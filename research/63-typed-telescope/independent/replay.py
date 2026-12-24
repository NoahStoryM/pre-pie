#!/usr/bin/env python3
"""Sol's independent fixtures; run on two fresh copies of pinned master."""
import argparse, concurrent.futures, os, pathlib, shutil, subprocess, tempfile
BASE='2529ea51d504e920b495b0cdc0dbcccfdc43bdfc'
p=argparse.ArgumentParser();p.add_argument('--repo',type=pathlib.Path,default=pathlib.Path.cwd());p.add_argument('--racket',default='racket');p.add_argument('--logs',type=pathlib.Path,required=True);a=p.parse_args()
repo=a.repo.resolve();racket=shutil.which(a.racket) or str(pathlib.Path(a.racket).resolve());logs=a.logs.resolve();logs.mkdir(parents=True,exist_ok=False)
here=pathlib.Path(__file__).resolve().parent
negative={'bad-arity','bad-free','bad-partial','bad-proof','bad-tail','large-bad','lexical','repeated'}
def run(cmd,**kw):return subprocess.run(cmd,check=True,**kw)
def extract(t):return t.rsplit('PREPIE_CHECKED_SOURCE_BEGIN\n',1)[1].split('PREPIE_CHECKED_SOURCE_END',1)[0]
with tempfile.TemporaryDirectory(prefix='pre-pie-63-sol-') as td:
    td=pathlib.Path(td);archive=td/'pinned.tar'
    with archive.open('wb') as f:run(['git','-C',str(repo),'archive',BASE],stdout=f)
    trees={k:td/k for k in ('old','new')}
    for root in trees.values():
        root.mkdir();run(['tar','-xf',str(archive),'-C',str(root)])
    run(['patch','-p1','--batch','--forward','-i',str(here.parent/'typed-telescope.patch')],cwd=trees['new'])
    def env(tree,mode):
        collects=td/(tree+'-collects')
        if not collects.exists():
            collects.mkdir();(collects/'pre-pie').symlink_to(trees[tree],target_is_directory=True)
        return os.environ|{'PLTCOLLECTS':str(collects)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1','PREPIE_VERIFY_SOURCE':str(mode)}
    of=env('old',1);nf={m:env('new',m) for m in (0,1)}
    def trial(case):
        f,m=case; r=subprocess.run([racket,str(f)],env=nf[m],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        (logs/f'{f.stem}.{m}.log').write_text(r.stdout)
        success=f.stem not in negative
        assert (r.returncode==0)==success,(f,m,r.stdout)
        if success and m==1:
            assert 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in r.stdout
            (logs/f'{f.stem}.pp').write_text(extract(r.stdout))
        return f.stem,m,r.returncode
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        results=list(pool.map(trial,[(f,m) for f in sorted((here/'candidate').glob('*.rkt')) for m in (0,1)]))
    for r in results:print(*r,sep='\t')
    print('PASS',len(results),'Sol modes')
    for f in sorted((here/'hand').glob('*.rkt')):
        if f.stem=='provider':continue
        r=run([racket,str(f)],env=of,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        assert 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in r.stdout
        hand=logs/f'{f.stem}.hand.pp';hand.write_text(extract(r.stdout))
        result=run([racket,str(trees['old']/'tests/migration/scoped-diff.rkt'),str(trees['old']),str(hand),str(logs/f'{f.stem}.pp')],env=of,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        print(f.stem,result.stdout.strip());(logs/f'{f.stem}.compare.log').write_text(result.stdout)
