from pathlib import Path
import os, re, subprocess, tempfile
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RACKET = os.environ.get("RACKET", "racket")
POS = ("positive", "once-ann", "once-result", "once-scrutinee", "once-shape", "once-nested", "module-interop", "module-interop-once")
NEG = {
    "zero-wrong": ("(record E () #:type-name Empty)\n(define (bad) : Word (match E [(E) null]))", "type mismatch"),
    "old-motive": ("(record cell ([x : Word]) #:type-name Cell)\n(define (bad [p : Cell]) : Word (match p #:motive (z Word) [(cell x) x]))", "match no longer accepts"),
    "ann-constant": ("(record cell ([x : Word]) #:type-name Cell)\n(define (bad [p : Cell]) : (= Word (cell-x p) (cell-x p)) (match (ann p Cell) : (= Word (cell-x p) (cell-x p)) [(cell x) (refl Word x)]))", "type mismatch"),
    "wrong-motive": ("(record cell ([A : Type0] [x : A]) #:type-name Cell)\n(define (bad [p : Cell]) : (cell-A p) (match p : (cell-A p) [(cell A x) A]))", "type mismatch"),
    "let-parallel-forward": ("(define (bad [x : Word]) : Word (let ([y : Word x] [z : Word y]) : Word z))", "unbound mathematical name"),
    "lambda-not-let": ("(define (bad [x : Word]) : Word ((λ ([T : Type0]) : T x) Word))", "type mismatch"),
    "wrong-list-length": ("(define (bad [p : (List Word Word)]) : Word (match p [(list x) x]))", "List pattern arity"),
    "result-pattern-binder": ("(record cell ([x : Word]) #:type-name Cell)\n(define (bad [p : Cell]) : Word (match p : (= Word x x) [(cell x) (refl Word x)]))", "unbound mathematical name"),
}
with tempfile.TemporaryDirectory(prefix="prepie-match-") as td:
    mount=Path(td); (mount/"pre-pie").symlink_to(ROOT,target_is_directory=True)
    env=os.environ | {"PLTCOLLECTS":str(mount)+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"}
    def run(path,audit):
        return subprocess.run([RACKET,str(path)],cwd=ROOT,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=240)
    for name in POS:
        traces=[]
        for audit in (False,True):
            r=run(HERE/(name+".rkt"),audit)
            assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
            closures=r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
            assert closures>0 and r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==closures*int(audit)
            trace=mount/(name+str(audit)+".pp")
            trace.write_text(re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",r.stdout,re.S)[-1])
            traces.append(trace)
            print("PASS",name,audit,flush=True)
        r=subprocess.run([RACKET,str(HERE.parent/"scoped-diff.rkt"),str(ROOT),*map(str,traces)],capture_output=True,text=True,timeout=240)
        assert r.returncode==0 and "exact scoped declarations" in r.stdout,(r.stdout,r.stderr)
    for name,(body,needle) in NEG.items():
        p=mount/(name+".rkt");p.write_text("#lang pre-pie\n"+body+"\n")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(re.escape(p.name)+r":\d+:\d+:",r.stderr),r.stderr
            print("PASS rejection",name,audit,flush=True)
    interop_neg={
        "module-interop-constant-bad": "type mismatch",
        "module-interop-shadow-bad": "List pattern needs visible List type",
    }
    for name,needle in interop_neg.items():
        p=HERE/(name+".rkt")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(re.escape(p.name)+r":\d+:\d+:",r.stderr),r.stderr
            print("PASS rejection",name,audit,flush=True)
print(f"PASS match binding: {len(POS)} positive + {len(NEG)+len(interop_neg)} negative modules in both modes")
