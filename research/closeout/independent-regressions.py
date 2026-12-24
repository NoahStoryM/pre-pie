from pathlib import Path
import argparse,os,sys,re,subprocess,time,json,shutil
p=argparse.ArgumentParser(description="Independent historical regression groups")
p.add_argument("repository",type=Path)
p.add_argument("group",choices=("core","surface","evidence","performance","wasm","boundaries","docs"))
p.add_argument("--output",type=Path,required=True,help="fresh output directory for this group")
p.add_argument("--racket",default=os.environ.get("RACKET","racket"))
p.add_argument("--pre-racket-root",type=Path,default=os.environ.get("PRE_RACKET_ROOT"))
p.add_argument("--wabt-bin",type=Path,default=os.environ.get("WABT_BIN"))
args=p.parse_args()
ROOT=args.repository.resolve()
GROUP=args.group
OUT=args.output.resolve()
OUT.mkdir(parents=True,exist_ok=False)
(OUT/"logs").mkdir()
exe=shutil.which(args.racket)
if not exe: raise SystemExit("Racket not found")
RACKET=Path(exe).absolute()
RACO=RACKET.parent/"raco"
if not RACO.is_file(): raise SystemExit("raco not found alongside racket")
env=os.environ|{"PATH":str(RACKET.parent)+os.pathsep+os.environ["PATH"],"RACKET":str(RACKET)}
BASE=Path(__file__).resolve().parent
commit=subprocess.check_output(["git","-C",str(ROOT),"rev-parse","HEAD"],text=True).strip()
tree=subprocess.check_output(["git","-C",str(ROOT),"rev-parse","HEAD^{tree}"],text=True).strip()
dirty=subprocess.check_output(["git","-C",str(ROOT),"status","--porcelain","--untracked-files=no"],text=True)
if dirty: raise SystemExit("Tracked source changes: use clean checkout")
(OUT/"subject.json").write_text(json.dumps({"commit":commit,"tree":tree,"repository":str(ROOT),"racket":str(RACKET)},indent=2)+"\n")
results=[]
X=Path('research/experiments')
C=X/'checked-core'
E=C/'evidence'
S=C/'sharing'
def run(name,args,expect=None,extra_env=None,timeout=240):
    env1=env| (extra_env or {})
    args=[str(a) for a in args]
    if args[0]=="racket": args[0]=str(RACKET)
    if args[0]=="raco": args[0]=str(RACO)
    start=time.monotonic()
    try:
        p=subprocess.run([str(a) for a in args],cwd=ROOT,env=env1,
                         stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=timeout)
        output=p.stdout;rc=p.returncode
        if isinstance(expect,tuple):
            # An explicitly predicted budget no-judgment is a HOLD, not acceptance.
            marker,other=expect
            ok=rc!=0 and marker in output and other in output
            status='EXPECTED-HOLD' if ok else 'FAIL'
        else:
            ok=(rc==0 and (expect is None or expect in output))
            status='PASS' if ok else 'FAIL'
    except subprocess.TimeoutExpired as exc:
        output=str(exc.stdout or '');rc=None;status='TIMEOUT';ok=False
    path=OUT/'logs'/(name+'.log'); path.write_text(output)
    count=re.findall(r'\b([0-9]+) tests? passed\b',output)
    record={'name':name,'status':status,'exit':rc,'elapsed_s':round(time.monotonic()-start,3),
            'cmd':[str(a) for a in args],'tests':count,'log':str(path)}
    with (OUT/f'{GROUP}.jsonl').open('a') as f:f.write(json.dumps(record)+'\n')
    print(status,name, f"{record['elapsed_s']}s", 'tests='+','.join(count) if count else '',flush=True)
    results.append(ok)
    return ok

# The full #54 fixture is assembled from the exact this-commit source recipe.
def ctp54():
    e=ROOT/X
    paths=['ctp/category.pp','architecture-audit-49/path-end-category.pp','architecture-audit-49/path-category.pp',
           'ctp-constructors/opposite.pp','ctp-constructors/product.pp','ctp-constructors/category-constructors.pp',
           'ctp-constructors/product-functors.pp','ctp-constructors/functor-between.pp','ctp-constructors/two-factor.pp']
    texts=[(e/p).read_text() for p in paths]
    texts[2]=texts[2].split('(: Selector U)')[0]
    p=OUT/'ctp54.pp';p.write_text('\n'.join(texts));return p
BUDGET='pre-pie: normalization budget exhausted (no judgment)'
if GROUP=='core':
    run('version',['racket','--version'])
    run('core-rackunit',['raco','test','tests/core-test.rkt'])
    run('cli',['bash','tests/cli.sh'])
    for name in ['coarsen','ctp','dependent-records','executable','product-layout','refine','truncation','architecture-audit-49','ctp-constructors']:
        run('rackunit-'+name,['raco','test',X/name/'check.rkt'])
    for name in ['examples/four.pp','examples/pairs.pp','examples/identity.pp',
                 str(X/'refine/subset.pp'),str(X/'coarsen/prop-bundles.pp'),str(X/'coarsen/split-classifier.pp'),
                 str(X/'ctp/category.pp'),str(X/'executable/classifier.pp'),str(X/'product-layout/layout.pp'),
                 str(X/'truncation/trunc-interface.pp')]:
        run('cli-'+Path(name).stem,['racket','main.rkt',name])
    run('dependent-records-entry',['racket',X/'dependent-records/check.rkt'])
    run('ctp-constructors-independent',['racket',X/'ctp-constructors/independent-check.rkt'])
    run('sealed-host-identity',['raco','test',X/'sealed-interface/host-identity.rkt'])
elif GROUP=='surface':
    run('pre-pie-surface',['raco','test',X/'pre-pie-surface/check.rkt'])
    p_env={'PLTCOLLECTS':str(ROOT/X/'pre-pie-surface')+os.pathsep}
    for f in ['records.rkt','modules/client.rkt','modules/macro-client.rkt','ctp/endomorphisms.rkt','ctp/client.rkt','identity/refl.rkt','identity/client.rkt']:
        run('old-surface-'+f.replace('/','-'),['racket',X/'pre-pie-surface/examples'/f],extra_env=p_env)
    run('base-sharing',['python3',X/'base-sharing/check.py',ROOT])
    trace_env={'PREPIE_EVIDENCE_CHECK':str(ROOT/E/'file-check.rkt'),
               'PREPIE_PRECISE_CHECK':str(ROOT/S/'compare.rkt')}
    run('null-record-surface',['python3',X/'null-record-surface/check.py',ROOT],extra_env=trace_env,timeout=600)
    run('base-surface-next',['python3',X/'base-surface-next/check.py',ROOT],extra_env=trace_env,timeout=900)
    run('uniform-record-baseline',['python3',X/'uniform-record-baseline/check.py',ROOT,ROOT],timeout=300)
    run('typed-base-ordinary-negative',['python3',X/'typed-base-math/check-negative.py',ROOT])
elif GROUP=='evidence':
    run('checked-core-pr53',['raco','test',C/'check.rkt'])
    run('checked-core-independent',['raco','test',C/'independent-check.rkt'])
    run('coarse-regression',['sh',E/'run-regression.sh'])
    run('coarse-assembled',['racket',E/'assembled-check.rkt'],(BUDGET,'record-expanded: stock/export pass (53 declarations)'))
    run('coarse-record-threshold',['racket',E/'record-budget-check.rkt'])
    run('coarse-stats',['racket',E/'evidence-stats.rkt'])
    p=ctp54()
    run('coarse-ctp54',['racket',E/'file-check.rkt','--budget','100000000','--no-prefix-rechecks',p],(BUDGET,'stock/export pass (103 declarations)'))
    run('precise-regression',['sh',S/'run-regression.sh'])
    run('precise-assembled',['racket',S/'assembled.rkt'])
    run('precise-check-only',['racket',S/'assembled.rkt','--check-only'],(BUDGET,'record-expanded: stock/export pass (53 declarations)'))
    run('precise-record-prefix',['racket',S/'record-prefix.rkt'])
    run('precise-ctp54',['racket',S/'compare.rkt','--budget','100000000','--no-prefix-rechecks','--compare-coarse',p])
    run('typed-base-math',['racket',S/'compare.rkt','--budget','100000000','--compare-coarse',X/'typed-base-math/ordinary.pp',X/'typed-base-math/ctp-finite.pp'])
    run('typed-base-scoped',['racket',X/'typed-base-math/scoped-equality.rkt',ROOT,X/'typed-base-math/ordinary.pp'])
elif GROUP=='performance':
    run('normalization-baseline',['racket',X/'normalization-baseline/measure.rkt','--candidate'],timeout=400)
    run('record-sharing',['racket',X/'record-sharing/check.rkt'],timeout=400)
    run('record-sharing-profile',['racket',X/'record-sharing/profile.rkt'],timeout=400)
    run('uniform-record-cost',['racket',X/'uniform-record-baseline/representation-cost.rkt',ROOT])
    run('null-record-profile',['python3',X/'null-record-surface/profile.py',ROOT,ROOT],timeout=240)
    # Exact thresholds and remaining Null-tail semantics are separate review
    # drivers, avoiding repeating all long binary searches on known boundaries.
elif GROUP=='wasm':
    if not args.pre_racket_root or not args.wabt_bin:
        raise SystemExit("wasm needs --pre-racket-root and --wabt-bin")
    frozen=Path(args.pre_racket_root).resolve()
    wabt=Path(args.wabt_bin).resolve()
    actual=subprocess.check_output(["git","-C",str(frozen),"rev-parse","HEAD"],text=True).strip()
    if actual!="865d51b009e3684ec08ca397a79ed661f85f5a07":
        raise SystemExit("Unexpected frozen PreRacket commit: "+actual)
    if subprocess.check_output(["git","-C",str(frozen),"status","--porcelain","--untracked-files=no"],text=True):
        raise SystemExit("Frozen PreRacket tracked source modified")
    collect=OUT/"collects";collect.mkdir()
    (collect/"pre-racket").symlink_to(frozen/"pkgs/pre-racket-lib",target_is_directory=True)
    pre_env={"PATH":str(wabt)+os.pathsep+env["PATH"],"PLTCOLLECTS":str(collect)+os.pathsep}
    (OUT/"bridge-dependency.json").write_text(json.dumps({"pre_racket":actual,"wabt_bin":str(wabt),"expected_wabt_release":"1.0.36","historically_verified_release_sha256":"4aa0929db06c2376cc76f6d9e920dbde2ea6f1fd55bbaed6cd65167e9e39ecd3"},indent=2)+"\n")
    # Confirm exact binaries available; no attempt to switch historical versions.
    for tool in ['wat2wasm','wasm-validate','wasm-interp']:
        run('dependency-'+tool,[str(wabt/tool),'--version'],expect="1.0.36",extra_env=pre_env)
    run('erasure-probes',['raco','test',X/'shared/erasure-probes.rkt'],extra_env=pre_env)
    for name,entry in [('classifier','executable/frozen-pre-racket.rkt'),('shared','shared/run.rkt'),
        ('product-layout','product-layout/run.rkt'),('open-composition','open-composition/run.rkt'),
        ('module-link','module-link/run.rkt'),('sealed-interface','sealed-interface/run.rkt')]:
        out=OUT/('wasm-'+name)
        run('wasm-'+name,['racket',X/entry,out],extra_env=pre_env,timeout=300)
elif GROUP=="boundaries":
    run("precise-record-boundary",["racket",BASE/"independent-precise-boundary.rkt",ROOT,"records","31542480"])
    run("precise-ctp-boundary",["racket",BASE/"independent-precise-boundary.rkt",ROOT,ctp54(),"41558084"])
    run("null-tail-keypoints",["racket",BASE/"independent-null-tail-keypoints.rkt",ROOT],timeout=300)
    run("uniform-record-precise",["racket",S/"compare.rkt","--budget","100000000","--compare-coarse",X/"uniform-record-baseline/singleton.pp"])
elif GROUP=="docs":
    run("tutorial",["python3","docs/tutorial-zh-base-candidate/run.py","--recheck"],timeout=600)
    run("questions-zh",["python3","docs/questions-zh/examples/check.py"],timeout=600)
    for name in ("common","base"):
        trace=OUT/("questions-"+name+".pp")
        r=run("questions-trace-"+name,["racket",f"docs/questions-zh/examples/{name}.rkt"],extra_env={"PLTCOLLECTS":str(ROOT/X/"base-surface-next")+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"})
        if r:
            blocks=re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",(OUT/"logs"/("questions-trace-"+name+".log")).read_text(),flags=re.S)
            if not blocks:
                print("FAIL missing checked source trace", name); results.append(False); continue
            trace.write_text(blocks[-1])
            run("questions-coarse-"+name,["racket",E/"file-check.rkt","--budget","100000000","--no-prefix-rechecks",trace],expect="independent signature pass")
            run("questions-precise-"+name,["racket",S/"compare.rkt","--budget","100000000","--no-prefix-rechecks","--compare-coarse",trace],expect="precise verify pass")
else: raise SystemExit("unknown group")
if not all(results): raise SystemExit(1)

