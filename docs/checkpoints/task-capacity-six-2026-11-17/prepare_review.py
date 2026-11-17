"""Freeze the independent reader before its first invocation."""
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
paths = sorted(BASE.glob('*.py')) + [BASE / 'epoch-results.json', BASE / 'queries.json', BASE / 'qualification.json', BASE / 'legacy-intake.json']
identities = {}
with tarfile.open(BASE / 'review-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'review-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
for label, suffix in [('historical', []), ('current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode(errors='replace')
print('Independent historical/current preservation and48 controls PASS.')
