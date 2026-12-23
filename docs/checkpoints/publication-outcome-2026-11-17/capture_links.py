"""Capture the selected handoff routes once through the public task interface."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
if subprocess.check_output(['git', 'rev-parse', 'HEAD']).strip() != b'3e04f0830abb0338542027d7bf2d2634c34596e7':
    raise SystemExit('The dated link capture is retired. Use packet_artifacts.py to restore its outputs.')
assert not (BASE / 'links-before.tar.gz').exists(), 'one-shot link capture already exists'
with tarfile.open(BASE / 'links-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), BASE / 'review_links.py', PART,
                 Path('tools/read_task_tree.pl'), Path('tools/update_task_tree_index.pl')):
        archive.add(path, arcname=str(path), recursive=False)

def run(argv, label):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '.' + channel + '.gz')).write_bytes(
            gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; original channels retained'

run(['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'], 'index-refresh')
part = PART.read_bytes()
(BASE / 'task-after.md.gz').write_bytes(gzip.compress(part, mtime=0))
index = Path('docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl').read_bytes()
(BASE / 'task-index-after.jsonl.gz').write_bytes(gzip.compress(index, mtime=0))
(BASE / 'link-inputs.json').write_text(json.dumps(dict(
    part=dict(path=str(PART), sha256=hashlib.sha256(part).hexdigest(), bytes=len(part),
              mode=oct(PART.stat().st_mode & 0o7777)),
    index=dict(path='docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl',
               sha256=hashlib.sha256(index).hexdigest(), bytes=len(index))), indent=2) + '\n')
for label, identity in [('parent-after', 'TYPE-REFERENCE-BOOK.1.2.23.4'),
                        ('next-after', 'TYPE-REFERENCE-BOOK.1.2.23.4.38')]:
    run(['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', identity], label)
print('Captured index refresh and two post-edit public route queries; readonly review follows.')
