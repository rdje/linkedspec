"""One-shot diagnostic: inspect source only, never run inspected programs."""
import gzip
import hashlib
import importlib.util
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-other-io-2026-11-17')
HEAD = '193cf737dc4de027728146ab7bbdf7687cf2d0a7'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'probe-before.tar.gz').exists(), 'one-shot capture'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def ident(path):
    data = path.read_bytes()
    assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
    return dict(bytes=len(data), sha256=sha(data), mode=stat.S_IMODE(path.stat().st_mode))


refs = json.loads((PRIOR / 'references.json').read_bytes())
names = sorted(set(refs) | {str(PRIOR / n) for n in ('review.py', 'references.json', 'before.tar.gz', 'before-identities.json')}
    | {'tools/project_data_run.sh', 'tools/project_data_env.sh', 'tools/run_python_project_data.sh'})
records = {}
for name in names:
    row = ident(Path(name))
    body = subprocess.check_output(['git', 'show', HEAD + ':' + name])
    assert sha(body) == row['sha256']
    blob = subprocess.check_output(['git', 'rev-parse', HEAD + ':' + name], text=True).strip()
    records[name] = dict(row, revision=HEAD, blob=blob)
(BASE / 'git-inputs.json').write_text(json.dumps(records, indent=2, sort_keys=True) + '\n')
paths = sorted(BASE.glob('*.py')) + sorted(BASE.glob('*.pl')) + [BASE / 'git-inputs.json', Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')]
with tarfile.open(BASE / 'probe-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'probe-before-identities.json').write_text(json.dumps({str(p): ident(p) for p in paths}, sort_keys=True, indent=2) + '\n')
spec = importlib.util.spec_from_file_location('prior_source_reader', PRIOR / 'review.py')
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
plan, sources, retained = mod.recover()
for name, (body, mode) in sources.items():
    assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == (body, mode)
(BASE / 'sources.json').write_text(json.dumps({n: dict(bytes=len(b), sha256=sha(b), mode=m) for n,(b,m) in sources.items()}, indent=2, sort_keys=True) + '\n')
request = dict(ppi_version=plan['ppi_version'], documents=[dict(path=n, source=sources[n][0].decode(), sha256=sha(sources[n][0])) for n in plan['sources']])
data = json.dumps(request, ensure_ascii=False, sort_keys=True).encode()
argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'inspect.pl')]
(BASE / 'probe-command.json').write_text(json.dumps(dict(argv=argv, cwd='.', stdin_bytes=len(data), stdin_sha256=sha(data)), indent=2) + '\n')
(BASE / 'probe-stdin.gz').write_bytes(gzip.compress(data, mtime=0))
result = subprocess.run(argv, input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
for channel in ('stdout', 'stderr'):
    (BASE / ('probe-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
(BASE / 'probe-exit.txt').write_text(str(result.returncode) + '\n')
assert result.returncode == 0 and not result.stderr, result.stderr.decode()
output=json.loads(result.stdout)
assert all(d['roundtrip'] and not d['unknown_tokens'] for d in output['documents'])
rows = [dict(parent=d['path'], location=s['location'], statement=s['statement'], **decl)
    for d in output['documents'] for s in d['sites'] if s['binding'] for decl in s['binding']['declarations']]
(BASE / 'candidates.json').write_text(json.dumps(rows, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(sources=len(sources), open_words=sum(len(d['sites']) for d in output['documents']), candidates=len(rows),
    rows=[{k:r[k] for k in ('parent','location','symbol','source_path','declaration_location','scope')} | dict(gap_count=len(r['gap']), gap=[g['content'] for g in r['gap']]) for r in rows]), sort_keys=True))
