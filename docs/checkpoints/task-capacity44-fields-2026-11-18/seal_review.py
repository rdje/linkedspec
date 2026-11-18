"""Seal completed data/instruments before the final readonly reviews."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'review-input-identities.json').exists()
ids = {}
for path in BASE.rglob('*'):
    if path.is_file():
        assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
(BASE / 'review-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
for label, flags in [('historical', []), ('current', ['--current'])]:
    command = dict(argv=['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *flags], cwd='.')
    (BASE / (label + '-command.json')).write_text(json.dumps(command, indent=2) + '\n')
    child = subprocess.run(command['argv'], capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / (label + '-result.json')).write_text(json.dumps(dict(command, exit=child.returncode), indent=2) + '\n')
    assert child.returncode == 0, child.stderr.decode()
    print(child.stdout.decode(), flush=True)
