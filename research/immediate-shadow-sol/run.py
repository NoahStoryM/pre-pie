"""Isolated #84 follow-up; exact #83 archive plus #84 and this directory."""
from pathlib import Path
import os,sys,re,tempfile,shutil,subprocess,argparse,hashlib
HERE=Path(__file__).resolve().parent; ROOT=HERE.parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--racket',default='racket');parser.add_argument('--r4-only',action='store_true');args=parser.parse_args()
racket=str(Path(args.racket).resolve()) if '/' in args.racket else args.racket
assert hashlib.sha256((ROOT/'private/surface.rkt').read_bytes()).hexdigest()=='dcb1551bc8788a524483d91a356f46c0d73a004c5d34cd4e50c5a5d1bcd15113'
with tempfile.TemporaryDirectory(prefix='prepie-shadow-spine-') as td:
 t=Path(td);repo=t/'pre-pie';shutil.copytree(ROOT,repo,ignore=shutil.ignore_patterns('.git','compiled','__pycache__'))
 d=repo/'research/immediate-shadow-sol'
 env=dict(os.environ,PLTCOLLECTS=str(t)+os.pathsep,PREPIE_PRINT_EXPANSION='1')
 def patch(path,digest):
  subprocess.run([sys.executable,str(path)],cwd=repo,check=True)
  assert hashlib.sha256((repo/'private/surface.rkt').read_bytes()).hexdigest()==digest
 def test(file,mode,expect,marker=None):
  p=subprocess.run([racket,str(file)],cwd=repo,env=env|{'PREPIE_VERIFY_SOURCE':str(mode)},capture_output=True,text=True,timeout=300)
  assert (p.returncode==0)==expect,(file,mode,p.stdout,p.stderr)
  assert 'budget exhausted' not in p.stderr and 'contract violation' not in p.stderr
  print(file.relative_to(d),mode,'PASS' if expect else 'REJECT',flush=True)
  if expect:
   blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',p.stdout,re.S);assert blocks
   assert p.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')==len(blocks)*mode
   if marker:
    for mark in (marker if isinstance(marker,tuple) else (marker,)):
     assert p.stdout.count(mark+'\n')==1
   return blocks[-1]
  print(p.stderr.splitlines()[0],flush=True)
 def modes(specs):
  outputs=[]
  for mode in (0,1):
   q={}
   for name,expect,marker in specs:q[name]=test(d/(name+'.rkt'),mode,expect,marker)
   outputs.append(q)
  return outputs
 def compare(outputs):
  assert outputs[0]['good']==outputs[1]['good']
  pp=t/'good-final.pp';pp.write_text(outputs[1]['good'])
  r=subprocess.run([racket,str(d/'compare.rkt'),str(pp)],cwd=repo,env=env,capture_output=True,text=True,check=True,timeout=300)
  print(r.stdout,end='',flush=True)
 patch(repo/'research/immediate-sol/patch.py','2a8c0d94a9160c59f77dffe19beb521dcba206e595662c33e1478b985a81b272')
 patch(d/'patch.py','1cd5a3720d307e76420cc3bfb80ccf37f47e732dbbeb711ade355e8eb74530b4')
 print('R1 literal spine',flush=True)
 main=[('good',True,None)]+[(f.stem,False,None) for f in sorted(d.glob('*-reject.rkt'))]
 if not args.r4_only:
  out=modes(main+[('extra/macro-flat',True,'ONCE'),('extra/macro-spine-reject',False,None),('extra/nested-annotation-reject',False,None)])
  compare(out)
 # This deliberately records unresolved old local define behavior.
 if not args.r4_only: modes([('extra/internal-duplicate',True,None)])
 patch(d/'patch-macro-spine.py','63bd754fe841f3dade47cfd29a740d63fe981e45abe714032e49c7784b4cfdaf')
 print('R2 native macro-expanded spine',flush=True)
 if not args.r4_only: modes([('extra/macro-spine-reject',True,'ONCE'),('extra/macro-fallback',True,'FALLBACK_ONCE'),
        ('extra/nested-annotation-reject',False,None),('extra/empty-spine',False,None)])
 patch(d/'patch-zero.py','6e9146495a04a6bc55ec52d768ddbbf4dd62d774cbf27024e42425bc84012da8')
 print('R3 zero application as transparent spine identity',flush=True)
 if not args.r4_only:
  out=modes([('good',True,None),('extra/empty-spine',True,None),('extra/macro-spine-reject',True,'ONCE'),('extra/macro-fallback',True,'FALLBACK_ONCE'),('extra/nested-annotation-reject',False,None),('stored-partial-reject',False,None),('barrier-ann-reject',False,None)])
  compare(out)
 # Preserve the three independently discovered R3 failures before repair.
 discovered=[('extra/visible-list',False,None),
             ('extra/visible-list-future-shadow',False,None),
             ('extra/zero-lambda-spine',False,None)]
 modes(discovered)
 patch(d/'patch-visible.py','7ef98dff69cf534382edd5d1b859ea242065386c7996ce135233422c0e7b4279')
 print('R4 scoped parameter domain witnesses and naked zero-lambda identity',flush=True)
 out=modes(main+[('extra/macro-flat',True,'ONCE'),
             ('extra/macro-spine-reject',True,'ONCE'),
             ('extra/macro-fallback',True,'FALLBACK_ONCE'),
             ('extra/nested-annotation-reject',False,None),
             ('extra/empty-spine',True,None),
             ('extra/visible-list',True,None),
             ('extra/visible-list-variants',True,None),
             ('extra/visible-list-shadow-reject',False,None),
             ('extra/visible-list-arity-reject',False,None),
             ('extra/visible-list-future-shadow',True,None),
             ('extra/zero-lambda-spine',True,None),
             ('extra/zero-typed-barrier-reject',False,None)])
 compare(out)
 # Frozen #84 formation boundary is intentionally unchanged by R4.
 modes([('../immediate-sol/good',True,('OPERATOR_ONCE','ARGUMENT_ONCE')),
        ('../immediate-sol/extra/formation-special',True,None),
        ('../immediate-sol/extra/formation-stand-reject',False,None),
        ('../immediate-sol/alias-ann-reject',False,None)])
 print('PASS selected isolated shadow/spine stages and exact Core contrasts; internal same-block define issue retained',flush=True)
