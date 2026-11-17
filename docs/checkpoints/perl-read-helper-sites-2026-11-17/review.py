"""Readonly helper source recovery; never execute any inspected program or writer."""
import argparse
import copy
import gzip
import hashlib
import io
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR = Path('docs/checkpoints/perl-nonadjacent-literals-2026-11-17')
OLD_IO = 'docs/checkpoints/perl-other-io-2026-11-17/commands/corpus-stdout.gz'


def sha(body):
    return hashlib.sha256(body).hexdigest()


def archive(label):
    identities = json.loads((BASE / (label + '-identities.json')).read_bytes())
    result = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'r:gz') as packed:
        for member in packed:
            assert member.isfile() and member.name not in result
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body = packed.extractfile(member).read()
            row = identities[member.name]
            assert (len(body), sha(body), stat.S_IMODE(member.mode)) == (row['bytes'], row['sha256'], row['mode']), 'archive identity'
            result[member.name] = (body, row['mode'])
    assert set(result) == set(identities), 'archive population'
    return result


def git_inputs():
    rows = json.loads((BASE / 'git-inputs.json').read_bytes())
    result = {}
    for name, row in rows.items():
        blob = subprocess.check_output(['git', 'rev-parse', row['revision'] + ':' + name], text=True).strip()
        assert blob == row['blob'], 'Git blob'
        body = subprocess.check_output(['git', 'cat-file', 'blob', blob])
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']), 'Git byte identity'
        result[name] = (body, row['mode'])
    return result


def channels(label, argv, data=b'', retained_stdin=None):
    expected = dict(argv=argv, cwd='.', stdin_bytes=len(data), stdin_sha256=sha(data))
    if retained_stdin is not None:
        expected['retained_stdin'] = retained_stdin
    assert json.loads((BASE / (label + '-command.json')).read_bytes()) == expected, 'actual command/input'
    assert (BASE / (label + '-exit.txt')).read_text() == '0\n', 'native exit'
    out = gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes())
    err = gzip.decompress((BASE / (label + '-stderr.gz')).read_bytes())
    return out, err


def observe(label, script, data, retained_stdin=None):
    argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / script)]
    out, err = channels(label, argv, data, retained_stdin)
    assert not err, 'native stderr'
    request = json.loads(data)
    output = json.loads(out)
    assert output['ppi_version'] == request['ppi_version'] == '1.270', 'PPI version'
    assert [d['path'] for d in output['documents']] == [d['path'] for d in request['documents']], 'document population'
    for actual, expected in zip(output['documents'], request['documents']):
        assert actual['source_sha256'] == expected['sha256'] == sha(expected['source'].encode()), 'source body'
        assert actual['roundtrip'] and not actual['unknown_tokens'], 'source roundtrip'
    return output


def position(source, location):
    line, column, _ = location
    starts = [0] + [i + 1 for i, value in enumerate(source) if value == '\n']
    return starts[line - 1] + column - 1


def region_contract(row, source):
    region = row['source_region']
    start, end = region['start'], region['end']
    assert 0 <= start < end <= len(source), 'definition source range'
    assert source[start:end] == region['source'] and sha(region['source'].encode()) == region['sha256'], 'definition source body'
    assert position(source, row['location']) == start, 'definition source location'
    assert source[start:start + 3] == 'sub', 'definition source head'


def site_contract(actual, expected):
    assert [d['path'] for d in actual['documents']] == [d['path'] for d in expected['documents']], 'IO document population'
    for current, old in zip(actual['documents'], expected['documents']):
        assert len(current['sites']) == len(old['sites']), 'IO site population'
        for row, prior in zip(current['sites'], old['sites']):
            for key in ('ordinal', 'class', 'word', 'raw', 'location', 'statement', 'role', 'mode', 'operand', 'handle'):
                assert row.get(key) == prior.get(key), 'IO source ' + key


def projection_contract(actual, expected):
    for table, label in (('definitions', 'definition population'), ('file_read_routes', 'read route population'), ('helper_words', 'caller population')):
        assert len(actual[table]) == len(expected[table]), label
    for row, old in zip(actual['definitions'], expected['definitions']):
        assert (row['parent'], row['name'], row['location'], row['source_region']) == (old['parent'], old['name'], old['location'], old['source_region']), 'definition identity'
    for row, old in zip(actual['file_read_routes'], expected['file_read_routes']):
        assert row['formal_slot'] == old['formal_slot'], 'formal source slot'
        assert row['qualification'] == old['qualification'], 'read source qualification'
        assert row == old, 'read source relation'
    for row, old in zip(actual['helper_words'], expected['helper_words']):
        assert (row['parent'], row['ordinal'], row['location'], row['raw']) == (old['parent'], old['ordinal'], old['location'], old['raw']), 'caller source identity'
        assert row['context'] == old['context'], 'caller source context'
        assert row['formal_relations'] == old['formal_relations'], 'caller argument relation'
        assert row == old, 'caller source relation'
    assert actual == expected, 'projection summary'


def specimen_oracle(rows, output, relations):
    projection = relations.project(output)
    assert [d['path'] for d in output['documents']] == ['specimen:' + r['id'] for r in rows], 'specimen population'
    results = []
    for expected in rows:
        parent = 'specimen:' + expected['id']
        routes = [[r['qualification'], r['formal_slot']] for r in projection['file_read_routes'] if r['parent'] == parent]
        calls = [[w['qualification'], [[r['formal_slot'], r['cardinality'],
            ''.join(p['content'] for p in r['argument_group']) if r['argument_group'] is not None else None]
            for r in w['formal_relations']]] for w in projection['helper_words'] if w['parent'] == parent and w['role'] != 'declaration-word']
        results.append(routes == expected['routes'] and calls == expected['calls'])
    return all(results)


def report(current=False):
    frozen = {}
    for label in ('probe-before', 'qualified-before', 'analysis-before', 'controls-before', 'review-before'):
        for name, pair in archive(label).items():
            if name.startswith(str(BASE) + '/') and name.endswith(('.py', '.pl', '.json', '.diff')):
                assert name not in frozen or frozen[name] == pair, 'frozen overlap'
                frozen[name] = pair
                assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'frozen instrument/input'
    inputs = git_inputs()
    data = gzip.decompress(inputs[str(PRIOR / 'probe-stdin.gz')][0])
    request = json.loads(data)
    identities = json.loads(inputs[str(PRIOR / 'sources.json')][0])
    assert len(request['documents']) == len(identities) == 159
    assert len({d['path'] for d in request['documents']}) == len(request['documents']), 'source uniqueness'
    for document in request['documents']:
        body = document['source'].encode()
        row = identities[document['path']]
        assert (len(body), sha(body)) == (row['bytes'], row['sha256']), 'retained source identity'
    original = observe('probe', 'lexer.pl', data, str(PRIOR / 'probe-stdin.gz'))
    corpus = observe('qualified-corpus', 'lexer-qualified.pl', data)
    assert gzip.decompress((BASE / 'qualified-corpus-stdin.gz').read_bytes()) == data, 'qualified actual source bytes'
    old_io = json.loads(gzip.decompress(inputs[OLD_IO][0]))
    site_contract(original, old_io)
    site_contract(corpus, old_io)
    for old, new in zip(original['documents'], corpus['documents']):
        assert all(s['location'] is None for s in old['subroutines']), 'original null location refusal'
        assert all(isinstance(s['location'], list) for s in new['subroutines']), 'qualified source locations'
        source = next(d['source'] for d in request['documents'] if d['path'] == new['path'])
        for sub in new['subroutines']:
            region_contract(sub, source)
        for word in new['helper_words']:
            start = position(source, word['location'])
            assert source[start:start + len(word['raw'])] == word['raw'], 'caller source word'
    prefix = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl']
    out, err = channels('position-diagnostic', prefix + [str(BASE / 'diagnose-position.pl')])
    assert not err and json.loads(out) == dict(ambiguous=None, qualified=[1, 1, 1]), 'native pos diagnosis'
    out, err = channels('position-opcodes', prefix + ['-MO=Concise,-exec', str(BASE / 'diagnose-position.pl')])
    assert b' pos[' in out and b' entersub' in out, 'native position opcode oracle'
    specimen = json.loads((BASE / 'location-specimen.json').read_bytes())
    location_data = json.dumps(dict(ppi_version='1.270', documents=[dict(path='specimen:location-oracle', source=specimen['source'], sha256=sha(specimen['source'].encode()))]), ensure_ascii=False, sort_keys=True).encode()
    old = observe('location-original', 'lexer.pl', location_data)
    new = observe('location-renamed', 'lexer-qualified.pl', location_data)
    assert old['documents'][0]['subroutines'][0]['location'] is None
    assert new['documents'][0]['subroutines'][0]['location'] == specimen['expected_sub_location'] == [1, 1, 1], 'renamed location GREEN'
    import logic
    import relations
    old_projection = json.loads(gzip.decompress((BASE / 'projection.json.gz').read_bytes()))
    assert old_projection == logic.project(corpus), 'retained preliminary projection'
    expected = relations.project(corpus)
    stored = json.loads(gzip.decompress((BASE / 'qualified-projection.json.gz').read_bytes()))
    projection_contract(stored, expected)
    specimens = json.loads((BASE / 'specimens.json').read_bytes())
    def specimen_data(rows):
        return json.dumps(dict(ppi_version='1.270', documents=[dict(path='specimen:' + r['id'], source=r['source'], sha256=sha(r['source'].encode())) for r in rows]), ensure_ascii=False, sort_keys=True).encode()
    observed = observe('specimens', 'lexer-qualified.pl', specimen_data(specimens))
    assert specimen_oracle(specimens, observed, relations), 'independent source specimens'
    heredoc = next(d for d in observed['documents'] if d['path'] == 'specimen:heredoc-body')
    assert "read_file('inert');\nTEXT\n" in heredoc['subroutines'][0]['source_region']['source'], 'heredoc complete definition body'
    changed = dict(specimens[1], source=specimens[1]['source'].replace('($label,$path)', '($path,$label)'))
    red = observe('formal-swapped', 'lexer-qualified.pl', specimen_data([changed]))
    assert not specimen_oracle([specimens[1]], red, relations), 'actual formal-slot source RED'
    controls = []
    for label, mutate in (
        ('definition population', lambda p: p['definitions'].pop()),
        ('read route population', lambda p: p['file_read_routes'].pop()),
        ('caller population', lambda p: p['helper_words'].pop()),
        ('formal source slot', lambda p: next(r for r in p['file_read_routes'] if r['formal_slot'] is not None).update(formal_slot=999)),
        ('read source qualification', lambda p: p['file_read_routes'][0].update(qualification='invented')),
        ('caller source identity', lambda p: p['helper_words'][0].update(ordinal=-1)),
        ('caller source context', lambda p: p['helper_words'][0].update(context={'invented': True})),
        ('caller argument relation', lambda p: next(w for w in p['helper_words'] if w['formal_relations'])['formal_relations'][0].update(formal_slot=999)),
    ):
        damaged = copy.deepcopy(stored)
        mutate(damaged)
        try:
            projection_contract(damaged, expected)
        except AssertionError as error:
            assert str(error) == label, (label, str(error))
            controls.append(label)
        else:
            raise AssertionError('control survived ' + label)
    sub = next(s for d in corpus['documents'] for s in d['subroutines'])
    source = next(d['source'] for d in request['documents'] if d['path'] == next(x['path'] for x in corpus['documents'] if x['subroutines']))
    damaged = copy.deepcopy(sub)
    damaged['source_region']['source'] += 'x'
    try:
        region_contract(damaged, source)
    except AssertionError as error:
        assert str(error) == 'definition source body'
        controls.append(str(error))
    else:
        raise AssertionError('source body control survived')
    if current:
        for document in request['documents']:
            path = Path(document['path'])
            assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev, 'current source locality'
            assert path.read_bytes() == document['source'].encode() and stat.S_IMODE(path.stat().st_mode) == identities[document['path']]['mode'], 'current source body/mode'
    return dict(result='PASS', boundary='retained source forms; no inspected program execution', counts=expected['counts'],
        IO_sites=sum(len(d['sites']) for d in corpus['documents']), vocabulary=corpus['helper_tail_vocabulary'],
        source_specimens=len(specimens), actual_formal_swap='RED at native lexer exit0',
        position_correction='actual pos opcode/null RED versus entersub/named location GREEN, both native0',
        rejected_controls=controls, current_source_inputs=len(identities) if current else None,
        limits='No evaluated paths, actual argument expansion/arity, resolved callee or source phase, full graph or native/registration admission.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
