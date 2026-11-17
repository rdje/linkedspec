"""One-shot static probe; no inspected program is compiled or executed."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = '48daa024ba9b51ca45dec54499f3a377d34bfd3a'
PRIOR = Path('docs/checkpoints/perl-nonadjacent-literals-2026-11-17')
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'probe-before.tar.gz').exists(), 'capture is one-shot'


def identity(path):
    body = path.read_bytes()
    assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
    return dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))


names = [str(PRIOR / n) for n in ('probe-stdin.gz', 'sources.json')]
names += ['docs/checkpoints/perl-other-io-2026-11-17/commands/corpus-stdout.gz',
    'tools/project_data_run.sh', 'tools/project_data_env.sh', 'tools/run_python_project_data.sh', 'tools/host_ram_usage.sh']
records = {}
for name in names:
    row = identity(Path(name))
    assert subprocess.check_output(['git', 'show', HEAD + ':' + name]) == Path(name).read_bytes()
    records[name] = dict(row, revision=HEAD, blob=subprocess.check_output(['git', 'rev-parse', HEAD + ':' + name], text=True).strip())
(BASE / 'git-inputs.json').write_text(json.dumps(records, indent=2, sort_keys=True) + '\n')
paths = sorted(BASE.glob('*.py')) + sorted(BASE.glob('*.pl')) + [BASE / 'git-inputs.json', Path('MEMORY.md'), Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')]
with tarfile.open(BASE / 'probe-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'probe-before-identities.json').write_text(json.dumps({str(p): identity(p) for p in paths}, indent=2, sort_keys=True) + '\n')
data = gzip.decompress((PRIOR / 'probe-stdin.gz').read_bytes())
request = json.loads(data)
identities = json.loads((PRIOR / 'sources.json').read_bytes())
assert len(request['documents']) == len(identities) == 159
for row in request['documents']:
    body = row['source'].encode()
    assert row['sha256'] == identities[row['path']]['sha256'] == hashlib.sha256(body).hexdigest()
    assert identity(Path(row['path'])) == identities[row['path']]
    assert Path(row['path']).read_bytes() == body
ram = subprocess.run(['bash', 'tools/host_ram_usage.sh'], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
(BASE / 'probe-memory-stdout.gz').write_bytes(gzip.compress(ram.stdout, mtime=0))
(BASE / 'probe-memory-stderr.gz').write_bytes(gzip.compress(ram.stderr, mtime=0))
assert ram.returncode == 0 and not ram.stderr and int(ram.stdout) < 80, 'defer source job until sufficient host headroom'
argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'lexer.pl')]
(BASE / 'probe-command.json').write_text(json.dumps(dict(argv=argv, cwd='.', stdin_bytes=len(data), stdin_sha256=hashlib.sha256(data).hexdigest(), retained_stdin=str(PRIOR / 'probe-stdin.gz')), indent=2) + '\n')
child = subprocess.run(argv, input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
for channel in ('stdout', 'stderr'):
    (BASE / ('probe-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
(BASE / 'probe-exit.txt').write_text(str(child.returncode) + '\n')
assert child.returncode == 0 and not child.stderr, child.stderr.decode()
observed = json.loads(child.stdout)
assert all(d['roundtrip'] and not d['unknown_tokens'] for d in observed['documents'])
rows = []
for document in observed['documents']:
    by_location = {tuple(sub['location']): sub for sub in document['subroutines']}
    selected = {}
    for site in document['sites']:
        if site['role'] not in ('literal-input-declaration', 'unresolved-file-input-operand'):
            continue
        named = site['context']['named_sub']
        if named:
            key = tuple(named['location'])
            selected.setdefault(key, []).append(dict(location=site['location'], operand=site.get('operand'), role=site['role'], anonymous=site['context']['anonymous_before_named']))
    for key, sites in selected.items():
        sub = by_location[key]
        rows.append(dict(parent=document['path'], name=sub['name'], location=sub['location'], sites=sites,
            first_statements=[s['content'][:260] for s in sub['body_statements'][:3]]))
(BASE / 'helper-candidates.json').write_text(json.dumps(rows, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(documents=len(observed['documents']), sites=sum(len(d['sites']) for d in observed['documents']),
    named_subs=sum(len(d['subroutines']) for d in observed['documents']), vocabulary=observed['helper_tail_vocabulary'],
    candidate_definitions=len(rows), sample=rows[:14], helper_words=sum(len(d['helper_words']) for d in observed['documents'])), sort_keys=True))
