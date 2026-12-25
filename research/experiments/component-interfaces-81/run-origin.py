"""Additional exact same-name/different module-origin witness, separately cold."""
from pathlib import Path
import argparse,os,re,shutil,subprocess,tempfile,hashlib,json
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[2]
p=argparse.ArgumentParser();p.add_argument('--racket',default='racket');p.add_argument('--output',type=Path,required=True);a=p.parse_args()
racket=str(Path(shutil.which(a.racket) or a.racket).resolve());out=a.output.resolve();out.mkdir(parents=True,exist_ok=False)
def need(x,m):
 if not x:raise RuntimeError(m)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
need((HERE/'origin-a.rkt').read_bytes()==(HERE/'origin-b.rkt').read_bytes(),'providers identical text')
with tempfile.TemporaryDirectory(prefix='prepie81-origins-') as td:
 mount=Path(td);(mount/'pre-pie').symlink_to(ROOT,target_is_directory=True)
 copy=mount/'cases';shutil.copytree(HERE,copy,ignore=shutil.ignore_patterns('compiled','__pycache__'))
 env=os.environ|{'PLTCOLLECTS':str(mount)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1'}
 for k in ('PREPIE_EVIDENCE_CHECK','PREPIE_PRECISE_CHECK'):env.pop(k,None)
 metadata=[]
 for mode in (0,1):
  for name,ok in [('same-name',True),('negative/cross-origin-same-name',False),('outer-compute',True)]:
   rr=subprocess.run([racket,str(copy/(name+'.rkt'))],env=env|{'PREPIE_VERIFY_SOURCE':str(mode)},cwd=ROOT,capture_output=True,text=True,timeout=240)
   base=name.replace('/','-')+'-'+str(mode);(out/(base+'.stdout')).write_text(rr.stdout);(out/(base+'.stderr')).write_text(rr.stderr)
   cnt=rr.stdout.count('PREPIE_CHECKED_SOURCE_BEGIN\n')
   if ok:
    need(rr.returncode==0 and not rr.stderr and cnt>0 and cnt==rr.stdout.count('PREPIE_CHECKED_SOURCE_END\n') and rr.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')==cnt*mode,base+' '+rr.stderr)
    if mode:
     trace=out/(name+'.pp');trace.write_text(re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',rr.stdout,re.S)[-1])
   else:need(rr.returncode!=0 and 'type mismatch' in rr.stderr and 'cross-origin-same-name.rkt:3:' in rr.stderr and 'contract violation' not in rr.stderr and 'budget exhausted' not in rr.stderr,base+' '+rr.stderr)
   metadata.append({'case':base,'exit':rr.returncode,'closures':cnt,'stderr_sha':sha(out/(base+'.stderr'))})
   print('PASS',base,flush=True)
 for name in ('same-name','outer-compute'):
  rr=subprocess.run([racket,str(ROOT/'tests/migration/replay-source.rkt'),'--budget','100000000',str(out/(name+'.pp'))],cwd=ROOT,env=env,capture_output=True,text=True,timeout=240)
  (out/(name+'-replay.log')).write_text(rr.stdout+rr.stderr);need(rr.returncode==0 and 'independent signature + exact scoped correspondence' in rr.stdout and not rr.stderr,'supplementary direct recheck '+name)
 (out/'receipt.json').write_text(json.dumps({'version':subprocess.check_output([racket,'--version'],text=True).strip(),'provider_file_sha':sha(HERE/'origin-a.rkt'),'results':metadata,'direct_replay':['same-name','outer-compute']},indent=2)+'\n')
 print('PASS direct replay',flush=True)
