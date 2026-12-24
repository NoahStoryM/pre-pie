"""Real module instantiation, negative diagnostics, and optional independent traces."""
from pathlib import Path
import os, sys, subprocess, tempfile, time, re
HERE = Path(__file__).resolve().parent
ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parents[2]
RACKET = os.environ.get("RACKET", "racket")
COARSE = os.environ.get("PREPIE_EVIDENCE_CHECK")
PRECISE = os.environ.get("PREPIE_PRECISE_CHECK")
ENV = os.environ | {"PLTCOLLECTS": str(HERE) + os.pathsep,
                    "PREPIE_PRINT_EXPANSION": "1"}
POS = ["quickstart.rkt", "basic.rkt", "records.rkt", "lists.rkt",
       "hygiene.rkt", "inline-equivalence.rkt", "modules/client.rkt",
       "ctp/endomorphisms.rkt", "ctp/client.rkt"]
NEG = {
    "accessor-collision.rkt":"duplicate mathematical/type binding",
    "closed-motive-limit.rkt":"expected result not syntactically available",
    "cons-synth.rkt":"pack needs a Sigma type to check against",
    "dependent-constructor.rkt":"type mismatch",
    "empty-top-wrong.rkt":"type mismatch",
    "empty-wrong.rkt":"type mismatch",
    "forward-field.rkt":"unbound mathematical name",
    "inline-forward.rkt":"unbound mathematical name",
    "inline-opacity.rkt":"type mismatch",
    "large-as-small.rkt":"large type is not an inhabitant of U",
    "list-bad-tail.rkt":"type mismatch",
    "list-large-as-small.rkt":"large type is not an inhabitant of U",
    "list-length.rkt":"type mismatch",
    "list-synth.rkt":"pack needs a Sigma type to check against",
    "missing-type-name.rkt":"#:type-name Type",
    "motive-wrong.rkt":"type mismatch",
    "multiple-clauses.rkt":"only one irrefutable record/List pattern clause supported",
    "nested-pattern.rkt":"only irrefutable identifier field patterns supported",
    "nominal-hold.rkt":"expected record or annotated definition",
    "opaque-reveal.rkt":"type mismatch",
    "pattern-arity.rkt":"record pattern arity",
    "pattern-duplicate.rkt":"invalid or duplicate mathematical binders",
    "same-name.rkt":"record constructor and #:type-name must differ",
    "schema-export.rkt":"provided identifier is not defined or required",
    "top-match-duplicate.rkt":"duplicate mathematical binding",
    "type-value-collision.rkt":"duplicate mathematical/type binding",
    "value-type-collision.rkt":"duplicate mathematical/type binding",
    "list-pattern-arity.rkt":"List pattern arity",
    "record-empty-wrong.rkt":"type mismatch",
    "match-shadow.rkt":"pattern constructor shadowed by local mathematical binding",
    "namespace-base.rkt":"duplicate mathematical/type binding",
}
with tempfile.TemporaryDirectory(prefix="prepie-base-surface-") as tmp:
    for rel in POS:
        start = time.monotonic()
        r = subprocess.run([RACKET,str(HERE/"examples"/rel)],cwd=ROOT,env=ENV,
                           capture_output=True,text=True,timeout=180)
        assert r.returncode==0,(rel,r.stderr)
        blocks=re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",
                          r.stdout,flags=re.S)
        assert blocks,rel
        pp=Path(tmp)/rel.replace("/","-").replace(".rkt",".pp")
        pp.write_text(blocks[-1])
        if rel=="inline-equivalence.rkt":
            exact=subprocess.run([RACKET,str(HERE/"exact-inline.rkt"),str(pp)],cwd=ROOT,
                                 capture_output=True,text=True,timeout=180)
            assert exact.returncode==0,exact.stdout+exact.stderr
            print(exact.stdout.strip(),flush=True)
        for tool,expected in [(COARSE,"independent signature pass"),(PRECISE,"precise verify pass")]:
            if not tool: continue
            e=subprocess.run([RACKET,tool,"--budget","100000000","--no-prefix-rechecks",str(pp)],
                             cwd=ROOT,capture_output=True,text=True,timeout=180)
            assert e.returncode==0,(rel,e.stdout,e.stderr)
            assert expected in e.stdout,(rel,e.stdout)
            print(e.stdout.strip().replace(str(pp),rel),flush=True)
        print(f"PASS {rel} {time.monotonic()-start:.3f}s",flush=True)
    for rel,needle in NEG.items():
        r=subprocess.run([RACKET,str(HERE/"examples"/"negative"/rel)],cwd=ROOT,env=ENV,
                         capture_output=True,text=True,timeout=180)
        assert r.returncode!=0 and needle in r.stderr,(rel,r.stderr)
        assert "budget exhausted" not in r.stderr,(rel,r.stderr)
        assert re.search(re.escape(rel)+r":\d+:\d+:",r.stderr),(rel,r.stderr)
        print(f"PASS negative/{rel} [{needle}; source location retained]",flush=True)
print(f"{len(POS)} positive + {len(NEG)} negative = {len(POS)+len(NEG)} actual module-instantiation tests passed"
      + ("; #55 trace recheck" if COARSE else "")
      + ("; #58 precise trace recheck" if PRECISE else ""),flush=True)
