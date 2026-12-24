"""Frozen-baseline ordinary language entrypoint regression."""
import subprocess,os,sys,time
from pathlib import Path
here=Path(__file__).resolve().parent
root=Path(sys.argv[1]).resolve()
evidence=Path(sys.argv[2]).resolve() if len(sys.argv)>2 else None
env=os.environ|{'PLTCOLLECTS':str(root/'research/experiments/pre-pie-surface')+os.pathsep}
racket=os.environ.get('RACKET','racket')
cases={
'positive singleton.pp':('singleton.pp',None),
'positive surface.rkt':('surface.rkt',None),
'old empty Pi':('negative/zero-pi.pp','Pi and Sigma need at least one binder'),
'old empty Sigma':('negative/zero-sigma.pp','Pi and Sigma need at least one binder'),
'surface zero Sigma':('negative/zero-sigma.rkt','nonempty Sigma required'),
'empty record':('negative/empty-record.rkt','empty record'),
'split one':('negative/split-one.rkt','split-record currently requires two fields'),
'split three':('negative/split-three.rkt','split-record currently requires two fields'),
'Null not judgmentally singleton':('negative/null-defeq.pp','refl requires definitionally equal endpoints'),
'Pair vs tail List':('negative/pair-is-list.pp','type mismatch'),
'large dependent list not U':('negative/large-dependent-list.pp','large type is not an inhabitant of U'),
'field not forward visible':('negative/future-field.rkt','unbound mathematical name'),
'missing named field':('negative/missing-field.rkt','missing, unknown, or duplicate named field'),
'wrong dependent field':('negative/wrong-field.rkt','type mismatch'),
'opaque distinct type':('negative/opaque-not-structural.rkt','type mismatch'),
'surface large refl':('negative/surface-large-refl.rkt','U is a large type, not an inhabitant of U'),
}
for label,(file,diag) in cases.items():
    p=here/file
    cmd=([racket,str(root/'main.rkt'),str(p)] if p.suffix=='.pp' else [racket,str(p)])
    r=subprocess.run(cmd,env=env,cwd=root,capture_output=True,text=True,timeout=120)
    if diag is None:
        assert r.returncode==0,(label,r.stderr)
    else:
        assert r.returncode!=0 and diag in r.stderr and "budget exhausted" not in r.stderr,(label,r.stderr)
    print('PASS',label,'accepted' if not diag else f'[{diag}]',flush=True)
print(f'{len(cases)} baseline entrypoint checks passed')
if evidence:
    r=subprocess.run([racket,str(evidence/'research/experiments/checked-core/evidence/file-check.rkt'),
        '--budget','100000000',str(here/'singleton.pp')],cwd=evidence,capture_output=True,text=True,timeout=120)
    assert r.returncode==0,r.stdout+r.stderr
    print(r.stdout.strip())
