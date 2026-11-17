"""One-shot exact source-head diagnosis; no inspected program runs."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'heads-before.tar.gz').exists()
p = Path(__file__).resolve().relative_to(Path.cwd())
with tarfile.open(BASE / 'heads-before.tar.gz', 'x:gz') as packed:
    packed.add(p, arcname=str(p), recursive=False)
(BASE / 'heads-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size, sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode))}, indent=2) + '\n')
argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), '--current']
(BASE / 'original-reader-command.json').write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
r = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
for channel in ('stdout', 'stderr'):
    (BASE / ('original-reader-' + channel + '.gz')).write_bytes(gzip.compress(getattr(r, channel), mtime=0))
(BASE / 'original-reader-exit.txt').write_text(str(r.returncode) + '\n')
assert r.returncode == 1 and b'definition source head' in r.stderr
x = json.loads(gzip.decompress((BASE / 'qualified-corpus-stdout.gz').read_bytes()))
rows = [dict(parent=d['path'], name=s['name'], location=s['location'], head=s['source_region']['source'][:100], first_part=s['parts'][0])
    for d in x['documents'] for s in d['subroutines'] if not s['source_region']['source'].startswith('sub')]
(BASE / 'source-head-diagnosis.json').write_text(json.dumps(rows, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(original_reader_exit=r.returncode, rejected_source_heads=rows), sort_keys=True))
