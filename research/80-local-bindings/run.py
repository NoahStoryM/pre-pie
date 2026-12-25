"""P0 isolated source/independent recheck in current candidate collection."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os,re,subprocess,tempfile
from negative_cases import NEG
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
RACKET=os.environ.get('RACKET','racket')
POS=('marked','basic','hygiene','equivalent','module-client','sol-macro-twice-reject','sol-shift-eliminators','sol-shift-positive','formal-positive','binder-equivalences','binder-positive')
with tempfile.TemporaryDirectory(prefix='prepie80-') as td:
 mount=Path(td);(mount/'pre-pie').symlink_to(ROOT,target_is_directory=True)
 env=os.environ | {'PLTCOLLECTS':str(mount)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1'}
 tasks=[]
 for name in POS:
  for audit in (0,1):tasks.append((name,HERE/(name+'.rkt'),audit,None))
 for name,(body,needle) in NEG.items():
  path=mount/(name+'.rkt');path.write_text('#lang pre-pie\n'+body+'\n')
  for audit in (0,1):tasks.append((name,path,audit,needle))
 def test(task):
  name,path,audit,needle=task
  r=subprocess.run([RACKET,str(path)],cwd=ROOT,env=env|{'PREPIE_VERIFY_SOURCE':str(audit)},capture_output=True,text=True,timeout=300)
  if needle is not None:
   assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
   assert 'budget exhausted' not in r.stderr and 'contract violation' not in r.stderr,(name,audit,r.stderr)
   assert re.search(re.escape(path.name)+r':\d+:\d+:',r.stderr),(name,audit,r.stderr)
   return name,audit,'REJECT'
  assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
  blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',r.stdout,re.S)
  assert blocks and r.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')==len(blocks)*audit
  if name=='binder-positive':assert r.stdout.count('SHADOW_DOMAIN_ONCE\n')==1
  if name=='hygiene':
   assert r.stdout.count('LOCAL_RHS_ONCE\n')==2
   assert r.stdout.count('LOCAL_DEFINITION_ONCE\n')==2
   assert r.stdout.count('LOCAL_DOMAIN_ONCE\n')==1
  (mount/(name+str(audit)+'.pp')).write_text(blocks[-1])
  return name,audit,'PASS'
 with ThreadPoolExecutor(max_workers=4) as pool:
  for result in pool.map(test,tasks):print(*result,flush=True)
 for n in POS:
  assert (mount/(n+'0.pp')).read_bytes()==(mount/(n+'1.pp')).read_bytes(),n
 r=subprocess.run([RACKET,str(HERE/'compare.rkt'),str(mount/'equivalent1.pp'),str(mount/'marked1.pp'),str(mount/'binder-equivalences1.pp')],cwd=ROOT,capture_output=True,text=True,timeout=300)
 assert r.returncode==0 and not r.stderr,(r.stdout,r.stderr)
 print(r.stdout,end='')
 r=subprocess.run([RACKET,str(HERE/'sol-raw-witness.rkt')],cwd=ROOT,capture_output=True,text=True,timeout=300)
 assert r.returncode==0 and not r.stderr and 'UNUSED RHS retained in scoped Core' in r.stdout,(r.stdout,r.stderr)
 print(r.stdout,end='')
 r=subprocess.run([RACKET,str(HERE/'budget.rkt')],cwd=ROOT,capture_output=True,text=True,timeout=300)
 assert r.returncode==0 and not r.stderr and 'BUDGET-0 expected no judgment' in r.stdout,(r.stdout,r.stderr)
 print(r.stdout,end='')
 r=subprocess.run([RACKET,str(HERE/'source-boundary.rkt')],cwd=ROOT,capture_output=True,text=True,timeout=300)
 assert r.returncode==0 and not r.stderr and 'SOURCE-MODE boundary:' in r.stdout,(r.stdout,r.stderr)
 print(r.stdout,end='')
 print('PASS local bindings:',len(tasks),'dual mode; 2 earlier exact groups and 10 repeated-binder exact pairs')
