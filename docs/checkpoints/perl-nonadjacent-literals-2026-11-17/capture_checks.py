"""One-shot source controls; use review.py for historical recovery."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile
import logic

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'checks-before.tar.gz').exists()
names=sorted(BASE.glob('*.py'))+[BASE/'specimens.json']
with tarfile.open(BASE/'checks-before.tar.gz','x:gz') as tar:
    for p in names:
        tar.add(p,arcname=str(p),recursive=False)
(BASE/'checks-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in names},indent=2,sort_keys=True)+'\n')
specimens=json.loads((BASE/'specimens.json').read_bytes())
version=json.loads(gzip.decompress((BASE/'probe-stdin.gz').read_bytes()))['ppi_version']
(BASE/'commands').mkdir()


def run(label,script,rows):
    request=dict(ppi_version=version,documents=[dict(path='specimen:'+s['id'],source=s['source'],sha256=hashlib.sha256(s['source'].encode()).hexdigest()) for s in rows])
    data=json.dumps(request,sort_keys=True,ensure_ascii=False).encode()
    argv=['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/script)]
    prefix=BASE/'commands'/label
    prefix.with_suffix('.json').write_text(json.dumps(dict(argv=argv,cwd='.',stdin_bytes=len(data),stdin_sha256=hashlib.sha256(data).hexdigest()),indent=2)+'\n')
    r=subprocess.run(argv,input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    for k in ('stdin','stdout','stderr'):
        Path(str(prefix)+'-'+k+'.gz').write_bytes(gzip.compress(data if k=='stdin' else getattr(r,k),mtime=0))
    Path(str(prefix)+'-exit.txt').write_text(str(r.returncode)+'\n')
    assert r.returncode==0 and not r.stderr,r.stderr.decode()
    return json.loads(r.stdout)


observed=logic.specimen_projection(run('specimens-inspect','inspect.pl',specimens),run('specimens-inventory','inventory.pl',specimens))
assert observed==[s['expected'] for s in specimens],observed
changed=dict(specimens[0],source=specimens[0]['source'].replace("my $marker='unchanged';","$path='tests/changed.json';"))
red=logic.specimen_projection(run('write-inspect','inspect.pl',[changed]),run('write-inventory','inventory.pl',[changed]))
assert red!=[specimens[0]['expected']] and red[0][0]['qualification']=='excluded-gap'
result=dict(result='PASS',specimens=len(specimens),actual_changed_source=dict(oracle='RED',native_exits=[0,0],reason='intervening path write replaces independent declaration'),observed=observed,red=red)
(BASE/'source-controls.json').write_text(json.dumps(result,sort_keys=True,indent=2)+'\n')
print(json.dumps({k:v for k,v in result.items() if k not in ('observed','red')},sort_keys=True))
