"""Run old reference and isolated match/let candidate without modifying source."""
from pathlib import Path
import argparse, hashlib, os, re, shutil, subprocess, tempfile
from negative_cases import NEG
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path,default=ROOT);p.add_argument("--racket",default="racket");args=p.parse_args()
    racket=str(Path(shutil.which(args.racket) or args.racket).resolve())
    root=args.root.resolve()
    frozen={str(p.relative_to(root)):hashlib.sha256(p.read_bytes()).hexdigest() for p in (root/"private").glob("*.rkt")}
    with tempfile.TemporaryDirectory(prefix="prepie-match-study-") as td:
        temp=Path(td); work=temp/"candidate";shutil.copytree(root,work,ignore=shutil.ignore_patterns(".git","compiled","__pycache__"))
        study=work/"research/match-let-binding";study.mkdir(parents=True,exist_ok=True)
        for f in HERE.iterdir():
            if f.is_file():shutil.copy2(f,study/f.name)
        collections=temp/"collections";collections.mkdir();(collections/"pre-pie").symlink_to(work,target_is_directory=True)
        env=dict(os.environ,PLTCOLLECTS=str(collections)+os.pathsep,PREPIE_PRINT_EXPANSION="1",RACKET=racket)
        def run(file,audit,expected=None):
            r=subprocess.run([racket,str(file)],cwd=work,env=env|{"PREPIE_VERIFY_SOURCE":str(int(audit))},capture_output=True,text=True,timeout=180)
            if expected is None:
                assert r.returncode==0 and not r.stderr,(file,audit,r.stderr)
                n=r.stdout.count("PREPIE_CHECKED_SOURCE_BEGIN\n")
                assert n>0 and r.stdout.count("PREPIE_CHECKED_SOURCE_END\n")==n
                assert r.stdout.count("PREPIE_INDEPENDENT_SOURCE_VERIFIED\n")==n*int(audit)
            else:
                assert r.returncode!=0 and expected in r.stderr,(file,audit,r.returncode,r.stderr)
                assert "budget exhausted" not in r.stderr and "contract violation" not in r.stderr
                if file.name=="negative-temp.rkt": assert re.search(re.escape(file.name)+r":\d+:\d+:",r.stderr),r.stderr
        for audit in (False,True):
            run(study/"reference-equivalences.rkt",audit)
            run(study/"zero-legacy.rkt",audit)
            print("PASS frozen reference and zero-pattern exception",audit,flush=True)
        subprocess.run(["git","apply","--check",str(study/"surface.patch")],cwd=work,check=True)
        subprocess.run(["git","apply",str(study/"surface.patch")],cwd=work,check=True)
        for p,sha in frozen.items():
            if p!="private/surface.rkt": assert hashlib.sha256((work/p).read_bytes()).hexdigest()==sha,p
        for audit in (False,True):
            for name in ("positive","once","once-ann","once-let","once-result","zero-legacy"):
                run(study/(name+".rkt"),audit);print("PASS candidate",name,audit,flush=True)
            for name,(body,needle) in NEG.items():
                path=study/"negative-temp.rkt";path.write_text('#lang s-exp "../../base.rkt"\n(define (first [p : (List Word)]) : Word (split p (z Word) ((x tail) x)))\n'+body+"\n")
                run(path,audit,needle);print("PASS rejection",name,audit,flush=True)
            path.unlink()
            run(study/"known-limit.rkt",audit,"once: value expanded twice");print("HOLD known nested expected type macro limitation",audit,flush=True)
        # Actual tutorial migration in disposable copy only.
        tutorial=work/"docs/tutorial-zh/examples/03-records.rkt"
        old="""  (match (mark-word w (refl Word w))
    #:motive (q (= (marked-A q) (marked-x q) (marked-x q)))
    [(marked A x proof) proof]))"""
        new="""  (let ([q : Marked (mark-word w (refl Word w))])
    : (= (marked-A q) (marked-x q) (marked-x q))
    (match q [(marked A x proof) proof])))"""
        t=tutorial.read_text();assert t.count(old)==1;tutorial.write_text(t.replace(old,new))
        proc=subprocess.run(["python3",str(work/"docs/tutorial-zh/run.py"),"--recheck"],cwd=work,env=env,capture_output=True,text=True,timeout=600)
        assert proc.returncode==0,(proc.stdout,proc.stderr)
        print(proc.stdout, end="",flush=True)
        assert all(hashlib.sha256((root/p).read_bytes()).hexdigest()==sha for p,sha in frozen.items())
        print("PASS unchanged original private sources",flush=True)
if __name__=="__main__":main()
