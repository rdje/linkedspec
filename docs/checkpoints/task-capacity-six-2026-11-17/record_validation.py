"""Retain final focused data, documentation and ownership checks."""
from datetime import datetime, timezone
import gzip
import html
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.42'
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review_qualified.py', BASE / 'REVIEW.md', BASE / 'legacy-intake-qualified.json',
         Path('tools/update_task_tree_index.pl'), Path('tools/read_task_tree.pl'), Path('tools/run_mdbook_local.sh'),
         Path('tools/update_reference_scope.py'), Path('tools/reference_scope.py'), Path('scripts/check_memory_architecture.sh'),
         Path('tools/roll_document_history.pl'), Path('knowledge-map/scripts/gen_knowledge_map.sh'),
         Path('docs/linkedspec-book/src/development/documentation-workflow.md'), Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'),
         Path('docs/knowledge/six-source-task-data-epoch-boundary.md'), Path('MEMORY.md')]
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        archive.add(path, arcname=str(path), recursive=False)


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, label + ' failed; full native channels retained'
    return result.stdout


for label, suffix in [('historical', []), ('current', ['--current'])]:
    run('validation-' + label, ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_qualified.py'), *suffix])
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('validation-owner', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', OWNER]).decode()
assert query == Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md').read_text(), 'exact public task owner'
start = query.index('- ID: `TYPE-REFERENCE-BOOK.8`')
end = query.index('\n- ID:', start + 1)
legacy = query[start:end]
assert '  Goal: Reconcile the exact legacy documentation task-status contradictions encountered during intake.' in legacy
assert 'legacy-intake-qualified.json' in legacy
assert json.loads((BASE / 'legacy-intake-qualified.json').read_bytes())['repair_owner'] == 'TYPE-REFERENCE-BOOK.8'
assert '  Added ownership42: verify_epochs() source scans docs/tasks/*.md' in query
assert '- ID: `' + OWNER + '`\n  Status: `completed`' in query
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'Twenty-five commentary pointers free 9,649 current-text bytes' in plain
assert 'all 39 original-source/node queries and 48 preservation controls pass' in plain
assert 'complete before-use custody of that wildcard population remains native-input task 4.2' in plain
(BASE / 'book-note.html').write_bytes(rendered)
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-diff', ['git', 'diff', '--check'])
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS', selected='historical/current data controls, public owner/index, qualified legacy owner, explicit wildcard gap, Knowledge, rendered book, memory, histories, scope and diff',
    pending='Mandatory routing pressure and all registered integrity doctrines run once through normal commit hooks; no exact-HEAD canonical receipt is claimed.',
    limits='Focused data proof only. Native/wildcard/source-origin closure4.2/SESSION5, legacy8 and guards39/41 remain open; no fresh audit/test/runtime/physical admission.'), indent=2) + '\n')
print('Focused data/publication checks PASS; mandatory normal hooks remain.')
