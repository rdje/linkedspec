"""Capture independent final namespace before readonly recovery."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
paths = [BASE / name for name in ('capture_final.py', 'review.py', 'transition_guard.py', 'cleanup.py')]
paths += [BASE / name for name in ('plan.json.gz', 'headers.json.gz', 'after-rust-entries.json.gz', 'disposal.json', 'removal-journal.jsonl')]
ids = {}
with tarfile.open(BASE / 'final-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'final-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
import review

plan = review.load('plan.json.gz')
found = review.snapshot(plan)
(BASE / 'final-namespace.json.gz').write_bytes(gzip.compress(json.dumps(found, sort_keys=True).encode(), mtime=0))
for label, suffix in [('historical', []), ('current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(command, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    command.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(command, indent=2) + '\n')
    assert child.returncode == 0, child.stderr.decode()
    print(child.stdout.decode(), flush=True)
