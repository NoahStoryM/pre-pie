"""Cross-module Record schema acceptance: source/recheck, negatives, cold compile."""
from pathlib import Path
import argparse,concurrent.futures,hashlib,json,os,re,shutil,subprocess,tempfile
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[2]
p=argparse.ArgumentParser();p.add_argument('--racket',default='racket');p.add_argument('--output',type=Path,required=True);p.add_argument('--jobs',type=int,choices=(1,2),default=1);args=p.parse_args()
RACKET=str(Path(shutil.which(args.racket) or args.racket).resolve());RACO=str(Path(RACKET).parent/'raco')
out=args.output.resolve();out.mkdir(parents=True,exist_ok=False);logs=out/'logs';logs.mkdir()
pos=('client','type-only','ctor-only','reexport-client','nested-client','macro-client',
     'copied-client','sealed-client','structural','core-schema','core-explicit','zero-bare','zero-fold','local-bindings',
     'supplemental/opaque-local')
neg={
 'wrong-law':'type mismatch','phase':'unbound mathematical name','excluded':'unbound mathematical name',
 'missing-ctor':'unknown record/List constructor pattern','shadow-type':'unknown record',
 'shadow-ctor':'pattern constructor shadowed by local mathematical binding','arity':'record pattern arity',
 'missing-field':'missing, unknown, or duplicate named field','small':'large type is not an inhabitant of Type0',
 'forged-type':'native binding is not a checked mathematical name','forged-ctor':'unknown record/List constructor pattern',
 'g1-type-only':'type mismatch','g1-unused-type':'type mismatch','wrong-pattern-type':'type mismatch',
 'host-use':'record schema is not a host expression','forward':'unbound mathematical name',
 'phase-copy':'syntax-local-value: unbound identifier','seal-refl':'type mismatch',
 'seal-rep':'pack requires a Sigma type','duplicate-type':'duplicate mathematical/type binding',
 'no-private':'unbound mathematical name',
 'nonempty-type-application':'application operator does not have a Pi type',
 'host-zero-use':'record schema is not a host expression'}
# Preserve exact independent fixtures in their original relative module context.
supp_neg={
 'supplemental/leading-local':'only leading match-define forms, local define/signature forms, set! forms and one result are supported',
 'supplemental/leading-imported':'only leading match-define forms, local define/signature forms, set! forms and one result are supported',
 'supplemental/after-signature-local':'local signature must be followed by its definition',
 'supplemental/after-signature-imported':'local signature must be followed by its definition',
 'supplemental/tail-macro-local':'local definitions need a final result; a definition is not a mathematical expression',
 'supplemental/tail-macro-imported':'local definitions need a final result; a definition is not a mathematical expression',
 'supplemental/opaque-reject':'type mismatch',
}
def artifact_label(name):return name.replace('/','-')
def compiled_consumer(cases,name):
 source=cases/(name+'.rkt')
 return source.parent/'compiled'/(source.stem+'_rkt.zo')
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
  label=tag+artifact_label(name)+'-'+str(int(audit));(logs/(label+'.stdout')).write_text(r.stdout);(logs/(label+'.stderr')).write_text(r.stderr)
  starts=r.stdout.count('PREPIE_CHECKED_SOURCE_BEGIN\n');ends=r.stdout.count('PREPIE_CHECKED_SOURCE_END\n');ver=r.stdout.count('PREPIE_INDEPENDENT_SOURCE_VERIFIED\n')
  if needle:
   location=(re.search(r'phase-type-provider\.rkt:\d+:\d+\s',r.stderr) if name=='negative/phase-copy' else re.search(r'\.rkt:\d+:\d+:',r.stderr))
   need(r.returncode!=0 and needle in r.stderr and not re.search('budget exhausted|contract violation',r.stderr) and location,label+' unexpected rejection '+r.stderr)
   if name.startswith('negative/g1-'):need('bad-provider.rkt:' in r.stderr,'G1 error from unused provider body')
  else:
   need(r.returncode==0 and not r.stderr and starts>0 and starts==ends and ver==starts*int(audit),label+' unexpected success/failure '+r.stderr)
   blocks=re.findall(r'PREPIE_CHECKED_SOURCE_BEGIN\n(.*?)PREPIE_CHECKED_SOURCE_END\n',r.stdout,re.S)
   if name=='local-bindings' and not tag:need(r.stdout.count('IMPORTED_SCHEMA_LOCAL_ONCE\n')==1,'source macro expanded exactly once')
   if audit:
    trace=out/(label+'.pp');trace.write_text(blocks[-1])
  return {'name':name,'mode':'independent' if audit else 'source','tag':tag,'exit':r.returncode,'expected':needle,'closures':starts,'independent_markers':ver,'stdout_sha':sha(logs/(label+'.stdout')),'stderr_sha':sha(logs/(label+'.stderr'))}
 specs=[(name,audit,None,'') for name in pos for audit in (False,True)]
 specs += [('negative/'+name,audit,needle,'') for name,needle in neg.items() for audit in (False,True)]
 specs += [(name,audit,needle,'') for name,needle in supp_neg.items() for audit in (False,True)]
 with concurrent.futures.ThreadPoolExecutor(max_workers=args.jobs) as pool:
  for result in pool.map(run,specs):
   records.append(result);print(('REJECT' if result['expected'] else 'PASS'),result['name'],result['mode'],flush=True)
 # Replay final closures independently through stable public elaborator + Checked Core verifier,
 # not merely checking that the surface printed a marker.
 for name in pos:
  label=artifact_label(name)
  need((logs/(label+'-0.stdout')).read_bytes()==(logs/(label+'-1.stdout')).read_bytes().replace(b'PREPIE_INDEPENDENT_SOURCE_VERIFIED\n',b''),'all source/audit closures exact '+name)
  f=out/(label+'-1.pp');r=subprocess.run([RACKET,str(ROOT/'tests/migration/replay-source.rkt'),'--budget','100000000',*(['--surface-locals'] if name in ('local-bindings','supplemental/opaque-local') else []),str(f)],env=env,cwd=ROOT,capture_output=True,text=True,timeout=240)
  (logs/(label+'-replay.log')).write_text(r.stdout+r.stderr)
  need(r.returncode==0 and 'independent signature + exact scoped correspondence' in r.stdout and not r.stderr,'direct Checked Core replay '+name)
  records.append({'name':name,'tag':'independent-core-trace','exit':r.returncode,'trace_sha':sha(f)});print('PASS direct independent replay',name,flush=True)
 # Imported named schema and its explicit dependent Sigma produce the exact same closed trace.
 for audit in (0,1):
  left=logs/(f'core-schema-{audit}.stdout');right=logs/(f'core-explicit-{audit}.stdout')
  need(left.read_bytes()==right.read_bytes(),'named schema vs explicit Sigma exact serialized source')
 need((out/'core-schema-1.pp').read_bytes()==(out/'core-explicit-1.pp').read_bytes(),'exact final closure')
 need((out/'type-only-1.pp').read_text().count('(: ')==13,'schema-only import retains complete provider closure')
 records.append({'tag':'exact-core-source-contrast','trace_sha':sha(out/'core-schema-1.pp')})
 print('PASS imported schema vs explicit Sigma: byte-identical checked source in both modes',flush=True)
 for audit in (0,1):
  need((logs/f'zero-bare-{audit}.stdout').read_bytes()==(logs/f'zero-fold-{audit}.stdout').read_bytes(),
       'imported direct/renamed/prefixed/reexported zero-fold exact trace')
 records.append({'tag':'exact-schema-zero-fold-contrast','trace_sha':sha(out/'zero-fold-1.pp')})
 print('PASS imported schema zero-fold aliases: exact checked source in both modes',flush=True)
 (out/'source-receipt.json').write_text(json.dumps({'version':version,'records':records,'fixture_hashes':source},sort_keys=True,indent=2)+'\n')
 # Provider-only compiled artifacts first; consumer source is still cold.
 # This exercises deserialization of the *schema payload*, not merely
 # runtime use of a previously elaborated compiled consumer.
 provider_env=env|{'PREPIE_PRINT_EXPANSION':'0','PREPIE_VERIFY_SOURCE':'0'}
 providers=('provider','nested-provider','facade','reexport','alias-provider','zero-facade','zero-provider','supplemental/provider')
 r=subprocess.run([RACO,'make',*(str(cases/(name+'.rkt')) for name in providers)],
                  env=provider_env,cwd=ROOT,capture_output=True,text=True,timeout=240)
 (logs/'provider-raco-make.log').write_text(r.stdout+r.stderr)
 need(r.returncode==0,'provider-only compile '+r.stderr)
 provider_zo={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))}
 need(provider_zo,'provider compiled artifacts')
 cold_consumers=('client','type-only','nested-client','copied-client','zero-fold','local-bindings','supplemental/opaque-local')
 for name in cold_consumers:
  need(not compiled_consumer(cases,name).exists(),'consumer is still source-cold')
  records.append(run((name,True,None,'compiled-provider-')))
  label=artifact_label(name)
  need((out/('compiled-provider-'+label+'-1.pp')).read_bytes()==(out/(label+'-1.pp')).read_bytes(),'deserialized schema exact trace '+name)
  print('PASS source consumer against cold compiled providers',name,flush=True)
 need(provider_zo=={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))},'provider compiled artifacts unchanged')
 # Cold compile actual copied source files, including intentionally invalid provided module.
 for name in pos:
  need(not compiled_consumer(cases,name).exists(),'consumer fixture must start cold')
 r=subprocess.run([RACO,'make',*(str(cases/(name+'.rkt')) for name in pos),str(cases/'negative/g1-type-only.rkt')],env=env|{'PREPIE_PRINT_EXPANSION':'0','PREPIE_VERIFY_SOURCE':'0'},cwd=ROOT,capture_output=True,text=True,timeout=240)
 (logs/'raco-make.log').write_text(r.stdout+r.stderr);need(r.returncode==0,'cold compile '+r.stderr)
 compiled={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))};need(compiled,'compiled fixture artifacts present')
 for name in pos:
  records.append(run((name,True,None,'compiled-')));print('PASS compiled',name,flush=True)
 records.append(run(('negative/g1-type-only',True,neg['g1-type-only'],'compiled-')))
 print('PASS compiled invalid provider still rejected',flush=True)
 need(compiled=={str(p.relative_to(cases)):sha(p) for p in sorted(cases.rglob('*.zo'))},'compiled files immutable after run')
 need(source==fingerprint(cases),'all fixtures unchanged')
 (out/'receipt.json').write_text(json.dumps({'classification':'RECORD_SCHEMA_CROSS_MODULE_FORMAL','version':version,'source_positive':len(pos),'source_negative':len(neg)+len(supp_neg),'modes':2,'direct_independent_traces':len(pos),'provider_only_compiled_artifacts':provider_zo,'compiled_artifacts':compiled,'records':records,'fixture_hashes':source},sort_keys=True,indent=2)+'\n')
 print('PASS Record schema',len(pos),'positive +',len(neg)+len(supp_neg),'negative in two modes;',len(pos),'direct replays;',len(pos)+len(cold_consumers)+1,'compiled checks',flush=True)
