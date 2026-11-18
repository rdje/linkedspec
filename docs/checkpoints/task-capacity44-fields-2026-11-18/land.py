"""Guarded/resumable publication of the qualified v1 task-data epoch."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tarfile
import tempfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1', LC_ALL='C')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def save(name, value):
    with (BASE / name).open('x') as stream:
        stream.write(json.dumps(value, sort_keys=True, indent=2) + '\n')


def run(label, argv):
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    child = subprocess.run(argv, cwd=ROOT, env=ENV, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    save(label + '-result.json', dict(command, exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat()))
    assert child.returncode == 0 and not child.stderr, 'native landing refusal: ' + label
    return child.stdout


q = json.loads((BASE / 'qualification.json').read_bytes())
assert q['owner'] == 'TYPE-REFERENCE-BOOK.1.2.23.4.44.0' and q['tree'] == 'CONFORMANCE-SOURCE-READING'
assert q['source_path'] == 'docs/tasks/CONFORMANCE-SOURCE-READING.md'
assert q['activation'] == '121a3730a1df8f1a664ee52d07c5ab326b41bcc5'
assert q['result'] == 'PASS' and q['source_mutated'] is False and q['shared_tool_changed'] is False
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], env=ENV, text=True).strip() == q['activation']
before = gzip.decompress((BASE / 'source.md.gz').read_bytes())
after = gzip.decompress((BASE / 'proposal.md.gz').read_bytes())
manifest = (BASE / 'proposal-manifest.json').read_bytes()
assert sha(before) == q['source_sha256'] and sha(after) == q['proposal_sha256'] and sha(manifest) == q['manifest_sha256']
expected_manifest = dict(version=1, epoch=q['owner'], tree=q['tree'], source_commit=q['activation'],
                         source_path=q['source_path'], source_blob=q['source_blob'], sha256=sha(before),
                         bytes=len(before), lines=before.count(b'\n'), selected=sorted(q['selected']))
assert json.loads(manifest) == expected_manifest
frozen = json.loads((BASE / 'before-input-identities.json').read_bytes())
for path in ('tools/task_narrative.py', str(BASE / 'oracle.py')):
    assert sha(Path(path).read_bytes()) == frozen[path]['sha256'], 'qualification instrument changed'
import oracle
oracle.verify(before, after, q['tree'], q['owner'], q['selected'])
sys.path.insert(0, 'tools')
import task_narrative as subject

source = subject.epoch_local_file(q['source_path'])
target = subject.epoch_local_file(subject.epoch_path(q['owner']), allow_missing=True)
assert not Path('docs/tasks', q['tree'] + '.index.jsonl').exists()
journal = BASE / 'landing-journal.jsonl'
if not journal.exists():
    assert source.read_bytes() == before and not target.exists(), 'exact initial real namespace'
    inputs = list(BASE.glob('*.py')) + [BASE / name for name in
             ('PLAN.md', 'qualification.json', 'controls.json', 'source.md.gz', 'proposal.md.gz', 'proposal-manifest.json')]
    inputs += [Path(q['source_path']), Path('tools/task_narrative.py'), Path('tools/read_task_narrative.py'),
               Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
    identities = {}
    with tarfile.open(BASE / 'landing-inputs.tar.gz', 'x:gz') as archive:
        for path in sorted(set(inputs)):
            assert not path.is_symlink() and path.is_file() and path.stat().st_dev == ROOT.stat().st_dev
            body = path.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=sha(body), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    save('landing-input-identities.json', identities)
    with journal.open('x') as stream:
        stream.write(json.dumps(dict(phase='qualified', source_sha256=q['source_sha256'],
                                      proposal_sha256=q['proposal_sha256'], manifest_sha256=q['manifest_sha256'])) + '\n')
else:
    rows = [json.loads(line) for line in journal.read_text().splitlines()]
    assert rows[0] == dict(phase='qualified', source_sha256=q['source_sha256'],
                           proposal_sha256=q['proposal_sha256'], manifest_sha256=q['manifest_sha256'])


def phase(name):
    with journal.open('a') as stream:
        stream.write(json.dumps(dict(phase=name, utc=datetime.now(timezone.utc).isoformat())) + '\n')


assert stat.S_IMODE(source.stat().st_mode) == q['source_mode']
if target.exists():
    assert target.read_bytes() == manifest, 'unexpected real manifest'
else:
    assert source.read_bytes() == before, 'source must precede new manifest'
    with target.open('xb') as stream:
        stream.write(manifest)
    phase('manifest')
if source.read_bytes() == before:
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(dir=source.parent, prefix='.capacity44-', delete=False) as stream:
            temporary = Path(stream.name)
            os.fchmod(stream.fileno(), q['source_mode'])
            stream.write(after)
        assert source.read_bytes() == before and target.read_bytes() == manifest, 'publication inputs moved'
        os.replace(temporary, source)
        temporary = None
    finally:
        if temporary is not None:
            temporary.unlink()
    phase('source')
else:
    assert source.read_bytes() == after, 'unexpected real source'
assert source.read_bytes() == after and target.read_bytes() == manifest

# Existing receipts may be reused only after exact successful output recovery.
def query(label, argv, expected):
    result_path = BASE / (label + '-result.json')
    if result_path.exists():
        result = json.loads(result_path.read_bytes())
        assert result['exit'] == 0 and result['argv'] == argv
        output = gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes())
        assert not gzip.decompress((BASE / (label + '-stderr.gz')).read_bytes())
    else:
        output = run(label, argv)
    assert output == expected, 'exact public original-source query'


argv = ['bash', 'tools/run_python_project_data.sh', 'tools/read_task_narrative.py',
        '--tree', q['tree'], '--epoch', q['owner']]
query('query-all', argv + ['--all'], before)
old_nodes = oracle.split(before)[1]
for index, key in enumerate(q['selected']):
    query('query-' + str(index).zfill(3), argv + ['--id', key], old_nodes[key])
if not (BASE / 'metadata-result.json').exists():
    run('metadata', ['bash', 'tools/run_python_project_data.sh', 'tools/check_task_narrative.py'])
else:
    assert json.loads((BASE / 'metadata-result.json').read_bytes())['exit'] == 0
assert subject.epoch_source(q['owner'])[1] == before
assert source.read_bytes() == after and target.read_bytes() == manifest
phase('verified')
if not (BASE / 'landing-result.json').exists():
    save('landing-result.json', dict(result='PASS', source_sha256=sha(source.read_bytes()),
                                     manifest_sha256=sha(target.read_bytes()), source_mode=stat.S_IMODE(source.stat().st_mode),
                                     queries=len(q['selected']) + 1, selected=len(q['selected']), shared_tool_changed=False))
print(json.dumps(dict(result='PASS', selected=len(q['selected']), queries=len(q['selected']) + 1,
                      renewed_bytes=q['proof']['renewed_bytes'])), flush=True)
