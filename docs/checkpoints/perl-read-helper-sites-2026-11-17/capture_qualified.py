"""One-shot location diagnosis, original RED, renamed GREEN, qualified corpus."""
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-nonadjacent-literals-2026-11-17')
assert not (BASE / 'qualified-before.tar.gz').exists()
source = "sub read_text {\n my ($path)=@_;\n open my $fh, '<', $path or die $!;\n}\nmy $value=read_text('tests/input.json');\n"
specimen = dict(id='location-oracle', source=source, expected_sub_location=[1, 1, 1])
(BASE / 'location-specimen.json').write_text(json.dumps(specimen, indent=2) + '\n')
old = (BASE / 'lexer.pl').read_text()
new = (BASE / 'lexer-qualified.pl').read_text()
expected = old.replace('sub pos {', 'sub source_position {')
for name in ('node', '_', 'parent', 'sub', 'body', 'token', 'statement'):
    expected = expected.replace('pos($' + name + ')', 'source_position($' + name + ')')
assert new == expected and new.count('pos($source)') == 1
(BASE / 'location-helper.diff').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True), new.splitlines(keepends=True), fromfile='original/lexer.pl', tofile='qualified/lexer.pl')))
paths = sorted(BASE.glob('*.py')) + sorted(BASE.glob('*.pl')) + [BASE / 'location-specimen.json', BASE / 'location-helper.diff']
with tarfile.open(BASE / 'qualified-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')


def run(label, argv, data=b''):
    (BASE / (label + '-command.json')).write_text(json.dumps(dict(argv=argv, cwd='.', stdin_bytes=len(data), stdin_sha256=hashlib.sha256(data).hexdigest()), indent=2) + '\n')
    if data:
        (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(data, mtime=0))
    child = subprocess.run(argv, input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / (label + '-exit.txt')).write_text(str(child.returncode) + '\n')
    return child


prefix = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl']
probe = run('position-diagnostic', prefix + [str(BASE / 'diagnose-position.pl')])
assert probe.returncode == 0 and not probe.stderr
assert json.loads(probe.stdout) == dict(ambiguous=None, qualified=[1, 1, 1])
opcodes = run('position-opcodes', prefix + ['-MO=Concise,-exec', str(BASE / 'diagnose-position.pl')])
assert opcodes.returncode == 0
assert b' pos[' in opcodes.stdout and b' entersub' in opcodes.stdout
request = dict(ppi_version='1.270', documents=[dict(path='specimen:location-oracle', source=source, sha256=hashlib.sha256(source.encode()).hexdigest())])
data = json.dumps(request, ensure_ascii=False, sort_keys=True).encode()
outputs = []
for label, script in (('location-original', 'lexer.pl'), ('location-renamed', 'lexer-qualified.pl')):
    child = run(label, prefix + [str(BASE / script)], data)
    assert child.returncode == 0 and not child.stderr
    output = json.loads(child.stdout)
    assert output['documents'][0]['roundtrip'] and not output['documents'][0]['unknown_tokens']
    outputs.append(output['documents'][0]['subroutines'][0]['location'])
assert outputs == [None, specimen['expected_sub_location']], outputs
corpus = gzip.decompress((PRIOR / 'probe-stdin.gz').read_bytes())
child = run('qualified-corpus', prefix + [str(BASE / 'lexer-qualified.pl')], corpus)
assert child.returncode == 0 and not child.stderr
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
result = dict(result='PASS', root='Unqualified pos uses the Perl regex-position operation; the custom function is bypassed. Exact rename alone restores source locations.',
    original_location=None, qualified_location=outputs[1], original_native_exit=0, qualified_native_exit=0,
    opcodes='pos and entersub distinguish native builtin from named function call', candidate_definitions=len(rows),
    vocabulary=observed['helper_tail_vocabulary'], helper_words=sum(len(d['helper_words']) for d in observed['documents']))
(BASE / 'location-qualification.json').write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
print(json.dumps(dict(result=result, sample=rows[:12]), sort_keys=True))
