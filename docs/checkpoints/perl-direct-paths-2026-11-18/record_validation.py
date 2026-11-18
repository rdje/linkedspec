"""Capture the selected structural landing and documentation checks once."""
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
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.0'
PARENT = OWNER.rsplit('.', 1)[0]
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'REVIEW.md',
         Path('tools/update_task_tree_index.pl'), Path('tools/read_task_tree.pl'),
         Path('tools/run_mdbook_local.sh'), Path('tools/update_reference_scope.py'),
         Path('tools/reference_scope.py'), Path('scripts/check_memory_architecture.sh'),
         Path('tools/roll_document_history.pl'), Path('knowledge-map/scripts/gen_knowledge_map.sh'),
         Path('docs/linkedspec-book/src/development/documentation-workflow.md'), PART,
         Path('docs/knowledge/perl-direct-open-source-structure.md'), Path('MEMORY.md')]
identities = {}
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(),
                                     mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'validation-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, label + ' failed; native channels retained'
    return result.stdout


# Both structural recovery modes already passed against these unchanged inputs.
for label, current in [('historical', False), ('current', True)]:
    assert json.loads((BASE / ('review-' + label + '-result.json')).read_bytes())['exit'] == 0
    observed = json.loads(gzip.decompress((BASE / ('review-' + label + '-stdout.gz')).read_bytes()))
    assert observed['result'] == 'PASS' and observed['current_boundary'] is current
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('validation-owner', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', OWNER])
assert query == PART.read_bytes(), 'exact public owner'
assert ('- ID: `' + OWNER + '`\n  Status: `completed`').encode() in query
assert ('- ID: `' + PARENT + '.1`\n  Status: `pending`').encode() in query
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'adds full statement trees for all 322 sites and operand trees for 192 opens' in plain
assert '10,128 PPI Variable-family nodes with their containers and previous peers' in plain
assert 'PPI1.270 returns an inner Variable statement' in plain
assert 'These are source views, with no evaluated argument or reached-read claim.' in plain
(BASE / 'book-note.html.gz').write_bytes(gzip.compress(rendered, mtime=0))
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-diff', ['git', 'diff', '--check'])
(BASE / 'validation.json').write_text(json.dumps(dict(
    result='PASS',
    selected='Retained historical/current structural recovery, public owner/index, Knowledge, rendered book, memory, both histories, scope and whitespace.',
    pending='Routing pressure and all registered integrity doctrines remain governed by the normal commit hooks; no fresh canonical receipt is claimed.',
    limits='Source structure only; closed expression/root/target work and broader semantic/native/registration admission remain open.'), indent=2) + '\n')
print('Selected structural and documentation checks PASS; normal commit hooks remain.')
