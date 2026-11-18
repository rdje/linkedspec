"""Capture the full source structure without interpreting inspected programs."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-read-helper-sites-2026-11-17')
assert not (BASE / 'structure-before.tar.gz').exists(), 'one-shot structural capture'
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'prepare_lexer.py', BASE / 'lexer.pl', BASE / 'source-request.gz',
         BASE / 'source-inputs.json', BASE / 'lexer-extension.diff', PRIOR / 'qualified-corpus-stdout.gz',
         Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh'), Path('tools/run_python_project_data.sh')]
identities = {}
with tarfile.open(BASE / 'structure-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'structure-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
request = gzip.decompress((BASE / 'source-request.gz').read_bytes())
argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'lexer.pl')]
command = dict(argv=argv, cwd='.', stdin_bytes=len(request), stdin_sha256=hashlib.sha256(request).hexdigest(),
               started_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'structure-command.json').write_text(json.dumps(command, indent=2) + '\n')
child = subprocess.run(argv, input=request, capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('structure-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
command.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'structure-result.json').write_text(json.dumps(command, indent=2) + '\n')
assert child.returncode == 0 and not child.stderr, 'native structure capture failed; actual channels retained'
observed = json.loads(child.stdout)
baseline = json.loads(gzip.decompress((PRIOR / 'qualified-corpus-stdout.gz').read_bytes()))
assert observed['ppi_version'] == baseline['ppi_version'] == '1.270'
assert len(observed['documents']) == len(baseline['documents']) == 159
for actual, old in zip(observed['documents'], baseline['documents']):
    assert actual['roundtrip'] and not actual['unknown_tokens']
    reduced = {key: value for key, value in actual.items() if key != 'path_declarations'}
    reduced['sites'] = [{key: value for key, value in site.items() if not key.startswith('path_')} for site in actual['sites']]
    assert reduced == old, 'every inherited source/site/helper field must stay exact'
summary = dict(result='PASS', documents=159, sites=sum(len(doc['sites']) for doc in observed['documents']),
               open_operand_trees=sum('path_operand_parts' in site for doc in observed['documents'] for site in doc['sites']),
               variable_declarations=sum(len(doc['path_declarations']) for doc in observed['documents']),
               unchanged='Every inherited source/site/helper field, source digest, roundtrip and unknown-token result.',
               limits='Source structure only. No finite-value or target qualification, callee/phase resolution, inspected-program execution or native-input admission.')
assert summary['sites'] == 322 and summary['open_operand_trees'] == 192
(BASE / 'structure-summary.json').write_text(json.dumps(summary, indent=2, sort_keys=True) + '\n')
print(json.dumps(summary, sort_keys=True))
