#!/usr/bin/env python3
"""Replay isolated #63 liststar study on exact frozen master + #68 patch."""
import argparse, concurrent.futures, hashlib, os, pathlib, shutil, subprocess, tempfile
MASTER='2529ea51d504e920b495b0cdc0dbcccfdc43bdfc'
DRAFT='0f12a3a1085dd7fba7a1a4e6bbea94d9a95d70f2'
BASE_PATCH_SHA='3295dbc6abcaf4303cbbcae24dcecce11c73b552162f53f2e5da536e41002d7f'
p=argparse.ArgumentParser()
p.add_argument('--repo',type=pathlib.Path,required=True)
p.add_argument('--racket',default='racket')
p.add_argument('--logs',type=pathlib.Path,required=True)
p.add_argument('--jobs',type=int,default=4)
a=p.parse_args()
repo=a.repo.resolve();racket=str(pathlib.Path(shutil.which(a.racket) or a.racket).resolve())
logs=a.logs.resolve();logs.mkdir(parents=True,exist_ok=False)
here=pathlib.Path(__file__).resolve().parent
assert hashlib.sha256((here/'baseline68.patch').read_bytes()).hexdigest()==BASE_PATCH_SHA
def checked(cmd,**kw): return subprocess.run(cmd,check=True,**kw)
def command(cmd,**kw): return subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180,**kw)
def extract(s):
    return s.rsplit('PREPIE_CHECKED_SOURCE_BEGIN\n',1)[1].split('PREPIE_CHECKED_SOURCE_END',1)[0]
assert subprocess.check_output(['git','-C',str(repo),'rev-parse',MASTER],text=True).strip()==MASTER
if subprocess.run(['git','-C',str(repo),'cat-file','-e',DRAFT],capture_output=True).returncode==0:
    changed=subprocess.check_output(['git','-C',str(repo),'diff','--name-only',MASTER,DRAFT],text=True).splitlines()
    assert all(n.startswith('research/63-typed-telescope/') for n in changed),changed
    b=subprocess.check_output(['git','-C',str(repo),'show',DRAFT+':research/63-typed-telescope/typed-telescope.patch'])
    assert b==(here/'baseline68.patch').read_bytes()
    print('Exact draft object and #68 patch verified')
else:
    print('Draft object absent locally; exact frozen master + embedded #68 patch SHA verified. Remote tree/blob receipt documented.')
with tempfile.TemporaryDirectory(prefix='prepie63-liststar-') as d:
    td=pathlib.Path(d); archive=td/'pinned.tar'
    with archive.open('wb') as f: checked(['git','-C',str(repo),'archive',MASTER],stdout=f)
    trees={}
    for tag in ('old','new'):
        parent=td/tag;parent.mkdir();root=parent/'pre-pie';root.mkdir()
        trees[tag]=root
        checked(['tar','-xf',str(archive),'-C',str(root)])
        checked(['patch','-p1','--batch','--forward','-i',str(here/'baseline68.patch')],cwd=root)
        if tag=='new':checked(['patch','-p1','--batch','--forward','-i',str(here/'liststar.patch')],cwd=root)
        shutil.copytree(here/'experiment',root/'experiment')
    def env(root,mode):
        return dict(os.environ,PLTCOLLECTS=str(root.parent)+os.pathsep,PREPIE_VERIFY_SOURCE=str(mode),PREPIE_PRINT_EXPANSION='1')
    root=trees['new']
    positive={'positive.rkt','hand.rkt','once-run.rkt','star-positive.rkt','star-hand.rkt','star-lang.rkt','star-null-regression.rkt'}
    paths=sorted(p for p in (root/'experiment').glob('*.rkt') if p.name in positive or p.name.startswith(('neg-','star-neg-','star-once-')))
    def trial(case):
        path,mode=case
        r=command([racket,str(path)],env=env(root,mode),cwd=root)
        (logs/f'{path.stem}.{mode}.log').write_text(r.stdout)
        neg='neg-' in path.name
        # Expected negative must be a user source error, not missing file, contract or host failure.
        if neg:
            first=r.stdout.splitlines()[0]
            good=r.returncode!=0 and (path.name+':' in first and any(x in first for x in ('pre-pie:', 'type mismatch', 'lambda requires','not a type','large type','List*:')))
        else:
            good=r.returncode==0 and (mode==0 or 'PREPIE_INDEPENDENT_SOURCE_VERIFIED\nPREPIE_CHECKED_SOURCE_BEGIN' in r.stdout)
            if good and mode==1: (logs/f'{path.stem}.pp').write_text(extract(r.stdout))
        return path.stem,mode,good,r.returncode
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as ex:
        results=list(ex.map(trial,[(path,m) for path in paths for m in (0,1)]))
    for r in results: print(*r,sep='\t')
    assert all(r[2] for r in results)
    print('PASS',len(results),'mode checks',flush=True)
    old=trees['old'];r=command([racket,str(old/'experiment/positive.rkt')],env=env(old,1),cwd=old)
    assert r.returncode==0 and 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in r.stdout
    (logs/'baseline68-positive.log').write_text(r.stdout)
    (logs/'baseline68-positive.pp').write_text(extract(r.stdout))
    for tag,a1,b1 in [('new-hand','star-hand','star-positive'),('old-new','baseline68-positive','positive'),('legacy-hand','hand','positive')]:
        for label,cmd in [('scoped',[racket,'tests/migration/scoped-diff.rkt',str(root),str(logs/(a1+'.pp')),str(logs/(b1+'.pp'))]),
                          ('raw',[racket,'experiment/compare-evidence.rkt',str(logs/(a1+'.pp')),str(logs/(b1+'.pp'))])]:
            r=command(cmd,cwd=root)
            (logs/f'{tag}-{label}.log').write_text(r.stdout)
            print(tag,label,r.stdout.strip());assert r.returncode==0
    r=command([racket,'tests/migration/replay-source.rkt','--budget','100000000',str(logs/'star-positive.pp'),str(logs/'star-hand.pp')],cwd=root)
    (logs/'independent-replay.log').write_text(r.stdout);print(r.stdout,end='');assert r.returncode==0
    r=command([racket,'tests/migration/replay-source.rkt','--budget','0',str(logs/'star-positive.pp')],cwd=root)
    (logs/'zero-budget.log').write_text(r.stdout)
    assert r.returncode!=0 and 'budget exhausted (no judgment)' in r.stdout
    print('PASS explicit zero-budget no judgment')
