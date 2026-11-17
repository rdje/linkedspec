"""One-shot focused source/document checks and exact current-claim binding."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1'
CLAIM = Path('docs/claims/' + OWNER + '.json')
assert not (BASE / 'validation-before.tar.gz').exists()
paths = [Path(__file__).resolve().relative_to(Path.cwd()), BASE / 'review_qualified.py', CLAIM,
    Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'),
    Path('tools/run_mdbook_local.sh'), Path('tools/roll_document_history.pl'), Path('scripts/check_memory_architecture.sh'),
    Path('scripts/check_readme_routing_pressure.pl'), Path('docs/linkedspec-book/src/development/documentation-workflow.md')]
with tarfile.open(BASE / 'validation-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'validation-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
commands = [
    ('historical', ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_qualified.py')]),
    ('current', ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_qualified.py'), '--current']),
    ('book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book']),
    ('memory', ['bash', 'scripts/check_memory_architecture.sh']),
    ('changes', ['perl', 'tools/roll_document_history.pl', '--surface', 'change_history', '--check']),
    ('notes', ['perl', 'tools/roll_document_history.pl', '--surface', 'engineering_notes', '--check']),
    ('pressure', ['perl', 'scripts/check_readme_routing_pressure.pl']),
    ('diff', ['git', 'diff', '--check']),
]
results = {}
historical = None
for label, argv in commands:
    (BASE / ('validation-' + label + '-command.json')).write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
    child = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    for channel in ('stdout', 'stderr'):
        (BASE / ('validation-' + label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / ('validation-' + label + '-exit.txt')).write_text(str(child.returncode) + '\n')
    results[label] = child.returncode
    (BASE / 'validation.json').write_text(json.dumps(results, indent=2) + '\n')
    assert child.returncode == 0, (label, child.stdout[-1600:].decode(errors='replace'), child.stderr[-1600:].decode(errors='replace'))
    if label == 'historical':
        historical = json.loads(child.stdout)
        assert historical['current_source_inputs'] is None
    if label == 'current':
        current = json.loads(child.stdout)
        assert current['current_source_inputs'] == 159
        assert {k: v for k, v in current.items() if k != 'current_source_inputs'} == {k: v for k, v in historical.items() if k != 'current_source_inputs'}
        record = json.loads(CLAIM.read_bytes())
        record['claims'][0]['rederive']['command'] = ' '.join(argv)
        record['claims'][0]['rederive']['result'] = json.dumps(current, sort_keys=True)
        record['claims'][0]['scope'] += ' The current-source leg is dated to this retained body epoch; default readonly recovery remains historical when source versions advance.'
        CLAIM.write_text(json.dumps(record, indent=2) + '\n')
        (BASE / 'claim-boundary-qualification.json').write_text(json.dumps(dict(result='PASS', historical_current_field=None,
            dated_current_field=159, every_other_field_identical=True, before_image='validation-before.tar.gz', source_observations_unchanged=True), indent=2) + '\n')
    print(label + ': PASS', flush=True)
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_text()
a = rendered.index('<p>The bounded read-helper source pass')
b = rendered.index('</p>', a) + 4
paragraph = rendered[a:b]
assert all(value in paragraph for value in ('159', '322', '128', '83', '81', 'packet', 'slurp'))
assert 'PPI::Statement::Scheduled' in rendered and 'syntactically scalar prefix' in rendered
(BASE / 'book-rendered-paragraph.html').write_text(paragraph + '\n')
print('rendered helper/source boundaries: PASS', flush=True)
