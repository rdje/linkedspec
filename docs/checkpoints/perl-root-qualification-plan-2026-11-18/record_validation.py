"""Retain the selected root-plan and documentation checks once."""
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
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.0'
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'REVIEW.md',
         Path('tools/update_task_tree_index.pl'), Path('tools/run_mdbook_local.sh'),
         Path('tools/update_reference_scope.py'), Path('tools/reference_scope.py'),
         Path('knowledge-map/scripts/gen_knowledge_map.sh'), Path('scripts/check_memory_architecture.sh'),
         Path('tools/roll_document_history.pl'), Path('MEMORY.md'),
         Path('docs/linkedspec-book/src/development/documentation-workflow.md'),
         Path('docs/knowledge/task-evidence-capacity-and-type-index-guard.md')]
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


expected = json.loads((BASE / 'plan-result.json').read_bytes())
for label, suffix in [('historical', []), ('current', ['--current'])]:
    result = json.loads(run(label, ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix]))
    comparison = dict(result, current_boundary=False)
    assert comparison == expected, 'same qualified plan result'
run('validation-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
run('validation-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'Capture root context before interpreting a constructed path.' in plain
assert 'canonical five records to fit 16,384 bytes' in plain
assert 'task narrative capacity is renewed before the next source-anchor slice.' in plain
(BASE / 'book-note.html.gz').write_bytes(gzip.compress(rendered, mtime=0))
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-diff', ['git', 'diff', '--check'])
for channel in ('stdout', 'stderr'):
    (BASE / ('publication-outer-' + channel + '.gz')).write_bytes(gzip.compress(Path('.linkedspec-data/perl-root-plan-publication-' + channel + '.log').read_bytes(), mtime=0))
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS',
    selected='Historical/current plan recovery, eight plan corruptions, existing index GREEN/oversize RED, public owner lookup, book rendering, Knowledge/scope, memory, both histories and whitespace.',
    pending='Routing pressure and all registered integrity doctrines remain governed by normal commit hooks; no new canonical proof is claimed.',
    limits='Plan and existing metadata guard only; all future source anchors/constructions and broader semantic/native/registration work remain open.'), indent=2) + '\n')
print('Selected root-plan, existing guard and documentation checks PASS; normal hooks remain.')
