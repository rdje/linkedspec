"""Qualify PPI's argument-list Variable-family node without rewriting originals."""
from datetime import datetime, timezone
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'qualified-controls-before.tar.gz').exists()
old = (BASE / 'structural_oracle.py').read_text()
marker = "            assert site['path_previous_peer']['location'] == [2, 1, 1], 'constructor declaration peer'"
extra = '''
            argument = doc['path_declarations'][2]
            assert argument['class'] == 'PPI::Statement::Variable' and argument['container'] == {'class': 'PPI::Structure::List', 'location': [3, 5, 5]}, 'argument variable container'
            assert argument['location'] == [3, 6, 6] and argument['content'] == "my $fh, '<', $path", 'argument variable source'
'''
assert old.count(marker) == 1
new = old.replace(marker, marker + extra.rstrip(), 1)
target = BASE / 'structural_oracle_qualified.py'
assert not target.exists()
target.write_text(new)
original_specimens = json.loads((BASE / 'structural-specimens.json').read_bytes())
qualified_specimens = [dict(row) for row in original_specimens]
assert qualified_specimens[1]['id'] == 'constructor' and qualified_specimens[1]['declarations'] == 2
qualified_specimens[1]['declarations'] = 3
(BASE / 'structural-specimens-qualified.json').write_text(json.dumps(qualified_specimens, indent=2) + '\n')
(BASE / 'oracle-qualification.diff').write_text(''.join(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
    fromfile=str(BASE / 'structural_oracle.py'), tofile=str(target), n=0)))
paths = [Path(__file__).relative_to(Path.cwd()), target, BASE / 'structural_oracle.py', BASE / 'structural-specimens.json',
         BASE / 'structural-specimens-qualified.json', BASE / 'oracle-qualification.diff', BASE / 'specimens-stdout.gz',
         BASE / 'lexer-full.pl', BASE / 'source-request.gz', BASE / 'full-stdout.gz']
identities = {}
with tarfile.open(BASE / 'qualified-controls-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-controls-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
import structural_oracle as original_oracle
import structural_oracle_qualified as oracle
observed = json.loads(gzip.decompress((BASE / 'specimens-stdout.gz').read_bytes()))
try:
    original_oracle.verify_specimens(observed, original_specimens)
except AssertionError as error:
    assert str(error) == 'specimen declarations'
else:
    raise AssertionError('original declaration-count refusal disappeared')
oracle.verify_specimens(observed, qualified_specimens)
changed = [dict(row) for row in qualified_specimens]
changed[1]['source'] = changed[1]['source'].replace("'tests'", "'changed'", 1)
request = dict(ppi_version='1.270', documents=[dict(path='specimen:' + row['id'], source=row['source'],
    sha256=hashlib.sha256(row['source'].encode()).hexdigest()) for row in changed])
raw = json.dumps(request, sort_keys=True).encode()
argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'lexer-full.pl')]
record = dict(argv=argv, cwd='.', stdin_bytes=len(raw), stdin_sha256=hashlib.sha256(raw).hexdigest(), started_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'qualified-changed-source-stdin.gz').write_bytes(gzip.compress(raw, mtime=0))
(BASE / 'qualified-changed-source-command.json').write_text(json.dumps(record, indent=2) + '\n')
child = subprocess.run(argv, input=raw, capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('qualified-changed-source-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'qualified-changed-source-result.json').write_text(json.dumps(record, indent=2) + '\n')
assert child.returncode == 0 and not child.stderr
try:
    oracle.verify_specimens(json.loads(child.stdout), changed)
except AssertionError as error:
    assert str(error) == 'constructor root literal'
else:
    raise AssertionError('changed source survived the authored root oracle')
corpus = json.loads(gzip.decompress((BASE / 'full-stdout.gz').read_bytes()))
inputs = json.loads(gzip.decompress((BASE / 'source-request.gz').read_bytes()))
positions = oracle.verify_positions(corpus, inputs['documents'])
marker = Path('.linkedspec-data/direct-open-inventory-7f7f263e.marker')
assert not marker.exists()
result = dict(result='PASS', specimens=8, original_oracle='RED: specimen declarations',
    qualified_oracle='GREEN: includes exact argument-list Variable-family node', changed_source='RED: constructor root literal at both native exits0',
    checked_leaf_source_spans=positions, scheduled_marker_absent=True,
    limits='Source Variable-family nodes, not a census of standalone initializer statements. No finite path/value/callee/phase/native admission.')
(BASE / 'structural-controls-qualified.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
