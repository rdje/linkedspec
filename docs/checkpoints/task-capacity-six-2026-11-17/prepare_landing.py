"""Freeze and exercise the independent logical-channel landing bridge."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'landing-before.tar.gz').exists()
assert json.loads((BASE / 'channel-GREEN-result.json').read_bytes())['exit'] == 0
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'review_landing.py', BASE / 'normalize_channel.py',
         BASE / 'channel-representation.json', BASE / 'channel-before.tar.gz', BASE / 'channel-before-identities.json',
         BASE / 'publication-stderr.txt.gz']
for label in ('channel-RED', 'channel-GREEN'):
    paths += [BASE / (label + suffix) for suffix in ('-command.json', '-result.json', '-stdout.gz', '-stderr.gz')]
identities = {}
with tarfile.open(BASE / 'landing-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'landing-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
for label, suffix in [('landing-historical', []), ('landing-current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_landing.py'), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode(errors='replace')
print('Historical/current data recovery and lossless channel bridge PASS.')
