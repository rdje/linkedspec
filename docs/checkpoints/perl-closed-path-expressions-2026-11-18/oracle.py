"""Authored examples and independent boundaries for closed source candidates."""


def verify_specimens(analysis, specimens):
    assert len(analysis['documents']) == len(specimens), 'specimen population'
    for doc, specimen in zip(analysis['documents'], specimens):
        assert doc['path'] == 'specimen:' + specimen['id'], 'specimen identity'
        direct = [row['direct'].get('model_value') if row['direct'] else None for row in doc['sites']]
        assert direct == specimen['direct'], 'authored direct values'
        initializers = [row['model_value'] for row in doc['declaration_candidates'] if row.get('ast') is not None]
        assert initializers == specimen['closed_initializers'], 'authored initializer values'
        for row in doc['declaration_candidates']:
            assert row['binding'] == 'unqualified same-source spelling candidate', 'binding remains unqualified'
        if 'projection_match' in specimen:
            assert doc['sites'][0]['direct']['matches_inherited_projection'] is specimen['projection_match'], 'full operand boundary'
        if specimen['id'] == 'scope-write-candidates':
            assert len(doc['declaration_candidates']) == 2, 'distinct scope candidates survive'
    assert len(analysis['conditions']) == 4, 'source conditions retained'
