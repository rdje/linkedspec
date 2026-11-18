"""Freeze and capture the supported historical and current readers once."""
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
assert not (BASE / 'recovery-before.tar.gz').exists(), 'one-shot reader capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'model.py', BASE / 'oracle.py',
         BASE / 'target-identities.json', BASE / 'target-lookups.json', BASE / 'source-identities.json',
         BASE / 'capture-summary.json',
         Path('docs/checkpoints/perl-literal-open-qualification-2026-11-17/targets-identities.json'),
         Path('docs/checkpoints/perl-variable-literal-qualification-2026-11-17/targets-identities.json')]
ids = {}
with tarfile.open(BASE / 'recovery-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'recovery-before-identities.json').write_text(json.dumps(ids, indent=2, sort_keys=True) + '\n')
for label, suffix in [('historical', []), ('current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' reader refused; channels retained'
for channel in ('stdout', 'stderr'):
    (BASE / ('capture-outer-' + channel + '.gz')).write_bytes(gzip.compress(Path('.linkedspec-data/perl-closed-capture-' + channel + '.log').read_bytes(), mtime=0))
print('Historical/current closed-expression recovery and controls PASS.')
