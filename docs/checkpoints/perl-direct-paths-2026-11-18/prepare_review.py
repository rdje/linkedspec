"""Freeze the readonly structural recovery before use."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'review-before.tar.gz').exists()
paths = sorted(BASE.glob('*.py')) + [BASE / 'source-inputs.json', BASE / 'structural-controls-qualified.json']
identities = {}
with tarfile.open(BASE / 'review-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'review-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
for label, suffix in [('review-historical', []), ('review-current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, child.stderr.decode(errors='replace')
print('Historical/current structural recovery and ten evidence controls PASS.')
