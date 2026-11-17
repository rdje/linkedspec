"""One-shot independent source expectations and actual formal-slot RED."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'controls-before.tar.gz').exists()
paths = [BASE / 'relations.py', BASE / 'specimens.json', Path(__file__).resolve().relative_to(Path.cwd()), BASE / 'lexer-qualified.pl']
with tarfile.open(BASE / 'controls-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'controls-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
import relations
specimens = json.loads((BASE / 'specimens.json').read_bytes())


def run(label, rows):
    request = dict(ppi_version='1.270', documents=[dict(path='specimen:' + row['id'], source=row['source'], sha256=hashlib.sha256(row['source'].encode()).hexdigest()) for row in rows])
    data = json.dumps(request, sort_keys=True, ensure_ascii=False).encode()
    argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'lexer-qualified.pl')]
    (BASE / (label + '-command.json')).write_text(json.dumps(dict(argv=argv, cwd='.', stdin_bytes=len(data), stdin_sha256=hashlib.sha256(data).hexdigest()), indent=2) + '\n')
    (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(data, mtime=0))
    child = subprocess.run(argv, input=data, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    (BASE / (label + '-exit.txt')).write_text(str(child.returncode) + '\n')
    assert child.returncode == 0 and not child.stderr, child.stderr.decode()
    output = json.loads(child.stdout)
    assert all(d['roundtrip'] and not d['unknown_tokens'] for d in output['documents'])
    return output


def oracle(rows, output):
    projection = relations.project(output)
    results = []
    for row in rows:
        parent = 'specimen:' + row['id']
        routes = [[r['qualification'], r['formal_slot']] for r in projection['file_read_routes'] if r['parent'] == parent]
        calls = [[w['qualification'], [[r['formal_slot'], r['cardinality'],
            ''.join(p['content'] for p in r['argument_group']) if r['argument_group'] is not None else None]
            for r in w['formal_relations']]] for w in projection['helper_words'] if w['parent'] == parent and w['role'] != 'declaration-word']
        results.append(dict(id=row['id'], expected=dict(routes=row['routes'], calls=row['calls']), actual=dict(routes=routes, calls=calls),
            result='PASS' if routes == row['routes'] and calls == row['calls'] else 'RED'))
    return dict(result='PASS' if all(r['result'] == 'PASS' for r in results) else 'RED', specimens=results)


output = run('specimens', specimens)
healthy = oracle(specimens, output)
(BASE / 'specimen-oracle.json').write_text(json.dumps(healthy, indent=2, sort_keys=True) + '\n')
assert healthy['result'] == 'PASS', healthy
heredoc = next(d for d in output['documents'] if d['path'] == 'specimen:heredoc-body')
assert "read_file('inert');\nTEXT\n" in heredoc['subroutines'][0]['source_region']['source']
second = specimens[1]
changed = dict(second, source=second['source'].replace('($label,$path)', '($path,$label)'))
red = oracle([second], run('formal-swapped', [changed]))
assert red['result'] == 'RED' and red['specimens'][0]['actual']['routes'] == [['adjacent-formal-open-source', 0]]
(BASE / 'formal-swapped-oracle.json').write_text(json.dumps(red, indent=2, sort_keys=True) + '\n')
corpus = json.loads(gzip.decompress((BASE / 'qualified-corpus-stdout.gz').read_bytes()))
projection = relations.project(corpus)
(BASE / 'qualified-projection.json.gz').write_bytes(gzip.compress(json.dumps(projection, sort_keys=True).encode(), mtime=0))
print(json.dumps(dict(result='PASS', specimens=len(specimens), actual_formal_swap='RED at native lexer exit0', heredoc_body='retained, inert payload not a call', counts=projection['counts']), sort_keys=True))
