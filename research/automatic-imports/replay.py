"""Copy a frozen baseline and apply this research patch; keep original untouched."""
from pathlib import Path
import argparse,hashlib,json,os,shutil,subprocess,tempfile
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
p=argparse.ArgumentParser()
p.add_argument("--root",type=Path,default=ROOT)
p.add_argument("--racket",default="racket")
args=p.parse_args()
root=args.root.resolve()
racket=str(Path(shutil.which(args.racket) or args.racket).resolve())
with tempfile.TemporaryDirectory(prefix="prepie-import-study-") as td:
    tmp=Path(td);candidate=tmp/"candidate"
    shutil.copytree(root,candidate,ignore=shutil.ignore_patterns(".git","compiled","__pycache__"))
    fixtures=candidate/"research/automatic-imports";fixtures.mkdir(parents=True,exist_ok=True)
    for f in HERE.iterdir():
        if f.is_file():shutil.copy2(f,fixtures/f.name)
    frozen={str(p.relative_to(root)):hashlib.sha256(p.read_bytes()).hexdigest() for p in (root/"private").glob("*.rkt")}
    subprocess.run(["git","apply","--check",str(fixtures/"surface.patch")],cwd=candidate,check=True)
    subprocess.run(["git","apply",str(fixtures/"surface.patch")],cwd=candidate,check=True)
    for rel,sha in frozen.items():
        if rel!="private/surface.rkt":assert hashlib.sha256((candidate/rel).read_bytes()).hexdigest()==sha
    subprocess.run(["python3",str(fixtures/"run.py")],cwd=candidate,env=dict(os.environ,RACKET=racket),check=True)
    indep=tmp/"independent";indep.mkdir()
    manifest=json.loads((fixtures/"independent-fixtures.json").read_text())
    for rel,item in manifest.items():
        path=(indep/rel).resolve()
        assert path.is_relative_to(indep)
        path.parent.mkdir(parents=True,exist_ok=True)
        data=item["text"].encode()
        assert hashlib.sha256(data).hexdigest()==item["sha256"]
        path.write_bytes(data)
    out=tmp/"result"
    subprocess.run(["python3",str(indep/"run.py"),str(candidate),racket,str(out)],check=True)
    results=json.loads((out/"result.json").read_text())
    assert len(results)==40 and all(r["good"] for r in results)
    # Baseline reserved-spelling limitation is intentionally a counterexample,
    # not a proof of accepting the host Number as a checked descriptor.
    m=tmp/"mount";m.mkdir();(m/"pre-pie").symlink_to(candidate,target_is_directory=True)
    r=subprocess.run([racket,str(fixtures/"reserved-word.rkt")],cwd=candidate,
                     env=dict(os.environ,PLTCOLLECTS=str(m)+os.pathsep,PREPIE_VERIFY_SOURCE="1",PREPIE_PRINT_EXPANSION="1"),
                     capture_output=True,text=True)
    assert r.returncode==0 and "(define " in r.stdout and " Word)" in r.stdout and "PREPIE_INDEPENDENT_SOURCE_VERIFIED" in r.stdout
    print("KNOWN LIMIT reserved-word import silently resolves core spelling")
    assert all(hashlib.sha256((root/p).read_bytes()).hexdigest()==s for p,s in frozen.items())
    print("PASS 14 implementation cases, 40 independent dual-mode cases; original private source bytes unchanged")
