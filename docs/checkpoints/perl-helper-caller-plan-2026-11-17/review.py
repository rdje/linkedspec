"""Readonly plan recovery uses retained epochs, never live pointer assumptions."""
import argparse
import copy
import hashlib
import io
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile
import gzip

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2'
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
    ids = [m[1] for m in starts]
    assert len(set(ids)) == len(ids), 'duplicate stable ID'
    return ids, {m[1]: text[m.start(): starts[i + 1].start() if i + 1 < len(starts) else len(text)]
        for i, m in enumerate(starts)}


def verify(old, after):
    old_ids, before = nodes(old)
    new_ids, current = nodes(after[PART][0])
    children = [PARENT + '.' + str(n) for n in range(4)]
    assert [n for n in new_ids if n not in children] == old_ids, 'old ID order'
    assert [n for n in new_ids if n not in before] == children, 'new child order'
    for key in old_ids:
        if key != PARENT:
            assert before[key] == current[key], 'old node body'
    for field in ('Goal', 'Acceptance'):
        pattern = r'^  ' + field + r': .*?$'
        assert re.findall(pattern, before[PARENT], re.M) == re.findall(pattern, current[PARENT], re.M), 'parent ' + field
    assert 'Status: `active`' in current[PARENT], 'parent status'
    assert 'Status: `completed`' in current[OWNER], 'plan status'
    assert all('Status: `pending`' in current[n] for n in children[1:]), 'future child status'
    assert current[PARENT].count('  Children:') == 1, 'parent child field'
    assert all('`.' + str(n) + '`' in current[PARENT] for n in range(4)), 'parent children'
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
    for path, (body, mode) in before.items():
        if path.startswith(str(BASE) + '/') and path.endswith('.py'):
            assert (Path(path).read_bytes(), stat.S_IMODE(Path(path).stat().st_mode)) == (body, mode), 'frozen producer'
    refs = json.loads(before[str(BASE / 'git-inputs.json')][0])
    inputs = {}
    for path, row in refs.items():
        blob = subprocess.check_output(['git', 'rev-parse', row['revision'] + ':' + path], text=True).strip()
        assert blob == row['blob'], 'Git blob'
        body = subprocess.check_output(['git', 'cat-file', 'blob', blob])
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']), 'Git input bytes'
        inputs[path] = body
    children = verify(inputs[PART], after)
    command = json.loads((BASE / 'public-query.json').read_bytes())
    assert command == dict(argv=['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT], cwd='.')
    assert (BASE / 'public-query-exit.txt').read_text() == '0\n'
    assert not gzip.decompress((BASE / 'public-query-stderr.gz').read_bytes())
    assert gzip.decompress((BASE / 'public-query-stdout.gz').read_bytes()) == after[PART][0], 'public lookup owner'
    controls = []
    for label, victim, old, new in (
        ('parent Goal', PART, b'  Goal: Resolve declared file-read helper bodies', b'  Goal: Wrong declared file-read helper bodies'),
        ('parent Acceptance', PART, b'  Acceptance: Bind each owned helper formal', b'  Acceptance: Drop each owned helper formal'),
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
            controls.append(label)
        else:
            raise AssertionError('control survived ' + label)
    if current:
        for path, pair in after.items():
            assert (Path(path).read_bytes(), stat.S_IMODE(Path(path).stat().st_mode)) == pair, 'current plan boundary'
    return dict(result='PASS', boundary='retained plan epoch', preserved_parent=['Goal', 'Acceptance'], children=children,
        next_action=NEXT, public_queries=1, rejected_controls=controls, current_boundary=current,
        limits='No new source classification, evaluated path, helper/test execution, full graph or registration/native admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
