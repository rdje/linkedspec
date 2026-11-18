"""Bounded source-expression candidates, with no Perl binding or callee inference."""
import hashlib
import json
import re

PATH_TEXT = re.compile(r'[A-Za-z0-9_./-]*\Z')
SCALAR = re.compile(r'\$[A-Za-z_]\w*\Z')


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, ensure_ascii=False,
                                     separators=(',', ':')).encode()).hexdigest()


def literal(node, mode=False):
    raw = node.get('content') or ''
    family = node['class']
    if family == 'PPI::Token::Quote::Single' and raw[:1] == raw[-1:] == "'":
        value = raw[1:-1]
    elif family == 'PPI::Token::Quote::Double' and raw[:1] == raw[-1:] == '"':
        value = raw[1:-1]
    elif family == 'PPI::Token::Quote::Literal':
        match = re.fullmatch(r'q\s*([^\w\s])([^\s]*)([^\w\s])', raw)
        if not match or {'(': ')', '[': ']', '{': '}', '<': '>'}.get(match[1], match[1]) != match[3]:
            return None
        value = match[2]
    else:
        return None
    allowed = re.fullmatch(r'[A-Za-z0-9_./<>:()|-]+', value) if mode else PATH_TEXT.fullmatch(value)
    if not allowed:
        return None
    if not mode and node.get('literal_ascii') != value:
        return None
    return value


def groups(parts):
    """Split significant top-level comma syntax; never expand a Perl list."""
    result = [[]]
    for part in parts:
        if part['class'] == 'PPI::Token::Operator' and part.get('content') == ',':
            result.append([])
        else:
            result[-1].append(part)
    if result and not result[-1]:
        result.pop()  # A single trailing comma remains source syntax.
    return result if result and all(result) else None


def list_parts(node):
    children = node.get('children', [])
    if node['class'] != 'PPI::Structure::List' or len(children) != 1:
        return None
    statement = children[0]
    return statement.get('children') if statement['class'].startswith('PPI::Statement') else None


def expression(parts, constructors=True):
    """Recognize literals, grouping, concatenation and bounded class constructors."""
    def atom(index):
        if index >= len(parts):
            return None
        node = parts[index]
        value = literal(node)
        if value is not None:
            return dict(kind='literal', value=value, location=node['location']), index + 1
        inside = list_parts(node)
        if inside is not None:
            nested = expression(inside, constructors)
            return (dict(kind='group', expression=nested, location=node['location']), index + 1) if nested else None
        if constructors and index + 3 < len(parts):
            head, arrow, method, arguments = parts[index:index + 4]
            if (head['class'] == 'PPI::Token::Word' and head.get('content') == 'File::Spec'
                    and arrow['class'] == 'PPI::Token::Operator' and arrow.get('content') == '->'
                    and method['class'] == 'PPI::Token::Word' and method.get('content') in ('catfile', 'catdir')):
                inside = list_parts(arguments)
                separated = groups(inside) if inside is not None else None
                if separated and 1 <= len(separated) <= 16:
                    # Nested constructors and list expansion remain unqualified.
                    args = [expression(group, False) for group in separated]
                    if all(arg is not None for arg in args):
                        return dict(kind='constructor', method=method['content'], arguments=args,
                                    location=head['location']), index + 4
        return None

    first = atom(0)
    if first is None:
        return None
    terms, index = [first[0]], first[1]
    while index < len(parts):
        operator = parts[index]
        if operator['class'] != 'PPI::Token::Operator' or operator.get('content') != '.':
            return None
        following = atom(index + 1)
        if following is None:
            return None
        terms.append(following[0])
        index = following[1]
    return terms[0] if len(terms) == 1 else dict(kind='concat', terms=terms)


def request_key(request):
    return json.dumps(request, sort_keys=True, separators=(',', ':'))


def value(ast, observations, requests):
    if ast['kind'] == 'literal':
        return ast['value']
    if ast['kind'] == 'group':
        return value(ast['expression'], observations, requests)
    if ast['kind'] == 'concat':
        terms = [value(term, observations, requests) for term in ast['terms']]
        return ''.join(terms) if all(term is not None for term in terms) else None
    assert ast['kind'] == 'constructor'
    args = [value(arg, observations, requests) for arg in ast['arguments']]
    assert all(arg is not None for arg in args), 'constructor arguments are closed and unnested'
    request = dict(method=ast['method'], arguments=args)
    key = request_key(request)
    requests[key] = request
    return observations.get(key)


def open_operand(site):
    parts = list(site['path_full_statement_parts'])
    if not parts or parts[0]['class'] != 'PPI::Token::Word' or parts[0].get('content') != 'open':
        return dict(status='unqualified-context')
    if parts[0]['location'] != site['location']:
        return dict(status='unqualified-context')
    rest = parts[1:]
    if rest and rest[-1].get('content') == ';':
        rest.pop()
    parenthesized = bool(rest and rest[0]['class'] == 'PPI::Structure::List')
    if parenthesized:
        arguments = list_parts(rest[0])
        tail = rest[1:]
        if arguments is None or (tail and (tail[0]['class'] != 'PPI::Token::Operator'
                                          or tail[0].get('content') not in ('or', '||'))):
            return dict(status='unqualified-call-tail')
    else:
        # Low-precedence `or` separates the source error tail. `||` stays in
        # the operand, unlike the older bounded projection.
        boundary = next((index for index, node in enumerate(rest)
                         if node['class'] == 'PPI::Token::Operator' and node.get('content') == 'or'), len(rest))
        arguments, tail = rest[:boundary], rest[boundary:]
    separated = groups(arguments)
    if separated is None or len(separated) != 3:
        return dict(status='unqualified-argument-groups')
    handle = separated[0]
    if handle and handle[0].get('content') == 'my':
        handle = handle[1:]
    if len(handle) != 1 or handle[0]['class'] != 'PPI::Token::Symbol':
        return dict(status='unqualified-handle')
    mode = literal(separated[1][0], True) if len(separated[1]) == 1 else None
    if mode != site.get('mode'):
        return dict(status='unqualified-mode')
    operand = separated[2]
    return dict(status='source-arguments', mode=mode, parenthesized=parenthesized,
                operand=operand, tail=tail, ast=expression(operand),
                scalar=operand[0]['content'] if len(operand) == 1
                and operand[0]['class'] == 'PPI::Token::Symbol' and SCALAR.fullmatch(operand[0]['content']) else None,
                matches_inherited_projection=operand == site['path_operand_parts'])


def declaration(row):
    if row['container']['class'] not in ('PPI::Document', 'PPI::Structure::Block'):
        return None
    parts = row['parts']
    if (len(parts) < 5 or parts[0].get('content') != 'my'
            or parts[1]['class'] != 'PPI::Token::Symbol' or not SCALAR.fullmatch(parts[1]['content'])
            or parts[2]['class'] != 'PPI::Token::Operator' or parts[2].get('content') != '='
            or parts[-1].get('content') != ';'):
        return None
    return dict(symbol=parts[1]['content'], expression=parts[3:-1], ast=expression(parts[3:-1]))


def derive(corpus, observations=None):
    observations = observations or {}
    requests, documents = {}, []
    for doc in corpus['documents']:
        sites, candidates = [], []
        for index, site in enumerate(doc['sites']):
            syntax = open_operand(site) if 'path_operand_parts' in site else None
            if syntax and syntax.get('ast'):
                syntax['model_value'] = value(syntax['ast'], observations, requests)
            sites.append(dict(index=index, original_sha256=digest(site), direct=syntax))
        wanted = {row['direct']['scalar'] for row in sites
                  if row['direct'] and row['direct'].get('scalar')}
        for index, row in enumerate(doc['path_declarations']):
            candidate = declaration(row)
            if candidate is None or candidate['symbol'] not in wanted:
                continue
            candidate.update(index=index, original_sha256=digest(row),
                             matching_site_indices=[site['index'] for site in sites if site['direct']
                                                    and site['direct'].get('scalar') == candidate['symbol']],
                             binding='unqualified same-source spelling candidate')
            if candidate['ast'] is not None:
                candidate['model_value'] = value(candidate['ast'], observations, requests)
            candidates.append(candidate)
        documents.append(dict(path=doc['path'], source_sha256=doc['source_sha256'], sites=sites,
                              declaration_candidates=candidates))
    return dict(source_corpus_sha256=digest(corpus), documents=documents,
                constructor_requests=[requests[key] for key in sorted(requests)],
                conditions=['Source model only; no actual callee or evaluated application value.',
                            'File::Spec model values are the retained public API observations on the recorded host.',
                            'Same-source variable spellings do not prove binding, order, scope, phase or write freedom.',
                            'Candidate file lookup assumes the repository working directory; root2 must qualify that condition.'])
