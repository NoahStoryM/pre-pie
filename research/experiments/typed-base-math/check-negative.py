from pathlib import Path
import subprocess,tempfile,os,sys,json
HERE=Path(__file__).resolve().parent
repo=Path(sys.argv[1]).resolve()
cases=json.loads((HERE/'negative-suffixes.json').read_text())
for label,case in cases.items():
    with tempfile.NamedTemporaryFile(mode='w',suffix='.pp') as f:
        f.write((HERE/'ordinary.pp').read_text()+"\n"+case['body']+"\n");f.flush()
        q=subprocess.run([os.environ.get('RACKET','racket'),str(repo/'main.rkt'),f.name],capture_output=True,text=True,cwd=repo,timeout=120)
        assert q.returncode!=0 and case['diagnostic'] in q.stderr and 'budget exhausted' not in q.stderr,(label,q.stderr)
        print('PASS',label,case['diagnostic'])
print(f'{len(cases)} ordinary typing negatives passed')
