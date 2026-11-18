"""Readonly recovery of the bounded root plan and existing index-cap guard."""
import argparse
import copy
import fnmatch
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile
import types

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = '29c37e2bcec737788e7aebf5df774b40ebc7acf1'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2'
OWNER, ANCHORS = PARENT + '.0', PARENT + '.1'
CAPACITY = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
INDEX = 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def unpack(label):
    ids = json.loads((BASE / (label + '-identities.json')).read_bytes())
    found = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as archive:
        for member in archive:
            assert member.isfile() and member.name not in found
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body = archive.extractfile(member).read()
            row = ids[member.name]
            assert (len(body), sha(body), stat.S_IMODE(member.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            found[member.name] = (body, row['mode'])
    assert set(found) == set(ids), 'archive population'
    return found


def nodes(body):
    text = body.decode()
    starts = list(re.finditer(r'^- ID: `([^`]+)`\n', text, re.M))
    ids = [match[1] for match in starts]
    assert len(set(ids)) == len(ids), 'duplicate stable ID'
    return ids, {match[1]: text[match.start(): starts[index + 1].start() if index + 1 < len(starts) else len(text)]
                 for index, match in enumerate(starts)}


def verify(old, after):
    old_ids, previous = nodes(old)
    new_ids, current = nodes(after[PART][0])
    children = [PARENT + '.' + str(index) for index in range(4)]
    additions = children + [CAPACITY]
    assert [key for key in new_ids if key not in additions] == old_ids, 'old ID order'
    assert [key for key in new_ids if key not in previous] == additions, 'new child order'
    for key in old_ids:
        if key != PARENT:
            assert current[key] == previous[key], 'old node body'
    for field in ('Goal', 'Acceptance'):
        pattern = r'^  ' + field + r': .*?$'
        assert re.findall(pattern, current[PARENT], re.M) == re.findall(pattern, previous[PARENT], re.M), 'parent ' + field
    assert 'Status: `active`' in current[PARENT] and 'Status: `completed`' in current[OWNER], 'plan status'
    assert all('Status: `pending`' in current[key] for key in children[1:]), 'future child status'
    assert 'Status: `pending`' in current[CAPACITY], 'capacity status'
    assert 'After the root plan, before root anchors and conditional constructions' in current[CAPACITY], 'capacity schedule'
    assert current[PARENT].count('  Children:') == 1 and all('`.' + str(index) + '`' in current[PARENT] for index in range(4)), 'parent children'
    assert re.search(rb'^\| 1 \| `' + CAPACITY.encode() + rb'` \| `pending` \|', after['docs/tasks/TYPE-REFERENCE-BOOK.md'][0], re.M), 'frontier'
    memory = after['MEMORY.md'][0].decode()
    assert '- active_work_unit: `' + OWNER + '` (completed)' in memory and CAPACITY in memory and ANCHORS in memory, 'pointer'
    assert '- in_flight_uncommitted: none;' in memory, 'clean pointer'
    assert CAPACITY in after['LIVE_ACHIEVEMENT_STATUS.md'][0].decode(), 'live next action'
    return children


def index_guard(before):
    rows = [json.loads(line) for line in before['doctrine/readme_stability/routes.jsonl'][0].splitlines()]
    surface = next(row for row in rows if row.get('type') == 'surface' and row.get('id') == 'task_evidence')
    assert not any(fnmatch.fnmatchcase(INDEX, pattern) for pattern in surface['members']), 'separate collection membership'
    cap = surface['member_limits'][INDEX]['max_bytes']
    assert cap == 16_384, 'retained index policy cap'
    module = types.ModuleType('retained_type_index_guard')
    module.__file__ = 'tools/task_narrative.py'
    exec(compile(before['tools/task_narrative.py'][0], module.__file__, 'exec'), module.__dict__)
    module.read = lambda path: before[path][0]
    normal = module.current('TYPE-REFERENCE-BOOK')
    assert OWNER in normal, 'actual activated index accepted'
    index_rows = [json.loads(line) for line in before[INDEX][0].splitlines()]
    assert len(index_rows) == 5
    index_rows[0]['authority'] = 'x' * (cap + 1)
    altered = b''.join(module.canonical(row) for row in index_rows)
    assert len(altered) > cap and len(altered.splitlines()) == 5
    module.read = lambda path: altered if path == INDEX else before[path][0]
    try:
        module.current('TYPE-REFERENCE-BOOK')
    except ValueError as error:
        assert str(error) == 'TYPE index bound', 'specific existing cap refusal'
    else:
        raise AssertionError('oversized TYPE index accepted')
    return dict(normal='GREEN on actual retained index/parts', oversize='RED: TYPE index bound', cap=cap,
                scope='Exact existing checker function and canonical five-record oversize control; no repository index is mutated.',
                conclusion='The TYPE index is omitted from task_evidence aggregate membership but independently bounded by task metadata; no repair is required.')


def report(current=False):
    before, after = unpack('before'), unpack('after-docs')
    for name, pair in before.items():
        if name.startswith(str(BASE) + '/') and name.endswith('.py'):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'frozen producer'
    references = json.loads(before[str(BASE / 'git-inputs.json')][0])
    original = {}
    for name, row in references.items():
        assert row['revision'] == HEAD
        metadata, actual_name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', name])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert (actual_name.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (name, b'blob', row['blob'], row['mode']), 'Git identity/mode'
        body = subprocess.check_output(['git', 'cat-file', 'blob', row['blob']])
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']), 'Git input body'
        original[name] = body
    children = verify(original[PART], after)
    guard = index_guard(before)
    command = json.loads((BASE / 'public-query-command.json').read_bytes())
    result = json.loads((BASE / 'public-query-result.json').read_bytes())
    assert command['argv'] == ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', CAPACITY]
    assert command['cwd'] == result['cwd'] == '.' and result['exit'] == 0
    assert not gzip.decompress((BASE / 'public-query-stderr.gz').read_bytes())
    assert gzip.decompress((BASE / 'public-query-stdout.gz').read_bytes()) == after[PART][0], 'public owner lookup'
    controls = []
    cases = [
        ('parent Goal', PART, b'  Goal: Qualify source root/declaration/scope anchors', b'  Goal: Drop source root/declaration/scope anchors'),
        ('parent Acceptance', PART, b'  Acceptance: Exact root expressions, source lineage,', b'  Acceptance: Ignore root expressions, source lineage,'),
        ('future child status', PART, ('- ID: `' + ANCHORS + '`\n  Status: `pending`').encode(), ('- ID: `' + ANCHORS + '`\n  Status: `completed`').encode()),
        ('capacity status', PART, ('- ID: `' + CAPACITY + '`\n  Status: `pending`').encode(), ('- ID: `' + CAPACITY + '`\n  Status: `completed`').encode()),
        ('old node body', PART, b'  Outcome: 6 sources/33 IDs/25 pointers/9649 bytes/', b'  Outcome: changed sources/33 IDs/25 pointers/9649 bytes/'),
        ('capacity schedule', PART, b'After the root plan, before root anchors and conditional constructions', b'After all future work, ignore root anchors and conditional constructions'),
        ('frontier', 'docs/tasks/TYPE-REFERENCE-BOOK.md', ('| 1 | `' + CAPACITY + '`').encode(), b'| 1 | `WRONG`'),
        ('clean pointer', 'MEMORY.md', b'- in_flight_uncommitted: none;', b'- in_flight_uncommitted: work;'),
    ]
    for label, name, old, new in cases:
        damaged = copy.deepcopy(after)
        body, mode = damaged[name]
        assert body.count(old) == 1, 'effective plan mutation'
        damaged[name] = (body.replace(old, new, 1), mode)
        try:
            verify(original[PART], damaged)
        except AssertionError as error:
            assert str(error) == label, (label, str(error))
            controls.append(label)
        else:
            raise AssertionError('surviving plan control ' + label)
    if current:
        for name, pair in after.items():
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'current plan epoch'
        for name in ('tools/task_narrative.py', 'doctrine/readme_stability/routes.jsonl'):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == before[name], 'current policy/checker epoch'
    return dict(result='PASS', boundary='retained root plan', preserved_parent=['Goal', 'Acceptance'], children=children,
                next_action=CAPACITY, then=ANCHORS, public_queries=1, rejected_controls=controls,
                type_index_guard=guard, current_boundary=current,
                limits='Inherited159/322/52/33 remain the earlier source/target observations. No new binding, conditional path, reached IO, feature, semantic/native or registration admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
