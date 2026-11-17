"""One-shot whitespace repair preserving actual native-used producers and delta."""
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'landing-before.tar.gz').exists()
targets = [BASE/n for n in ('lexer.pl','lexer-qualified.pl','location-helper.diff')]


def pack(label, paths):
    with tarfile.open(BASE/(label+'.tar.gz'),'x:gz') as packed:
        for path in paths:
            packed.add(path,arcname=str(path),recursive=False)
    (BASE/(label+'-identities.json')).write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
        sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')


pack('landing-before',targets+[BASE/'review_landing.py',Path(__file__).resolve().relative_to(Path.cwd())])
r = subprocess.run(['git','diff','--cached','--check'],stdout=subprocess.PIPE,stderr=subprocess.PIPE)
(BASE/'whitespace-red-command.json').write_text(json.dumps(dict(argv=['git','diff','--cached','--check'],cwd='.',exit=r.returncode),indent=2)+'\n')
for channel in ('stdout','stderr'):
    (BASE/('whitespace-red-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
assert r.returncode==2 and b'new blank line at EOF' in r.stdout and b'trailing whitespace' in r.stdout and not r.stderr
old = targets[0].read_bytes()
new = targets[1].read_bytes()
for path in targets[:2]:
    body = path.read_bytes()
    assert body.endswith(b'\n\n') and not body.endswith(b'\n\n\n')
    path.write_bytes(body[:-1])
targets[2].write_text(''.join(difflib.unified_diff(old.decode().splitlines(keepends=True),new.decode().splitlines(keepends=True),
    fromfile='original/lexer.pl',tofile='qualified/lexer.pl',n=0)))
pack('landing-after',targets+[BASE/'review_landing.py'])
for label,script,prior in (('landing-original','lexer.pl','location-original'),('landing-qualified','lexer-qualified.pl','specimens')):
    data = gzip.decompress((BASE/(prior+'-stdin.gz')).read_bytes())
    argv = ['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/script)]
    (BASE/(label+'-command.json')).write_text(json.dumps(dict(argv=argv,cwd='.',stdin_bytes=len(data),stdin_sha256=hashlib.sha256(data).hexdigest()),indent=2)+'\n')
    r = subprocess.run(argv,input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    for channel in ('stdout','stderr'):
        (BASE/(label+'-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
    (BASE/(label+'-exit.txt')).write_text(str(r.returncode)+'\n')
    assert r.returncode==0 and not r.stderr and r.stdout==gzip.decompress((BASE/(prior+'-stdout.gz')).read_bytes()), 'native output changed'
argv = ['bash','tools/run_python_project_data.sh',str(BASE/'review_landing.py'),'--current']
(BASE/'landing-review-command.json').write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
r = subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for channel in ('stdout','stderr'):
    (BASE/('landing-review-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
(BASE/'landing-review-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
print(r.stdout.decode(),end='')
