"""Correct the independent reader's ledger filename without changing evidence."""
from datetime import datetime, timezone
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'qualified-before.tar.gz').exists(), 'one-shot reader correction'
original = (BASE / 'review.py').read_text()
old = "    identities = json.loads((BASE / (label + '-identities.json')).read_bytes())"
new = "    identity_name = 'qualification-identities.json' if label == 'qualification-before' else label + '-identities.json'\n    identities = json.loads((BASE / identity_name).read_bytes())"
assert original.count(old) == 1
corrected = original.replace(old, new)
old = "def report(current=False):\n    qualification = archive('qualification-before')"
new = "def report(current=False):\n    archive('qualified-before')\n    qualification = archive('qualification-before')"
assert corrected.count(old) == 1
corrected = corrected.replace(old, new)
target = BASE / 'review_qualified.py'
assert not target.exists()
target.write_text(corrected)
(BASE / 'reader-correction.diff').write_text(''.join(difflib.unified_diff(original.splitlines(True), corrected.splitlines(True),
    fromfile=str(BASE / 'review.py'), tofile=str(target), n=0)))
failure = json.loads((BASE / 'historical-result.json').read_bytes())
assert failure['exit'] == 1
stderr = gzip.decompress((BASE / 'historical-stderr.gz').read_bytes())
assert b'FileNotFoundError' in stderr and b'qualification-before-identities.json' in stderr
assert (BASE / 'qualification-identities.json').is_file()
(BASE / 'reader-correction.json').write_text(json.dumps(dict(
    result='exact source correction prepared', original_exit=1,
    cause='Reader derived qualification-before-identities.json; the retained qualifier actually writes qualification-identities.json.',
    change='Use the actual ledger filename for that archive and verify this separate corrected source before recovery. No old source, result, archive, hash or native data is rewritten.',
    original_outer_boundary='prepare_review.py outer assertion was observed via the tool, without separate outer channels; the actual child command/exit/full channels are retained.'), indent=2) + '\n')
paths = [Path(__file__).relative_to(Path.cwd()), target, BASE / 'reader-correction.json', BASE / 'reader-correction.diff']
identities = {}
with tarfile.open(BASE / 'qualified-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
for label, suffix in [('qualified-historical', []), ('qualified-current', ['--current'])]:
    argv = ['bash', 'tools/run_python_project_data.sh', str(target), *suffix]
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode(errors='replace')
print('Corrected historical/current reader PASS; original ledger-name RED retained.')
