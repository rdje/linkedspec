"""Retain full statement trees alongside the inherited bounded operand view."""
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
assert not (BASE / 'full-before.tar.gz').exists(), 'one-shot full statement capture'
original = (BASE / 'lexer.pl').read_text()
old = '            statement => ref($statement) ? $statement->content : undef, context => context($token), %$shape};'
new = '''            statement => ref($statement) ? $statement->content : undef,
            path_full_statement_parts => ref($statement) ? [map { path_snapshot_node($_) } $statement->schildren] : undef,
            path_full_statement_location => ref($statement) ? source_position($statement) : undef,
            context => context($token), %$shape};'''
assert original.count(old) == 1
extended = original.replace(old, new, 1)
target = BASE / 'lexer-full.pl'
assert not target.exists()
target.write_text(extended)
(BASE / 'full-statement-extension.diff').write_text(''.join(difflib.unified_diff(original.splitlines(True), extended.splitlines(True),
    fromfile=str(BASE / 'lexer.pl'), tofile=str(target), n=0)))
paths = [Path(__file__).relative_to(Path.cwd()), target, BASE / 'lexer.pl', BASE / 'full-statement-extension.diff',
         BASE / 'source-request.gz', BASE / 'source-inputs.json', BASE / 'structure-stdout.gz',
         Path('tools/project_data_run.sh'), Path('tools/project_data_env.sh')]
identities = {}
with tarfile.open(BASE / 'full-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'full-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
request = gzip.decompress((BASE / 'source-request.gz').read_bytes())
argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(target)]
record = dict(argv=argv, cwd='.', stdin_bytes=len(request), stdin_sha256=hashlib.sha256(request).hexdigest(),
              started_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'full-command.json').write_text(json.dumps(record, indent=2) + '\n')
child = subprocess.run(argv, input=request, capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('full-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'full-result.json').write_text(json.dumps(record, indent=2) + '\n')
assert child.returncode == 0 and not child.stderr, 'native full capture failed; channels retained'
observed = json.loads(child.stdout)
prior = json.loads(gzip.decompress((BASE / 'structure-stdout.gz').read_bytes()))
for actual, before in zip(observed['documents'], prior['documents']):
    reduced = dict(actual)
    reduced['sites'] = [{key: value for key, value in site.items() if not key.startswith('path_full_statement_')} for site in actual['sites']]
    assert reduced == before, 'first structural observations must remain exact'
    assert all(site['path_full_statement_parts'] is not None for site in actual['sites'])
summary = dict(result='PASS', documents=len(observed['documents']), full_statement_trees=sum(len(doc['sites']) for doc in observed['documents']),
               open_operand_trees=sum('path_operand_parts' in site for doc in observed['documents'] for site in doc['sites']),
               variable_declarations=sum(len(doc['path_declarations']) for doc in observed['documents']),
               limits='Full PPI structure plus the separate inherited bounded operand projection. Neither is evaluated argument, path, callee or reached-IO proof.')
assert (summary['documents'], summary['full_statement_trees'], summary['open_operand_trees'], summary['variable_declarations']) == (159, 322, 192, 10128)
(BASE / 'full-summary.json').write_text(json.dumps(summary, indent=2, sort_keys=True) + '\n')
print(json.dumps(summary, sort_keys=True))
