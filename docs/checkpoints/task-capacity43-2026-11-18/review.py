"""Readonly recovery of ten commentary-only task-data epochs."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile
import types
import oracle

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = '4f721495bfd12cc40f58c6d9545c0050d0711ef6'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def archive(label):
    identities = json.loads((BASE / (label + '-identities.json')).read_bytes())
    found = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as packed:
        for member in packed:
            assert member.isfile() and member.name not in found
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body = packed.extractfile(member).read()
            row = identities[member.name]
            assert (len(body), sha(body), stat.S_IMODE(member.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            found[member.name] = (body, row['mode'])
    assert set(found) == set(identities), 'archive population'
    for name, pair in found.items():
        if name.startswith(str(BASE) + '/') and name.endswith('.py'):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'frozen project producer'
    return found


def packed(name):
    return gzip.decompress((BASE / name).read_bytes())


def source_git(row, body):
    assert row['source_commit'] == HEAD
    metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', row['source_path']])[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert (name.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (row['source_path'], b'blob', row['source_blob'], row['mode']), 'Git source identity/mode'
    assert subprocess.check_output(['git', 'cat-file', 'blob', row['source_blob']]) == body, 'retained Git source'


def preserve(before, after, manifest, row):
    assert (manifest['source_commit'], manifest['source_path'], manifest['source_blob'], manifest['sha256'], manifest['bytes']) == (
        HEAD, row['source_path'], row['source_blob'], sha(before), len(before)), 'source identity'
    assert manifest['tree'] == row['tree'] and manifest['epoch'] == row['epoch'], 'epoch identity'
    assert manifest['selected'] == sorted(set(row['selected_ids'])), 'manifest selection'
    return oracle.verify(before, after, row['tree'], row['epoch'], row['selected_ids'])


def native(label, argv):
    command = json.loads((BASE / (label + '-command.json')).read_bytes())
    result = json.loads((BASE / (label + '-result.json')).read_bytes())
    assert command['argv'] == result['argv'] == argv and command['cwd'] == result['cwd'] == '.', 'native command identity'
    assert result['exit'] == 0 and not packed(label + '-stderr.gz'), 'native exit/channels'
    return packed(label + '-stdout.gz')


def resource(selection_before, qualification_before):
    saved = json.loads((BASE / 'selection.json').read_bytes())
    assert saved == json.loads(qualification_before[str(BASE / 'selection.json')][0]), 'frozen resource result'
    assert saved['source_commit'] == HEAD and saved['source_mutation'] is False
    alternatives = saved['qualified']
    assert len({row['tree'] for row in alternatives}) == len(alternatives), 'unique resource alternatives'
    for row in alternatives:
        before, mode = selection_before[row['source_path']]
        assert mode == row['mode'] and packed(row['tree'] + '-source.md.gz') == before
        after = packed(row['tree'] + '-proposal.md.gz')
        proof = oracle.verify(before, after, row['tree'], row['epoch'], row['selected_ids'])
        assert all(row[key] == value for key, value in proof.items())
        assert len(before) - len(after) == row['renewed_bytes'] and sha(after) == row['proposal_sha256']
        source_git(row, before)
    # Reproduce the source-bearing exclusion using the actual retained tool.
    module = types.ModuleType('retained_capacity_projector')
    module.__file__ = 'tools/task_narrative.py'
    exec(compile(selection_before['tools/task_narrative.py'][0], module.__file__, 'exec'), module.__dict__)
    assert tuple(module.CORE) == oracle.CORE
    path = 'docs/tasks/CONFORMANCE-SOURCE-READING.md'
    before = selection_before[path][0]
    prefix, nodes, tail = oracle.split_source(before)
    key, epoch = 'CONFORMANCE-SOURCE-READING.1.1', OWNER + '.99'
    projected = module.compact_epoch(nodes[key], 'CONFORMANCE-SOURCE-READING', key, epoch)
    after = prefix + b''.join(projected if name == key else node for name, node in nodes.items()) + tail
    try:
        oracle.verify(before, after, 'CONFORMANCE-SOURCE-READING', epoch, [key])
    except AssertionError as error:
        assert str(error) == 'commentary-only selection'
    else:
        raise AssertionError('scope-bearing source accepted')
    return dict(alternatives=len(alternatives), fixed_label_projected_bytes=sum(row['renewed_bytes'] for row in alternatives),
                rejected_conformance='RED: commentary-only selection', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.44',
                limits='Retained input-cohort alternatives at a shared prototype label, not joint/future/exhaustive capacity.')


def report(current=False):
    selected_inputs = archive('selection-before')
    qualified_inputs = archive('qualification-before')
    archive('review-before')
    resource_result = resource(selected_inputs, qualified_inputs)
    observed = json.loads((BASE / 'epoch-results.json').read_bytes())
    qualified = json.loads((BASE / 'qualification.json').read_bytes())
    assert observed['owner'] == qualified['owner'] == OWNER
    assert observed['source_commit'] == qualified['source_commit'] == HEAD
    assert len(observed['sources']) == len(qualified['sources']) == 10
    queries = json.loads((BASE / 'queries.json').read_bytes())
    checked, controls, counts = [], [], []
    for number, (row, proposal) in enumerate(zip(observed['sources'], qualified['sources']), 1):
        assert all(row[key] == value for key, value in proposal.items()), 'qualification/actual boundary'
        assert row['epoch'] == OWNER + '.' + str(number), 'distinct data epoch'
        label = f'epoch-{number:02d}'
        inputs, outputs = archive(label + '-before'), archive(label + '-after')
        before, after = packed(row['source_packet']), packed(label + '-after.md.gz')
        assert inputs[row['source_path']] == qualified_inputs[row['source_path']] == (before, row['mode']), 'before-use target'
        assert outputs[row['source_path']] == (after, row['mode']), 'after-use target'
        assert packed(row['proposal_packet']) == after and sha(after) == row['proposal_sha256'], 'exact qualified proposal'
        source_git(row, before)
        manifest_bytes = (BASE / (label + '-manifest.json')).read_bytes()
        manifest = json.loads(manifest_bytes)
        assert outputs[row['manifest_path']] == (manifest_bytes, 0o644) and row['manifest_path'] not in inputs, 'new manifest input'
        assert set(outputs) == set(inputs) | {row['manifest_path']}, 'declared epoch input population'
        for name, pair in inputs.items():
            if name not in (row['source_path'], 'MEMORY.md'):
                assert outputs[name] == pair, 'other declared input unchanged'
        proof = preserve(before, after, manifest, row)
        assert all(row[key] == value for key, value in proof.items()), 'source populations'
        assert len(before) - len(after) == row['renewed_bytes'] and len(after) == row['proposal_bytes'], 'byte reduction'
        native(label, ['bash', 'tools/run_python_project_data.sh', 'tools/migrate_task_narrative.py', '--apply',
                       '--epoch', row['epoch'], '--tree', row['tree'], '--source-commit', HEAD])
        prefix, old, tail = oracle.split_source(before)
        new = oracle.split_source(after)[1]
        cohort = [item for item in queries if item['epoch'] == row['epoch']]
        assert [item['id'] for item in cohort] == [None, *old], 'complete public query population'
        for item in cohort:
            argv = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py', '--tree', row['tree'], '--epoch', row['epoch']]
            argv += ['--all'] if item['id'] is None else ['--id', item['id']]
            output = native(item['label'], argv)
            assert output == (before if item['id'] is None else old[item['id']]), 'exact public source recovery'
            assert (len(output), sha(output)) == (item['bytes'], item['sha256'])
            checked.append(item['label'])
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
        goal = next(value for name, value in oracle.fields(new[selected]) if name == 'Goal')
        altered_goal = after.replace(new[selected], new[selected].replace(goal, b'  Goal: deliberately altered\n', 1), 1)
        altered_open = after.replace(new[unselected], new[unselected] + b'  Changed: deliberately altered\n', 1)
        for reason, damaged in (
            ('complete frontier and tail', after + b'changed tail\n'),
            ('complete prefix', b'changed prefix\n' + after),
            ('ordered complete IDs', after.replace(('- ID: `' + selected + '`').encode(), ('- ID: `' + selected + '.999`').encode(), 1)),
            ('contract Goal', altered_goal),
            ('exact selected pointer', after.replace(('--id ' + selected + '`').encode(), b'--id WRONG`', 1)),
            ('complete unselected body', altered_open),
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
            assert (Path(row['source_path']).read_bytes(), stat.S_IMODE(Path(row['source_path']).stat().st_mode)) == (after, row['mode']), 'current target'
            assert Path(row['manifest_path']).read_bytes() == manifest_bytes, 'current manifest'
        counts.append(dict(tree=row['tree'], epoch=row['epoch'], ids=len(old), selected=len(manifest['selected']),
                           public_queries=len(cohort), renewed_bytes=len(before) - len(after), tail_bytes=len(tail)))
    assert checked == [row['label'] for row in queries], 'full ordered query ledger'
    assert len(controls) == 80
    excluded = 'docs/tasks/CONFORMANCE-SOURCE-READING.md'
    if current:
        assert (Path(excluded).read_bytes(), stat.S_IMODE(Path(excluded).stat().st_mode)) == selected_inputs[excluded], 'excluded source unchanged'
    return dict(result='PASS', boundary='retained ten-source task data', sources=counts,
                ids=sum(row['ids'] for row in counts), selected=sum(row['selected'] for row in counts),
                renewed_bytes=sum(row['renewed_bytes'] for row in counts), public_queries=len(checked),
                rejected_controls=controls, resource_selection=resource_result, current_boundary=current,
                namespace_input_custody='gap4.2: tools/catalogues/declared-target/cohort snapshots do not prove complete wildcard namespace first-use custody.',
                limits='Historical audits/tests/retirements remain historical. No new source reading, runtime, semantic/native/physical admission, tool/cap change or guard39/41 repair; further capacity is owned44.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
