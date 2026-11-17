"""One-shot before-use recovery instrument archive."""
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'review-before.tar.gz').exists()
paths = sorted(BASE.glob('*.py')) + [BASE / 'location-qualification.json']
with tarfile.open(BASE / 'review-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'review-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
