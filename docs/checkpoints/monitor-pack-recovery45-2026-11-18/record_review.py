"""Seal the actual final reader/input files before executing readonly review."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'review-input-identities.json').exists()
paths = [path for path in BASE.rglob('*') if path.is_file() and not path.is_symlink()]
ids = {}
for path in paths:
    body = path.read_bytes()
    ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
(BASE / 'review-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
for label, flags in [('historical', []), ('originals', ['--originals'])]:
    command = dict(argv=['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *flags], cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(command, indent=2) + '\n')
    result = subprocess.run(command['argv'], capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    command.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(command, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode()
    print(result.stdout.decode(), flush=True)
