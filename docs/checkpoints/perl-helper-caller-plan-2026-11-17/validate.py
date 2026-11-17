"""One-shot focused plan validation and explicit historical claim boundary."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.0'
CLAIM = Path('docs/claims/' + OWNER + '.json')
assert not (BASE / 'validation-before.tar.gz').exists()
paths = [Path(__file__).resolve().relative_to(Path.cwd()), BASE / 'review.py', CLAIM,
    Path('tools/run_python_project_data.sh'), Path('tools/project_data_env.sh'), Path('tools/project_data_run.sh'),
    Path('tools/run_mdbook_local.sh'), Path('scripts/check_memory_architecture.sh'), Path('tools/roll_document_history.pl'),
    Path('scripts/check_readme_routing_pressure.pl'), Path('docs/linkedspec-book/src/development/documentation-workflow.md')]
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'validation-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
commands = [
    ('historical', ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py')]),
    ('book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book']),
    ('memory', ['bash', 'scripts/check_memory_architecture.sh']),
    ('changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check']),
    ('notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check']),
    ('pressure', ['perl', 'scripts/check_readme_routing_pressure.pl']),
    ('diff', ['git', 'diff', '--check']),
]
results = {}
for label, argv in commands:
    (BASE / ('validation-' + label + '-command.json')).write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
    child = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    for channel in ('stdout', 'stderr'):
        (BASE / ('validation-' + label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / ('validation-' + label + '-exit.txt')).write_text(str(child.returncode) + '\n')
    results[label] = child.returncode
    (BASE / 'validation.json').write_text(json.dumps(results, indent=2) + '\n')
    assert child.returncode == 0, (label, child.stdout[-1500:].decode(errors='replace'), child.stderr[-1500:].decode(errors='replace'))
    if label == 'historical':
        historical = json.loads(child.stdout)
        original = json.loads((BASE / 'plan-review.json').read_bytes())
        assert original.pop('current_boundary') is True
        assert historical['current_boundary'] is False
        assert original == {k: v for k, v in historical.items() if k != 'current_boundary'}
        record = json.loads(CLAIM.read_bytes())
        record['claims'][0]['rederive']['result'] = json.dumps(historical, sort_keys=True)
        CLAIM.write_text(json.dumps(record, indent=2) + '\n')
        (BASE / 'claim-boundary-qualification.json').write_text(json.dumps(dict(result='PASS', actual_first_current=True,
            actual_default_historical=False, every_other_result_identical=True, original_preserved='plan-review.json and validation-before.tar.gz'), indent=2) + '\n')
    print(label + ': PASS', flush=True)
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_text()
a = rendered.index('<p>For a file-read helper, qualify')
b = rendered.index('</p>', a) + 4
paragraph = rendered[a:b]
assert 'formal argument slot' in paragraph and 'File::Spec' in paragraph and 'does not prove a read happened' in paragraph
(BASE / 'book-rendered-paragraph.html').write_text(paragraph + '\n')
print('rendered helper boundary: PASS', flush=True)
