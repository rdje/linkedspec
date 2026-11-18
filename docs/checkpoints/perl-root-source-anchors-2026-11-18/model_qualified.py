"""Address source syntax without inferring a Perl binding or evaluated path."""
import hashlib
import json
import re

ROOT_WORDS = {'__FILE__', '__DIR__', 'chdir', 'cwd', 'getcwd', 'abs_path', 'realpath',
              'dirname', 'catfile', 'catdir', 'rel2abs', 'tmpdir', 'tempdir', 'tempfile',
              'File::Spec', 'FindBin', 'Cwd', 'eval', 'do', 'require', 'use',
              'BEGIN', 'UNITCHECK', 'CHECK', 'INIT', 'END', 'my', 'our', 'state', 'local',
              'shift', 'pop', 'caller', 'open', 'sysopen', 'read', 'sysread', 'readline'}
WRITE_OPERATORS = {'=', '+=', '-=', '*=', '/=', '%=', '**=', '.=', 'x=', '<<=', '>>=',
                   '&=', '|=', '^=', '&&=', '||=', '//=', '++', '--', '=~'}
WRITE_WORDS = {'push', 'pop', 'shift', 'unshift', 'splice', 'delete', 'chop', 'chomp',
               'substr', 'vec', 'read', 'sysread', 'recv', 'open', 'sysopen', 'readline'}


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, ensure_ascii=False,
                                     separators=(',', ':')).encode()).hexdigest()


def text(source, node):
    return source[node['start']:node['end']]


def lineage(nodes, index):
    result = []
    while index is not None:
        result.append(index)
        index = nodes[index]['parent']
    return result


def derive(request, native, inherited, closed):
    assert len(request['documents']) == len(native['documents']) == len(inherited['documents']) == len(closed['documents'])
    result = []
    for supplied, doc, old, expressions in zip(request['documents'], native['documents'], inherited['documents'], closed['documents']):
        assert supplied['path'] == doc['path'] == old['path'] == expressions['path']
        assert supplied['sha256'] == doc['source_sha256'] == old['source_sha256'] == expressions['source_sha256']
        nodes, source = doc['nodes'], supplied['source']
        symbols, opaque, roots, writes, declarations = [], [], [], [], []
        significant = [i for i in doc['tokens'] if nodes[i]['class'] not in ('PPI::Token::Whitespace', 'PPI::Token::Comment', 'PPI::Token::Pod')]
        for i, node in enumerate(nodes):
            if node['class'] == 'PPI::Statement::Variable':
                declarations.append(i)
        for position, i in enumerate(significant):
            node = nodes[i]
            spelling = text(source, node)
            if node['class'] == 'PPI::Token::Symbol' or node['class'] == 'PPI::Token::Magic':
                symbols.append(dict(node=i, spelling=spelling, lineage=lineage(nodes, i),
                                    previous=significant[position-1] if position else None,
                                    next=significant[position+1] if position+1 < len(significant) else None))
            # These are potential opaque effects; no absence-of-writes conclusion follows.
            if any(part in node['class'] for part in ('Quote', 'Regexp', 'HereDoc', 'Unknown', 'Unmatched', 'Data')):
                opaque.append(i)
            if spelling in ROOT_WORDS or (node['class'] == 'PPI::Token::Symbol'
                                         and re.search(r'\$(?:ENV|FindBin::|main::|::)', spelling)):
                roots.append(i)
            if ((node['class'] == 'PPI::Token::Operator' and spelling in WRITE_OPERATORS)
                    or (node['class'] == 'PPI::Token::Word' and spelling in WRITE_WORDS)):
                writes.append(i)
        token_locations = {(tuple(nodes[i]['location']), nodes[i]['class'], text(source, nodes[i])): i for i in doc['tokens']}
        sites = []
        for index, site in enumerate(old['sites']):
            i = token_locations[(tuple(site['location']), site['class'], site['raw'])]
            sites.append(dict(index=index, original_sha256=digest(site), node=i, lineage=lineage(nodes, i),
                              role=site['role'], binding='unqualified'))
        candidates = []
        for candidate in expressions['declaration_candidates']:
            original = old['path_declarations'][candidate['index']]
            matches = [i for i in declarations if nodes[i]['location'] == original['location']
                       and nodes[i]['ppi_content_sha256'] == hashlib.sha256(original['content'].encode()).hexdigest()]
            assert len(matches) == 1, 'exact declaration source anchor'
            i = matches[0]
            candidates.append(dict(original=candidate, node=i, lineage=lineage(nodes, i),
                                   same_spelling_symbols=[row['node'] for row in symbols if row['spelling'] == candidate['symbol']],
                                   binding='unqualified same-source spelling candidate'))
        result.append(dict(path=doc['path'], source_sha256=doc['source_sha256'], sites=sites,
                           declaration_candidates=candidates, symbols=symbols,
                           variable_statement_nodes=declarations, opaque_tokens=opaque, opaque_source_gaps=doc['gaps'],
                           root_syntax_tokens=roots, possible_write_syntax_tokens=writes,
                           conditions=['File labels and CWD are separate runtime inputs.',
                                       'Ancestors retain lexical/package/sub/phase syntax; execution order is unqualified.',
                                       'All symbol matches are spellings, including shadowed/caller/environment/generated values.',
                                       'Possible writes and opaque syntax are retained, not an exhaustive effect analysis.',
                                       'Generated/output/readback roles remain inherited; no reached IO or source-origin credit.']))
    return dict(documents=result, source_boundary='static PPI source anchors; no binding/path/callee admission')
