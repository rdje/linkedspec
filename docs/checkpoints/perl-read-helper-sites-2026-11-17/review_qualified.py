"""Qualify source heads for scheduled Sub-family nodes; preserve the original RED."""
import argparse
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import tarfile
import review as original

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())


def region_contract(row, source):
    region = row['source_region']
    start, end = region['start'], region['end']
    assert 0 <= start < end <= len(source), 'definition source range'
    assert source[start:end] == region['source'] and original.sha(region['source'].encode()) == region['sha256'], 'definition source body'
    assert original.position(source, row['location']) == start, 'definition source location'
    # A Sub-family query also returns scheduled blocks. Only a named helper
    # asserts a function declaration; every unnamed source head is retained.
    head = row['parts'][0]['content']
    assert source[start:start + len(head)] == head, 'definition source head'
    if row['name'] is not None:
        assert head == 'sub', 'definition source head'


def report(current=False):
    frozen = original.archive('qualified-review-before')
    for name, pair in frozen.items():
        if name.endswith(('.py', '.pl', '.json')):
            assert (Path(name).read_bytes(), stat.S_IMODE(Path(name).stat().st_mode)) == pair, 'qualified recovery instrument/input'
    request = json.loads(gzip.decompress((BASE / 'sub-family-stdin.gz').read_bytes()))
    corpus_request = json.loads(gzip.decompress(original.git_inputs()[str(original.PRIOR / 'probe-stdin.gz')][0]))
    selected = {'t/scalar_numeric_contract.t', 't/scalar_text_contract.t'}
    expected = [d for d in corpus_request['documents'] if d['path'] in selected]
    control = json.loads((BASE / 'sub-family-specimen.json').read_bytes())
    expected.append(dict(path='specimen:scheduled-head', source=control['source'], sha256=original.sha(control['source'].encode())))
    assert request == dict(ppi_version='1.270', documents=expected), 'exact family source request'
    argv = ['bash', 'tools/project_data_run.sh', 'env', 'PERL5LIB=', 'PERL5OPT=', 'perl', str(BASE / 'diagnose-sub-family.pl')]
    data = json.dumps(request, sort_keys=True, ensure_ascii=False).encode()
    out, err = original.channels('sub-family', argv, data)
    assert not err, 'family native stderr'
    observed = json.loads(out)
    assert observed['ppi_version'] == '1.270'
    assert [d['path'] for d in observed['documents']] == [d['path'] for d in expected]
    beginnings = []
    for row, source in zip(observed['documents'], expected):
        assert row['source_sha256'] == source['sha256'] and row['roundtrip'], 'family source identity'
        for node in row['rows']:
            if node['head'] == 'BEGIN':
                assert node['class'] == 'PPI::Statement::Scheduled' and node['isa_sub'], 'scheduled public class oracle'
                beginnings.append(dict(parent=row['path'], location=node['location']))
    assert len(beginnings) == 3, 'actual and controlled scheduled sources'
    sample = observed['documents'][-1]
    assert [(r['head'], r['class']) for r in sample['rows']] == [('BEGIN', 'PPI::Statement::Scheduled'), ('sub', 'PPI::Statement::Sub')]
    assert (BASE / 'original-reader-exit.txt').read_text() == '1\n'
    assert b'AssertionError: definition source head' in gzip.decompress((BASE / 'original-reader-stderr.gz').read_bytes()), 'retained original reader RED'
    original.region_contract = region_contract
    result = original.report(current)
    corpus = json.loads(gzip.decompress((BASE / 'qualified-corpus-stdout.gz').read_bytes()))
    unnamed = [(d, s) for d in corpus['documents'] for s in d['subroutines'] if s['name'] is None and s['parts'][0]['content'] == 'BEGIN']
    assert len(unnamed) == 2 and {d['path'] for d, s in unnamed} == selected
    victim_doc, victim = unnamed[0]
    source = next(d['source'] for d in corpus_request['documents'] if d['path'] == victim_doc['path'])
    damaged = copy.deepcopy(victim)
    damaged['name'] = 'invented-helper'
    try:
        region_contract(damaged, source)
    except AssertionError as error:
        assert str(error) == 'definition source head'
    else:
        raise AssertionError('scheduled block promoted to helper')
    result.update(source_head_qualification='Original head-assumption RED; public Scheduled isa-Sub oracle and qualified recovery GREEN. Source data/roles unchanged.',
        retained_unnamed_BEGIN=2, scheduled_promotion_control='RED', source_specimens_with_phase_control=result['source_specimens'] + 1)
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--current', action='store_true')
    args = parser.parse_args()
    print(json.dumps(report(args.current), sort_keys=True))
