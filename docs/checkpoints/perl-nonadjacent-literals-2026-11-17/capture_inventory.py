"""One-shot cross-scope quoted-declaration/source-open census."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'inventory-before.tar.gz').exists()
names=[BASE/'inventory.pl',Path(__file__).resolve().relative_to(Path.cwd()), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'),Path('tools/run_python_project_data.sh')]
with tarfile.open(BASE/'inventory-before.tar.gz','x:gz') as tar:
    for p in names:
        tar.add(p,arcname=str(p),recursive=False)
(BASE/'inventory-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in names},indent=2,sort_keys=True)+'\n')
data=gzip.decompress((BASE/'probe-stdin.gz').read_bytes())
argv=['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/'inventory.pl')]
(BASE/'inventory-command.json').write_text(json.dumps(dict(argv=argv,cwd='.',stdin_bytes=len(data),stdin_sha256=hashlib.sha256(data).hexdigest()),indent=2)+'\n')
r=subprocess.run(argv,input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for k in ('stdout','stderr'):
    (BASE/('inventory-'+k+'.gz')).write_bytes(gzip.compress(getattr(r,k),mtime=0))
(BASE/'inventory-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
x=json.loads(r.stdout)
assert all(d['roundtrip'] and not d['unknown_tokens'] for d in x['documents'])
rows=[]
for d in x['documents']:
    for s in d['sites']:
        if not s['role'].startswith('unresolved-file-'): continue
        for v in d['variables']:
            if s['operand'] not in v['symbols']: continue
            fixed=[q for q in v['quotes'] if q['literal'] and '/' in q['literal'] and not q['literal'].startswith('/')]
            if fixed: rows.append(dict(parent=d['path'],open=s['location'],operand=s['operand'],declaration=v['location'],content=v['content'],scope=v['scope'],quotes=fixed))
(BASE/'cross-scope-candidates.json').write_text(json.dumps(rows,sort_keys=True,indent=2)+'\n')
print(json.dumps(dict(documents=len(x['documents']),variables=sum(len(d['variables']) for d in x['documents']),cross_scope_candidates=rows),sort_keys=True))
