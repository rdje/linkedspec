"""Independent readonly historical recovery of the selected data epoch."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
TREE = 'MDBOOK-VARIANT-AGNOSTIC'
SOURCE = '14faadc4af41ef84216ebe7001a1eb68c3ce06da'
CORE = ('Status', 'Goal', 'Acceptance', 'Dependencies', 'Children', 'Parent',
        'Verification tier', 'Focused checks', 'Canonical trigger', 'Claim verification',
        'Commit', 'Commit subject', 'Planned verification tier', 'Planned focused checks',
        'Planned canonical trigger', 'Planned claim verification', 'Superseded by')
parser = argparse.ArgumentParser()
parser.add_argument('--current', action='store_true')
args = parser.parse_args()

def unpack(name):
    return gzip.decompress((BASE / name).read_bytes())

def split_document(raw):
    lines = raw.splitlines(keepends=True)
    frontiers = [index for index, line in enumerate(lines) if line == b'## Current Frontier\n']
    assert len(frontiers) == 1, 'frontier-boundary'
    content, tail = lines[:frontiers[0]], b''.join(lines[frontiers[0]:])
    starts = [index for index, line in enumerate(content) if line.startswith(b'- ID: `')]
    prefix, nodes = b''.join(content[:starts[0]]), {}
    for index, start in enumerate(starts):
        match = re.fullmatch(rb'- ID: `([^`\n]+)`\n', content[start])
        assert match, 'id-format'
        key = match[1].decode()
        assert key not in nodes, 'duplicate-id'
        nodes[key] = b''.join(content[start:starts[index + 1] if index + 1 < len(starts) else len(content)])
    return prefix, nodes, tail

def fields(raw):
    lines, result, index = raw.splitlines(keepends=True), [], 1
    while index < len(lines):
        match = re.fullmatch(rb'  ([A-Za-z][A-Za-z /()-]*):[^\n]*\n?', lines[index])
        if not match:
            index += 1
            continue
        label, value = match[1].decode(), lines[index]
        index += 1
        while index < len(lines) and (lines[index].startswith(b'    ') or lines[index].startswith(b'\t')):
            value += lines[index]
            index += 1
        result.append((label, value))
    for label in CORE:
        assert sum(name == label for name, value in result) <= 1, 'duplicate-core'
    return result

before, after = unpack('target-before.md.gz'), unpack('target-after.md.gz')
manifest = json.loads((BASE / 'epoch-manifest.json').read_text())
result = json.loads((BASE / 'epoch-result.json').read_text())
inputs = json.loads((BASE / 'epoch-inputs.json').read_text())['project_inputs']
with tarfile.open(BASE / 'epoch-before.tar.gz') as archive:
    for name, identity in inputs.items():
        member = archive.getmember(name)
        body = archive.extractfile(member).read()
        assert len(body) == identity['bytes']
        assert hashlib.sha256(body).hexdigest() == identity['sha256']
        assert member.mode == identity['mode']
    assert archive.extractfile('docs/tasks/' + TREE + '.md').read() == before
tree_record = subprocess.check_output(['git', 'ls-tree', '-z', SOURCE, '--', 'docs/tasks/' + TREE + '.md']).split(b'\0')[0]
header, name = tree_record.split(b'\t', 1)
mode, kind, blob = header.decode().split()
assert mode == '100644' and kind == 'blob'
assert name.decode() == 'docs/tasks/' + TREE + '.md'
assert subprocess.check_output(['git', 'cat-file', 'blob', blob]) == before
subprocess.run(['git', 'merge-base', '--is-ancestor', SOURCE, 'HEAD'], check=True)

def validate(image):
    original, current, row, observed_mode = image['before'], image['after'], image['manifest'], image['mode']
    assert row['source_commit'] == SOURCE and row['source_path'] == 'docs/tasks/' + TREE + '.md', 'source-reference'
    assert row['source_blob'] == blob, 'source-blob'
    assert row['sha256'] == hashlib.sha256(original).hexdigest(), 'source-hash'
    assert row['bytes'] == len(original) and row['lines'] == original.count(b'\n'), 'source-size'
    assert row['epoch'] == OWNER and row['tree'] == TREE and row['version'] == 1, 'manifest-identity'
    assert observed_mode == inputs['docs/tasks/' + TREE + '.md']['mode'] == 0o644, 'mode'
    old_prefix, old_nodes, old_tail = split_document(original)
    new_prefix, new_nodes, new_tail = split_document(current)
    assert old_prefix == new_prefix, 'prefix-loss'
    assert old_tail == new_tail, 'tail-loss'
    assert list(old_nodes) == list(new_nodes), 'id-order'
    selected = row['selected']
    assert selected == sorted(set(selected)) and all(key in old_nodes for key in selected), 'manifest-selection'
    for key, body in old_nodes.items():
        old_items, new_items = fields(body), fields(new_nodes[key])
        old_fields, new_fields = dict(old_items), dict(new_items)
        for label in CORE:
            assert old_fields.get(label) == new_fields.get(label), 'core-loss:' + label
        if key not in selected:
            assert body == new_nodes[key], 'unselected-body'
            continue
        assert re.match(rb'  Status: `(done|completed|closed|superseded)`', old_fields['Status']), 'selected-open'
        assert not any(label in ('Scope', 'Depends on', 'Requires', 'Preconditions', 'Contract', 'Authority') for label in old_fields), 'extra-contract'
        pointer = (f'  Narrative epoch: `{OWNER}`; exact accepted source via '
                   f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                   f'--tree {TREE} --epoch {OWNER} --id {key}`.\n\n').encode()
        expected = body.splitlines(keepends=True)[0] + b''.join(value for label, value in old_items if label in CORE) + pointer
        assert new_nodes[key] == expected, 'selected-body'
    return old_nodes, old_tail

image = dict(before=before, after=after, manifest=manifest, mode=result['mode'])
originals, tail = validate(image)
assert result['before_bytes'] == len(before) and result['after_bytes'] == len(after)
assert result['renewed_bytes'] == len(before) - len(after) == 6521
assert result['ids'] == len(originals) == 8 and result['selected'] == len(manifest['selected']) == 6
assert result['source_sha256'] == hashlib.sha256(before).hexdigest()
assert result['after_sha256'] == hashlib.sha256(after).hexdigest()
assert result['manifest_sha256'] == hashlib.sha256((BASE / 'epoch-manifest.json').read_bytes()).hexdigest()
assert json.loads((BASE / 'migration-result.json').read_text())['exit'] == 0
queries = json.loads((BASE / 'queries.json').read_text())
assert [row['id'] for row in queries] == [None, *originals]
assert len(queries) == result['public_queries'] == 9
for row in queries:
    label = row['label']
    expected = before if row['id'] is None else originals[row['id']]
    assert unpack(label + '-stdout.gz') == expected
    assert unpack(label + '-stderr.gz') == b''
    assert hashlib.sha256(expected).hexdigest() == row['sha256'] and len(expected) == row['bytes']
    assert json.loads((BASE / (label + '-result.json')).read_text())['exit'] == 0

controls = []
def reject(name, reason, mutate):
    changed = copy.deepcopy(image)
    mutate(changed)
    try:
        validate(changed)
    except AssertionError as error:
        assert str(error) == reason, (name, str(error))
        controls.append(name)
    else:
        raise AssertionError('accepted alteration: ' + name)

reject('source-hash', 'source-hash', lambda value: value['manifest'].update(sha256='0' * 64))
reject('source-blob', 'source-blob', lambda value: value['manifest'].update(source_blob='0' * 40))
reject('wrong-mode', 'mode', lambda value: value.update(mode=0o600))
reject('lost-tail', 'tail-loss', lambda value: value.update(after=value['after'][:-1]))
first_selected = manifest['selected'][0]
selected_body = split_document(after)[1][first_selected]
goal = next(value for label, value in fields(selected_body) if label == 'Goal')
reject('changed-goal', 'core-loss:Goal', lambda value: value.update(after=value['after'].replace(goal, goal.replace(b'Goal:', b'Goal: altered', 1), 1)))
reject('duplicate-goal', 'duplicate-core', lambda value: value.update(after=value['after'].replace(goal, goal + goal, 1)))
pointer = next(line for line in selected_body.splitlines(keepends=True) if line.startswith(b'  Narrative epoch:'))
reject('missing-pointer', 'selected-body', lambda value: value.update(after=value['after'].replace(pointer, b'', 1)))
unselected = next(key for key in originals if key not in manifest['selected'])
old_body = split_document(after)[1][unselected]
reject('unselected-body', 'unselected-body', lambda value: value.update(after=value['after'].replace(old_body, old_body + b'\n', 1)))
reject('manifest-selection', 'unselected-body', lambda value: value['manifest']['selected'].pop(0))
reject('duplicate-id', 'duplicate-id', lambda value: value.update(after=value['after'].replace(selected_body, selected_body + selected_body, 1)))
if args.current:
    assert (ROOT / ('docs/tasks/' + TREE + '.md')).read_bytes() == after
    assert (ROOT / ('docs/history/task-narrative-epochs/' + OWNER + '.json')).read_bytes() == (BASE / 'epoch-manifest.json').read_bytes()
print(json.dumps(dict(result='PASS', tree=TREE, ids=len(originals), selected=len(manifest['selected']),
                      unselected=len(originals) - len(manifest['selected']), public_queries=len(queries),
                      tail_bytes=len(tail), renewed_bytes=len(before) - len(after), rejected_controls=controls,
                      boundary='current target/manifest also checked' if args.current else 'historical retained source and observations'), sort_keys=True))
