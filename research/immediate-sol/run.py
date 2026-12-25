"""Replay in independent temporary checkout; never modify original collection."""
from pathlib import Path
import os,sys,re,tempfile,shutil,subprocess,argparse,hashlib
HERE=Path(__file__).resolve().parent; ROOT=HERE.parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--racket',default='racket'); args=parser.parse_args()
racket=str(Path(args.racket).resolve()) if '/' in args.racket else args.racket
base='dcb1551bc8788a524483d91a356f46c0d73a004c5d34cd4e50c5a5d1bcd15113'
assert hashlib.sha256((ROOT/'private/surface.rkt').read_bytes()).hexdigest()==base, 'run on exact unpatched #83 tree'
with tempfile.TemporaryDirectory(prefix='prepie-immediate-sol-') as td:
 t=Path(td); repo=t/'pre-pie';shutil.copytree(ROOT,repo,ignore=shutil.ignore_patterns('.git','compiled','__pycache__'))
 d=repo/'research/immediate-sol'
 env=dict(os.environ,PLTCOLLECTS=str(t)+os.pathsep,PREPIE_PRINT_EXPANSION='1')
 def execute(file,mode,expect,one=False):
  p=subprocess.run([racket,str(file)],cwd=repo,env=env|{'PREPIE_VERIFY_SOURCE':str(mode)},capture_output=True,text=True,timeout=300)
  assert (p.returncode==0)==expect,(file,mode,p.stdout,p.stderr)
  print(file.relative_to(d),mode,'PASS' if expect else 'REJECT',flush=True)
  assert 'contract violation' not in p.stderr and 'budget exhausted' not in p.stderr
  if expect:
   blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',p.stdout,re.S)
   assert blocks
   assert p.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')==len(blocks)*mode
   if one:
    assert p.stdout.count('OPERATOR_ONCE\n')==p.stdout.count('ARGUMENT_ONCE\n')==1
   return blocks[-1]
  else:
   print(p.stderr.splitlines()[0],flush=True)
 for mode in (0,1):
  for file in sorted((d/'baseline').glob('*.rkt')):execute(file,mode,'-reject' not in file.name)
 subprocess.run([sys.executable,str(d/'patch.py')],cwd=repo,check=True)
 assert hashlib.sha256((repo/'private/surface.rkt').read_bytes()).hexdigest()=='2a8c0d94a9160c59f77dffe19beb521dcba206e595662c33e1478b985a81b272'
 outputs=[]
 for mode in (0,1):
  outputs.append(execute(d/'good.rkt',mode,True,True))
  for file in sorted(d.glob('*-reject.rkt')):execute(file,mode,False)
  for file in sorted((d/'extra').glob('*.rkt')):execute(file,mode,'-reject' not in file.name)
 assert outputs[0]==outputs[1]
 pp=t/'canonical.pp';pp.write_text(outputs[1])
 p=subprocess.run([racket,str(d/'compare.rkt'),str(pp)],cwd=repo,env=env,capture_output=True,text=True,check=True,timeout=300)
 print(p.stdout,end='')
 print('PASS 8 baseline + 22 candidate dual mode; exact four scoped Core outputs',flush=True)
