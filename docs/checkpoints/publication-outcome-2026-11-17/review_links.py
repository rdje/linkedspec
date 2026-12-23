"""Recover the finite parent37/38 correction without consulting live task state."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import tarfile

BASE = Path(__file__).resolve().parent
REPO = BASE.parents[2]
LOCAL = REPO / '.linkedspec-data' / 'historical-artifacts' / BASE.relative_to(REPO)
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4'
OLD_CHILD, NEW_CHILD = PARENT + '.37', PARENT + '.38'

def node(text, identity):
    start = text.index('- ID: `' + identity + '`\n')
    end = text.find('\n- ID:', start + 1)
    return text[start:end if end >= 0 else len(text)]

def children(text):
    return next(line for line in text.splitlines() if line.startswith('  Children:'))

publication_archive = BASE / 'publication-before.tar.gz'
if not publication_archive.exists():
    publication_archive = LOCAL / publication_archive.name
if not publication_archive.is_file():
    raise SystemExit(f'Missing historical artifact {publication_archive.relative_to(REPO)}. See {BASE.relative_to(REPO)}/REVIEW.md.')
assert not publication_archive.is_symlink()
with tarfile.open(publication_archive) as archive:
    before = archive.extractfile(PART).read().decode()
with tarfile.open(BASE / 'links-before.tar.gz') as archive:
    after = archive.extractfile(PART).read().decode()
    archived_reader = archive.extractfile(str(Path(__file__).relative_to(REPO))).read()
    assert hashlib.sha256(archived_reader).hexdigest() == 'd0a2459509afff6014fa208e87b04dee9d7cafa5e4bc6b6a90e9c7cc07c38782'
assert gzip.decompress((BASE / 'task-after.md.gz').read_bytes()).decode() == after
inputs = json.loads((BASE / 'link-inputs.json').read_text())
assert hashlib.sha256(after.encode()).hexdigest() == inputs['part']['sha256']
index = gzip.decompress((BASE / 'task-index-after.jsonl.gz').read_bytes())
assert hashlib.sha256(index).hexdigest() == inputs['index']['sha256']
parent_before = node(before, PARENT)
parent_after = node(after, PARENT)
assert OLD_CHILD not in children(parent_before)
assert node(before, OLD_CHILD) == node(after, OLD_CHILD), 'existing37-body-preserved'
assert parent_before.replace(children(parent_before), children(parent_after), 1) == parent_after, 'parent-other-bytes-preserved'
before_output = gzip.decompress((BASE / 'parent-before.stdout.gz').read_bytes()).decode()
assert node(before_output, PARENT) == parent_before
assert gzip.decompress((BASE / 'parent-before.stderr.gz').read_bytes()) == b''
for label, identity in [('parent-after', PARENT), ('next-after', NEW_CHILD)]:
    command = json.loads((BASE / (label + '-command.json')).read_text())
    assert command['argv'] == ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', identity]
    assert json.loads((BASE / (label + '-result.json')).read_text())['exit'] == 0
    output = gzip.decompress((BASE / (label + '.stdout.gz')).read_bytes()).decode()
    assert node(output, identity) == node(after, identity)
    assert gzip.decompress((BASE / (label + '.stderr.gz')).read_bytes()) == b''

def validate_parent(value):
    line = children(value)
    assert line.count('`' + OLD_CHILD + '`') == 1, 'missing37'
    assert line.count('`' + NEW_CHILD + '`') == 1, 'missing38'
    assert re.findall(r'`([^`]+)`', line) == re.findall(r'`([^`]+)`', children(parent_before)) + [OLD_CHILD, NEW_CHILD], 'old-children-preserved'

validate_parent(parent_after)
rejected = []
for identity, reason in [(OLD_CHILD, 'missing37'), (NEW_CHILD, 'missing38')]:
    altered = parent_after.replace(', `' + identity + '`', '', 1)
    try:
        validate_parent(altered)
    except AssertionError as error:
        assert str(error) == reason
        rejected.append(reason)
    else:
        raise AssertionError('accepted omission: ' + identity)
print(json.dumps(dict(result='PASS', existing37_preserved=True, selected_routes=[OLD_CHILD, NEW_CHILD],
                      rejected_controls=rejected, scope='Finite historical manual-parent correction and public lookups; no global hierarchy enforcement claim.'), sort_keys=True))
