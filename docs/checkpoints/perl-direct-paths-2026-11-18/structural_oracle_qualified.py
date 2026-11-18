"""Authored structural expectations; no path values or programs are evaluated."""
import hashlib


def leaves(parts):
    result = []
    for part in parts:
        if 'children' in part:
            result.extend(leaves(part['children']))
        elif part['content'] is not None:
            result.append(part['content'])
    return result


def verify_specimens(output, specimens):
    assert len(output['documents']) == len(specimens), 'specimen population'
    for doc, specimen in zip(output['documents'], specimens):
        assert doc['path'] == 'specimen:' + specimen['id'], 'specimen identity'
        assert doc['source_sha256'] == hashlib.sha256(specimen['source'].encode()).hexdigest(), 'specimen source'
        assert doc['roundtrip'] and not doc['unknown_tokens'], 'specimen roundtrip'
        assert [site['role'] for site in doc['sites']] == specimen['roles'], 'specimen IO roles'
        assert len(doc['path_declarations']) == specimen['declarations'], 'specimen declarations'
        site = doc['sites'][0]
        assert site['path_full_statement_parts'] and site['path_full_statement_location'], 'complete statement tree'
        if specimen['id'] == 'literal':
            assert doc['path_declarations'][0]['parts'][3]['literal_ascii'] == 'tests/input.json', 'literal initializer'
            assert site['path_previous_peer']['location'] == [1, 1, 1], 'adjacent declaration peer'
        elif specimen['id'] == 'constructor':
            tokens = leaves(doc['path_declarations'][1]['parts'])
            assert 'File::Spec' in tokens and 'catfile' in tokens and "'input.json'" in tokens, 'constructor tree'
            assert doc['path_declarations'][0]['parts'][3]['literal_ascii'] == 'tests', 'constructor root literal'
            assert site['path_previous_peer']['location'] == [2, 1, 1], 'constructor declaration peer'
            argument = doc['path_declarations'][2]
            assert argument['class'] == 'PPI::Statement::Variable' and argument['container'] == {'class': 'PPI::Structure::List', 'location': [3, 5, 5]}, 'argument variable container'
            assert argument['location'] == [3, 6, 6] and argument['content'] == "my $fh, '<', $path", 'argument variable source'
        elif specimen['id'] == 'boolean-boundary':
            tokens = leaves(site['path_full_statement_parts'])
            assert '||' in tokens and "'fallback.json'" in tokens, 'full boolean source boundary'
            assert site['operand'] == "'0'", 'separate inherited bounded projection'
        elif specimen['id'] == 'word-list':
            assert 'qw(t fixtures x.json)' in leaves(doc['path_declarations'][0]['parts']), 'word-list source retained'
        elif specimen['id'] == 'shadow':
            outer, inner = doc['path_declarations']
            assert outer['container'] != inner['container'] == site['path_container'], 'distinct source containers'
            assert site['path_previous_peer']['location'] == inner['location'], 'inner declaration peer'
        elif specimen['id'] == 'write':
            assert site['path_previous_peer']['location'] == [2, 1, 1], 'intervening write location'
            assert site['path_previous_peer']['class'] != 'PPI::Statement::Variable', 'intervening non-declaration peer'
        elif specimen['id'] == 'scheduled':
            assert any(block['parent_class'] == 'PPI::Statement::Scheduled' for block in site['context']['blocks']), 'scheduled source context'
            assert site['context']['named_sub'] is None, 'scheduled is not named helper'
        elif specimen['id'] == 'heredoc':
            assert site['location'][0] == 4 and "'tests/input.json'" in leaves(site['path_full_statement_parts']), 'real source after inert heredoc'
    return True


def verify_positions(output, requests):
    assert len(output['documents']) == len(requests), 'source population'
    checked = 0
    for doc, request in zip(output['documents'], requests):
        source = request['source']
        assert doc['path'] == request['path'] and doc['source_sha256'] == request['sha256'], 'source identity'
        assert doc['roundtrip'] and not doc['unknown_tokens'], 'source roundtrip'
        offsets = [0]
        offsets.extend(index + 1 for index, char in enumerate(source) if char == '\n')

        def walk(parts):
            nonlocal checked
            for part in parts:
                assert len(part['location']) == 3 and all(type(value) is int and value > 0 for value in part['location']), 'node source location'
                if 'children' in part:
                    walk(part['children'])
                elif part['content'] is not None:
                    line, column, logical = part['location']
                    start = offsets[line - 1] + column - 1
                    assert source[start:start + len(part['content'])] == part['content'], 'leaf source bytes'
                    checked += 1
        for declaration in doc['path_declarations']:
            walk(declaration['parts'])
        for site in doc['sites']:
            walk(site['path_full_statement_parts'])
            assert site['path_full_statement_location'] == site['path_full_statement_parts'][0]['location'], 'statement source location'
    return checked
