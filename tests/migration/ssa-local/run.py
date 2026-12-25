"""Formal local SSA source/independent checker, precise scoped equivalence and negative diagnostics."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os,re,subprocess,tempfile
from negative_cases import NEG
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[2];RACKET=os.environ.get('RACKET','racket')
POS=('basic','equivalent','hygiene','module-client')
with tempfile.TemporaryDirectory(prefix='prepie-p1-') as td:
 mount=Path(td);(mount/'pre-pie').symlink_to(ROOT,target_is_directory=True)
 env=os.environ|{'PLTCOLLECTS':str(mount)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1'}
 tasks=[(n,HERE/(n+'.rkt'),audit,None) for n in POS for audit in (0,1)]
 for name,(body,needle) in NEG.items():
  f=mount/(name+'.rkt');f.write_text('#lang pre-pie\n'+body+'\n')
  tasks += [(name,f,audit,needle) for audit in (0,1)]
 def check(t):
  name,f,audit,needle=t
  r=subprocess.run([RACKET,str(f)],cwd=ROOT,env=env|{'PREPIE_VERIFY_SOURCE':str(audit)},capture_output=True,text=True,timeout=300)
  if needle is not None:
   assert r.returncode!=0 and needle in r.stderr,(name,audit,r.stdout,r.stderr)
   assert 'budget exhausted' not in r.stderr and 'contract violation' not in r.stderr,(name,audit,r.stderr)
   assert re.search(re.escape(f.name)+r':\d+:\d+:',r.stderr),(name,audit,r.stderr)
   return name,audit,'REJECT'
  assert r.returncode==0 and not r.stderr,(name,audit,r.stdout,r.stderr)
  blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',r.stdout,re.S)
  assert blocks and r.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')==len(blocks)*audit
  if name=='hygiene':
   assert r.stdout.count('P1_RHS_ONCE\n')==2 and r.stdout.count('P1_SET_ONCE\n')==2,(r.stdout,r.stderr)
  (mount/(name+str(audit)+'.pp')).write_text(blocks[-1])
  return name,audit,'PASS'
 with ThreadPoolExecutor(max_workers=int(os.environ.get("SSA_JOBS", "2"))) as pool:
  for res in pool.map(check,tasks):print(*res,flush=True)
 for n in POS:assert (mount/(n+'0.pp')).read_bytes()==(mount/(n+'1.pp')).read_bytes()
 r=subprocess.run([RACKET,str(HERE/'compare.rkt'),str(mount/'equivalent1.pp')],cwd=ROOT,capture_output=True,text=True,timeout=300)
 assert r.returncode==0 and not r.stderr,(r.stdout,r.stderr)
 print(r.stdout,end='')
 print('PASS formal SSA:',len(tasks),'dual mode, exact scoped parity')
