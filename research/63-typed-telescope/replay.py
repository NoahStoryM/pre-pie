#!/usr/bin/env python3
"""Recreate the isolated #63 experiment from its exact frozen Git commit."""
import argparse, concurrent.futures, os, pathlib, shutil, subprocess, tempfile
BASE = '2529ea51d504e920b495b0cdc0dbcccfdc43bdfc'
parser = argparse.ArgumentParser()
parser.add_argument('--repo', type=pathlib.Path, default=pathlib.Path.cwd())
parser.add_argument('--racket', default='racket')
parser.add_argument('--logs', type=pathlib.Path, required=True)
args = parser.parse_args()
repo = args.repo.resolve()
racket = shutil.which(args.racket) or str(pathlib.Path(args.racket).resolve())
logs = args.logs.resolve()
logs.mkdir(parents=True, exist_ok=False)
fixture = pathlib.Path(__file__).resolve().parent
def call(cmd, **kw):
    return subprocess.run(cmd, check=True, **kw)
assert subprocess.check_output(['git','-C',str(repo),'rev-parse',BASE],text=True).strip()==BASE
with tempfile.TemporaryDirectory(prefix='pre-pie-63-') as directory:
    root=pathlib.Path(directory)/'pinned'
    root.mkdir()
    archive=pathlib.Path(directory)/'baseline.tar'
    with archive.open('wb') as f:
        call(['git','-C',str(repo),'archive',BASE],stdout=f)
    call(['tar','-xf',str(archive),'-C',str(root)])
    call(['patch','-p1','--batch','--forward','-i',str(fixture/'typed-telescope.patch')],cwd=root)
    shutil.copytree(fixture/'experiment',root/'experiment')
    paths=sorted(p for p in (root/'experiment').glob('*.rkt') if p.name.startswith('neg-') or p.name in ('positive.rkt','hand.rkt','once-run.rkt'))
    def run(case):
        p,mode=case
        e=os.environ.copy();e['PREPIE_VERIFY_SOURCE']=str(mode);e['PREPIE_PRINT_EXPANSION']='1'
        a=subprocess.run([racket,str(p)],env=e,cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        (logs/f'{p.stem}.{mode}.log').write_text(a.stdout)
        ok=(a.returncode==0)==(not p.name.startswith('neg-')) and (p.name.startswith('neg-') or mode==0 or 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in a.stdout)
        return p.stem,mode,ok,a.returncode
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        reports=list(pool.map(run,[(p,m) for p in paths for m in (0,1)]))
    for r in reports: print(*r,sep='\t')
    assert all(r[2] for r in reports)
    print('PASS',len(reports),'mode checks',flush=True)
    for name in ('positive','hand'):
        txt=(logs/f'{name}.1.log').read_text()
        begin=txt.rfind('PREPIE_CHECKED_SOURCE_BEGIN')
        end=txt.rfind('PREPIE_CHECKED_SOURCE_END')
        assert 0<=begin<end
        (logs/f'{name}.pp').write_text(txt[begin+len('PREPIE_CHECKED_SOURCE_BEGIN'):end].strip()+'\n')
    hand=str(logs/'hand.pp'); positive=str(logs/'positive.pp')
    commands=[
        [racket,'tests/migration/scoped-diff.rkt',str(root),hand,positive],
        [racket,'experiment/compare-evidence.rkt',hand,positive],
        [racket,'tests/migration/replay-source.rkt','--budget','100000000',hand,positive]]
    for idx,cmd in enumerate(commands):
        p=call(cmd,cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        (logs/f'comparison-{idx}.log').write_text(p.stdout);print(p.stdout,end='')
    p=subprocess.run([racket,'tests/migration/replay-source.rkt','--budget','0',positive],cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
    (logs/'zero-budget.log').write_text(p.stdout)
    assert p.returncode!=0 and 'budget exhausted (no judgment)' in p.stdout
    print('PASS explicit zero-budget no judgment')
