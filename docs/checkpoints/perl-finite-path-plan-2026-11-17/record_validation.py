"""Retain the finite-path plan's focused publication checks."""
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
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.0'
assert not (BASE / 'validation-before.tar.gz').exists(), 'one-shot validation capture'
paths = [Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'REVIEW.md',
         Path('tools/run_mdbook_local.sh'), Path('tools/update_reference_scope.py'), Path('tools/reference_scope.py'),
         Path('scripts/check_memory_architecture.sh'), Path('scripts/check_readme_stability.sh'),
         Path('tools/roll_document_history.pl'), Path('docs/linkedspec-book/src/development/documentation-workflow.md'),
         Path('MEMORY.md')]
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'publish-observed-result.json').write_text(json.dumps(dict(
    exit=0, collection_utc=datetime.now(timezone.utc).isoformat(),
    boundary='Observed completed outer tool session58995; full separated native channels are publish-stdout.txt/publish-stderr.txt. This collection timestamp is after execution.'), indent=2) + '\n')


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
    run('validation-' + label, ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py'), *suffix])
run('validation-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'Finite path qualification proceeds in separate source passes.' in plain
assert 'A finite source candidate does not establish an evaluated path, resolved callee or reached read.' in plain
(BASE / 'book-note.html').write_bytes(rendered)
run('validation-memory', ['bash', 'scripts/check_memory_architecture.sh'])
run('validation-changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check'])
run('validation-notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check'])
run('validation-scope', ['bash', 'tools/run_python_project_data.sh', 'tools/update_reference_scope.py', '--owner', OWNER])
run('validation-pressure', ['bash', 'scripts/check_readme_stability.sh'])
run('validation-diff', ['git', 'diff', '--check'])
(BASE / 'validation.json').write_text(json.dumps(dict(result='PASS', selected='historical/current plan controls, public lookup, rendered book, scope, memory, histories, pressure and diff',
    limits='Focused plan proof only; no source reclassification, evaluated path, runtime replay or admission. Normal hooks govern landing; native/source-origin closure4.2/SESSION5 remains open.'), indent=2) + '\n')
print('Selected finite-path plan checks PASS; normal hooks govern landing.')
