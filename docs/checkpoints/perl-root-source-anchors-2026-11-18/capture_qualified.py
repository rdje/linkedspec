"""One-shot parser-only capture; recovery never runs this writer."""
from datetime import datetime, timezone
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-direct-paths-2026-11-18')
CLOSED = Path('docs/checkpoints/perl-closed-path-expressions-2026-11-18')
HEAD = 'da7db44740b3ccef5b4a2394a95843281b7b2fa6'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'qualified-before.tar.gz').exists(), 'one-shot capture'
inputs = [BASE / name for name in ('capture_qualified.py', 'anchors_qualified.pl', 'model_qualified.py', 'oracle_qualified.py', 'review_qualified.py', 'specimens_qualified.json', 'qualify.py', 'diagnose.pl')]
inputs += [PRIOR / name for name in ('source-request.gz', 'source-inputs.json', 'full-stdout.gz')]
inputs += [CLOSED / name for name in ('corpus-analysis.json.gz', 'target-identities.json')]
inputs += [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh', 'tools/project_data_env.sh')]
ids = {}
with tarfile.open(BASE / 'qualified-before.tar.gz', 'x:gz') as archive:
    for path in inputs:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

# Actual owned instruments and logical source inputs are retained before use.
import model_qualified as model
import oracle_qualified as oracle


def packed(name, body):
    (BASE / name).write_bytes(gzip.compress(body, mtime=0))


def run(label, supplied):
    label = 'qualified-' + label
    argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'anchors_qualified.pl')]
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(command, indent=2) + '\n')
    packed(label + '-stdin.gz', json.dumps(supplied, ensure_ascii=False).encode())
    child = subprocess.run(argv, input=gzip.decompress((BASE / (label + '-stdin.gz')).read_bytes()), capture_output=True)
    for channel in ('stdout', 'stderr'):
        packed(label + '-' + channel + '.gz', getattr(child, channel))
    command.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(command, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' parser refused; complete channels retained'
    return json.loads(child.stdout)


request = json.loads(gzip.decompress((PRIOR / 'source-request.gz').read_bytes()))
inherited = json.loads(gzip.decompress((PRIOR / 'full-stdout.gz').read_bytes()))
closed = json.loads(gzip.decompress((CLOSED / 'corpus-analysis.json.gz').read_bytes()))
refs = json.loads((PRIOR / 'source-inputs.json').read_bytes())
for row in request['documents']:
    path = Path(row['path'])
    assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
    assert path.read_bytes() == row['source'].encode() and stat.S_IMODE(path.stat().st_mode) == refs[row['path']]['mode'], 'activation-exact source'
native = run('corpus', request)
oracle.validate_source(request, native)
analysis = model.derive(request, native, inherited, closed)
packed('qualified-analysis.json.gz', json.dumps(analysis, sort_keys=True, ensure_ascii=False).encode())
specimens = json.loads((BASE / 'specimens_qualified.json').read_bytes())
specimen_request = dict(ppi_version='1.270', documents=[dict(path='specimen:' + row['id'], source=row['source'], sha256=hashlib.sha256(row['source'].encode()).hexdigest()) for row in specimens])
specimen_native = run('specimens', specimen_request)
oracle.validate_source(specimen_request, specimen_native)
oracle.validate_specimens(specimens, specimen_native)
oracle.validate_heredoc(specimen_native, specimens)
changed = copy.deepcopy(specimen_request)
changed['documents'][0]['source'] = changed['documents'][0]['source'].replace("my $root = 'inner'", "my $leaf = 'inner'", 1)
changed['documents'][0]['sha256'] = hashlib.sha256(changed['documents'][0]['source'].encode()).hexdigest()
changed_native = run('changed', changed)
oracle.validate_source(changed, changed_native)
try:
    oracle.validate_specimens(specimens, changed_native)
except AssertionError as error:
    assert str(error) == 'authored symbol counts'
else:
    raise AssertionError('real changed source survived old authored oracle')
print('Static source capture and authored/source-change controls PASS; application files were never executed.')
