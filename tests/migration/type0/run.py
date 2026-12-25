"""Type0 is one lexical public token; checked core remains stock U."""
from pathlib import Path
import os,re,subprocess,tempfile
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
RACKET=os.environ.get("RACKET","racket")
POS=("positive","explicit-user-rename","alias-client","host-template-client","unused-host-u")
NEG={
    "bad-host-u":"native binding is not a checked mathematical name",
    "bad-host-type0":"native binding is not a checked mathematical name",
    "bad-copy-keyword":"native binding is not a checked mathematical name",
    "bad-phase":"unbound mathematical name",
    "bad-old-macro":"unbound mathematical name",
    "bad-old-u":"unbound mathematical name",
    "bad-Type":"unbound mathematical name",
    "bad-Type1":"unbound mathematical name",
    "bad-Level":"unbound mathematical name",
    "bad-self":"Type0 is a large type, not an inhabitant of Type0",
    "bad-large":"large type is not an inhabitant of Type0",
    "bad-export-u":"not included",
    "bad-export-type":"not included",
}
with tempfile.TemporaryDirectory(prefix="prepie-type0-") as td:
    mount=Path(td);(mount/"pre-pie").symlink_to(ROOT,target_is_directory=True)
    env=os.environ | {"PLTCOLLECTS":str(mount)+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"}
    def run(src,audit):
        return subprocess.run([RACKET,str(src)],cwd=ROOT,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=240)
    for name in POS:
        traces=[]
        for audit in (False,True):
            r=run(HERE/(name+".rkt"),audit)
            assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
            blocks=re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",r.stdout,re.S)
            assert blocks and r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==len(blocks)*int(audit),(name,audit)
            assert re.search(r"(?<![\w-])U(?![\w-])",blocks[-1]),(name,blocks[-1])
            assert not re.search(r"(?<![\w-])Type0(?![\w-])",blocks[-1]),(name,blocks[-1])
            path=mount/f"{name}-{audit}.pp";path.write_text(blocks[-1]);traces.append(path)
            print("PASS",name,audit,flush=True)
        r=subprocess.run([RACKET,str(HERE.parent/"scoped-diff.rkt"),str(ROOT),*map(str,traces)],capture_output=True,text=True,timeout=240)
        assert r.returncode==0 and "exact scoped declarations" in r.stdout,(r.stdout,r.stderr)
    for name,needle in NEG.items():
        p=HERE/(name+".rkt")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(r"\.rkt:\d+:\d+:",r.stderr),r.stderr
            print("PASS rejection",name,audit,flush=True)
    # Raw legacy source retains its own U spelling and diagnostics.
    raw=mount/"raw.pp";raw.write_text("(: bad U)\n(define bad U)\n")
    r=subprocess.run([RACKET,str(ROOT/"main.rkt"),str(raw)],capture_output=True,text=True,timeout=240)
    assert r.returncode!=0 and "U is a large type, not an inhabitant of U" in (r.stdout+r.stderr),(r.stdout,r.stderr)
    assert "Type0" not in (r.stdout+r.stderr),(r.stdout,r.stderr)
    print("PASS raw core U diagnostic unchanged",flush=True)
print(f"PASS Type0: {len(POS)} positive + {len(NEG)} negative modules in both modes; raw U retained")
