"""Actually instantiate candidate modules, exercise both checks and source diagnostics."""
from pathlib import Path
import os, re, subprocess, tempfile
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2]
RACKET=os.environ.get("RACKET","racket")
NEG={
    "anonymous-body": ('(define bad (λ ([_ : Word]) : Word _))', 'anonymous binding'),
    "anonymous-domain": ('(: bad (Π ([_ : Type0] [x : _]) Word))\n(define (bad _ x) x)', 'anonymous binding'),
    "anonymous-sigma": ('(: bad (Σ ([_ : Type0]) _))\n(define bad null)', 'anonymous binding'),
    "anonymous-head": ('(define bad (λ ([_ : (-> Word Word)] [x : Word]) : Word (_ x)))', 'anonymous binding'),
    "anonymous-list-prefix": ('(define-syntax-rule (_ x) x)\n(define (bad [x : Word]) : (List Word) (list Word (_ x)))', 'anonymous binding'),
    "anonymous-argument": ('(define bad : Word ((λ ([_ : Word] [x : Word]) : Word x) null null))', 'type mismatch'),
    "ordinary-duplicate": ('(define bad (λ ([a : Word] [a : Word]) : Word a))', 'invalid or duplicate mathematical binders'),
    "bad-family": ('(define (bad [a : Word]) : (Pair Word Word) (cons* Word a (λ (x) Type0) Word))', 'Type0 is a large type'),
    "large-domain": ('(define bad : (Σ ([A : Type0]) A) (cons* Type0 Word (λ (T) T) null))', 'Type0 is a large type'),
    "bad-tail": ('(define (bad [a : Word]) : (Σ ([x : Word]) (= Word x x)) (cons* Word a (λ (x) (= Word x x)) null))', 'type mismatch'),
    "old-cons": ('(define (bad [a : Word]) : (Pair Word Word) (cons a a))', 'type mismatch'),
    "wrong-shadow": ('(define (bad [a : Word]) : (Σ ([x : Word] [y : Word]) (= Word x x)) (list* Word a Word a (= Word a a) (refl Word a)))', 'type mismatch'),
    "generated-null-is-not-anchor": ('(define bad : (Σ ([N : Type0]) N) (list* Type0 (List) Null null))', 'type mismatch'),
    "explicit-null-is-anchor": ('(define bad : (Pair Type0 Null) (list* Type0 Null Null null))', 'type mismatch'),
    "no-anchor": ('(define (bad [a : Word]) : (Σ ([x : Word]) (= Word x x)) (list* Word (ann a Word) (= Word a a) (refl Word a)))', 'type mismatch'),
    "bad-list-arity": ('(define bad : Null (list Word))', 'interleaved type/value pairs'),
    "bad-star-arity": ('(define bad : Null (list*))', 'explicit tail'),
    "bad-type-star": ('(define bad : Type0 (List*))', 'expected at least the tail type'),
    "non-first-class-list": ('(define bad : Null list)', 'native binding is not a checked mathematical name'),
    "pack-synthesis": ('(define (bad [a : Word]) : Word (split (pack a a) (z Word) ((x y) x)))', 'pack needs a Sigma type'),
    "legacy-letrec": ('(define (bad [x : Word]) : Word (letrec ([y x]) y))', 'unbound mathematical name'),
}
with tempfile.TemporaryDirectory(prefix="prepie-constructions-") as td:
    mount=Path(td); (mount/"pre-pie").symlink_to(ROOT,target_is_directory=True)
    env=os.environ | {"PLTCOLLECTS":str(mount)+os.pathsep,"PREPIE_PRINT_EXPANSION":"1"}
    def run(src,audit):
        return subprocess.run([RACKET,str(src)],cwd=ROOT,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=240)
    traces={}
    for name in ("positive","client","forms-list","forms-hand","once"):
        for audit in (False,True):
            r=run(HERE/(name+".rkt"),audit)
            assert r.returncode==0,(name,audit,r.stdout,r.stderr)
            closures=r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
            assert closures>0 and r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==closures*int(audit)
            print("PASS",name,audit,flush=True)
            body=re.findall(r"PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n",r.stdout,re.S)[-1]
            out=mount/f"{name}-{audit}.pp";out.write_text(body);traces[name,audit]=out
    for left,right in [(traces[name,False],traces[name,True]) for name in ("positive","client","forms-list","forms-hand","once")]+[(traces["forms-list",True],traces["forms-hand",True])]:
        r=subprocess.run([RACKET,str(HERE.parent/"scoped-diff.rkt"),str(ROOT),str(left),str(right)],capture_output=True,text=True,timeout=240)
        assert r.returncode==0 and "exact scoped declarations" in r.stdout,(r.stdout,r.stderr)
        print(r.stdout.strip(),flush=True)
    for name,(body,needle) in NEG.items():
        p=mount/(name+".rkt");p.write_text("#lang pre-pie\n"+body+"\n")
        for audit in (False,True):
            r=run(p,audit)
            assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
            assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr,r.stderr
            assert re.search(re.escape(p.name)+r":\d+:\d+:",r.stderr),r.stderr
            print("PASS rejection",name,audit,flush=True)
print(f"PASS Base construction: 5 positive + {len(NEG)} negative modules in both modes")
