"""Qualify a bounded source proposal before the existing epoch writer runs."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import sys
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '14faadc4af41ef84216ebe7001a1eb68c3ce06da'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
CANDIDATES = ('PHASE3-EXECUTION-SEMANTICS', 'DOC-CODEBASE-ALIGNMENT', 'PLUGIN-MODERNIZATION')
CORE = ('Status', 'Goal', 'Acceptance', 'Dependencies', 'Children', 'Parent',
        'Verification tier', 'Focused checks', 'Canonical trigger', 'Claim verification',
        'Commit', 'Commit subject', 'Planned verification tier', 'Planned focused checks',
        'Planned canonical trigger', 'Planned claim verification', 'Superseded by')
assert not (BASE / 'qualification.json').exists()
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
producers = [Path(__file__).relative_to(ROOT), BASE / 'probe_dependency.py',
             Path('tools/task_narrative.py'), Path('tools/migrate_task_narrative.py'),
             Path('tools/read_task_narrative.py'), Path('tools/run_python_project_data.sh'),
             Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'),
             Path('docs/checkpoints/task-headroom-staged-2026-11-17/scan.py')]
identities = {}
with tarfile.open(BASE / 'qualification-producers.tar.gz', 'x:gz') as archive:
    for path in producers:
        assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(),
                                     mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualification-producers.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')

def native(label, argv, expected=0, data=None):
    (BASE / (label + '-command.json')).write_text(json.dumps(dict(argv=argv, cwd='.', expected_exit=expected), indent=2) + '\n')
    if data is not None:
        (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(data, mtime=0))
    child = subprocess.run(argv, input=data, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / (label + '-exit.txt')).write_text(str(child.returncode) + '\n')
    assert child.returncode == expected, label + ' unexpected exit; full actual channels retained'
    return child

raw_tree = native('qualification-tree', ['git', 'ls-tree', '-rz', HEAD, '--', 'docs/tasks']).stdout
tree = {}
for cell in raw_tree.split(b'\0'):
    if cell:
        header, name = cell.split(b'\t', 1)
        mode, kind, blob = header.decode().split()
        if kind == 'blob':
            tree[name.decode()] = dict(mode=mode, blob=blob)
names = [f'docs/tasks/{name}.md' for name in (*CANDIDATES, 'REPO-ROOT-PATH-PORTABILITY')]
request = ''.join(tree[name]['blob'] + '\n' for name in names).encode()
packed = native('qualification-blobs', ['git', 'cat-file', '--batch'], data=request).stdout
sources, records, offset = {}, {}, 0
for name in names:
    end = packed.index(b'\n', offset)
    blob, kind, count = packed[offset:end].decode().split()
    count = int(count)
    body = packed[end + 1:end + 1 + count]
    assert kind == 'blob' and blob == tree[name]['blob']
    assert hashlib.sha1(b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest() == blob
    assert packed[end + 1 + count:end + 2 + count] == b'\n'
    offset = end + 2 + count
    assert Path(name).read_bytes() == body
    identity = Path(name).stem
    sources[identity] = body
    (BASE / ('source-' + identity + '.md.gz')).write_bytes(gzip.compress(body, mtime=0))
    records[identity] = dict(path=name, revision=HEAD, **tree[name], bytes=len(body),
                             sha256=hashlib.sha256(body).hexdigest())
assert offset == len(packed)
(BASE / 'qualification-sources.json').write_text(json.dumps(records, indent=2, sort_keys=True) + '\n')

def fields(body):
    lines, result, cursor = body.splitlines(keepends=True), [], 1
    while cursor < len(lines):
        match = re.fullmatch(rb'  ([A-Za-z][A-Za-z /()-]*):[^\n]*\n?', lines[cursor])
        if not match:
            cursor += 1
            continue
        label, value = match[1].decode(), lines[cursor]
        cursor += 1
        while cursor < len(lines) and (lines[cursor].startswith(b'    ') or lines[cursor].startswith(b'\t')):
            value += lines[cursor]
            cursor += 1
        result.append((label, value))
    return result

sys.path.insert(0, str(ROOT / 'tools'))
from task_narrative import CORE as actual_core, compact_epoch
assert CORE == actual_core
reports = []
for identity in CANDIDATES:
    body = sources[identity]
    assert records[identity]['path'][:-3] + '.index.jsonl' not in tree
    assert len(re.findall(rb'^## Current Frontier\n', body, re.M)) == 1
    content, tail = body.split(b'## Current Frontier\n', 1)
    starts = list(re.finditer(rb'^- ID: `([^`\n]+)`\n', content, re.M))
    selected, violations, labels_seen, rendered = [], [], set(), []
    for index, match in enumerate(starts):
        key = match[1].decode()
        value = content[match.start():starts[index + 1].start() if index + 1 < len(starts) else len(content)]
        items = fields(value)
        labels = [label for label, field in items]
        status = next((field for label, field in items if label == 'Status'), b'')
        candidate = value
        if re.match(rb'  Status: `(done|completed|closed|superseded)`', status) and b'  Narrative:' not in value and b'  Narrative epoch:' not in value:
            duplicates = [label for label in CORE if labels.count(label) > 1]
            unsafe = [label for label in labels if label in ('Scope', 'Depends on', 'Requires', 'Preconditions', 'Contract')]
            if duplicates or unsafe:
                violations.append(dict(id=key, duplicate_core=duplicates, extra_contracts=unsafe))
            else:
                pointer = (f'  Narrative epoch: `{OWNER}`; exact accepted source via '
                           f'`bash tools/run_python_project_data.sh tools/read_task_narrative.py '
                           f'--tree {identity} --epoch {OWNER} --id {key}`.\n\n').encode()
                proposal = value.splitlines(keepends=True)[0] + b''.join(field for label, field in items if label in CORE) + pointer
                assert proposal == compact_epoch(value, identity, key, OWNER)
                if len(proposal) < len(value):
                    candidate = proposal
                    selected.append(key)
                    labels_seen.update(label for label in labels if label not in CORE)
        rendered.append(candidate)
    prefix = content[:starts[0].start()]
    result = prefix + b''.join(rendered) + b'## Current Frontier\n' + tail
    (BASE / ('proposal-' + identity + '.md.gz')).write_bytes(gzip.compress(result, mtime=0))
    reports.append(dict(tree=identity, compatible=bool(selected) and not violations, ids=len(starts),
                        selected=selected, excluded_contracts=violations, selected_noncore_labels=sorted(labels_seen),
                        before_bytes=len(body), after_bytes=len(result), proposed_saved_bytes=len(body) - len(result),
                        tail_bytes=len(b'## Current Frontier\n') + len(tail)))
probe = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'probe_dependency.py'), '--case']
red = native('dependency-alias', probe + ['alias'], expected=1)
green = native('dependency-canonical', probe + ['canonical'])
assert b'dependency contract removed by closed narrative projection' in red.stderr
assert not json.loads(red.stdout)['preserved'] and json.loads(green.stdout)['preserved']
assert Path('docs/tasks/REPO-ROOT-PATH-PORTABILITY.md').read_bytes() == sources['REPO-ROOT-PATH-PORTABILITY']
choices = sorted((row for row in reports if row['compatible']), key=lambda row: -row['proposed_saved_bytes'])
assert choices, 'no safe eligible source; original sources unchanged'
report = dict(owner=OWNER, activation=HEAD, candidates=reports, proposed_tree=choices[0]['tree'],
              dependency_alias=dict(actual_red_exit=red.returncode, canonical_green_exit=green.returncode,
                                    source_unchanged=True, root_cause='Depends on is outside CORE; compact_epoch keeps only canonical fields.',
                                    ownership='Current38 owns exclusion/intake; shared generic guard repair must be separately scheduled.'),
              limits='Source proposals and one finite pure projection diagnostic only. No epoch mutation/capacity credit, runtime/parity or full native/input-origin closure;4.2/SESSION5 remains open.')
(BASE / 'qualification.json').write_text(json.dumps(report, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(proposed_tree=choices[0]['tree'], proposed_saved_bytes=choices[0]['proposed_saved_bytes'],
                      selected=len(choices[0]['selected']), alias_red=red.returncode, canonical_green=green.returncode), sort_keys=True))
