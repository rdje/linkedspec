"""Readonly historical recovery of six distinct source-bound data epochs."""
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
HEAD = 'b22c39a0620024b49561a883de44048bf8afc310'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.42'
CORE = ('Status', 'Goal', 'Acceptance', 'Dependencies', 'Children', 'Parent', 'Verification tier',
        'Focused checks', 'Canonical trigger', 'Claim verification', 'Commit', 'Commit subject',
        'Planned verification tier', 'Planned focused checks', 'Planned canonical trigger',
        'Planned claim verification', 'Superseded by')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def archive(label):
    identity_name = 'qualification-identities.json' if label == 'qualification-before' else label + '-identities.json'
    identities = json.loads((BASE / identity_name).read_bytes())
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
    for path, pair in rows.items():
        if path.startswith(str(BASE) + '/') and path.endswith('.py'):
            assert (Path(path).read_bytes(), stat.S_IMODE(Path(path).stat().st_mode)) == pair, 'frozen project producer'
    return rows


def nodes(body):
    assert body.count(b'## Current Frontier\n') == 1, 'frontier delimiter'
    content, tail = body.split(b'## Current Frontier\n')
    starts = []
    offset = 0
    for line in content.splitlines(keepends=True):
        if line.lstrip(b' \t').startswith(b'- ID: '):
            assert line.startswith(b'- ID: '), 'complete flat definition population'
            match = re.fullmatch(rb'- ID: `([^`\n]+)`\n', line)
            assert match
            starts.append((match[1].decode(), offset))
        offset += len(line)
    assert starts and len({key for key, offset in starts}) == len(starts), 'unique ID population'
    rows = {key: content[offset: starts[index + 1][1] if index + 1 < len(starts) else len(content)]
            for index, (key, offset) in enumerate(starts)}
    return content[:starts[0][1]], rows, b'## Current Frontier\n' + tail


def fields(node):
    rows = []
    for line in node.splitlines(keepends=True)[1:]:
        match = re.match(rb'^  ([A-Za-z][A-Za-z /()-]*):', line)
        if match:
            rows.append((match[1].decode(), line))
        elif line.startswith((b'    ', b'\t')):
            assert rows
            rows[-1] = (rows[-1][0], rows[-1][1] + line)
        else:
            assert not line.strip(), 'unqualified node content'
    for label in CORE:
        assert sum(name == label for name, value in rows) <= 1, 'unique source contract'
    return rows


def preserve(before, after, manifest, row):
    assert (manifest['source_commit'], manifest['source_path'], manifest['source_blob'], manifest['sha256'], manifest['bytes']) == (
        HEAD, row['source_path'], row['source_blob'], sha(before), len(before)), 'source identity'
    assert manifest['tree'] == row['tree'] and manifest['epoch'] == row['epoch'], 'epoch identity'
    assert manifest['selected'] == sorted(set(row['selected_ids'])), 'manifest selection'
    prefix, original, tail = nodes(before)
    after_prefix, current, after_tail = nodes(after)
    assert list(original) == list(current), 'ordered complete IDs'
    assert prefix == after_prefix, 'complete prefix'
    assert tail == after_tail, 'complete frontier and tail'
    for key, node in original.items():
        source_fields = fields(node)
        if key not in manifest['selected']:
            assert current[key] == node, 'complete unselected body'
            continue
        assert {name for name, value in source_fields} - set(CORE) == {'Verification'}, 'commentary-only selection'
        current_fields = fields(current[key])
        for label in CORE:
            assert [value for name, value in current_fields if name == label] == [value for name, value in source_fields if name == label], 'contract ' + label
        pointer = (f'  Narrative epoch: `{row["epoch"]}`; exact accepted source via '
                   f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                   f'--tree {row["tree"]} --epoch {row["epoch"]} --id {key}`.\n\n').encode()
        expected = node.splitlines(keepends=True)[0] + b''.join(value for name, value in source_fields if name in CORE) + pointer
        assert current[key] == expected, 'exact selected pointer'
    return prefix, original, current, tail


def report(current=False):
    archive('qualified-before')
    qualification = archive('qualification-before')
    frozen_review = archive('review-before')
    observed = json.loads((BASE / 'epoch-results.json').read_bytes())
    qualified = json.loads((BASE / 'qualification.json').read_bytes())
    assert observed['owner'] == qualified['owner'] == OWNER
    assert observed['source_commit'] == qualified['source_commit'] == HEAD
    assert len(observed['sources']) == len(qualified['sources']) == 6
    query_rows = json.loads((BASE / 'queries.json').read_bytes())
    checked_queries = []
    controls = []
    counts = []
    for number, (row, proposal) in enumerate(zip(observed['sources'], qualified['sources']), 1):
        assert all(row[key] == value for key, value in proposal.items()), 'qualification/actual boundary'
        assert row['epoch'] == OWNER + '.' + str(number), 'distinct data epoch label'
        label = f'epoch-{number:02d}'
        before_inputs = archive(label + '-before')
        after_inputs = archive(label + '-after')
        before = gzip.decompress((BASE / (row['tree'] + '-source.md.gz')).read_bytes())
        after = gzip.decompress((BASE / (label + '-after.md.gz')).read_bytes())
        assert before_inputs[row['source_path']] == qualification[row['source_path']] == (before, row['mode']), 'actual target before-use input'
        assert after_inputs[row['source_path']] == (after, row['mode']), 'actual target after-use input'
        assert gzip.decompress((BASE / (row['tree'] + '-proposal.md.gz')).read_bytes()) == after, 'exact qualified proposal'
        assert subprocess.check_output(['git', 'cat-file', 'blob', row['source_blob']]) == before, 'retained Git source'
        metadata, path = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', row['source_path']])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert (path.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (row['source_path'], b'blob', row['source_blob'], row['mode']), 'Git source identity/mode'
        manifest_bytes = (BASE / (label + '-manifest.json')).read_bytes()
        manifest = json.loads(manifest_bytes)
        assert after_inputs[row['manifest_path']] == (manifest_bytes, 0o644), 'actual manifest input'
        assert row['manifest_path'] not in before_inputs, 'manifest must be new'
        prefix, old, new, tail = preserve(before, after, manifest, row)
        assert (len(before), sha(before), len(after), sha(after), len(before) - len(after)) == (
            row['source_bytes'], row['source_sha256'], row['after_bytes'], row['after_sha256'], row['renewed_bytes']), 'exact byte reduction'
        assert (len(old), len(manifest['selected']), len(old) - len(manifest['selected']), len(tail)) == (
            row['ids'], row['selected'], row['unselected'], row['tail_bytes']), 'exact source populations'
        native = json.loads((BASE / (label + '-result.json')).read_bytes())
        assert native['exit'] == 0 and not gzip.decompress((BASE / (label + '-stderr.gz')).read_bytes()), 'native epoch result'
        rows = [item for item in query_rows if item['epoch'] == row['epoch']]
        assert [item['id'] for item in rows] == [None, *old], 'complete public query population'
        for item in rows:
            output = gzip.decompress((BASE / (item['label'] + '-stdout.gz')).read_bytes())
            assert output == (before if item['id'] is None else old[item['id']]), 'public exact source recovery'
            assert (len(output), sha(output)) == (item['bytes'], item['sha256'])
            assert json.loads((BASE / (item['label'] + '-result.json')).read_bytes())['exit'] == 0
            assert not gzip.decompress((BASE / (item['label'] + '-stderr.gz')).read_bytes())
            checked_queries.append(item['label'])
        for reason in ('source identity', 'manifest selection'):
            damaged = copy.deepcopy(manifest)
            if reason == 'source identity':
                damaged['sha256'] = '0' * 64
            else:
                damaged['selected'].append(damaged['selected'][0])
            try:
                preserve(before, after, damaged, row)
            except AssertionError as error:
                assert str(error) == reason
                controls.append((row['tree'], reason))
            else:
                raise AssertionError('surviving manifest control')
        selected = row['selected_ids'][0]
        unselected = next(key for key in old if key not in manifest['selected'])
        goal = next(value for name, value in fields(new[selected]) if name == 'Goal')
        damaged_goal = after.replace(new[selected], new[selected].replace(goal, b'  Goal: deliberately altered\n', 1), 1)
        damaged_unselected = after.replace(new[unselected], new[unselected] + b'  Changed: deliberately altered\n', 1)
        for reason, damaged in (
            ('complete frontier and tail', after + b'changed historical tail\n'),
            ('complete prefix', b'changed source prefix\n' + after),
            ('ordered complete IDs', after.replace(('- ID: `' + selected + '`').encode(), ('- ID: `' + selected + '.999`').encode(), 1)),
            ('contract Goal', damaged_goal),
            ('exact selected pointer', after.replace(('--id ' + selected + '`').encode(), b'--id WRONG`', 1)),
            ('complete unselected body', damaged_unselected),
        ):
            assert damaged != after
            try:
                preserve(before, damaged, manifest, row)
            except AssertionError as error:
                assert str(error) == reason, (reason, str(error))
                controls.append((row['tree'], reason))
            else:
                raise AssertionError('surviving body control')
        if current:
            assert (Path(row['source_path']).read_bytes(), stat.S_IMODE(Path(row['source_path']).stat().st_mode)) == (after, row['mode']), 'current target boundary'
            assert Path(row['manifest_path']).read_bytes() == manifest_bytes, 'current manifest boundary'
        counts.append(dict(tree=row['tree'], epoch=row['epoch'], ids=len(old), selected=len(manifest['selected']),
                           public_queries=len(rows), renewed_bytes=len(before) - len(after), tail_bytes=len(tail)))
    assert checked_queries == [row['label'] for row in query_rows], 'full ordered query ledger'
    assert len(controls) == 48
    source = qualification['tools/task_narrative.py'][0]
    assert b"for path in (ROOT / 'docs/tasks').glob('*.md'):" in source, 'retained broader namespace source boundary'
    assert b"require(str(path.relative_to(ROOT)) in sources, 'unregistered epoch pointer source')" in source
    return dict(result='PASS', boundary='retained six-source data epoch', sources=counts,
                ids=sum(row['ids'] for row in counts), selected=sum(row['selected'] for row in counts),
                renewed_bytes=sum(row['renewed_bytes'] for row in counts), public_queries=len(checked_queries),
                rejected_controls=controls, current_boundary=current,
                namespace_input_custody='gap4.2: per-call retained tools/catalogues/declared-target/cohort inputs do not establish before-use custody for the complete wildcard task namespace',
                limits='Original audits/tests/publications/retirement remain historical. No runtime/parity/native/physical/full input-origin admission; guards39/41 and legacy8 remain open.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
