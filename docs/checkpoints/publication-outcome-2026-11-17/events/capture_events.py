"""Retain the completed publication's actual channels; never replay its writers."""
import gzip
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
SOURCE = Path(__file__).resolve().parent.relative_to(ROOT)
DEST = Path('docs/checkpoints/publication-outcome-2026-11-17')
HEAD = '3e04f0830abb0338542027d7bf2d2634c34596e7'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert subprocess.check_output(['git', 'status', '--porcelain=v1']) == b''
assert json.loads((SOURCE / 'publication-result.json').read_text())['result'] == 'PASS'
assert not DEST.exists(), 'one-shot outcome capture already exists'
event_paths = sorted(SOURCE.iterdir())
assert all(path.is_file() and not path.is_symlink() for path in event_paths)
size = json.loads((SOURCE / 'prepush-size.stdout').read_text())
pack = Path(size['evidence'])
pack_paths = sorted(path for path in pack.iterdir() if path.name != 'outgoing-estimate.pack')
assert all(path.is_file() and not path.is_symlink() for path in pack_paths)
assert gzip.decompress((pack / 'pack-stderr.gz').read_bytes()) == (pack / 'pack-stderr.log').read_bytes()
pack_paths = [path for path in pack_paths if path.name != 'pack-stderr.log']
DEST.mkdir()
with tarfile.open(DEST / 'capture-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), SOURCE / 'review_outcome.py'):
        archive.add(path, arcname=str(path), recursive=False)
entries = []
for group, paths in (('events', event_paths), ('pack', pack_paths)):
    for path in paths:
        data = path.read_bytes()
        compress = path.suffix == '.log'
        target = DEST / group / (path.name + '.gz' if compress else path.name)
        target.parent.mkdir(exist_ok=True)
        stored = gzip.compress(data, mtime=0) if compress else data
        target.write_bytes(stored)
        mode = path.stat().st_mode & 0o7777
        os.chmod(target, mode)
        assert (gzip.decompress(target.read_bytes()) if compress else target.read_bytes()) == data
        entries.append(dict(source=str(path), target=str(target.relative_to(DEST)),
                            encoding='gzip' if compress else 'identity',
                            source_bytes=len(data), source_sha256=hashlib.sha256(data).hexdigest(),
                            stored_bytes=len(stored), stored_sha256=hashlib.sha256(stored).hexdigest(),
                            mode=oct(mode)))
review = SOURCE / 'review_outcome.py'
shutil.copy2(review, DEST / 'review.py')
(DEST / 'events-manifest.json').write_text(json.dumps(dict(
    published_head=HEAD, entries=entries,
    excluded='Only the ignored diagnostic raw pack and its byte-identical duplicate stderr log are excluded from the completed monitor packet.',
    limits='After-event retention of actual project sources/channels. Original before-use packets remain intact. No retrospective outer-first-use, physical, native/toolchain or full source-origin credit; those remain4.2/SESSION5. Raw pack independent falsification remains30.'), indent=2) + '\n')
print(json.dumps(dict(result='PASS', published_head=HEAD,
                      retained='actual event channels and monitor metadata; raw pack stays ignored'), sort_keys=True))
