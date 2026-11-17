"""Correct the legacy owner draft, then publish from exact retained inputs."""
from datetime import datetime, timezone
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
assert not (BASE / 'completion-before.tar.gz').exists(), 'one-shot completion'
assert not Path('docs/claims/TYPE-REFERENCE-BOOK.1.2.23.4.42.json').exists(), 'original publication stopped before project docs'
original = (BASE / 'publish.py').read_text()
corrected = original
changes = {
    "text.index('- ID: `TYPE-REFERENCE-BOOK.1.2.23.4.8`')": "text.index('- ID: `TYPE-REFERENCE-BOOK.8`')",
    "intake = json.loads((BASE / 'legacy-intake.json').read_bytes())": "intake = json.loads((BASE / 'legacy-intake-qualified.json').read_bytes())",
    "'publication-before.tar.gz'": "'qualified-publication-before.tar.gz'",
    "'publication-identities.json'": "'qualified-publication-identities.json'",
}
for old, new in changes.items():
    assert corrected.count(old) >= 1
    corrected = corrected.replace(old, new)
old = "legacy = text[start:end]\nold = ', exact related index/history projections and this owner.'"
new = "legacy = text[start:end]\nassert '  Goal: Reconcile the exact legacy documentation task-status contradictions encountered during intake.' in legacy, 'legacy owner Goal'\nold = ', exact related index/history projections and this owner.'"
assert corrected.count(old) == 1
corrected = corrected.replace(old, new)
source = BASE / 'publish_qualified.py'
assert not source.exists()
source.write_text(corrected)
intake = json.loads((BASE / 'legacy-intake.json').read_bytes())
assert intake['repair_owner'] == 'TYPE-REFERENCE-BOOK.1.2.23.4.8'
intake['repair_owner'] = 'TYPE-REFERENCE-BOOK.8'
(BASE / 'legacy-intake-qualified.json').write_text(json.dumps(intake, indent=2) + '\n')
(BASE / 'publication-correction.diff').write_text(''.join(difflib.unified_diff(original.splitlines(True), corrected.splitlines(True),
    fromfile=str(BASE / 'publish.py'), tofile=str(source), n=0)))
review_path = BASE / 'REVIEW.md'
review = review_path.read_text()
assert review.count('`legacy-intake.json` records') == 1
review = review.replace('`legacy-intake.json` records', '`legacy-intake-qualified.json` records')
review += ('\nThe first publication draft references TYPE-REFERENCE-BOOK.1.2.23.4.8, which is\n'
           'the completed growth-assessment node, instead of the legacy owner\n'
           'TYPE-REFERENCE-BOOK.8. Its Owned-path assertion stops before writing\n'
           'project docs. The original intake/producer/before-image/full native\n'
           'channels remain. The qualified intake changes only repair_owner; the\n'
           'separate publication companion corrects that lookup and ledger path,\n'
           'adds an exact owner-Goal guard and retains separate before-images.\n')
before_review = review_path.read_bytes()
paths = [Path(__file__).relative_to(Path.cwd()), source, BASE / 'legacy-intake-qualified.json', BASE / 'publication-correction.diff',
         BASE / 'publish.py', BASE / 'legacy-intake.json', BASE / 'REVIEW.md', PART, Path('MEMORY.md')]
identities = {}
with tarfile.open(BASE / 'completion-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'completion-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
assert review_path.read_bytes() == before_review
review_path.write_text(review)


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, result.stderr.decode(errors='replace')
    return result.stdout


run('owner-index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('owner-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', 'TYPE-REFERENCE-BOOK.8']).decode()


def is_legacy_owner(text, owner):
    start = text.index('- ID: `' + owner + '`')
    end = text.index('\n- ID:', start + 1)
    return '  Goal: Reconcile the exact legacy documentation task-status contradictions encountered during intake.' in text[start:end]


assert is_legacy_owner(query, 'TYPE-REFERENCE-BOOK.8')
assert not is_legacy_owner(query, 'TYPE-REFERENCE-BOOK.1.2.23.4.8'), 'distinguishing wrong-owner control'
old_intake = json.loads((BASE / 'legacy-intake.json').read_bytes())
new_intake = json.loads((BASE / 'legacy-intake-qualified.json').read_bytes())
assert {key: value for key, value in old_intake.items() if key != 'repair_owner'} == {key: value for key, value in new_intake.items() if key != 'repair_owner'}
(BASE / 'owner-correction.json').write_text(json.dumps(dict(result='PASS', correct_owner='TYPE-REFERENCE-BOOK.8',
    wrong_owner_rejected='TYPE-REFERENCE-BOOK.1.2.23.4.8', intake_changed_fields=['repair_owner'],
    original_exit=1, original_boundary='Native publication stdout/stderr retained; assertion stopped before project-doc writes.'), indent=2) + '\n')
run('qualified-publication', ['bash', 'tools/run_python_project_data.sh', str(source)])
print('Corrected owner lookup, unchanged data evidence and publication PASS.')
