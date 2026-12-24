"""Compare exact same source #lang ctp body with old versus Null-terminal records.

Uses disposable copies of legacy adapter for trace only, and a shared frozen
stock reader for deterministic normalization tick thresholds. No production
source modified. The same full checked source closure is replayed.
"""
import os,sys,subprocess,tempfile,shutil,re
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROOT=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else HERE.parents[2]
STOCK=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else ROOT
RACKET=os.environ.get("RACKET","racket")
legacy=STOCK/"research/experiments/pre-pie-surface"
src=legacy/"examples/ctp/endomorphisms.rkt"
assert src.is_file()
new=(HERE/"pre-pie/language.rkt").read_text()
# Exact trace block, as used by new adapter.
start=new.index('  (when (equal? (getenv "PREPIE_PRINT_EXPANSION") "1")')
end=new.index('\n  (map (lambda (key)',start)
trace=new[start:end]
with tempfile.TemporaryDirectory(prefix="prepie-null-profile-") as tmp:
    t=Path(tmp)
    shutil.copytree(STOCK/"private",t/"private")
    dst=t/"research/experiments/legacy-profile"
    shutil.copytree(legacy/"pre-pie",dst/"pre-pie")
    old=dst/"pre-pie/language.rkt"
    s=old.read_text()
    needle='  (call-with-budget 100000000 (lambda () (elaborate (collect next))))'
    assert s.count(needle)==1
    old.write_text(s.replace(needle,'  (define all (collect next))\n  (call-with-budget 100000000 (lambda () (elaborate all)))\n'+trace))
    files=[]
    for label,collection in [("last-field",dst),("Null-tail",HERE)]:
        env=os.environ|{"PLTCOLLECTS":str(collection)+os.pathsep,
                         "PREPIE_PRINT_EXPANSION":"1"}
        r=subprocess.run([RACKET,str(src)],env=env,cwd=ROOT,capture_output=True,text=True,timeout=180)
        assert r.returncode==0,r.stderr
        blocks=re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",r.stdout,flags=re.S)
        assert blocks
        file=t/(label+".pp")
        file.write_text(blocks[-1]); files.append(str(file))
        print(label, len(blocks[-1].encode()), "trace bytes", flush=True)
    r=subprocess.run([RACKET,str(HERE/"threshold.rkt"),*files],cwd=ROOT,capture_output=True,text=True,timeout=180)
    assert r.returncode==0,r.stderr
    print(r.stdout)
