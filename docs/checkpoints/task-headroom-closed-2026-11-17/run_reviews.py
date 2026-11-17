"""Freeze the independent readers before their actual focused invocations."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert not (BASE / 'review-producers.tar.gz').exists()
with tarfile.open(BASE / 'review-producers.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'review_dependency.py',
                 Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')):
        archive.add(path, arcname=str(path), recursive=False)
observed = {}
for label, script, extra in [('review', 'review.py', []), ('review-current', 'review.py', ['--current']),
                              ('review-dependency', 'review_dependency.py', [])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / script), *extra]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and child.stderr == b'', label + ' failed; original source and channels retained'
    observed[label] = json.loads(child.stdout)
(BASE / 'reviews.json').write_text(json.dumps(observed, indent=2, sort_keys=True) + '\n')
print(json.dumps(observed, sort_keys=True))
