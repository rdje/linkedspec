"""Retain and exercise the closed-expression source model exactly once."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path, PurePosixPath
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
PRIOR = Path('docs/checkpoints/perl-direct-paths-2026-11-18')
HEAD = 'b248ad01041bd09dd2bd777850b4b6a4bc14acf0'
MARKER = Path('.linkedspec-data/closed-path-expression.marker')
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'before.tar.gz').exists() and not MARKER.exists(), 'one-shot capture and inert marker'
paths = [Path(__file__).relative_to(ROOT), BASE / 'model.py', BASE / 'oracle.py', BASE / 'specimens.json',
         BASE / 'constructor_probe.pl', PRIOR / 'lexer-full.pl', PRIOR / 'source-request.gz',
         PRIOR / 'source-inputs.json', PRIOR / 'full-stdout.gz',
         Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
identities = {}
with tarfile.open(BASE / 'before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(),
                                     mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'before-identities.json').write_text(json.dumps(identities, sort_keys=True, indent=2) + '\n')

import model
import oracle


def write_json(name, data):
    (BASE / name).write_text(json.dumps(data, sort_keys=True, indent=2) + '\n')


def packed(name, body):
    (BASE / name).write_bytes(gzip.compress(body, mtime=0))


def run(label, argv, supplied=None):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    write_json(label + '-command.json', record)
    if supplied is not None:
        packed(label + '-stdin.gz', supplied)
    child = subprocess.run(argv, input=supplied, capture_output=True)
    for channel in ('stdout', 'stderr'):
        packed(label + '-' + channel + '.gz', getattr(child, channel))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    write_json(label + '-result.json', record)
    assert child.returncode == 0 and not child.stderr, label + ' native refusal; full channels retained'
    return child.stdout


PREFIX = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=']
run('public-docs', PREFIX + ['perldoc', '-u', 'File::Spec'])
request = json.loads(gzip.decompress((PRIOR / 'source-request.gz').read_bytes()))
corpus = json.loads(gzip.decompress((PRIOR / 'full-stdout.gz').read_bytes()))
refs = json.loads((PRIOR / 'source-inputs.json').read_bytes())
assert len(corpus['documents']) == len(request['documents']) == len(refs) == 159
source_rows = {}
for supplied, observed in zip(request['documents'], corpus['documents']):
    path = Path(supplied['path'])
    body = supplied['source'].encode()
    assert path.as_posix() == observed['path'] and hashlib.sha256(body).hexdigest() == observed['source_sha256']
    assert not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
    assert path.read_bytes() == body and stat.S_IMODE(path.stat().st_mode) == refs[str(path)]['mode']
    tree = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', str(path)])
    metadata, name = tree[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert kind == b'blob' and name.decode() == str(path) and blob.decode() == refs[str(path)]['blob']
    assert int(mode, 8) & 0o777 == refs[str(path)]['mode']
    source_rows[str(path)] = dict(revision=HEAD, blob=blob.decode(), mode=int(mode, 8) & 0o777,
                                 bytes=len(body), sha256=hashlib.sha256(body).hexdigest())
write_json('source-identities.json', source_rows)


def analyze(label, observed):
    preflight = model.derive(observed)
    wanted = preflight['constructor_requests']
    native = json.loads(run(label + '-constructors', PREFIX + ['perl', str(BASE / 'constructor_probe.pl')],
                            json.dumps(dict(requests=wanted)).encode()))
    assert [row['request'] for row in native['results']] == wanted, 'exact constructor request population'
    mapping = {model.request_key(row['request']): row['value'] for row in native['results']}
    assert len(mapping) == len(wanted) and all(type(item) is str for item in mapping.values())
    result = model.derive(observed, mapping)
    assert result['constructor_requests'] == wanted
    packed(label + '-analysis.json.gz', json.dumps(result, sort_keys=True, ensure_ascii=False).encode())
    return result


analysis = analyze('corpus', corpus)
specimens = json.loads((BASE / 'specimens.json').read_bytes())


def parse_specimens(label, examples):
    supplied = dict(ppi_version='1.270', documents=[dict(path='specimen:' + row['id'], source=row['source'],
                    sha256=hashlib.sha256(row['source'].encode()).hexdigest()) for row in examples])
    observed = json.loads(run(label + '-ppi', PREFIX + ['perl', str(PRIOR / 'lexer-full.pl')], json.dumps(supplied).encode()))
    assert all(doc['roundtrip'] and not doc['unknown_tokens'] for doc in observed['documents'])
    return analyze(label, observed)


specimen_analysis = parse_specimens('specimens', specimens)
oracle.verify_specimens(specimen_analysis, specimens)
changed = [dict(row) for row in specimens]
changed[2]['source'] = changed[2]['source'].replace("'tests'", "'changed'", 1)
changed_analysis = parse_specimens('changed', changed)
try:
    oracle.verify_specimens(changed_analysis, changed)
except AssertionError as error:
    assert str(error) == 'authored direct values'
else:
    raise AssertionError('actual changed-source control survived')
assert not MARKER.exists(), 'inspected scheduled source executed'

# Retain candidate bytes only after a literal repository-file lookup under an
# explicit repository-CWD assumption. Variable spellings remain unbound.
lookups = []
for doc in analysis['documents']:
    original = next(row for row in corpus['documents'] if row['path'] == doc['path'])
    for row in doc['sites']:
        syntax = row['direct']
        if syntax and syntax.get('model_value') is not None and syntax.get('mode', '').startswith('<'):
            lookups.append(dict(source=doc['path'], site_index=row['index'], kind='direct-expression', value=syntax['model_value']))
    for row in doc['declaration_candidates']:
        if row.get('model_value') is None:
            continue
        reads = [index for index in row['matching_site_indices'] if original['sites'][index].get('mode', '').startswith('<')]
        if reads:
            lookups.append(dict(source=doc['path'], declaration_index=row['index'], site_indices=reads,
                                kind='unqualified-initializer-candidate', value=row['model_value']))
targets = {}
(BASE / 'targets').mkdir()
for lookup in lookups:
    spelling = lookup['value']
    if spelling in targets:
        continue
    path = PurePosixPath(spelling)
    row = dict(assumption='repository working directory; binding/root/phase not admitted')
    if not spelling or path.is_absolute() or '..' in path.parts or path.as_posix() != spelling:
        row['status'] = 'unqualified-relative-spelling'
    else:
        tree = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', spelling])
        if not tree or b' blob ' not in tree.split(b'\t', 1)[0]:
            row['status'] = 'not-a-retained-first-party-blob'
        else:
            metadata, name = tree[:-1].split(b'\t')
            mode, kind, blob = metadata.split()
            current = Path(spelling)
            assert name.decode() == spelling and kind == b'blob'
            assert all(not Path(*current.parts[:index]).is_symlink() for index in range(1, len(current.parts) + 1))
            assert current.is_file() and current.stat().st_dev == ROOT.stat().st_dev
            body = current.read_bytes()
            packet = 'targets/' + hashlib.sha256(spelling.encode()).hexdigest() + '.gz'
            packed(packet, body)
            assert subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()]) == body, 'exact target Git bytes'
            assert stat.S_IMODE(current.stat().st_mode) == int(mode, 8) & 0o777
            row.update(status='retained-conditional-target', path=spelling, revision=HEAD, blob=blob.decode(),
                       mode=int(mode, 8) & 0o777, bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), packet=packet)
    targets[spelling] = row
write_json('target-lookups.json', lookups)
write_json('target-identities.json', targets)
summary = dict(result='PASS', sources=len(analysis['documents']), sites=sum(len(doc['sites']) for doc in analysis['documents']),
               direct_open_records=sum(row['direct'] is not None for doc in analysis['documents'] for row in doc['sites']),
               direct_closed=sum(row['direct'] is not None and row['direct'].get('model_value') is not None
                                 for doc in analysis['documents'] for row in doc['sites']),
               declaration_candidates=sum(len(doc['declaration_candidates']) for doc in analysis['documents']),
               closed_initializer_candidates=sum(row.get('model_value') is not None for doc in analysis['documents'] for row in doc['declaration_candidates']),
               constructor_requests=len(analysis['constructor_requests']), target_lookups=len(lookups),
               retained_conditional_targets=sum(row['status'] == 'retained-conditional-target' for row in targets.values()),
               specimens=len(specimens), actual_changed_source='RED at native exits0', scheduled_marker='absent',
               limits='Source models and conditional candidate targets only; no binding/root/callee/application-value/reached-IO or native/registration admission.')
write_json('capture-summary.json', summary)
print(json.dumps(summary, sort_keys=True))
