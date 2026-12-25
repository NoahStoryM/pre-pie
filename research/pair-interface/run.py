#!/usr/bin/env python3
"""Replay a patch-only candidate in a disposable copy; no formal source edited."""
from pathlib import Path
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import tempfile
from negative_cases import CASES

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--racket", default="racket")
    parser.add_argument("--root", type=Path, default=ROOT)
    args=parser.parse_args()
    racket=shutil.which(args.racket)
    if not racket:
        raise SystemExit("Racket not found")
    racket=str(Path(racket).resolve())
    root=args.root.resolve()
    # Read from the pinned repo copy. Never patch the original directory.
    frozen={str(p.relative_to(root)):digest(p) for p in (root/"private").glob("*.rkt")}
    neg_expected={
        "large-domain-pair":"U is a large type",
        "large-domain-first":"U is a large type",
        "large-family-output":"U is a large type",
        "large-ordinary-cons":"U is a large type",
        "large-ordinary-cdr":"U is a large type",
        "large-domain-second":"U is a large type",
        "neutral-eta-not-defeq":"type mismatch",
        "nonvariable-not-abstracted":"type mismatch",
        "duplicate-shadows-first":"type mismatch",
        "old-unary-car-not-projection":"type mismatch",
        "old-unary-cdr-not-projection":"type mismatch",
        "old-family-cons":"lambda requires a Pi type",
        "bare-project":"unbound mathematical name",
        "project-no-arity":"malformed mathematical form",
        "pack-no-expected-type":"pack needs a Sigma type",
        "old-pair":"unbound mathematical name",
        "old-1st":"unbound mathematical name",
        "old-2nd":"unbound mathematical name",
    }
    with tempfile.TemporaryDirectory(prefix="prepie-pair-research-") as tmp:
        temp=Path(tmp); work=temp/"candidate"
        shutil.copytree(root,work,ignore=shutil.ignore_patterns(".git","compiled","__pycache__"))
        study=work/"research/pair-interface"
        # Allow use of script from an isolated review checkout with original root.
        if study.resolve()!=HERE:
            study.mkdir(parents=True,exist_ok=True)
            for p in HERE.iterdir():
                if p.is_file(): shutil.copy2(p,study/p.name)
        subprocess.run(["git","apply","--check",str(study/"surface.patch")],cwd=work,check=True)
        subprocess.run(["git","apply",str(study/"surface.patch")],cwd=work,check=True)
        for p,sha in frozen.items():
            if p!="private/surface.rkt":
                assert digest(work/p)==sha,f"unexpected private change {p}"
        # Keep legacy examples usable only inside the disposable study copy.
        projection_paths=[
            "math/products.rkt",
            "docs/tutorial-zh/examples/02-products.rkt",
            "docs/tutorial-zh/examples/03-records.rkt",
            "docs/tutorial-zh/examples/ctp/endomorphisms.rkt",
            "docs/tutorial-zh/examples/negative/09-pack-synth.rkt",
        ]
        for rel in projection_paths:
            p=work/rel; s=p.read_text()
            p.write_text(re.sub(r"\((car|cdr)(?=\s)",lambda m:"("+{"car":"project-first","cdr":"project-second"}[m[1]],s))
        for f in ["positive.rkt","provider.rkt","client.rkt"]:
            p=work/"tests/migration/constructions"/f
            p.write_text(re.sub(r"(?<![\w*+-])cons(?![\w*+-])","cons*",p.read_text()))
        collections=temp/"collections"; collections.mkdir()
        (collections/"pre-pie").symlink_to(work,target_is_directory=True)
        env=dict(os.environ, PLTCOLLECTS=str(collections)+os.pathsep,
                 PREPIE_PRINT_EXPANSION="1")
        def run(file, verify, expected=None):
            e=dict(env,PREPIE_VERIFY_SOURCE=str(verify))
            res=subprocess.run([racket,str(file)],cwd=work,env=e,capture_output=True,text=True,timeout=120)
            if expected is None:
                assert res.returncode==0 and not res.stderr,(file,res.returncode,res.stderr)
                if verify: assert "PREPIE_INDEPENDENT_SOURCE_VERIFIED" in res.stdout,file
            else:
                assert res.returncode!=0 and expected in res.stderr,(file,expected,res.returncode,res.stderr)
                assert not any(s in res.stderr for s in ["contract violation","collection not found","cannot open module file","reduction budget"]),res.stderr
        for mode in (0,1):
            for f in ("positive.rkt","first-class.rkt","modules.rkt"):
                run(study/f,mode); print(f"PASS {f} independent={mode}",flush=True)
            for name,body in CASES.items():
                path=study/"negative-temp.rkt"
                path.write_text('#lang s-exp "../../base.rkt"\n'+body+'\n')
                run(path,mode,neg_expected[name]); print(f"REJECT {name} independent={mode}",flush=True)
            path.unlink()
        examples=work/"docs/tutorial-zh/examples"
        historical=sorted(examples.glob("*.rkt"))+sorted((examples/"ctp").glob("*.rkt"))
        historical+=[work/"tests/migration/constructions"/f for f in ("positive.rkt","provider.rkt","client.rkt")]
        for path in historical:
            run(path,1); print("MIGRATED PASS",path.relative_to(work),flush=True)
        run(examples/"negative/09-pack-synth.rkt",1,"pack needs a Sigma type")
        print("MIGRATED REJECT pack-synthesis",flush=True)
        # Basic legacy stock CLI (core semantics unchanged).
        e=dict(os.environ,PATH=str(Path(racket).parent)+os.pathsep+os.environ["PATH"])
        subprocess.run(["bash","tests/cli.sh"],cwd=work,env=e,check=True)
        assert all(digest(root/p)==s for p,s in frozen.items()),"source bytes changed"
        print("PASS stock CLI and untouched original private sources",flush=True)

if __name__=="__main__":
    main()
