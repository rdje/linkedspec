"""Readonly recovery of the dated source anchors and their distinguishing controls."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile
import model_qualified as model
import oracle_final as oracle

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
CAPTURE = Path('.linkedspec-data/historical-artifacts') / BASE
PRIOR = Path('docs/checkpoints/perl-direct-paths-2026-11-18')
CLOSED = Path('docs/checkpoints/perl-closed-path-expressions-2026-11-18')
HEAD = 'da7db44740b3ccef5b4a2394a95843281b7b2fa6'
REVIEWER_IMAGE = '88222b3cb01fc95d35cc09e312db186c0b57008e'


def read_capture(name):
    path = CAPTURE / name
    if not path.is_file() or path.is_symlink():
        raise SystemExit(f'Missing local historical input {path}. See {BASE}/REVIEW.md.')
    return path.read_bytes()


def packed(name):
    return gzip.decompress(read_capture(name))


def retained():
    ids = json.loads((BASE / 'qualified-before-identities.json').read_bytes())
    found = {}
    with tarfile.open(BASE / 'qualified-before.tar.gz', 'r:gz') as archive:
        for item in archive:
            assert item.isfile() and item.name not in found
            assert not Path(item.name).is_absolute() and '..' not in Path(item.name).parts
            body = archive.extractfile(item).read()
            row = ids[item.name]
            assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'retained input identity'
            if item.name.startswith(str(BASE) + '/'):
                assert Path(item.name).read_bytes() == body and stat.S_IMODE(Path(item.name).stat().st_mode) == row['mode'], 'frozen instrument'
            found[item.name] = body
    assert set(found) == set(ids), 'retained input population'
    return found


def native(label):
    label = 'qualified-' + label
    command = json.loads(read_capture(label + '-command.json'))
    result = json.loads(read_capture(label + '-result.json'))
    expected = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'anchors_qualified.pl')]
    assert result['argv'] == command['argv'] == expected and result['cwd'] == command['cwd'] == '.', 'exact parser command'
    assert result['exit'] == 0 and not packed(label + '-stderr.gz'), 'native exit/channels'
    request, observed = json.loads(packed(label + '-stdin.gz')), json.loads(packed(label + '-stdout.gz'))
    oracle.validate_source(request, observed)
    return request, observed


def verify_analysis(request, observed, inherited, closed, analysis):
    assert analysis == model.derive(request, observed, inherited, closed), 'complete derived anchor population'
    assert len(analysis['documents']) == 159, 'complete159 sources'
    assert sum(len(row['sites']) for row in analysis['documents']) == 322, 'complete322 sites'
    assert sum(len(row['declaration_candidates']) for row in analysis['documents']) == 52, 'complete52 candidates'
    for row in analysis['documents']:
        assert len(row['conditions']) == 5, 'source conditions'
        for candidate in row['declaration_candidates']:
            assert candidate['binding'] == 'unqualified same-source spelling candidate', 'unbound candidate'


def report(current=False):
    inputs = retained()
    final_ids = json.loads((BASE / 'final-before-identities.json').read_bytes())
    with tarfile.open(BASE / 'final-before.tar.gz', 'r:gz') as archive:
        final_names = []
        for item in archive:
            body = archive.extractfile(item).read()
            row = final_ids[item.name]
            assert (len(body), hashlib.sha256(body).hexdigest(), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'final instrument archive'
            path = Path(item.name)
            if path == BASE / 'review_final.py':
                original = subprocess.check_output(['git', 'show', f'{REVIEWER_IMAGE}:{path}'])
            else:
                original = path.read_bytes()
            assert original == body and stat.S_IMODE(path.stat().st_mode) == row['mode'], 'final instrument bytes'
            final_names.append(item.name)
    assert set(final_names) == set(final_ids), 'final instrument population' 
    request, observed = native('corpus')
    original_request = json.loads(gzip.decompress(inputs[str(PRIOR / 'source-request.gz')]))
    assert request == original_request, 'complete original source request'
    inherited = json.loads(gzip.decompress(inputs[str(PRIOR / 'full-stdout.gz')]))
    closed = json.loads(gzip.decompress(inputs[str(CLOSED / 'corpus-analysis.json.gz')]))
    refs = json.loads(inputs[str(PRIOR / 'source-inputs.json')])
    for supplied in request['documents']:
        path = supplied['path']
        raw = subprocess.check_output(['git', 'cat-file', 'blob', refs[path]['blob']])
        assert raw == supplied['source'].encode(), 'retained original Git source'
        tree = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', path])
        metadata, name = tree[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert name.decode() == path and kind == b'blob' and blob.decode() == refs[path]['blob'] and int(mode, 8) & 0o777 == refs[path]['mode'], 'activation Git byte/mode identity'
        if current:
            actual = Path(path)
            assert not actual.is_symlink() and actual.stat().st_dev == Path.cwd().stat().st_dev
            assert actual.read_bytes() == raw and stat.S_IMODE(actual.stat().st_mode) == refs[path]['mode'], 'current source epoch'
    analysis = json.loads(packed('qualified-analysis.json.gz'))
    verify_analysis(request, observed, inherited, closed, analysis)
    specimens = json.loads(inputs[str(BASE / 'specimens_qualified.json')])
    specimen_request, specimen_native = native('specimens')
    assert [row['source'] for row in specimen_request['documents']] == [row['source'] for row in specimens], 'authored specimen inputs'
    oracle.validate_specimens(specimens, specimen_native)
    oracle.validate_heredoc(specimen_native, specimens)
    changed_request, changed_native = native('changed')
    wanted = copy.deepcopy(specimen_request)
    wanted['documents'][0]['source'] = wanted['documents'][0]['source'].replace("my $root = 'inner'", "my $leaf = 'inner'", 1)
    wanted['documents'][0]['sha256'] = hashlib.sha256(wanted['documents'][0]['source'].encode()).hexdigest()
    assert changed_request == wanted, 'actual changed-source request'
    try:
        oracle.validate_specimens(specimens, changed_native, [row['source'] for row in changed_request['documents']])
    except AssertionError as error:
        assert str(error) == 'authored symbol counts'
    else:
        raise AssertionError('changed source survived authored oracle')
    controls = []

    def reject(label, callback):
        try:
            callback()
        except AssertionError as error:
            assert str(error), 'reason-bearing refusal'
            controls.append(dict(control=label, refusal=str(error)))
        else:
            raise AssertionError('surviving control: ' + label)

    mutations = [
        ('source omission', lambda data: data['documents'].pop()),
        ('site omission', lambda data: next(row for row in data['documents'] if row['sites'])['sites'].pop()),
        ('candidate omission', lambda data: next(row for row in data['documents'] if row['declaration_candidates'])['declaration_candidates'].pop()),
        ('binding promotion', lambda data: next(row for row in data['documents'] if row['declaration_candidates'])['declaration_candidates'][0].update(binding='resolved')),
        ('symbol omission', lambda data: next(row for row in data['documents'] if row['symbols'])['symbols'].pop()),
        ('opaque omission', lambda data: next(row for row in data['documents'] if row['opaque_tokens'])['opaque_tokens'].pop()),
        ('root syntax omission', lambda data: next(row for row in data['documents'] if row['root_syntax_tokens'])['root_syntax_tokens'].pop()),
        ('possible write omission', lambda data: next(row for row in data['documents'] if row['possible_write_syntax_tokens'])['possible_write_syntax_tokens'].pop()),
        ('opaque source gap omission', lambda data: next(row for row in data['documents'] if row['opaque_source_gaps'])['opaque_source_gaps'].pop()),
        ('condition loss', lambda data: data['documents'][0]['conditions'].pop()),
    ]
    for label, mutate in mutations:
        damaged = copy.deepcopy(analysis)
        mutate(damaged)
        reject(label, lambda: verify_analysis(request, observed, inherited, closed, damaged))
    damaged = copy.deepcopy(specimen_native)
    damaged['documents'][0]['tokens'].pop()
    reject('token coverage', lambda: oracle.validate_source(specimen_request, damaged))
    damaged = copy.deepcopy(specimen_native)
    document = damaged['documents'][0]
    symbol = next(i for i in document['tokens'] if document['nodes'][i]['class'] == 'PPI::Token::Symbol')
    document['nodes'][symbol]['start'] += 1
    reject('source location', lambda: oracle.validate_source(specimen_request, damaged))
    damaged = copy.deepcopy(specimen_native)
    document = damaged['documents'][0]
    inner = [i for i in document['tokens'] if document['nodes'][i]['class'] == 'PPI::Token::Symbol' and specimens[0]['source'][document['nodes'][i]['start']:document['nodes'][i]['end']] == '$root'][1]
    document['nodes'][inner]['parent'] = 0
    oracle.validate_source(specimen_request, damaged)  # raw source/spans are still healthy
    reject('shadow lineage', lambda: oracle.validate_specimens(specimens, damaged))
    return dict(result='PASS', opaque_source_gaps=sum(len(row['gaps']) for row in observed['documents']), sources=159, sites=322, candidates=52,
                tokens=sum(len(row['tokens']) for row in observed['documents']),
                nodes=sum(len(row['nodes']) for row in observed['documents']),
                symbol_anchors=sum(len(row['symbols']) for row in analysis['documents']),
                specimens=len(specimens), changed_source='RED: authored symbol counts at parser exit0',
                controls=controls, current_boundary=current,
                limits='Static PPI token/ancestor/source views only. All candidates unbound; file-label/CWD, generated/environment/caller/order/effects remain conditional. No actual application/callee/path value, fixture, native or registration admission. Full native/physical/source-origin custody stays4.2/SESSION5.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
