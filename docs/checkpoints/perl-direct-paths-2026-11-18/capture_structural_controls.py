"""Capture authored inert specimens and a real changed-source RED."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'controls-before.tar.gz').exists()
marker = Path('.linkedspec-data/direct-open-inventory-7f7f263e.marker')
assert not marker.exists(), 'inert control marker must be absent'
specimens = [
    dict(id='literal', source="my $path = 'tests/input.json';\nopen my $fh, '<:raw', $path or die $!;\n", declarations=1, roles=['unresolved-file-input-operand']),
    dict(id='constructor', source="my $root = 'tests';\nmy $path = File::Spec->catfile($root, 'input.json');\nopen(my $fh, '<', $path);\n", declarations=2, roles=['unresolved-file-input-operand']),
    dict(id='boolean-boundary', source="open my $fh, '<', '0' || 'fallback.json';\n", declarations=0, roles=['literal-input-declaration']),
    dict(id='word-list', source="my $path = File::Spec->catfile(qw(t fixtures x.json));\nopen my $fh, '<', $path;\n", declarations=1, roles=['unresolved-file-input-operand']),
    dict(id='shadow', source="my $path = 'outer.json';\n{ my $path = 'inner.json'; open my $fh, '<', $path; }\n", declarations=2, roles=['unresolved-file-input-operand']),
    dict(id='write', source="my $path = 'input.json';\n$path = 'changed.json';\nopen my $fh, '<', $path;\n", declarations=1, roles=['unresolved-file-input-operand']),
    dict(id='scheduled', source="BEGIN { open my $fh, '>', '" + str(marker) + "'; print $fh 'must stay inert'; }\n", declarations=0, roles=['literal-output-declaration']),
    dict(id='heredoc', source="my $code = <<'PAYLOAD';\nopen my $fake, '<', 'inert.json';\nPAYLOAD\nopen my $real, '<', 'tests/input.json';\n", declarations=1, roles=['literal-input-declaration']),
]
(BASE / 'structural-specimens.json').write_text(json.dumps(specimens, indent=2) + '\n')
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'structural_oracle.py', BASE / 'lexer-full.pl', BASE / 'structural-specimens.json',
         BASE / 'source-request.gz', BASE / 'full-stdout.gz', Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
identities = {}
with tarfile.open(BASE / 'controls-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'controls-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')


def run(label, rows):
    request = dict(ppi_version='1.270', documents=[dict(path='specimen:' + row['id'], source=row['source'],
        sha256=hashlib.sha256(row['source'].encode()).hexdigest()) for row in rows])
    raw = json.dumps(request, sort_keys=True, ensure_ascii=False).encode()
    argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'lexer-full.pl')]
    record = dict(argv=argv, cwd='.', stdin_bytes=len(raw), stdin_sha256=hashlib.sha256(raw).hexdigest(), started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(raw, mtime=0))
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, input=raw, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, 'native specimen capture failed'
    return json.loads(child.stdout)


import structural_oracle as oracle
output = run('specimens', specimens)
oracle.verify_specimens(output, specimens)
assert not marker.exists(), 'inspected scheduled program executed'
changed = [dict(row) for row in specimens]
changed[1]['source'] = changed[1]['source'].replace("'tests'", "'changed'", 1)
wrong = run('changed-source', changed)
# Keep the actual changed-source identity valid; the authored semantic source
# expectation for the constructor root must still distinguish the mutation.
expected = [dict(row) for row in specimens]
expected[1]['source'] = changed[1]['source']
try:
    oracle.verify_specimens(wrong, expected)
except AssertionError as error:
    assert str(error) == 'constructor root literal'
else:
    raise AssertionError('changed source survived the independent oracle')
corpus = json.loads(gzip.decompress((BASE / 'full-stdout.gz').read_bytes()))
request = json.loads(gzip.decompress((BASE / 'source-request.gz').read_bytes()))
positions = oracle.verify_positions(corpus, request['documents'])
(BASE / 'structural-controls.json').write_text(json.dumps(dict(result='PASS', specimens=len(specimens),
    changed_source='RED: constructor root literal at both native exits0', checked_leaf_source_spans=positions,
    scheduled_marker_absent=not marker.exists(), limits='PPI source structure only; no finite path, evaluated argument, callee, reached IO or native-input admission.'), indent=2) + '\n')
print('Authored structural specimens, changed-source RED and source-span checks PASS.')
