"""G1 native module binding, lexical syntax identity and actual rechecking."""
from pathlib import Path
import hashlib, os, re, shutil, subprocess, tempfile
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
RACKET=os.environ.get("RACKET","racket")
RACO=os.environ.get("RACO",str(Path(shutil.which(RACKET) or RACKET).parent/"raco"))
POS=("client","math-shadow","alias-syntax","use-host-math-macro","phase","local-shadow",
     "directive-alias","local-keyword","top-define-shadow","colon-record","keyword-client",
     "keyword-rename-client","real-marker-use","pattern-directive")
NEG={
    "bad-pattern-directive":"only leading match-define forms",
    "bad-colon-binder":"invalid or duplicate mathematical binders",
    "bad-host-lambda":"Racket lambda is not mathematical syntax",
    "bad-host-word":"native binding is not a checked mathematical name",
    "bad-keyword-copy":"native binding is not a checked mathematical name",
    "bad-phase":"unbound mathematical name",
    "bad-forward":"forward or recursive mathematical declaration",
    "bad-self":"forward or recursive mathematical declaration",
    "bad-directive":"native module directive cannot be shadowed",
    "bad-imports":"use native require",
    "bad-top-define-shadow":"top-level declaration token is shadowed",
    "bad-colon":"expected record or annotated definition",
    "bad-directive-alias":"expected record or annotated definition",
    "bad-excluded":"unbound mathematical name",
    "bad-forgery":"native binding is not a checked mathematical name",
    "bad-host-use":"mathematical binding is not a host expression",
    "bad-opaque":"type mismatch",
    "unchecked-consumer":"type mismatch",
}
with tempfile.TemporaryDirectory(prefix="prepie-module-bindings-") as td:
    mount=Path(td); (mount/"pre-pie").symlink_to(ROOT,target_is_directory=True)
    copied=mount/"fixtures"
    shutil.copytree(HERE,copied,ignore=shutil.ignore_patterns("compiled","__pycache__"))
    env=os.environ | {"PLTCOLLECTS":str(mount)+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"}
    def run(path,audit):
        return subprocess.run([RACKET,str(path)],cwd=ROOT,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=240)
    def check_pos(name,audit,where=copied):
        r=run(where/(name+".rkt"),audit)
        assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
        starts=r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
        assert starts and starts==r.stdout.count("PREPIE_CHECKED_SOURCE_END\n")
        assert r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==starts*int(audit),(name,audit)
        if name=="client":
            # G1 retains provider A, secret, id, private, even though secret
            # is unused, with exactly 3 core library and 3 local declarations.
            final = re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",r.stdout,re.S)[-1]
            assert final.count("(: ")==10,(name,final)
        return r
    for name in POS:
        for audit in (False,True):
            check_pos(name,audit)
            print("PASS",name,audit,flush=True)
    for name,needle in NEG.items():
        p=copied/(name+".rkt")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(r"\.rkt:\d+:\d+:",r.stderr),r.stderr
            if name=="bad-directive":
                assert "ROUTED_NATIVE_REQUIRE" not in r.stdout,r.stdout
            print("PASS rejection",name,audit,flush=True)
    # Compilation is not mathematical certification, and the actual compiled
    # code must recheck in a fresh Racket process. Work only on copied inputs.
    compile_env=env|{"PREPIE_VERIFY_SOURCE":"0","PREPIE_PRINT_EXPANSION":"0"}
    r=subprocess.run([RACO,"make",str(copied/"client.rkt"),str(copied/"keyword-client.rkt"),
                      str(copied/"use-host-math-macro.rkt"),str(copied/"unchecked-consumer.rkt")],
                     cwd=ROOT,env=compile_env,capture_output=True,text=True,timeout=240)
    assert r.returncode==0,(r.stdout,r.stderr)
    for name in ("client","keyword-client","use-host-math-macro"):
        check_pos(name,True)
        print("PASS cold compiled",name,flush=True)
    r=run(copied/"unchecked-consumer.rkt",True)
    assert r.returncode!=0 and "type mismatch" in r.stderr,r.stderr
    print("PASS compiled marker is not proof; invalid required unit rejected",flush=True)
print(f"PASS module bindings: {len(POS)} positive + {len(NEG)} negative in both modes; G1 closure and cold compile/recheck")
