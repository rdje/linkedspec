"""One-shot exact task-data qualification; the actual source remains unchanged."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.44.0'
HEAD = '121a3730a1df8f1a664ee52d07c5ab326b41bcc5'
TREE = 'CONFORMANCE-SOURCE-READING'
SOURCE = Path('docs/tasks') / (TREE + '.md')
WORK = Path('.linkedspec-data/verification/task-capacity44-fields')
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1', LC_ALL='C')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def save(name, value):
    with (BASE / name).open('x') as stream:
        stream.write(json.dumps(value, sort_keys=True, indent=2) + '\n')


def native_call(label, argv):
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    child = subprocess.run(argv, cwd=ROOT, env=ENV, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    save(label + '-result.json', dict(command, exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat()))
    assert child.returncode == 0, 'native refusal: ' + label
    return child.stdout


assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], env=ENV, text=True).strip() == HEAD
assert not WORK.exists() and not (BASE / 'before-inputs.tar.gz').exists()
task_inputs = sorted(path for path in Path('docs/tasks').iterdir() if path.suffix == '.md' or path.name.endswith('.index.jsonl'))
epochs = sorted(Path('docs/history/task-narrative-epochs').glob('*.json'))
inputs = task_inputs + epochs + list(BASE.glob('*.py')) + [BASE / 'PLAN.md']
inputs += [Path('tools') / name for name in ('task_narrative.py', 'read_task_narrative.py', 'migrate_task_narrative.py',
                                           'run_python_project_data.sh', 'project_data_run.sh', 'project_data_env.sh')]
inputs += [Path('docs/decisions/0139-approved-archive-reference-contracts.md'), Path('MEMORY.md')]
identities = {}
with tarfile.open(BASE / 'before-inputs.tar.gz', 'x:gz') as archive:
    for path in sorted(set(inputs)):
        assert not path.is_symlink() and path.is_file() and path.stat().st_dev == ROOT.stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
save('before-input-identities.json', identities)

import oracle
sys.path.insert(0, 'tools')
import task_narrative as subject

before = SOURCE.read_bytes()
assert sha(before) == identities[str(SOURCE)]['sha256']
assert native_call('source', ['git', 'show', HEAD + ':' + str(SOURCE)]) == before
blob = native_call('source-blob', ['git', 'rev-parse', HEAD + ':' + str(SOURCE)]).decode().strip()
prefix, nodes, tail = oracle.split(before)
assert subject.nodes(before) == (prefix, nodes), 'independent complete source boundaries'
selected, rendered, spans = [], {}, {}
for key, body in nodes.items():
    assert re.fullmatch(re.escape(TREE) + r'(?:\.[0-9]+)*', key)
    candidate = body
    values = subject.fields(body)
    if (re.fullmatch(rb'  Status: `(done|completed|closed|superseded)`\n', values.get('Status', b''))
            and b'  Narrative:' not in body and b'  Narrative epoch:' not in body):
        span = oracle.verification_span(body)
        value = values.get('Verification')
        if span is not None and value:
            assert body[span[0]:span[1]] == value and body.count(value) == 1, 'same unique field interval'
            candidate = body.replace(value, b'', 1) + subject.epoch_pointer(TREE, key, OWNER)
            if len(candidate) < len(body):
                subject.compact_epoch(body, TREE, key, OWNER)  # Existing v1 source preconditions.
                selected.append(key)
                spans[key] = dict(start=span[0], end=span[1], sha256=sha(value), bytes=len(value))
            else:
                candidate = body
    rendered[key] = candidate
assert selected, 'profitable closed Verification fields required'
after = prefix + b''.join(rendered.values()) + tail
proof = oracle.verify(before, after, TREE, OWNER, selected)
assert proof['renewed_bytes'] > 4096, 'need meaningful actual capacity before mutation'
for label, body in [('source', before), ('proposal', after)]:
    (BASE / (label + '.md.gz')).write_bytes(gzip.compress(body, mtime=0))
row = dict(version=1, epoch=OWNER, tree=TREE, source_commit=HEAD, source_path=str(SOURCE), source_blob=blob,
           sha256=sha(before), bytes=len(before), lines=before.count(b'\n'), selected=sorted(selected))
manifest = subject.canonical(row)
assert len(manifest) <= 65536
(BASE / 'proposal-manifest.json').write_bytes(manifest)

controls = []


def refuses(label, candidate):
    try:
        oracle.verify(before, candidate, TREE, OWNER, selected)
    except AssertionError as error:
        controls.append(dict(control=label, refusal=str(error)))
    else:
        raise AssertionError('surviving preservation control: ' + label)


first = selected[0]
generic = prefix + b''.join(subject.compact_epoch(body, TREE, key, OWNER) if key in selected else body
                            for key, body in nodes.items()) + tail
refuses('actual generic projector drops operative fields', generic)
assert b'  Scope:' in nodes[first] and b'  Reading evidence:' in nodes[first]
for label, old, new in [('Scope', b'  Scope:', b'  Scope: CHANGED'),
                       ('reading evidence', b'  Reading evidence:', b'  Reading evidence: CHANGED'),
                       ('Goal', b'  Goal:', b'  Goal: CHANGED')]:
    changed = rendered[first].replace(old, new, 1)
    assert changed != rendered[first]
    refuses(label, after.replace(rendered[first], changed, 1))
open_key = next(key for key in nodes if key not in selected)
refuses('open/unselected body', after.replace(nodes[open_key], nodes[open_key] + b'  Unexpected: changed\n', 1))
refuses('missing epoch pointer', after.replace(subject.epoch_pointer(TREE, first, OWNER), b'', 1))
refuses('missing selected ID', after.replace(rendered[first], b'', 1))
refuses('complete prefix', b'CHANGED\n' + after)
refuses('complete frontier/tail', after + b'CHANGED\n')
save('controls.json', dict(result='PASS', controls=controls))

# All retained epoch inputs are present. Git transport stays at the actual root,
# independently of the relocated filesystem used by the unmodified validator.
WORK.mkdir()
for path in task_inputs + epochs:
    target = WORK / path
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(path, target)
assert len(list((WORK / 'docs/history/task-narrative-epochs').glob('*.json'))) == len(epochs)
calls = []


def captured_git(*args):
    label = 'fixture-git-' + str(len(calls)).zfill(4)
    calls.append(dict(label=label, args=list(args)))
    return native_call(label, ['git', *args])


real_root, real_git = subject.ROOT, subject.git
try:
    subject.ROOT, subject.git = ROOT / WORK, captured_git
    previous = subject.verify_epochs()
    (WORK / SOURCE).write_bytes(after)
    epoch_file = WORK / subject.epoch_path(OWNER)
    assert not epoch_file.exists()
    epoch_file.write_bytes(manifest)
    current = subject.verify_epochs()
    assert current == previous + len(selected), 'complete native registry delta'
    native_row, source = subject.epoch_source(OWNER)
    assert native_row == row and source == before, 'unmodified native v1 source reader'
    assert subject.current(TREE) == subject.nodes(after)[1], 'native current task data'
finally:
    subject.ROOT, subject.git = real_root, real_git
assert SOURCE.read_bytes() == before and stat.S_IMODE(SOURCE.stat().st_mode) == identities[str(SOURCE)]['mode'], 'source unchanged'
assert not Path(subject.epoch_path(OWNER)).exists(), 'no real manifest before admission'
save('qualification.json', dict(result='PASS', owner=OWNER, activation=HEAD, tree=TREE, source_path=str(SOURCE),
                                source_blob=blob, source_sha256=sha(before), source_mode=identities[str(SOURCE)]['mode'],
                                proposal_sha256=sha(after), manifest_sha256=sha(manifest), selected=selected, spans=spans,
                                proof=proof, controls=len(controls), native_before=previous, native_after=current,
                                fixture_git_calls=calls, seeded_epochs=len(epochs), seeded_task_inputs=len(task_inputs),
                                source_mutated=False, shared_tool_changed=False))
print(json.dumps(dict(result='PASS', **proof, controls=len(controls), seeded_epochs=len(epochs),
                      native_before=previous, native_after=current, real_source_unchanged=True)), flush=True)
