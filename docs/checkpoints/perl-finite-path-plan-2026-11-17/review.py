"""Readonly recovery of the retained finite-path plan and its controls."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = 'b91855c990d271efcd01b8ea9e09e6c22bb243f9'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2'
OWNER = PARENT + '.0'
NEXT = PARENT + '.1'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def unpack(label):
    identities = json.loads((BASE / (label + '-identities.json')).read_bytes())
    rows = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as packed:
        for member in packed:
            assert member.isfile() and member.name not in rows
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body = packed.extractfile(member).read()
            row = identities[member.name]
            assert (len(body), sha(body), stat.S_IMODE(member.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            rows[member.name] = (body, row['mode'])
    assert set(rows) == set(identities), 'archive population'
    return rows


def nodes(body):
    text = body.decode()
    starts = list(re.finditer(r'^- ID: `([^`]+)`\n', text, re.M))
    ids = [match[1] for match in starts]
    assert len(set(ids)) == len(ids), 'duplicate stable ID'
    return ids, {match[1]: text[match.start(): starts[index + 1].start() if index + 1 < len(starts) else len(text)]
                 for index, match in enumerate(starts)}


def verify(old, after):
    old_ids, before = nodes(old)
    new_ids, current = nodes(after[PART][0])
    children = [PARENT + '.' + str(index) for index in range(4)]
    assert [key for key in new_ids if key not in children] == old_ids, 'old ID order'
    assert [key for key in new_ids if key not in before] == children, 'new child order'
    for key in old_ids:
        if key != PARENT:
            assert before[key] == current[key], 'old node body'
    for field in ('Goal', 'Acceptance'):
        pattern = r'^  ' + field + r': .*?$'
        assert re.findall(pattern, before[PARENT], re.M) == re.findall(pattern, current[PARENT], re.M), 'parent ' + field
    assert 'Status: `active`' in current[PARENT], 'parent status'
    assert 'Status: `completed`' in current[OWNER], 'plan status'
    assert all('Status: `pending`' in current[key] for key in children[1:]), 'future child status'
    assert current[PARENT].count('  Children:') == 1, 'parent child field'
    assert all('`.' + str(index) + '`' in current[PARENT] for index in range(4)), 'parent children'
    root = after['docs/tasks/TYPE-REFERENCE-BOOK.md'][0].decode()
    assert re.search(r'^\| 1 \| `' + re.escape(NEXT) + r'` \| `pending` \|', root, re.M), 'frontier'
    memory = after['MEMORY.md'][0].decode()
    assert '- active_work_unit: `' + OWNER + '` (completed)' in memory and NEXT in memory, 'pointer'
    assert '- in_flight_uncommitted: none;' in memory, 'clean pointer'
    assert NEXT in after['LIVE_ACHIEVEMENT_STATUS.md'][0].decode(), 'live next action'
    return children


def report(current=False):
    before = unpack('before')
    after = unpack('after-docs')
    for path, pair in before.items():
        if path.startswith(str(BASE) + '/') and path.endswith('.py'):
            assert (Path(path).read_bytes(), stat.S_IMODE(Path(path).stat().st_mode)) == pair, 'frozen producer'
    refs = json.loads(before[str(BASE / 'git-inputs.json')][0])
    inputs = {}
    for path, row in refs.items():
        assert row['revision'] == HEAD
        entry = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', path])
        metadata, name = entry[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert name.decode() == path and kind == b'blob'
        assert (blob.decode(), int(mode, 8) & 0o777) == (row['blob'], row['mode']), 'Git blob/mode'
        body = subprocess.check_output(['git', 'cat-file', 'blob', row['blob']])
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']), 'Git input bytes'
        inputs[path] = body
    children = verify(inputs[PART], after)
    command = json.loads((BASE / 'public-query-command.json').read_bytes())
    assert command['argv'] == ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT]
    assert command['cwd'] == '.'
    result = json.loads((BASE / 'public-query-result.json').read_bytes())
    assert result['exit'] == 0
    assert not gzip.decompress((BASE / 'public-query-stderr.gz').read_bytes())
    assert gzip.decompress((BASE / 'public-query-stdout.gz').read_bytes()) == after[PART][0], 'public lookup owner'
    rejected = []
    for label, victim, old, new in (
        ('parent Goal', PART, b'  Goal: Resolve finite literal/root/File::Spec paths', b'  Goal: Drop finite literal/root/File::Spec paths'),
        ('parent Acceptance', PART, b'  Acceptance: Exact source expressions/selection/conditions', b'  Acceptance: Ignore source expressions/selection/conditions'),
        ('future child status', PART, ('- ID: `' + NEXT + '`\n  Status: `pending`').encode(), ('- ID: `' + NEXT + '`\n  Status: `completed`').encode()),
        ('frontier', 'docs/tasks/TYPE-REFERENCE-BOOK.md', ('| 1 | `' + NEXT + '`').encode(), b'| 1 | `WRONG`'),
        ('clean pointer', 'MEMORY.md', b'- in_flight_uncommitted: none;', b'- in_flight_uncommitted: work;'),
    ):
        damaged = copy.deepcopy(after)
        body, mode = damaged[victim]
        assert body.count(old) == 1
        damaged[victim] = (body.replace(old, new), mode)
        try:
            verify(inputs[PART], damaged)
        except AssertionError as error:
            assert str(error) == label, (label, str(error))
            rejected.append(label)
        else:
            raise AssertionError('surviving control ' + label)
    if current:
        for path, pair in after.items():
            assert (Path(path).read_bytes(), stat.S_IMODE(Path(path).stat().st_mode)) == pair, 'current plan boundary'
    return dict(result='PASS', boundary='retained plan epoch', preserved_parent=['Goal', 'Acceptance'],
                children=children, next_action=NEXT, public_queries=1, rejected_controls=rejected, current_boundary=current,
                limits='Inherited source/site/helper cohorts unchanged. No new source classification, evaluated path, callee, reached IO, graph or native/registration admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
