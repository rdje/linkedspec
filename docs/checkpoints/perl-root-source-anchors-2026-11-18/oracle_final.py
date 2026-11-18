"""Independent source-slice and authored source-context checks."""
import hashlib


def validate_source(request, native):
    assert native['ppi_version'] == request['ppi_version'] == '1.270', 'PPI epoch'
    assert len(native['documents']) == len(request['documents']), 'source population'
    tokens = 0
    for supplied, document in zip(request['documents'], native['documents']):
        source = supplied['source']
        assert supplied['path'] == document['path'], 'source order'
        assert hashlib.sha256(source.encode()).hexdigest() == supplied['sha256'] == document['source_sha256'], 'source digest'
        nodes = document['nodes']
        assert nodes and nodes[0]['class'] == 'PPI::Document' and nodes[0]['parent'] is None, 'document root'
        assert (nodes[0]['start'], nodes[0]['end']) == (0, len(source)), 'document extent'
        offsets = [0] + [i+1 for i, value in enumerate(source) if value == '\n']
        for i, node in enumerate(nodes):
            a, z = node['start'], node['end']
            assert 0 <= a < z <= len(source), 'source extent'
            line, column, _ = node['location']
            assert offsets[line-1] + column-1 == a, 'source location'
            parent = node['parent']
            if parent is not None:
                assert type(parent) is int and 0 <= parent < i, 'acyclic lineage'
                assert nodes[parent]['start'] <= a and z <= nodes[parent]['end'], 'parent source containment'
                assert not nodes[parent]['class'].startswith('PPI::Token'), 'token has no child'
        at = 0
        gaps = []
        seen = set()
        for index in document['tokens']:
            assert index not in seen, 'unique token'
            seen.add(index)
            node = nodes[index]
            assert node['class'].startswith('PPI::Token') and node['start'] >= at, 'ordered disjoint token spans'
            if node['start'] > at:
                gaps.append(dict(start=at, end=node['start'], kind='opaque source outside token content', sha256=hashlib.sha256(source[at:node['start']].encode()).hexdigest()))
            assert hashlib.sha256(source[node['start']:node['end']].encode()).hexdigest() == node['ppi_content_sha256'], 'exact token source content'
            at = node['end']
        if at < len(source):
            gaps.append(dict(start=at, end=len(source), kind='opaque source outside token content', sha256=hashlib.sha256(source[at:].encode()).hexdigest()))
        assert document['gaps'] == gaps, 'complete opaque source gaps'
        assert {i for i, row in enumerate(nodes) if row['class'].startswith('PPI::Token')} == seen, 'complete token population'
        tokens += len(seen)
    return tokens


def validate_specimens(specimens, native, actual_sources=None):
    assert len(specimens) == len(native['documents']), 'authored specimen population'
    for position, (expected, document) in enumerate(zip(specimens, native['documents'])):
        assert document['path'] == 'specimen:' + expected['id'], 'authored specimen identity'
        nodes, source = document['nodes'], actual_sources[position] if actual_sources is not None else expected['source']
        assert hashlib.sha256(source.encode()).hexdigest() == document['source_sha256'], 'authored actual-source identity'
        content = lambda i: source[nodes[i]['start']:nodes[i]['end']]
        symbols = [i for i in document['tokens'] if nodes[i]['class'] == 'PPI::Token::Symbol' or nodes[i]['class'] == 'PPI::Token::Magic']
        for spelling, count in expected['symbol_counts'].items():
            assert sum(content(i) == spelling for i in symbols) == count, 'authored symbol counts'
        words = {content(i) for i in document['tokens'] if nodes[i]['class'] == 'PPI::Token::Word'}
        assert set(expected['words']) <= words, 'authored words'
        for operator in expected.get('operators', []):
            assert any(content(i) == operator and nodes[i]['class'] == 'PPI::Token::Operator' for i in document['tokens']), 'authored write syntax'
        assert any(any(part in nodes[i]['class'] for part in ('Quote', 'Regexp', 'HereDoc')) for i in document['tokens']) == expected['opaque'], 'authored opaque syntax'

        def ancestors(index):
            result = []
            while nodes[index]['parent'] is not None:
                index = nodes[index]['parent']
                result.append(index)
            return result

        if 'scope_pair' in expected:
            matching = [i for i in symbols if content(i) == expected['scope_pair']]
            blocks = [[a for a in ancestors(i) if nodes[a]['class'] == 'PPI::Structure::Block'] for i in matching]
            assert len(matching) == 3 and not blocks[0] and blocks[1] == blocks[2] and len(blocks[1]) == 1, 'authored shadow scopes'
        if 'phase_symbol' in expected:
            matching = [i for i in symbols if content(i) == expected['phase_symbol']]
            assert any(any(content(a).startswith('BEGIN') for a in ancestors(i)) for i in matching), 'authored phase ancestor'
            assert any(not any(nodes[a]['class'] == 'PPI::Structure::Block' for a in ancestors(i)) for i in matching), 'authored outside-phase reference'
        if 'sub_symbol' in expected:
            matching = [i for i in symbols if content(i) == expected['sub_symbol']]
            assert matching and all(any(nodes[a]['class'] == 'PPI::Statement::Sub' and content(a).startswith('sub load_text') for a in ancestors(i)) for i in matching), 'authored caller ancestor'


def validate_heredoc(native, specimens):
    document = native['documents'][-1]
    source = specimens[-1]['source']
    assert document['path'] == 'specimen:heredoc'
    assert len(document['gaps']) == 1, 'authored heredoc gap'
    gap = document['gaps'][0]
    assert source[gap['start']:gap['end']] == "die 'INSPECTED_APPLICATION_EXECUTED';\nPAYLOAD\n", 'authored heredoc payload and terminator'
    assert any(row['class'] == 'PPI::Token::HereDoc' for row in document['nodes']), 'authored heredoc declaration'
