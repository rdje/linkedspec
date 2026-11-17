"""One-shot live task metadata correction, owned by this source slice."""
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'metadata-date-before.tar.gz').exists()
paths = [Path(__file__).resolve().relative_to(Path.cwd()), PART, BASE / 'REVIEW.md']
with tarfile.open(BASE / 'metadata-date-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'metadata-date-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2) + '\n')
s = PART.read_text()
assert s.count('- Last updated: `2026-11-13`') == 1
s = s.replace('- Last updated: `2026-11-13`', '- Last updated: `2026-11-17`')
owner = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1'
a = s.index('- ID: `' + owner + '`')
b = s.index('\n- ID:', a + 1)
s = s[:b] + '  Metadata correction: Mutable header still named November13 after November17 edits; refreshed to November17 for accurate continuity.\n' + s[b:]
PART.write_text(s)
p = BASE / 'REVIEW.md'
p.write_text(p.read_text() + '\nThe live task header still recorded November13 despite these November17 edits.\nThis slice corrects it to November17, with original header/current-node images\nretained in metadata-date-before.tar.gz; task index and scope are refreshed.\n')
