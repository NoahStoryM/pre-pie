#!/usr/bin/env python3
"""Replay independent Sol cases using frozen master and isolated candidate."""
import argparse, concurrent.futures, hashlib, os, pathlib, shutil, subprocess, tempfile
BASE='2529ea51d504e920b495b0cdc0dbcccfdc43bdfc'
p=argparse.ArgumentParser();p.add_argument('--repo',type=pathlib.Path,required=True);p.add_argument('--racket',default='racket');p.add_argument('--logs',type=pathlib.Path,required=True);p.add_argument('--jobs',type=int,default=4);a=p.parse_args()
repo=a.repo.resolve();racket=str(pathlib.Path(shutil.which(a.racket) or a.racket).resolve());logs=a.logs.resolve();logs.mkdir(parents=True,exist_ok=False)
here=pathlib.Path(__file__).resolve().parent
negative={
 'alias-prefix-repeat':'duplicate','bad-single':'U is a large type','bad-tail':'type mismatch','bad-tail-formation':'type mismatch',
 'first-v-second-negative':'type mismatch','negative-empty':'tail','negative-empty-type':'tail','negative-liststar-large':'large type',
 'negative-odd':'type/value','raw-macro-negative':'type mismatch','repeat-fixed-null':'duplicate','strict-repeat':'duplicate',
 'family-large-domain':'U is a large type','family-large-codomain':'U is a large type'}
compare=['identity-not-defeq','null-tail-shadow','old-comparison','shadow-own-type','shadow-nearest','renamed','lexical','once-raw','provider','legacy','family','rename-form','alias-prefix-tail','family-alias','types','raw-macro','implicit-global-tail','shapes','single-as-type','once-expanded']
def run(cmd,**kw):return subprocess.run(cmd,check=True,**kw)
def capture(cmd,**kw):return subprocess.run(cmd,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180,**kw)
def extract(t):return t.rsplit('PREPIE_CHECKED_SOURCE_BEGIN\n',1)[1].split('PREPIE_CHECKED_SOURCE_END',1)[0]
assert subprocess.check_output(['git','-C',str(repo),'rev-parse',BASE],text=True).strip()==BASE
assert hashlib.sha256((here.parent/'baseline68.patch').read_bytes()).hexdigest()=='3295dbc6abcaf4303cbbcae24dcecce11c73b552162f53f2e5da536e41002d7f'
assert hashlib.sha256((here.parent/'liststar.patch').read_bytes()).hexdigest()=='cf8146d8992e467e0c84c03d604eb7e8bec0cfb787d467bb345c84d6c297806e'
with tempfile.TemporaryDirectory(prefix='pre-pie-liststar-sol-') as td:
    td=pathlib.Path(td);archive=td/'pinned.tar'
    with archive.open('wb') as f:run(['git','-C',str(repo),'archive',BASE],stdout=f)
    trees={k:td/k/'pre-pie' for k in ('master','old','new')}
    for k,root in trees.items():
        root.mkdir(parents=True);run(['tar','-xf',str(archive),'-C',str(root)])
        if k!='master':run(['patch','-p1','--batch','--forward','-i',str(here.parent/'baseline68.patch')],cwd=root)
        if k=='new':run(['patch','-p1','--batch','--forward','-i',str(here.parent/'liststar.patch')],cwd=root)
    shutil.copytree(here.parent/'experiment',trees['new']/'experiment')
    def env(tree,mode):
        return os.environ|{'PLTCOLLECTS':str(trees[tree].parent)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1','PREPIE_VERIFY_SOURCE':str(mode)}
    def trial(case):
        f,m=case;r=capture([racket,str(f)],env=env('new',m))
        (logs/f'{f.stem}.{m}.log').write_text(r.stdout)
        reason=negative.get(f.stem)
        if reason:
            assert r.returncode!=0 and reason in r.stdout and 'budget exhausted' not in r.stdout and f.name+':' in r.stdout,(f,m,r.stdout)
        else:
            assert r.returncode==0 and (m==0 or 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in r.stdout),(f,m,r.stdout)
            if m==1:(logs/f'{f.stem}.pp').write_text(extract(r.stdout))
        return f.stem,m,r.returncode
    with concurrent.futures.ThreadPoolExecutor(max_workers=a.jobs) as pool:
        specs=[(f,m) for f in sorted((here/'candidate').glob('*.rkt')) if f.stem!='once-macros' for m in (0,1)]
        results=list(pool.map(trial,specs))
    for r in results:print(*r,sep='\t')
    print('PASS',len(results),'independent mode checks',flush=True)
    for stem in compare:
        ref=here/'refs'/(stem+'.rkt');tree='old' if stem=='old-comparison' else 'master'
        r=capture([racket,str(ref)],env=env(tree,1))
        assert r.returncode==0 and 'PREPIE_INDEPENDENT_SOURCE_VERIFIED' in r.stdout,(ref,r.stdout)
        hand=logs/(stem+'.hand.pp');hand.write_text(extract(r.stdout))
        result=run([racket,str(trees['master']/'tests/migration/scoped-diff.rkt'),str(trees['master']),str(hand),str(logs/(stem+'.pp'))],env=env('master',1),text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=180)
        print(stem,result.stdout.strip(),flush=True);(logs/(stem+'.compare.log')).write_text(result.stdout)
