"""Independent migration acceptance; every command uses the actual selected collection."""
from pathlib import Path
from type0_history import migrate_pinned_surface, restore_reference_surface, public_diagnostic
import argparse, ast, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PIN = "0b2051ecc0fd0459f1b114385de3bb2db1c1031e"
MASTER = "397a83b9d241b3708985aefd8dea93778f088b66"
WABT_SHA = "4aa0929db06c2376cc76f6d9e920dbde2ea6f1fd55bbaed6cd65167e9e39ecd3"
p = argparse.ArgumentParser(description=__doc__)
p.add_argument("group", choices=("core", "evidence", "surface", "math", "docs", "heavy"))
p.add_argument("--reference", type=Path, required=True)
p.add_argument("--output", type=Path, required=True)
p.add_argument("--racket", default=os.getenv("RACKET", "racket"))
p.add_argument("--pre-racket-root", type=Path, default=os.getenv("PRE_RACKET_ROOT"))
p.add_argument("--wabt-bin", type=Path, default=os.getenv("WABT_BIN"))
args = p.parse_args()
ref = args.reference.resolve()
out = args.output.resolve()
out.mkdir(parents=True, exist_ok=False)
racket = Path(shutil.which(args.racket) or args.racket).absolute()
raco = racket.parent / "raco"
if not racket.is_file() or not raco.is_file():
    raise SystemExit("BLOCKED: Racket/raco missing")
def git(repo, *rest):
    return subprocess.check_output(["git", "-C", str(repo), *rest], text=True).strip()
if git(ref, "rev-parse", "HEAD") != PIN or git(ref, "status", "--porcelain", "--untracked-files=no"):
    raise SystemExit("BLOCKED: reference must be clean and pinned")
if git(ROOT, "status", "--porcelain", "--untracked-files=no"):
    raise SystemExit("BLOCKED: candidate tracked tree must be clean")
head = git(ROOT, "rev-parse", "HEAD")
tree = git(ROOT, "rev-parse", "HEAD^{tree}")
racket_version = subprocess.check_output([str(racket), "--version"], text=True).strip()
if not re.search(r"\bv9\.3\b", racket_version):
    raise SystemExit("BLOCKED: requires Racket CS9.3")
metadata = {"candidate": head, "tree": tree, "reference": PIN, "racket": racket_version, "group": args.group}
(out/"subject.json").write_text(json.dumps(metadata, indent=2) + "\n")
base_env = dict(os.environ)
for key in ("PLTCOLLECTS", "PREPIE_PRINT_EXPANSION", "PREPIE_VERIFY_SOURCE",
            "PREPIE_EVIDENCE_CHECK", "PREPIE_PRECISE_CHECK"):
    base_env.pop(key, None)
base_env.update(PATH=str(racket.parent)+os.pathsep+base_env.get("PATH", ""), RACKET=str(racket), RACO=str(raco))
logs = out / "logs"; logs.mkdir()
records = []
def run(name, cmd, *, env=None, cwd=ROOT, reject=None, source=None, required=(), forbidden=(), timeout=180):
    started = time.monotonic()
    cmd = list(map(str, cmd))
    try:
        result = subprocess.run(cmd, cwd=cwd, env=base_env | (env or {}), text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
        code, text = result.returncode, result.stdout
        if reject is None:
            ok = code == 0 and all(mark in text for mark in required) and all(mark not in text for mark in forbidden)
        else:
            ok = (code != 0 and reject in text and "budget exhausted" not in text
                  and (source is None or re.search(re.escape(source.name)+r":\d+:\d+:", text)))
        status = ("EXPECTED-REJECTION" if reject is not None else "PASS") if ok else "FAIL"
    except subprocess.TimeoutExpired as exc:
        text = exc.stdout.decode(errors="replace") if isinstance(exc.stdout, bytes) else str(exc.stdout or "")
        code, status, ok = None, "BLOCKED-TIMEOUT", False
    (logs/(name+".log")).write_text(text)
    records.append({"name":name,"command":cmd,"cwd":str(cwd),"exit":code,"status":status,
                    "seconds":round(time.monotonic()-started,3),"diagnostic":reject,
                    "required":list(required)})
    (out/"receipt.json").write_text(json.dumps(metadata | {"steps":records}, indent=2)+"\n")
    print(status, name, flush=True)
    if not ok:
        raise SystemExit(f"unexpected result: {name}: see {logs/(name+'.log')}")
    return text

exp = ref / "research/experiments"
old_collection = exp / "base-surface-next"
legacy_collection = exp / "pre-pie-surface"
closeout = ref / "research/closeout"
coarse = exp / "checked-core/evidence/file-check.rkt"
precise = exp / "checked-core/sharing/compare.rkt"
def collect_env(path):
    return {"PLTCOLLECTS":str(path)+os.pathsep}
def trace(file_name, source, env, audit=False):
    text = run(file_name, [racket, source], env=env | {"PREPIE_PRINT_EXPANSION":"1"}
               | ({"PREPIE_VERIFY_SOURCE":"1"} if audit else {}),
               required=("PREPIE_INDEPENDENT_SOURCE_VERIFIED",) if audit else (),
               forbidden=() if audit else ("PREPIE_INDEPENDENT_SOURCE_VERIFIED",))
    blocks = re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n", text, re.S)
    if not blocks: raise SystemExit("missing checked source closure: "+file_name)
    if audit and text.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n") != len(blocks):
        raise SystemExit("not every closure has independent success: "+file_name)
    path = out/(file_name+".pp"); path.write_text(blocks[-1])
    return path
def independent_replay(label, tracefile):
    run(label+"-coarse", [racket,coarse,"--budget","100000000","--no-prefix-rechecks",tracefile],
        cwd=ref,required=("independent signature pass",))
    run(label+"-precise", [racket,precise,"--budget","100000000","--no-prefix-rechecks","--compare-coarse",tracefile],
        cwd=ref,required=("precise verify pass",))
def compare(label, old, new):
    run(label+"-scoped", [racket,HERE/"scoped-diff.rkt",ref,old,new],required=("exact scoped declarations",))

# Build a fresh real single-collection mount, separate from the old research
# collections. No package registration or shared installation is mutated.
with tempfile.TemporaryDirectory(prefix="pre-pie-migration-") as temp:
    mount = Path(temp)
    (mount/"pre-pie").symlink_to(ROOT, target_is_directory=True)
    formal_env = collect_env(mount)
    # Assert selected module paths, so no installed pre-pie fallback can
    # impersonate either implementation under test.
    def origin(name,env,expected):
        text=run(name,[racket,"-e","(require syntax/modresolve) (displayln (resolve-module-path 'pre-pie/lang/reader #f))"],env=env)
        path=Path(text.strip()).resolve()
        if path != expected.resolve(): raise SystemExit(f"wrong collection origin: {path}, expected {expected}")
    def materialize_history():
        # Keep the pinned history untouched. Materialize a second fixture
        # tree using explicit, counted source migrations, preserving exact
        # old core syntax (pack instead of former cons/list sugar). The old
        # reference still runs original files and the candidate runs these
        # migrated files; no filtering of checked declarations.
        migrated = mount / "history-migrated"
        shutil.copytree(old_collection / "examples", migrated)
        changes = {
          "quickstart.rkt": {"(list b a)": "(pack b (pack a null))"},
          "basic.rkt": {"(define (two x y) (list x y))": "(define (two x y) (pack x (pack y null)))",
                        "(list y x)": "(pack y (pack x null))",
                        "(ann (list Word Word)": "(ann (pack Word (pack Word null))"},
          "lists.rkt": {"(first (list x y))": "(first (pack x (pack y null)))",
                        "(ann (list x y)": "(ann (pack x (pack y null))",
                        "(cons x null)": "(pack x null)",
                        "(list null))": "(list Null null))", # preserve hygiene under shadowing
                        "(list Word (-> Word Word))": "(pack Word (pack (-> Word Word) null))",
                        "(pick-third (list x y z))": "(pick-third (pack x (pack y (pack z null))))",
                        "(ann (list Word Word Word)": "(ann (pack Word (pack Word (pack Word null)))",
                        "[_ : Word]) : Word\n  (match p [(list _) _])": "[outer : Word]) : Word\n  (match p [(list _) outer])",
                        "(preserve-outer (list x) y)": "(preserve-outer (pack x null) y)"},
          "negative/list-length.rkt": {"(list x x)": "(list Word x Word x)"},
          "negative/list-synth.rkt": {"(car (list x))": "(car (pack x null))"},
          "negative/cons-synth.rkt": {"(cons x null)": "(pack x null)"},
          "negative/top-match-duplicate.rkt": {"(list Word)": "(pack Word null)"},
        }
        for rel, edits in changes.items():
            path = migrated / rel
            source = path.read_text()
            for old_surface, new_surface in edits.items():
                if source.count(old_surface) != 1:
                    raise SystemExit("unexpected history migration occurrence: " + rel + " " + old_surface)
                source = source.replace(old_surface, new_surface)
            path.write_text(source)
        # Second migration preserves the exact old Split core for historical
        # source comparisons. Use explicit motives, not new named globals.
        projection_changes = {
            "basic.rkt": [("(car p)", "(split p (z Word) ((a b) a))", 1)],
            "lists.rkt": [
                ("(car p)", "(split p (z Word) ((a b) a))", 2),
                ("(car q)", "(split q (z Word) ((a b) a))", 2),
                ("(car (ann (pack x null) (Pair Word Null)))",
                 "(split (ann (pack x null) (Pair Word Null)) (z Word) ((a b) a))", 1),
                ("(car xs)", "(split xs (z U) ((a b) a))", 1)],
            "negative/list-synth.rkt": [
                ("(car (pack x null))", "(split (pack x null) (z Word) ((a b) a))", 1)],
            "negative/cons-synth.rkt": [
                ("(car (pack x null))", "(split (pack x null) (z Word) ((a b) a))", 1)],
        }
        e1="(product-compose (product-compose h g) f)"
        e2="(product-compose h (product-compose g f))"
        projection_changes["ctp/endomorphisms.rkt"] = [
            ("(car p)", "(split p (z Word) ((a b) a))", 3),
            ("(cdr p)", "(split p (z Word) ((a b) b))", 1),
            *[(f"({op} {v})", f"(split {v} (z EArr) ((a b) {field}))", 1)
              for v in ("g","f") for op,field in (("car","a"),("cdr","b"))],
            *[(f"({op} {e})", f"(split {e} (z EArr) ((a b) {field}))", count)
              for e,count in ((e1,2),(e2,1)) for op,field in (("car","a"),("cdr","b"))],
        ]
        for rel, edits in projection_changes.items():
            path = migrated / rel
            source = path.read_text()
            for old_surface, new_surface, count in edits:
                if source.count(old_surface) != count:
                    raise SystemExit("unexpected history projection migration occurrence: " + rel + " " + old_surface)
                source = source.replace(old_surface, new_surface)
            path.write_text(source)
        # Third migration removes the public explicit match motive. The
        # historical expression case is lowered to the same nested Split
        # and ascriptions, not merely a beta-equivalent application, to keep
        # the exact scoped declaration comparison meaningful.
        match_changes = {
            "lists.rkt": [
                ("(match p #:motive (q (= Word (split q (z Word) ((a b) a)) (split q (z Word) ((a b) a))))",
                 "(match p : (= Word (split p (z Word) ((a b) a)) (split p (z Word) ((a b) a)))"),
                ("(match p #:motive (q (= Null q q))", "(match p : (= Null p p)")],
            "negative/motive-wrong.rkt": [
                ("(match p #:motive (q (marked-A q))", "(match p : (marked-A p)")],
        }
        def motive(q):
            a = f"(ann {q} Marked)"
            return f"(= (marked-A {a}) (marked-x {a}) (marked-x {a}))"
        match_changes["records.rkt"] = [(
            "(match (make w) #:motive (q (= (marked-A q) (marked-x q) (marked-x q)))\n    [(marked A x p) p])",
            f"(split (ann (make w) Marked) (q {motive('q')})\n"
            f"    ((A rest) (split rest (r {motive('(pack A r)')})\n"
            f"      ((x tail) (split tail (t {motive('(pack A (pack x t))')})\n"
            f"        ((p end) p))))))")]
        for rel, edits in match_changes.items():
            path = migrated / rel
            source = path.read_text()
            for before, after in edits:
                if source.count(before) != 1:
                    raise SystemExit("unexpected history match migration occurrence: " + rel + " " + before)
                source = source.replace(before, after)
            path.write_text(source)
        # Native-module migration removes only the exact old registration
        # directives from disposable copies. The original fixture is still
        # executed and its entire ordered G1 closure is compared.
        module_changes = {
            "modules/client.rkt": "(imports construct project marked-A marked-proof token-A token-x token-proof)\n",
            "ctp/client.rkt": "(imports E EArr diagonal dupE)\n",
        }
        for rel, old_imports in module_changes.items():
            path = migrated / rel
            source = path.read_text()
            if source.count(old_imports) != 1:
                raise SystemExit("unexpected history import migration occurrence: " + rel)
            path.write_text(source.replace(old_imports, ""))
        # The final spelling-only migration is a line-exact audit of old
        # universe token positions in these disposable surface fixtures.
        migrate_pinned_surface(migrated)
        return migrated
    if args.group in ("surface","math","docs"):
        origin("formal-origin",formal_env,ROOT/"lang/reader.rkt")
        origin("reference-origin",collect_env(old_collection),old_collection/"pre-pie/lang/reader.rkt")
    if args.group=="core":
        for file in ("main.rkt","private/core.rkt","private/normalize.rkt",
                     "tests/core-test.rkt","tests/cli.sh"):
            expected = subprocess.check_output(["git","-C",str(ref),"show",MASTER+":"+file])
            if (ROOT/file).read_bytes()!=expected:
                raise SystemExit("frozen file changed: "+file)
        # #80 changes only source judgment hooks. Reverse the reviewed
        # migration patch on copied files, then require exact frozen bytes.
        with tempfile.TemporaryDirectory(prefix="source-local-hook-audit-") as td:
            frozen_copy=Path(td); (frozen_copy/"private").mkdir()
            for f in ("private/check.rkt","private/evidence-source.rkt"):
                shutil.copyfile(ROOT/f,frozen_copy/f)
            subprocess.run(["git","apply","--reverse","--unidiff-zero",str(HERE/"source-local-hooks.patch")],
                           cwd=frozen_copy,check=True)
            expected=subprocess.check_output(["git","-C",str(ref),"show",MASTER+":private/check.rkt"])
            if (frozen_copy/"private/check.rkt").read_bytes()!=expected:
                raise SystemExit("source checker outside reviewed hooks changed")
            if hashlib.sha256((frozen_copy/"private/evidence-source.rkt").read_bytes()).hexdigest()!="b7dc105f6caf73196602b093129ae1386a1f0605ae3f4262db0d2cb791bb87a4":
                raise SystemExit("source evidence producer outside reviewed hooks changed")
        for f,h in {
            "kernel.rkt":"fa2acf17c6bf2c7eb17320481eade160f26f3ac786f47466f74bf2c77e1f0f33",
            "private/checked-core.rkt":"2fb3d404089dc65c8e76122c4d729b178c9fe4d7ec4d3dbe1cb4a0204094952d",
            "private/scoped-evidence.rkt":"18511a241e8fe85f2f63d06b2665ed38d228231df260e2feb5bcdb5756911179",
            "private/precise-evidence.rkt":"1c2d6a12c1e2698d220b380bb03e12dbb190133a2cf5e3f2df95ae66f1255f92",
            "private/evidence.rkt":"c5de11bfc62188e88bc9d512f02b918ecb70c1e26ebcd575b01652104d426b39",
        }.items():
            if hashlib.sha256((ROOT/f).read_bytes()).hexdigest()!=h:
                raise SystemExit("frozen independent core/evidence file changed: "+f)
        run("frozen-source-mode-off", [racket,HERE/"source-mode-diff.rkt",ref,ROOT,
            ROOT/"examples/four.pp",ROOT/"examples/pairs.pp",ROOT/"examples/identity.pp",
            HERE/"fixtures/ordinary.pp"],required=("PASS frozen source-mode off scoped+behavior differential",))
        run("core-rackunit",[raco,"test",ROOT/"tests/core-test.rkt"],required=("156 tests passed",))
        run("legacy-cli",["bash","tests/cli.sh"])
        run("raw-ordinary",[racket,ROOT/"main.rkt",HERE/"fixtures/ordinary.pp"])
    elif args.group=="evidence":
        run("ordinary-api",[racket,HERE/"ordinary-api.rkt",HERE/"fixtures/ordinary.pp"],
            required=("PASS source-only/independent verified distinction",))
        run("formal-check-boundary",[raco,"test",HERE/"check-boundary.rkt"])
        run("formal-kernel-reference",[racket,HERE/"kernel-reference.rkt"],required=("TOTAL 46",))
        run("formal-kernel-independent-reference",[racket,HERE/"kernel-independent-reference.rkt"],required=("INDEPENDENT-TOTAL 30",))
        run("formal-typed-math",[racket,HERE/"replay-source.rkt","--budget","100000000",
            exp/"typed-base-math/ordinary.pp",exp/"typed-base-math/ctp-finite.pp"],required=("35 declarations","30 declarations"))
        # Identical raw source is independently checked by the two frozen research verifiers.
        independent_replay("ordinary-reference",HERE/"fixtures/ordinary.pp")
        for file in ("check.rkt","independent-check.rkt"):
            run("historical-"+file,[racket,exp/"checked-core"/file],cwd=ref)
        for directory in ("evidence","sharing"):
            run("historical-"+directory,["sh",exp/"checked-core"/directory/"run-regression.sh"],cwd=ref)
    elif args.group=="surface":
        run("local-bindings-p0", ["python3",ROOT/"research/80-local-bindings/run.py"],
            env=formal_env,required=("PASS local bindings:",),timeout=600)
        run("local-ssa", ["python3",HERE/"ssa-local/run.py"],
            env=formal_env,required=("PASS formal SSA:",),timeout=900)
        run("base-construction-migration", ["python3",HERE/"constructions/run.py"],
            env=formal_env,required=("PASS Base construction:",),timeout=600)
        run("explicit-pair-api", ["python3",HERE/"pair-interface/run.py"],
            env=formal_env,required=("PASS explicit pair API:",),timeout=600)
        run("type0-surface-name", ["python3",HERE/"type0/run.py"],
            env=formal_env,required=("PASS Type0:",),timeout=600)
        run("match-binding", ["python3",HERE/"match-binding/run.py"],
            env=formal_env,required=("PASS match binding:",),timeout=600)
        run("native-module-bindings", ["python3",HERE/"module-bindings/run.py"],
            env=formal_env,required=("PASS module bindings:",),timeout=600)
        run("typed-lambda-orthogonality", ["python3",HERE/"typed-lambda/run.py"],
            env=formal_env,required=("PASS typed lambda:",),timeout=600)
        run("record-schema-cross-module",
            ["python3",HERE/"record-schema/run.py","--racket",racket,
             "--output",out/"record-schema","--jobs","2"],
            env=formal_env,required=("PASS Record schema",),timeout=900)
        run("record-schema-local-ssa-interaction",
            ["python3",HERE/"record-ssa/run.py"],
            env=formal_env,required=("PASS integrated Record/SSA:",),timeout=600)
        # Both modern fixtures and negative examples are now written with
        # Type0. The old reference language must see its original U tokens,
        # never the candidate spelling. Reverse only audited lines in copies.
        reference_surface=mount/"reference-surface"
        reference_surface.mkdir()
        shutil.copytree(HERE/"fixtures",reference_surface/"fixtures")
        shutil.copytree(HERE/"negative",reference_surface/"negative")
        restore_reference_surface(reference_surface)
        old_client=reference_surface/"fixtures"/"client.rkt"
        text=old_client.read_text()
        line='(require "facade.rkt" (rename-in "provider.rkt" [Public Original] [seal original-pass]))\n'
        if text.count(line)!=1:
            raise SystemExit("unexpected reference client require")
        old_client.write_text(text.replace(line,line+"(imports Hidden pass Original original-pass)\n"))
        for file in ("same-source.rkt","client.rkt"):
            label=Path(file).stem
            src=HERE/"fixtures"/file
            old_src=reference_surface/"fixtures"/file
            old=trace(label+"-reference",old_src,collect_env(old_collection))
            new=trace(label+"-formal",src,formal_env)
            audited=trace(label+"-formal-audit",src,formal_env,audit=True)
            compare(label+"-old-new",old,new)
            compare(label+"-source-audit",new,audited)
            independent_replay(label+"-audit",audited)
        # The public cons is now one ordinary nondependent small-product function. Its old
        # two-value type is still rejected, but by type mismatch instead of
        # a missing name. Check both distinct diagnostics against actual code.
        negatives = {"annotation.rkt":"type mismatch",
                     "large-type.rkt":"large type is not an inhabitant of U",
                     "ordinary-cons.rkt":"unbound mathematical name","opacity.rkt":"type mismatch",
                     "private-refl.rkt":"private proof introduction","no-eta.rkt":"type mismatch"}
        for file,diagnostic in negatives.items():
            src=HERE/"negative"/file
            old_src=reference_surface/"negative"/file
            run("ref-negative-"+file,[racket,old_src],env=collect_env(old_collection),reject=diagnostic,source=old_src)
            for audited in (False,True):
                run("formal-negative-"+("audit-" if audited else "")+file,[racket,src],
                    env=formal_env | ({"PREPIE_VERIFY_SOURCE":"1"} if audited else {}),
                    reject=("type mismatch" if file == "ordinary-cons.rkt" else public_diagnostic(diagnostic)),source=src)
        old_record=HERE/"fixtures/old-record.rkt"
        run("old-record-original",[racket,old_record],env=collect_env(legacy_collection))
        run("old-record-formal-documented-delta",[racket,old_record],env=formal_env,
            reject="#:type-name Type",source=old_record)
        # Reuse exact history fixture data, not the old adapter's hardcoded
        # collection resolution. Explicitly select formal collection for
        # the same positive and negative source files.
        table={}
        module=ast.parse((old_collection/"check.py").read_text())
        for statement in module.body:
            if isinstance(statement,ast.Assign):
                for target in statement.targets:
                    if isinstance(target,ast.Name) and target.id in ("POS","NEG"):
                        table[target.id]=ast.literal_eval(statement.value)
        if len(table.get("POS",[]))!=9 or len(table.get("NEG",{}))!=31:
            raise SystemExit("unexpected pinned fixture manifest")
        migrated = materialize_history()
        for rel in table["POS"]:
            label=rel.replace("/","-").replace(".rkt","")
            src=old_collection/"examples"/rel
            # Same old/new program, both truly instantiated, formal actual
            # audit mode. Canonical correspondence checked independently.
            old=trace("history-"+label+"-ref",src,collect_env(old_collection))
            new=trace("history-"+label+"-formal",migrated/rel,formal_env,audit=True)
            compare("history-"+label,old,new)
            independent_replay("history-"+label,new)
        for rel,diagnostic in table["NEG"].items():
            src=old_collection/"examples/negative"/rel
            run("history-original-negative-"+rel,[racket,src],env=collect_env(old_collection),
                reject=diagnostic,source=src)
            src=migrated/"negative"/rel
            if rel == "schema-export.rkt":
                # The exact original still rejected above. This formal migration
                # changes only the historical schema-export boundary; its
                # existing Type0 spelling adapter is the sole source edit.
                assert diagnostic == "provided identifier is not defined or required"
                ordinary = trace("history-schema-export-formal",src,formal_env)
                audited = trace("history-schema-export-formal-audit",src,formal_env,audit=True)
                compare("history-schema-export-formal-source-audit",ordinary,audited)
                independent_replay("history-schema-export-formal",audited)
                continue
            run("history-negative-"+rel,[racket,src],env=formal_env | {"PREPIE_VERIFY_SOURCE":"1"},
                reject=public_diagnostic(diagnostic),source=src)
    elif args.group=="math":
        src=HERE/"fixtures/math-client.rkt"
        audited=trace("math-client-audit",src,formal_env,audit=True)
        independent_replay("math-client",audited)
        # Existing nontrivial finite category fixture via formal collection,
        # not a full import or new category implementation.
        migrated=materialize_history()
        trace("ctp-client-reference",old_collection/"examples/ctp/client.rkt",collect_env(old_collection))
        ctp=trace("ctp-client-formal",migrated/"ctp/client.rkt",formal_env,audit=True)
        independent_replay("ctp-client",ctp)
    elif args.group=="docs":
        run("tutorial-formal",["python3",ROOT/"docs/tutorial-zh/run.py","--recheck"],env=formal_env,timeout=600)
        # The pre-existing questions are tested under their own old/new
        # research collections, not substituted for the formal tutorial.
        run("questions-historical",["python3",ref/"docs/questions-zh/examples/check.py"],cwd=ref,timeout=300)
    elif args.group=="heavy":
        if not args.pre_racket_root or not args.wabt_bin:
            raise SystemExit("BLOCKED: heavy group requires frozen PreRacket and WABT")
        run("formal-budget-boundaries",[racket,HERE/"formal-boundaries.rkt",ref],timeout=400,
            required=("53 declarations; verification 31542480 exact","103 declarations; verification 41558084 exact"))
        run("pinned-tree",[ "python3",closeout/"verify-tree.py",PIN],cwd=ref)
        for group in ("core","surface","evidence","performance","wasm","boundaries","docs"):
            run("pinned-"+group,["python3",closeout/"independent-regressions.py",ref,group,
                                 "--output",out/("pinned-"+group),
                                 "--pre-racket-root",args.pre_racket_root.resolve(),"--wabt-bin",args.wabt_bin.resolve()],
                cwd=ref,timeout=1200)
if git(ROOT, "status", "--porcelain", "--untracked-files=no"):
    raise SystemExit("candidate tracked tree modified by tests")
if git(ref, "status", "--porcelain", "--untracked-files=no"):
    raise SystemExit("reference tracked tree modified by tests")
print(f"PASS migration {args.group}: {len(records)} command results; see receipt.json")
