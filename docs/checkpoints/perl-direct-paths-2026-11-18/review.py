"""Readonly historical recovery of the direct-open structural source ledger."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile
import structural_oracle as original_oracle
import structural_oracle_qualified as oracle

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-read-helper-sites-2026-11-17')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def unpack(label):
    identities = json.loads((BASE / (label + '-identities.json')).read_bytes())
    rows = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as archive:
        for member in archive:
            assert member.isfile() and member.name not in rows
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body = archive.extractfile(member).read()
            row = identities[member.name]
            assert (len(body), sha(body), stat.S_IMODE(member.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            rows[member.name] = (body, row['mode'])
    assert set(rows) == set(identities), 'archive population'
    for name, pair in rows.items():
        if name.startswith(str(BASE) + '/') and name.endswith(('.py', '.pl')):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'frozen producer'
    return rows


def verify(output, request, baseline, first):
    docs = output['documents']
    assert len(docs) == len(request['documents']) == len(baseline['documents']) == len(first['documents']) == 159, 'source population'
    assert output['ppi_version'] == request['ppi_version'] == baseline['ppi_version'] == '1.270', 'PPI identity'
    assert sum(len(doc['path_declarations']) for doc in docs) == sum(len(doc['path_declarations']) for doc in first['documents']), 'Variable-family population'
    for doc, supplied, old in zip(docs, request['documents'], baseline['documents']):
        assert doc['path'] == supplied['path'] == old['path'] and doc['source_sha256'] == supplied['sha256'], 'source identity'
        reduced = {key: value for key, value in doc.items() if key != 'path_declarations'}
        reduced['sites'] = [{key: value for key, value in site.items() if not key.startswith('path_')} for site in doc['sites']]
        assert reduced == old, 'inherited source/site/helper fields'
        source = supplied['source']
        for declaration in doc['path_declarations']:
            region = declaration['source_region']
            assert source[region['start']:region['end']] == region['source'] and sha(region['source'].encode()) == region['sha256'], 'declaration source region'
            container = declaration['container']
            assert container['class'].startswith('PPI::'), 'declaration container'
            assert (container['location'] is None) == (container['class'] == 'PPI::Document'), 'declaration container'
            previous = declaration['previous_peer']
            if previous:
                assert tuple(previous['location'][:2]) < tuple(declaration['location'][:2]), 'declaration peer order'
    spans = oracle.verify_positions(output, request['documents'])
    for doc, earlier in zip(docs, first['documents']):
        reduced = dict(doc)
        reduced['sites'] = [{key: value for key, value in site.items() if not key.startswith('path_full_statement_')} for site in doc['sites']]
        assert reduced == earlier, 'first structural fields'
    return dict(documents=len(docs), sites=sum(len(doc['sites']) for doc in docs),
                full_statements=sum(site.get('path_full_statement_parts') is not None for doc in docs for site in doc['sites']),
                operand_trees=sum('path_operand_parts' in site for doc in docs for site in doc['sites']),
                variable_family_nodes=sum(len(doc['path_declarations']) for doc in docs), checked_leaf_source_spans=spans)


def report(current=False):
    for label in ('prepare-before', 'structure-before', 'full-before', 'controls-before', 'qualified-controls-before', 'review-before'):
        unpack(label)
    request = json.loads(gzip.decompress((BASE / 'source-request.gz').read_bytes()))
    output = json.loads(gzip.decompress((BASE / 'full-stdout.gz').read_bytes()))
    first = json.loads(gzip.decompress((BASE / 'structure-stdout.gz').read_bytes()))
    baseline = json.loads(gzip.decompress((PRIOR / 'qualified-corpus-stdout.gz').read_bytes()))
    refs = json.loads((BASE / 'source-inputs.json').read_bytes())
    assert list(refs) == sorted(row['path'] for row in request['documents']), 'complete source reference set'
    for supplied in request['documents']:
        row = refs[supplied['path']]
        body = supplied['source'].encode()
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']) and row['sha256'] == supplied['sha256'], 'source reference bytes'
        metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', row['revision'], '--', supplied['path']])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert (name.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (supplied['path'], b'blob', row['blob'], row['mode']), 'source Git identity/mode'
        assert subprocess.check_output(['git', 'cat-file', 'blob', row['blob']]) == body
        if current:
            path = Path(supplied['path'])
            assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
            assert (path.read_bytes(), stat.S_IMODE(path.stat().st_mode)) == (body, row['mode']), 'current source boundary'
    counts = verify(output, request, baseline, first)
    for label in ('structure', 'full', 'specimens', 'qualified-changed-source'):
        assert json.loads((BASE / (label + '-result.json')).read_bytes())['exit'] == 0
        assert not gzip.decompress((BASE / (label + '-stderr.gz')).read_bytes())
    specimens = json.loads((BASE / 'structural-specimens-qualified.json').read_bytes())
    old_specimens = json.loads((BASE / 'structural-specimens.json').read_bytes())
    observed = json.loads(gzip.decompress((BASE / 'specimens-stdout.gz').read_bytes()))
    try:
        original_oracle.verify_specimens(observed, old_specimens)
    except AssertionError as error:
        assert str(error) == 'specimen declarations'
    else:
        raise AssertionError('original Variable-family refusal lost')
    oracle.verify_specimens(observed, specimens)
    changed = json.loads(gzip.decompress((BASE / 'qualified-changed-source-stdout.gz').read_bytes()))
    expected = [dict(row) for row in specimens]
    expected[1]['source'] = expected[1]['source'].replace("'tests'", "'changed'", 1)
    try:
        oracle.verify_specimens(changed, expected)
    except AssertionError as error:
        assert str(error) == 'constructor root literal'
    else:
        raise AssertionError('changed-source RED lost')
    controls = []
    for label in ('source population', 'old IO mode', 'full leaf source', 'Variable-family population',
                  'peer order', 'container', 'source region', 'statement location', 'operand preview', 'old helper word'):
        damaged = copy.deepcopy(output)
        if label == 'source population':
            damaged['documents'].pop()
            reason = 'source population'
        elif label == 'Variable-family population':
            next(doc for doc in damaged['documents'] if doc['path_declarations'])['path_declarations'].pop()
            reason = 'Variable-family population'
        elif label == 'old helper word':
            next(doc for doc in damaged['documents'] if doc['helper_words'])['helper_words'][0]['raw'] = 'wrong_helper'
            reason = 'inherited source/site/helper fields'
        elif label in ('old IO mode', 'full leaf source', 'statement location', 'operand preview'):
            site = next(site for doc in damaged['documents'] for site in doc['sites'] if 'path_operand_parts' in site)
            if label == 'old IO mode':
                site['mode'] = 'wrong-mode'
                reason = 'inherited source/site/helper fields'
            elif label == 'statement location':
                site['path_full_statement_location'] = [1, 99999, 99999]
                reason = 'statement source location'
            elif label == 'operand preview':
                site['path_operand_parts'] = []
                reason = 'first structural fields'
            else:
                leaf = site['path_full_statement_parts'][0]
                assert 'children' not in leaf and leaf['content'] is not None
                leaf['content'] = 'wrong source spelling'
                reason = 'leaf source bytes'
        else:
            declaration = next(row for doc in damaged['documents'] for row in doc['path_declarations'] if row['previous_peer'])
            if label == 'peer order':
                declaration['previous_peer']['location'] = declaration['location']
                reason = 'declaration peer order'
            elif label == 'container':
                declaration['container'] = {'class': 'PPI::Structure::Block', 'location': None}
                reason = 'declaration container'
            else:
                declaration['source_region']['sha256'] = '0' * 64
                reason = 'declaration source region'
        try:
            verify(damaged, request, baseline, first)
        except AssertionError as error:
            assert str(error) == reason, (label, str(error), reason)
            controls.append(label)
        else:
            raise AssertionError('surviving structural control ' + label)
    return dict(result='PASS', boundary='retained structural source epoch', **counts, specimens=len(specimens),
                changed_source='RED at native exits0', original_oracle='Variable-family count refusal retained', rejected_controls=controls,
                current_boundary=current, limits='Variable-family nodes include argument-list statements. No finite path/value/target/callee/reached-IO or native/registration admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
