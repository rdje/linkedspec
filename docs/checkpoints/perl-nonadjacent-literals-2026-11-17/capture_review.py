"""Retain the original verbose readonly result before a presentation-only delta."""
import gzip,hashlib,json,stat,subprocess,tarfile
from pathlib import Path
BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'first-review-stdout.gz').exists()
with tarfile.open(BASE/'first-review-producer.tar.gz','x:gz') as tar:
    p=Path(__file__).resolve().relative_to(Path.cwd());tar.add(p,arcname=str(p),recursive=False)
argv=['bash','tools/run_python_project_data.sh',str(BASE/'review.py'),'--current']
(BASE/'first-review-command.json').write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
r=subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for k in ('stdout','stderr'):(BASE/('first-review-'+k+'.gz')).write_bytes(gzip.compress(getattr(r,k),mtime=0))
(BASE/'first-review-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
x=json.loads(r.stdout)
relations=x['quoted_operand_relations']
print(json.dumps(dict(result=x['result'],cooccurrences=len(relations),plain_cooccurrences=[r for r in relations if r['plain']],bytes=len(r.stdout)),sort_keys=True))
