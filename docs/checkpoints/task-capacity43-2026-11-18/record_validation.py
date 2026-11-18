"""Capture the selected ten-source documentation and ownership checks once."""
from datetime import datetime, timezone
import gzip
import hashlib
import html
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
FOLLOWUP = 'TYPE-REFERENCE-BOOK.1.2.23.4.44'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'REVIEW.md',
         Path('tools/update_task_tree_index.pl'), Path('tools/read_task_tree.pl'),
         Path('tools/run_mdbook_local.sh'), Path('tools/update_reference_scope.py'), Path('tools/reference_scope.py'),
         Path('knowledge-map/scripts/gen_knowledge_map.sh'), Path('scripts/check_memory_architecture.sh'),
         Path('tools/roll_document_history.pl'), PART, Path('MEMORY.md'),
         Path('docs/linkedspec-book/src/development/documentation-workflow.md'), Path('docs/knowledge/ten-commentary-task-epochs.md')]
ids = {}
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'validation-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; full channels retained'
    return child.stdout


for label, current in [('historical', False), ('current', True)]:
    assert json.loads((BASE / (label + '-result.json')).read_bytes())['exit'] == 0
    result = json.loads(gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes()))
    assert result['result'] == 'PASS' and result['current_boundary'] is current
    assert len(result['rejected_controls']) == 80 and result['public_queries'] == 62
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('validation-owner', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', OWNER])
assert query == PART.read_bytes(), 'exact public owner'
assert ('- ID: `' + OWNER + '`\n  Status: `completed`').encode() in query
assert ('- ID: `' + FOLLOWUP + '`\n  Status: `pending`').encode() in query
assert b'Goal: Deliver a verified route for further task capacity' in query
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'Ten further task-data epochs retain 52 IDs and move 37 closed verification narratives' in plain
assert 'renewing 9,383 current-text bytes' in plain
assert 'all 62 queries and 80 preservation controls pass' in plain
assert 'That sum is not joint capacity or a future allowance.' in plain
(BASE / 'book-note.html.gz').write_bytes(gzip.compress(rendered, mtime=0))
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-diff', ['git', 'diff', '--check'])
for stage in ('recovery', 'publication'):
    for channel in ('stdout', 'stderr'):
        path = Path('.linkedspec-data/task-capacity43-' + stage + '-' + channel + '.log')
        (BASE / (stage + '-outer-' + channel + '.gz')).write_bytes(gzip.compress(path.read_bytes(), mtime=0))
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS',
    selected='Retained historical/current data recovery, 62 queries/80 controls and excluded-source RED; public ownership, book rendering, Knowledge/scope, memory, histories and whitespace.',
    pending='Mandatory routing pressure and all registered integrity doctrines run through normal commit hooks; no fresh canonical receipt is claimed.',
    limits='Data preservation only; historical source reading/audits/runtime claims stay historical. Capacity44 and native/wildcard/source-origin4.2/SESSION5 remain open.'), indent=2) + '\n')
print('Selected capacity43 documentation and integrity checks PASS; normal hooks remain.')
