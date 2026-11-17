"""Bounded source relations. Groups and spellings never imply evaluated arguments."""
from collections import Counter
import re

FILE_READ = {'literal-input-declaration', 'unresolved-file-input-operand'}
SCALAR = re.compile(r'\$[A-Za-z_]\w*\Z')


def signature(sub):
    statements = sub['body_statements']
    if not statements:
        return None
    first = statements[0]
    parts = first['parts']
    if first['class'] != 'PPI::Statement::Variable' or len(parts) != 5:
        return None
    if [parts[i]['content'] for i in (0, 2, 4)] != ['my', '=', ';']:
        return None
    left, right = parts[1]['content'], parts[3]['content']
    if right == '@_' and parts[1]['class'] == 'PPI::Structure::List':
        match = re.fullmatch(r'\(\s*(\$[A-Za-z_]\w*(?:\s*,\s*\$[A-Za-z_]\w*)*)\s*\)', left)
        if match:
            names = re.findall(r'\$[A-Za-z_]\w*', match[1])
            if len(set(names)) == len(names):
                return dict(kind='tuple-copy-source', slots={name: i for i, name in enumerate(names)}, declarations=[first], prefix_length=1)
    if SCALAR.fullmatch(left) and right == 'shift':
        declarations = []
        slots = {}
        for statement in statements:
            items = statement['parts']
            if statement['class'] != 'PPI::Statement::Variable' or len(items) != 5:
                break
            if [items[i]['content'] for i in (0, 2, 3, 4)] != ['my', '=', 'shift', ';']:
                break
            name = items[1]['content']
            if not SCALAR.fullmatch(name) or name in slots:
                break
            slots[name] = len(slots)
            declarations.append(statement)
        return dict(kind='leading-shift-source', slots=slots, declarations=declarations, prefix_length=len(declarations))
    return None


def arguments(parts):
    if parts is None:
        return None
    if not parts:
        return []
    groups = [[]]
    for part in parts:
        if part['content'] in (',', '=>'):
            if not groups[-1]:
                return None
            groups.append([])
        else:
            groups[-1].append(part)
    return groups if groups[-1] else None


def scalar_group(parts):
    if len(parts) != 1:
        return False
    item = parts[0]
    return (item['class'].startswith('PPI::Token::Quote::')
        or (item['class'] == 'PPI::Token::Symbol' and SCALAR.fullmatch(item['content']) is not None)
        or item['class'].startswith('PPI::Token::Number'))


def project(output):
    definitions = []
    routes = []
    words = []
    for document in output['documents']:
        parent = document['path']
        subs = {tuple(sub['location']): sub for sub in document['subroutines']}
        selected = {}
        for site in document['sites']:
            if site['role'] not in FILE_READ:
                continue
            named = site['context']['named_sub']
            row = dict(parent=parent, ordinal=site['ordinal'], location=site['location'], mode=site['mode'],
                operand=site['operand'], statement=site['statement'], context=site['context'], formal_slot=None)
            if not named:
                row['qualification'] = 'no-named-helper-context'
            else:
                key = tuple(named['location'])
                assert key in subs, 'named definition source'
                sub = subs[key]
                selected[key] = sub
                row['definition_location'] = sub['location']
                row['definition_name'] = sub['name']
                formal = signature(sub)
                if site['context']['anonymous_before_named']:
                    row['qualification'] = 'anonymous-before-named'
                elif not formal and re.fullmatch(r'\$_\[(0|[1-9][0-9]*)\]', site['operand']) and sub['body_statements'][0]['location'] == site['location']:
                    row.update(qualification='direct-argument-open-source', formal_slot=int(re.fullmatch(r'\$_\[(0|[1-9][0-9]*)\]', site['operand'])[1]),
                        formal_kind='direct-argument-element-source', formal_declarations=[])
                elif not formal:
                    row['qualification'] = 'formal-outside-bounded-leading-grammar'
                elif site['operand'] not in formal['slots']:
                    row['qualification'] = 'operand-not-a-bounded-formal'
                else:
                    index = formal['prefix_length']
                    direct = sub['body_statements'][index] if index < len(sub['body_statements']) else None
                    if not direct or direct['location'] != site['location']:
                        row['qualification'] = 'intervening-or-nested-source'
                    else:
                        row.update(qualification='adjacent-formal-open-source', formal_slot=formal['slots'][site['operand']],
                            formal_kind=formal['kind'], formal_declarations=formal['declarations'])
            routes.append(row)
        local = {}
        for key, sub in selected.items():
            row = dict(parent=parent, name=sub['name'], location=sub['location'], source_region=sub['source_region'],
                context=sub['context'], signature=signature(sub), body_location=sub['body_location'])
            definitions.append(row)
            local.setdefault(sub['name'], []).append(row)
        all_names = Counter(sub['name'] for sub in document['subroutines'] if sub['body_location'] is not None)
        for word in document['helper_words']:
            row = dict(parent=parent, **word, formal_relations=[])
            groups = arguments(word['argument_parts'])
            row['source_argument_groups'] = groups
            if word['role'] != 'unqualified-source-word':
                row['qualification'] = 'excluded-' + word['role']
            elif word['style'] != 'parenthesized' or groups is None:
                row['qualification'] = 'unbounded-call-form'
            elif word['raw'] not in local:
                row['qualification'] = 'no-local-read-definition'
            elif all_names[word['raw']] != 1:
                row['qualification'] = 'ambiguous-local-definitions'
            elif document['packages']:
                row['qualification'] = 'package-lookup-unqualified'
            else:
                definition = local[word['raw']][0]
                matching = [r for r in routes if r['parent'] == parent and r.get('definition_location') == definition['location']
                    and r['qualification'] in ('adjacent-formal-open-source', 'direct-argument-open-source')]
                if definition['context']['blocks']:
                    row['qualification'] = 'guarded-definition-unqualified'
                elif not matching:
                    row['qualification'] = 'no-bounded-formal-open-relation'
                else:
                    row['qualification'] = 'same-source-named-call-form'
                    for route in matching:
                        slot = route['formal_slot']
                        group = groups[slot] if slot < len(groups) else None
                        row['formal_relations'].append(dict(definition_location=definition['location'], open_ordinal=route['ordinal'],
                            formal_slot=slot, argument_group=group,
                            cardinality='scalar-source-prefix' if group is not None and all(scalar_group(g) for g in groups[:slot + 1])
                            else 'missing-or-list-expansion-unqualified'))
            words.append(row)
    return dict(definitions=definitions, file_read_routes=routes, helper_words=words,
        counts=dict(documents=len(output['documents']), definitions=len(definitions), file_read_routes=len(routes), helper_words=len(words),
            route_qualifications=dict(Counter(r['qualification'] for r in routes)),
            word_qualifications=dict(Counter(r['qualification'] for r in words)),
            relation_cardinalities=dict(Counter(r['cardinality'] for w in words for r in w['formal_relations']))))


def specimen_view(output):
    projection = project(output)
    return dict(routes=[dict(parent=r['parent'], qualification=r['qualification'], formal_slot=r['formal_slot']) for r in projection['file_read_routes']],
        calls=[dict(parent=w['parent'], qualification=w['qualification'], relations=[dict(formal_slot=r['formal_slot'], cardinality=r['cardinality'],
            argument=''.join(p['content'] for p in r['argument_group']) if r['argument_group'] is not None else None) for r in w['formal_relations']])
            for w in projection['helper_words'] if w['role'] != 'declaration-word'])
