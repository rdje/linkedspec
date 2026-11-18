"""Capture the selected closed-expression documentation and landing checks once."""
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
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.1'
NEXT = OWNER.rsplit('.', 1)[0] + '.2'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'REVIEW.md',
         Path('tools/update_task_tree_index.pl'), Path('tools/read_task_tree.pl'),
         Path('tools/run_mdbook_local.sh'), Path('tools/update_reference_scope.py'),
         Path('tools/reference_scope.py'), Path('scripts/check_memory_architecture.sh'),
         Path('tools/roll_document_history.pl'), Path('knowledge-map/scripts/gen_knowledge_map.sh'),
         BOOK, PART, Path('docs/knowledge/perl-closed-path-expression-boundaries.md'), Path('MEMORY.md')]
ids = {}
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'validation-before-identities.json').write_text(json.dumps(ids, indent=2, sort_keys=True) + '\n')


def run(label, argv, supplied=None):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    if supplied is not None:
        (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(supplied, mtime=0))
    child = subprocess.run(argv, input=supplied, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' refused; full native channels retained'
    return child.stdout


for label, current in [('historical', False), ('current', True)]:
    assert json.loads((BASE / (label + '-result.json')).read_bytes())['exit'] == 0
    observed = json.loads(gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes()))
    assert observed['result'] == 'PASS' and observed['current_boundary'] is current
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('validation-owner', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', OWNER])
assert query == PART.read_bytes(), 'exact public owner'
assert ('- ID: `' + OWNER + '`\n  Status: `completed`').encode() in query
assert ('- ID: `' + NEXT + '`\n  Status: `pending`').encode() in query
example = re.findall(r'```perl\n(use File::Spec \(\);\nmy \$concatenated = .*?)\n```', BOOK.read_text(), re.S)
assert len(example) == 1, 'exact documented expression example'
run('validation-example', ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', '-c'], example[0].encode())
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'The actual corpus has34 closed direct source expressions:32 inputs and two outputs.' in plain
assert 'The33 conditional target files exactly match the earlier32 literal inputs plus one historical baseline' in plain
assert 'Matching a scalar name elsewhere in the file does not resolve that binding.' in plain
assert 'No inspected program/helper executes during these source checks' in plain
(BASE / 'book-note.html.gz').write_bytes(gzip.compress(rendered, mtime=0))
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-diff', ['git', 'diff', '--check'])
for label in ('recovery', 'publication'):
    for channel in ('stdout', 'stderr'):
        path = Path('.linkedspec-data/perl-closed-' + label + '-' + channel + '.log')
        (BASE / (label + '-outer-' + channel + '.gz')).write_bytes(gzip.compress(path.read_bytes(), mtime=0))
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS',
    selected='Retained historical/current source-model recovery, 12 authored specimens/source RED/11 controls, public owner/index, book example syntax/render, Knowledge/scope, memory, histories and whitespace.',
    pending='Mandatory routing pressure and all registered integrity doctrines run through normal commit hooks. No fresh canonical receipt is claimed.',
    limits='Conditional source expressions/target identities only. Binding/root/scope/phase, broader semantic/native/registration and existing repair owners remain open.'), indent=2) + '\n')
print('Selected closed-expression and documentation checks PASS; normal hooks remain.')
