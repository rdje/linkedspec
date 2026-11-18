"""Readonly recovery of a fixed closed-expression and conditional-target epoch."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile
import model
import oracle

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-direct-paths-2026-11-18')
LITERAL = Path('docs/checkpoints/perl-literal-open-qualification-2026-11-17/targets-identities.json')
VARIABLE = Path('docs/checkpoints/perl-variable-literal-qualification-2026-11-17/targets-identities.json')
BINDING = 'unqualified same-source spelling candidate'
ASSUMPTION = 'repository working directory; binding/root/phase not admitted'
READ_ROLES = {'literal-input-declaration', 'unresolved-file-input-operand'}


def sha(body):
    return hashlib.sha256(body).hexdigest()


def packed(name):
    return gzip.decompress((BASE / name).read_bytes())


def unpack(label):
    ids = json.loads((BASE / (label + '-identities.json')).read_bytes())
    found = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as archive:
        for item in archive:
            assert item.isfile() and item.name not in found
            assert not Path(item.name).is_absolute() and '..' not in Path(item.name).parts
            body = archive.extractfile(item).read()
            row = ids[item.name]
            assert (len(body), sha(body), stat.S_IMODE(item.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            found[item.name] = body
            if item.name.startswith(str(BASE) + '/') and item.name.endswith(('.py', '.pl')):
                assert Path(item.name).read_bytes() == body and stat.S_IMODE(Path(item.name).stat().st_mode) == row['mode'], 'frozen producer'
    assert set(found) == set(ids), 'archive population'
    return found


def native(label):
    result = json.loads((BASE / (label + '-result.json')).read_bytes())
    command = json.loads((BASE / (label + '-command.json')).read_bytes())
    assert result['argv'] == command['argv'] and result['cwd'] == command['cwd'] == '.'
    assert result['exit'] == 0 and not packed(label + '-stderr.gz'), 'native exit/channels'
    return packed(label + '-stdout.gz')


def constructors(label, corpus):
    request = json.loads(packed(label + '-constructors-stdin.gz'))
    observed = json.loads(native(label + '-constructors'))
    expected = model.derive(corpus)['constructor_requests']
    assert request == dict(requests=expected), 'constructor stdin population'
    assert [row['request'] for row in observed['results']] == expected, 'constructor stdout population'
    mapping = {model.request_key(row['request']): row['value'] for row in observed['results']}
    assert len(mapping) == len(expected) and all(type(value) is str for value in mapping.values())
    return mapping, observed


def specimen_source(label):
    request = json.loads(packed(label + '-ppi-stdin.gz'))
    observed = json.loads(native(label + '-ppi'))
    assert observed['ppi_version'] == request['ppi_version'] == '1.270', 'specimen PPI epoch'
    assert len(observed['documents']) == len(request['documents']), 'specimen source population'
    for doc, supplied in zip(observed['documents'], request['documents']):
        source = supplied['source']
        assert doc['path'] == supplied['path'] and doc['source_sha256'] == supplied['sha256'] == sha(source.encode()), 'specimen source identity'
        assert doc['roundtrip'] and not doc['unknown_tokens'], 'specimen source roundtrip'
        offsets = [0] + [index + 1 for index, char in enumerate(source) if char == '\n']

        def walk(parts):
            for node in parts:
                if 'children' in node:
                    walk(node['children'])
                elif node['content'] is not None:
                    line, column, logical = node['location']
                    start = offsets[line - 1] + column - 1
                    assert source[start:start + len(node['content'])] == node['content'], 'specimen leaf source'
        for site in doc['sites']:
            walk(site['path_full_statement_parts'])
        for declaration in doc['path_declarations']:
            walk(declaration['parts'])
    return observed


def verify_analysis(corpus, analysis, mapping):
    assert len(analysis['documents']) == len(corpus['documents']), 'complete source population'
    for doc, old in zip(analysis['documents'], corpus['documents']):
        assert (doc['path'], doc['source_sha256']) == (old['path'], old['source_sha256']), 'source identity'
        assert len(doc['sites']) == len(old['sites']), 'complete IO population'
        for index, (row, source) in enumerate(zip(doc['sites'], old['sites'])):
            assert row['index'] == index and row['original_sha256'] == model.digest(source), 'inherited IO identity'
        for row in doc['declaration_candidates']:
            assert row['original_sha256'] == model.digest(old['path_declarations'][row['index']]), 'initializer source identity'
            assert row['binding'] == BINDING, 'unqualified binding boundary'
    assert analysis == model.derive(corpus, mapping), 'source-expression recovery'


def expected_lookups(corpus, analysis):
    result = []
    for old, doc in zip(corpus['documents'], analysis['documents']):
        for row in doc['sites']:
            syntax = row['direct']
            if syntax and syntax.get('model_value') is not None and old['sites'][row['index']]['role'] in READ_ROLES:
                result.append(dict(source=doc['path'], site_index=row['index'], kind='direct-expression', value=syntax['model_value']))
        for row in doc['declaration_candidates']:
            if row.get('model_value') is None:
                continue
            reads = [index for index in row['matching_site_indices'] if old['sites'][index]['role'] in READ_ROLES]
            if reads:
                result.append(dict(source=doc['path'], declaration_index=row['index'], site_indices=reads,
                                   kind='unqualified-initializer-candidate', value=row['model_value']))
    return result


def verify_lookups(corpus, analysis, lookups):
    by_path = {doc['path']: doc for doc in corpus['documents']}
    for row in lookups:
        indices = [row['site_index']] if row['kind'] == 'direct-expression' else row['site_indices']
        assert indices and all(by_path[row['source']]['sites'][index]['role'] in READ_ROLES for index in indices), 'file-read role'
    assert lookups == expected_lookups(corpus, analysis), 'target lookup relations'


def verify_targets(targets, bodies, historical):
    assert set(targets) == set(bodies) == set(historical), 'target population'
    for path, row in targets.items():
        old = historical[path]
        assert row['status'] == 'retained-conditional-target' and row['path'] == path and row['assumption'] == ASSUMPTION, 'target condition'
        assert row['mode'] == old['mode'], 'target historical mode'
        assert (len(bodies[path]), sha(bodies[path])) == (row['bytes'], row['sha256']) == (old['bytes'], old['sha256']), 'target byte identity'


def report(current=False):
    before = unpack('before')
    recovery = unpack('recovery-before')
    corpus = json.loads(gzip.decompress(before[str(PRIOR / 'full-stdout.gz')]))
    request = json.loads(gzip.decompress(before[str(PRIOR / 'source-request.gz')]))
    identities = json.loads((BASE / 'source-identities.json').read_bytes())
    assert len(identities) == len(request['documents']) == len(corpus['documents']) == 159, 'source input population'
    for supplied, old in zip(request['documents'], corpus['documents']):
        path, body = supplied['path'], supplied['source'].encode()
        row = identities[path]
        assert old['path'] == path and row['sha256'] == old['source_sha256'] == sha(body) and row['bytes'] == len(body)
        metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', row['revision'], '--', path])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert (name.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (path, b'blob', row['blob'], row['mode']), 'source Git identity'
        assert subprocess.check_output(['git', 'cat-file', 'blob', row['blob']]) == body, 'source Git bytes'
        if current:
            file = Path(path)
            assert not file.is_symlink() and file.stat().st_dev == Path.cwd().stat().st_dev
            assert file.read_bytes() == body and stat.S_IMODE(file.stat().st_mode) == row['mode'], 'current source'
    analysis = json.loads(packed('corpus-analysis.json.gz'))
    mapping, host = constructors('corpus', corpus)
    verify_analysis(corpus, analysis, mapping)
    specimens = json.loads(before[str(BASE / 'specimens.json')])
    observed_specimens = specimen_source('specimens')
    specimen_mapping, specimen_host = constructors('specimens', observed_specimens)
    specimen_analysis = json.loads(packed('specimens-analysis.json.gz'))
    verify_analysis(observed_specimens, specimen_analysis, specimen_mapping)
    oracle.verify_specimens(specimen_analysis, specimens)
    changed_request = json.loads(packed('changed-ppi-stdin.gz'))
    normal_request = json.loads(packed('specimens-ppi-stdin.gz'))
    expected_request = copy.deepcopy(normal_request)
    expected_request['documents'][2]['source'] = expected_request['documents'][2]['source'].replace("'tests'", "'changed'", 1)
    expected_request['documents'][2]['sha256'] = sha(expected_request['documents'][2]['source'].encode())
    assert changed_request == expected_request, 'actual changed-source request'
    changed_observation = specimen_source('changed')
    changed_mapping, changed_host = constructors('changed', changed_observation)
    changed_analysis = json.loads(packed('changed-analysis.json.gz'))
    verify_analysis(changed_observation, changed_analysis, changed_mapping)
    for field in ('os', 'perl_version', 'file_spec_version'):
        assert host[field] == specimen_host[field] == changed_host[field], 'native host epoch'
    targets = json.loads((BASE / 'target-identities.json').read_bytes())
    bodies = {path: packed(row['packet']) for path, row in targets.items()}
    historical = json.loads(recovery[str(LITERAL)])
    for path, row in json.loads(recovery[str(VARIABLE)]).items():
        assert path not in historical
        historical[path] = row
    verify_targets(targets, bodies, historical)
    lookups = json.loads((BASE / 'target-lookups.json').read_bytes())
    verify_lookups(corpus, analysis, lookups)
    assert set(targets) == {row['value'] for row in lookups}, 'lookup target population'
    for path, row in targets.items():
        metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', row['revision'], '--', path])[:-1].split(b'\t')
        mode, kind, blob = metadata.split()
        assert (name.decode(), kind, blob.decode(), int(mode, 8) & 0o777) == (path, b'blob', row['blob'], row['mode']), 'target Git identity'
        assert subprocess.check_output(['git', 'cat-file', 'blob', row['blob']]) == bodies[path], 'target Git bytes'
        if current:
            file = Path(path)
            assert not file.is_symlink() and file.stat().st_dev == Path.cwd().stat().st_dev
            assert file.read_bytes() == bodies[path] and stat.S_IMODE(file.stat().st_mode) == row['mode'], 'current target'
    controls = []

    def rejects(label, reason, action):
        try:
            action()
        except AssertionError as error:
            assert str(error) == reason, (label, str(error), reason)
            controls.append(label)
        else:
            raise AssertionError('surviving evidence control ' + label)

    rejects('actual changed source', 'authored direct values', lambda: oracle.verify_specimens(changed_analysis, specimens))
    for label, reason in [('source omission', 'complete source population'), ('site omission', 'complete IO population'),
                          ('old IO identity', 'inherited IO identity'), ('binding promotion', 'unqualified binding boundary'),
                          ('initializer omission', 'source-expression recovery')]:
        damaged = copy.deepcopy(analysis)
        if label == 'source omission':
            damaged['documents'].pop()
        elif label == 'site omission':
            next(doc for doc in damaged['documents'] if doc['sites'])['sites'].pop()
        elif label == 'old IO identity':
            next(row for doc in damaged['documents'] for row in doc['sites'])['original_sha256'] = '0' * 64
        elif label == 'binding promotion':
            next(row for doc in damaged['documents'] for row in doc['declaration_candidates'])['binding'] = 'resolved'
        else:
            next(doc for doc in damaged['documents'] if doc['declaration_candidates'])['declaration_candidates'].pop()
        rejects(label, reason, lambda damaged=damaged: verify_analysis(corpus, damaged, mapping))
    boolean = copy.deepcopy(specimen_analysis)
    boolean['documents'][5]['sites'][0]['direct']['model_value'] = '0'
    rejects('boolean truncation', 'authored direct values', lambda: oracle.verify_specimens(boolean, specimens))
    wrong_constructor = dict(specimen_mapping)
    wrong_constructor[next(key for key in wrong_constructor if 'catfile' in key)] = 'wrong/root.json'
    rejects('constructor result', 'authored direct values', lambda: oracle.verify_specimens(model.derive(observed_specimens, wrong_constructor), specimens))
    victim = next(iter(targets))
    altered_bodies = dict(bodies)
    altered_bodies[victim] += b'x'
    rejects('target bytes', 'target byte identity', lambda: verify_targets(targets, altered_bodies, historical))
    altered_targets = copy.deepcopy(targets)
    altered_targets[victim]['mode'] ^= 0o100
    rejects('target mode', 'target historical mode', lambda: verify_targets(altered_targets, bodies, historical))
    missing_targets = dict(targets)
    missing_targets.pop(victim)
    rejects('target omission', 'target population', lambda: verify_targets(missing_targets, bodies, historical))
    output_doc, output_index = next((doc, index) for doc in corpus['documents'] for index, site in enumerate(doc['sites'])
                                    if site['role'] == 'literal-output-declaration')
    promoted = lookups + [dict(source=output_doc['path'], site_index=output_index, kind='direct-expression', value='not-an-input')]
    rejects('output promotion', 'file-read role', lambda: verify_lookups(corpus, analysis, promoted))
    return dict(result='PASS', sources=len(analysis['documents']), sites=sum(len(doc['sites']) for doc in analysis['documents']),
                direct_open_records=sum(row['direct'] is not None for doc in analysis['documents'] for row in doc['sites']),
                direct_closed=sum(row['direct'] is not None and row['direct'].get('model_value') is not None for doc in analysis['documents'] for row in doc['sites']),
                direct_input_closed=sum(row['direct'] is not None and row['direct'].get('model_value') is not None
                                        and old['sites'][row['index']]['role'] in READ_ROLES
                                        for old, doc in zip(corpus['documents'], analysis['documents']) for row in doc['sites']),
                direct_output_closed=sum(row['direct'] is not None and row['direct'].get('model_value') is not None
                                         and old['sites'][row['index']]['role'] == 'literal-output-declaration'
                                         for old, doc in zip(corpus['documents'], analysis['documents']) for row in doc['sites']),
                declaration_candidates=sum(len(doc['declaration_candidates']) for doc in analysis['documents']),
                closed_initializer_candidates=sum(row.get('model_value') is not None for doc in analysis['documents'] for row in doc['declaration_candidates']),
                constructor_requests=len(mapping), conditional_targets=len(targets), historical_target_union='exact32 literal + one baseline; bytes/modes unchanged',
                specimens=len(specimens), changed_source='RED at native exits0', evidence_controls=controls[1:],
                native_host={field: host[field] for field in ('os', 'perl_version', 'file_spec_version')}, current_boundary=current,
                limits='All spelling candidates remain unbound. No new fixture coverage, actual application value/callee/reached IO, root/phase or native/registration admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
