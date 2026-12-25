"""Exercise the six ordinary functions using the actual Base language."""
from pathlib import Path
import os, re, subprocess, tempfile
from negative_cases import CASES
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
RACKET=os.environ.get("RACKET","racket")
EXPECTED={
 "large-domain-pair":"Type0 is a large type","large-domain-first":"Type0 is a large type",
 "large-family-output":"Type0 is a large type","large-ordinary-cons":"Type0 is a large type",
 "large-ordinary-cdr":"Type0 is a large type","large-domain-second":"Type0 is a large type",
 "neutral-eta-not-defeq":"type mismatch","nonvariable-not-abstracted":"type mismatch",
 "duplicate-shadows-first":"type mismatch","old-unary-car-not-projection":"type mismatch",
 "old-unary-cdr-not-projection":"type mismatch","old-family-cons":"lambda requires a Pi type",
 "bare-project":"unbound mathematical name","project-no-arity":"unbound mathematical name",
 "pack-no-expected-type":"pack needs a Sigma type","old-pair":"unbound mathematical name",
 "old-1st":"unbound mathematical name","old-2nd":"unbound mathematical name",
 "bare-project-second":"unbound mathematical name","project-first-call":"unbound mathematical name",
 "project-second-call":"unbound mathematical name","large-ordinary-car":"Type0 is a large type",
 "bad-dependent-tail":"type mismatch",
}
assert EXPECTED.keys()==CASES.keys()
with tempfile.TemporaryDirectory(prefix="prepie-pair-api-") as td:
    mount=Path(td); (mount/"pre-pie").symlink_to(ROOT,target_is_directory=True)
    env=os.environ | {"PLTCOLLECTS":str(mount)+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"}
    def run(path,audit):
        return subprocess.run([RACKET,str(path)],cwd=ROOT,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=240)
    for name in ("positive","first-class","modules"):
        for audit in (False,True):
            r=run(HERE/(name+".rkt"),audit)
            assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
            starts=r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
            assert starts>0 and starts==r.stdout.count("PREPIE_CHECKED_SOURCE_END\n")
            assert r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==starts*int(audit)
            print("PASS",name,audit,starts,flush=True)
    for name,body in CASES.items():
        p=mount/(name+".rkt");p.write_text("#lang pre-pie\n"+body+"\n")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and EXPECTED[name] in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(re.escape(p.name)+r":\d+:\d+:",r.stderr),r.stderr
            print("PASS rejection",name,audit,flush=True)
print(f"PASS explicit pair API: 3 positive + {len(CASES)} negative modules in both modes",flush=True)
