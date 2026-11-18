"""Freeze and run the readonly historical/current data readers once."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert not (BASE / 'review-before.tar.gz').exists(), 'one-shot reader capture'
paths = list(BASE.glob('*.py')) + [BASE / 'selection.json', BASE / 'qualification.json', BASE / 'epoch-results.json', BASE / 'queries.json']
ids = {}
with tarfile.open(BASE / 'review-before.tar.gz', 'x:gz') as archive:
    for path in sorted(set(paths)):
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'review-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
for label, suffix in [('historical', []), ('current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' reader failed; full channels retained'
for stage in ('selection', 'qualification', 'epochs'):
    for channel in ('stdout', 'stderr'):
        path = Path('.linkedspec-data/task-capacity43-' + stage + '-' + channel + '.log')
        (BASE / (stage + '-outer-' + channel + '.gz')).write_bytes(gzip.compress(path.read_bytes(), mtime=0))
print('Historical/current ten-source recovery and80 controls PASS.')
