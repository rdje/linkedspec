"""Retain selected data-epoch and publication checks before normal landing."""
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
assert not (BASE / 'validation-before.tar.gz').exists()
paths = [Path(__file__).relative_to(ROOT), BASE / 'review_historical.py', BASE / 'REVIEW.md',
         Path('tools/run_mdbook_local.sh'), Path('knowledge-map/scripts/gen_knowledge_map.sh'),
         Path('tools/update_task_tree_index.pl'), Path('tools/read_task_tree.pl'),
         Path('tools/update_reference_scope.py'), Path('tools/reference_scope.py'),
         Path('scripts/check_memory_architecture.sh'), Path('scripts/check_readme_stability.sh'),
         Path('docs/linkedspec-book/src/development/documentation-workflow.md'),
         Path('docs/knowledge/phase6-task-narrative-headroom.md'),
         Path('docs/knowledge/task-epoch-indented-node-boundary.md'),
         Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'), Path('MEMORY.md')]
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        archive.add(path, arcname=str(path), recursive=False)


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; source/full channels retained'
    return child.stdout


for label, suffix in [('historical', []), ('current', ['--current'])]:
    run('validation-' + label, ['bash', 'tools/run_python_project_data.sh',
        str(BASE / 'review_historical.py'), *suffix])
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('validation-repair41', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK',
                                   '--id', 'TYPE-REFERENCE-BOOK.1.2.23.4.41']).decode()
start = query.index('- ID: `TYPE-REFERENCE-BOOK.1.2.23.4`\n')
end = query.index('\n- ID:', start + 1)
parent = query[start:end]
children = next(line for line in parent.splitlines() if line.startswith('  Children:'))
assert children.count('`TYPE-REFERENCE-BOOK.1.2.23.4.41`') == 1
assert '- ID: `TYPE-REFERENCE-BOOK.1.2.23.4.41`\n  Status: `pending`\n' in query
assert 'Priority: P2 after feature coverage; before affected epochs.' in query
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert '26,685 becomes 23,730' in plain
assert 'PHASE6-DOCUMENTATION' in plain
assert '--epoch TYPE-REFERENCE-BOOK.1.2.23.4.40 --all' in plain
assert 'MEDIUM-IMPACT.3.4.1' in plain and 'MEDIUM-IMPACT.3.4.4' in plain
(BASE / 'book-note.html').write_bytes(rendered)
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py',
                         '--owner', 'TYPE-REFERENCE-BOOK.1.2.23.4.40'])
run('validation-pressure', ['bash', 'scripts/check_readme_stability.sh'])
run('validation-diff', ['git', 'diff', '--check'])
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS', selected='source/current/book/Knowledge/index/repair41-route/memory/history/scope/pressure/diff',
    limits='Focused data/publication checks. Native/source-origin closure remains4.2/SESSION5; nested guard/history audit41 remains open. No full CI or push on this ordinary data leaf.'), indent=2) + '\n')
print('Selected data/publication checks PASS; normal hooks govern landing.')
