"""One-shot typed source-family counterexample and qualified readonly recovery."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'qualified-review-before.tar.gz').exists()
source = "BEGIN { die 'must not execute'; }\nsub read_file { my ($path)=@_; open my $fh, '<', $path or die $!; }\n"
(BASE / 'sub-family-specimen.json').write_text(json.dumps(dict(source=source, expected_heads=['BEGIN','sub']), indent=2) + '\n')
paths = [BASE / 'review_qualified.py', BASE / 'diagnose-sub-family.pl', BASE / 'sub-family-specimen.json', Path(__file__).resolve().relative_to(Path.cwd())]
with tarfile.open(BASE / 'qualified-review-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-review-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
request = json.loads(gzip.decompress(Path('docs/checkpoints/perl-nonadjacent-literals-2026-11-17/probe-stdin.gz').read_bytes()))
documents = [d for d in request['documents'] if d['path'] in ('t/scalar_numeric_contract.t','t/scalar_text_contract.t')]
documents.append(dict(path='specimen:scheduled-head', source=source, sha256=hashlib.sha256(source.encode()).hexdigest()))
request = dict(ppi_version='1.270', documents=documents)
data = json.dumps(request, sort_keys=True, ensure_ascii=False).encode()
argv = ['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE / 'diagnose-sub-family.pl')]
(BASE / 'sub-family-command.json').write_text(json.dumps(dict(argv=argv,cwd='.',stdin_bytes=len(data),stdin_sha256=hashlib.sha256(data).hexdigest()),indent=2)+'\n')
(BASE / 'sub-family-stdin.gz').write_bytes(gzip.compress(data,mtime=0))
r = subprocess.run(argv,input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for channel in ('stdout','stderr'):
    (BASE / ('sub-family-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
(BASE / 'sub-family-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
argv = ['bash','tools/run_python_project_data.sh',str(BASE / 'review_qualified.py'),'--current']
(BASE / 'qualified-review-command.json').write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
r = subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for channel in ('stdout','stderr'):
    (BASE / ('qualified-review-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
(BASE / 'qualified-review-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
print(r.stdout.decode(),end='')
