"""Isolated #81 actual source/recheck, negative and cold compiled fixtures."""
from pathlib import Path
import argparse,concurrent.futures,hashlib,json,os,re,shutil,subprocess,tempfile
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[2]
p=argparse.ArgumentParser();p.add_argument('--racket',default='racket');p.add_argument('--output',type=Path,required=True);p.add_argument('--jobs',type=int,choices=(1,2),default=1);args=p.parse_args()
RACKET=str(Path(shutil.which(args.racket) or args.racket).resolve());RACO=str(Path(RACKET).parent/'raco')
out=args.output.resolve();out.mkdir(parents=True,exist_ok=False);logs=out/'logs';logs.mkdir()
pos=('api','word','pair','client','sealed','sealed-client','selective','selective-client','facade','identities','explicit-sigma','extra-law','hygiene','parametric-large')
neg={
'abstract-as-word':'type mismatch','abstract-refl':'type mismatch','cross-arguments':'type mismatch',
'cross-seals-same-rep':'type mismatch','cross-seals-different-rep':'type mismatch',
'cross-transparent-reps':'type mismatch','whole-seal-refl':'type mismatch','sealed-public-refl':'type mismatch',
'sealed-representation':'pack requires a Sigma type','private-name':'unbound mathematical name',
'type-only-seal':'type mismatch','ops-sealed-refl':'type mismatch','missing-law':'type mismatch','wrong-law':'type mismatch',
'opaque-not-axiom':'type mismatch','large-interface-small':'large type is not an inhabitant of Type0',
'import-schema-pattern':'unknown record/List constructor pattern','unsupported-roundtrip':'type mismatch',
'export-schema':'provided identifier is not defined or required','g1-consumer':'type mismatch',
'cross-call':'type mismatch','stale-law':'type mismatch','internal-after-seal':'type mismatch','bad-payload-implementation':'type mismatch','interface-family-small':'large type is not an inhabitant of Type0','opaque-proof-j':'type mismatch'}
def need(ok,msg):
 if not ok:raise RuntimeError(msg)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def fingerprint(root):
 return {str(p.relative_to(root)):sha(p) for p in sorted(root.rglob('*.rkt')) if 'compiled' not in p.parts}
version=subprocess.check_output([RACKET,'--version'],text=True).strip()
records=[]
with tempfile.TemporaryDirectory(prefix='prepie81-component-') as d:
 mount=Path(d);(mount/'pre-pie').symlink_to(ROOT,target_is_directory=True)
 cases=mount/'cases';shutil.copytree(HERE,cases,ignore=shutil.ignore_patterns('compiled','__pycache__'))
 source=fingerprint(cases)
 env=os.environ|{'PATH':str(Path(RACKET).parent)+os.pathsep+os.environ.get('PATH',''),'PLTCOLLECTS':str(mount)+os.pathsep,'PREPIE_PRINT_EXPANSION':'1'}
 env={k:v for k,v in env.items() if k not in ('PREPIE_EVIDENCE_CHECK','PREPIE_PRECISE_CHECK')}
 origin=subprocess.check_output([RACKET,'-e',"(require syntax/modresolve) (displayln (resolve-module-path 'pre-pie/lang/reader #f))"],env=env,text=True).strip()
 need(Path(origin).resolve()==ROOT/'lang/reader.rkt','exact subject collection')
 def run(spec):
  name,audit,needle,tag=spec
  path=cases/(name+'.rkt')
  r=subprocess.run([RACKET,str(path)],env=env|{'PREPIE_VERIFY_SOURCE':str(int(audit))},cwd=ROOT,text=True,capture_output=True,timeout=240)
  label=tag+name.replace('/','-')+'-'+str(int(audit));(logs/(label+'.stdout')).write_text(r.stdout);(logs/(label+'.stderr')).write_text(r.stderr)
  starts=r.stdout.count('PREPIE_CHECKED_SOURCE_BEGIN\n');ends=r.stdout.count('PREPIE_CHECKED_SOURCE_END\n');ver=r.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')
  if needle:
   need(r.returncode!=0 and needle in r.stderr and not re.search('budget exhausted|contract violation',r.stderr) and re.search(r'\.rkt:\d+:\d+:',r.stderr),label+' unexpected rejection '+r.stderr)
   if name=='negative/g1-consumer':need('bad-provider.rkt:' in r.stderr,'G1 error from unused provider body')
  else:
   need(r.returncode==0 and not r.stderr and starts>0 and starts==ends and ver==starts*int(audit),label+' unexpected success/failure '+r.stderr)
   blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',r.stdout,re.S)
   if audit:
    trace=out/(label+'.pp');trace.write_text(blocks[-1])
  return {'name':name,'mode':'independent' if audit else 'source','tag':tag,'exit':r.returncode,'expected':needle,'closures':starts,'independent_markers':ver,'stdout_sha':sha(logs/(label+'.stdout')),'stderr_sha':sha(logs/(label+'.stderr'))}
 specs=[(name,audit,None,'') for name in pos for audit in (False,True)]
 specs += [('negative/'+name,audit,needle,'') for name,needle in neg.items() for audit in (False,True)]
 with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
  for result in pool.map(run,specs):
   records.append(result);print(('REJECT' if result['expected'] else 'PASS'),result['name'],result['mode'],flush=True)
 # Replay final closures independently through stable public elaborator + Checked Core verifier,
 # not merely checking that the surface printed a marker.
 for name in ('client','sealed-client','selective-client','identities','explicit-sigma','extra-law','hygiene','parametric-large'):
  f=out/(name+'-1.pp');r=subprocess.run([RACKET,str(ROOT/'tests/migration/replay-source.rkt'),'--budget','100000000',str(f)],env=env,cwd=ROOT,capture_output=True,text=True,timeout=240)
  (logs/(name+'-replay.log')).write_text(r.stdout+r.stderr)
  need(r.returncode==0 and 'independent signature + exact scoped correspondence' in r.stdout and not r.stderr,'direct Checked Core replay '+name)
  records.append({'name':name,'tag':'independent-core-trace','exit':r.returncode,'trace_sha':sha(f)});print('PASS direct independent replay',name,flush=True)
 (out/'source-receipt.json').write_text(json.dumps({'version':version,'records':records,'fixture_hashes':source},sort_keys=True,indent=2)+'\n')
 # Cold compile actual copied source files, including intentionally invalid provided module.
 need(not list(cases.rglob('*.zo')),'fixture tree must start cold')
 r=subprocess.run([RACO,'make',str(cases/'client.rkt'),str(cases/'identities.rkt'),str(cases/'selective-client.rkt'),str(cases/'negative/g1-consumer.rkt')],env=env|{'PREPIE_PRINT_EXPANSION':'0','PREPIE_VERIFY_SOURCE':'0'},cwd=ROOT,capture_output=True,text=True,timeout=240)
 (logs/'raco-make.log').write_text(r.stdout+r.stderr);need(r.returncode==0,'cold compile '+r.stderr)
 compiled={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))};need(compiled,'compiled fixture artifacts present')
 for name in ('client','identities','selective-client'):
  records.append(run((name,True,None,'compiled-')));print('PASS compiled',name,flush=True)
 records.append(run(('negative/g1-consumer',True,neg['g1-consumer'],'compiled-')))
 print('PASS compiled invalid provider still rejected',flush=True)
 need(compiled=={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))},'compiled files immutable after run')
 need(source==fingerprint(cases),'all fixtures unchanged')
 (out/'receipt.json').write_text(json.dumps({'classification':'PP81_P1_EXISTING_CONSTRUCTIONS_ONLY','version':version,'source_positive':len(pos),'source_negative':len(neg),'modes':2,'direct_independent_traces':8,'compiled_artifacts':compiled,'records':records,'fixture_hashes':source},sort_keys=True,indent=2)+'\n')
 print('PASS #81',len(pos),'positive +',len(neg),'negative in two modes; eight direct replay and four compiled checks',flush=True)
