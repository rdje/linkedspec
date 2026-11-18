"""Seal actual seed artifacts, then execute the readonly inverse in both modes."""
import gzip
import json
from pathlib import Path
import stat
from evidence import BASE, identity, run, save, sha

assert not (BASE / 'review-input-identities.json').exists()
identities = {}
for path in BASE.rglob('*'):
    if path.is_file():
        row = identity(path)
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(row['mode']))
save('review-input-identities.json', identities)
for label, flags in [('historical', []), ('originals', ['--originals'])]:
    output = run(label, ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *flags])
    print(output.decode(), flush=True)
