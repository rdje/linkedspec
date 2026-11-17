"""Pure bounded source projection. No source programs or old writers execute."""
import re


def plain(variable):
    children=variable['direct_children']
    if variable['type']!='my' or len(children)!=5:
        return None
    if [c['content'] for c in (children[0],children[2],children[4])] != ['my','=',';']:
        return None
    symbol=children[1]['content']
    if children[1]['class']!='PPI::Token::Symbol' or not re.fullmatch(r'\$[A-Za-z_]\w*',symbol):
        return None
    quotes=[q for q in variable['quotes'] if q['content']==children[3]['content'] and q['class']==children[3]['class']]
    if len(quotes)!=1 or not quotes[0]['literal']:
        return None
    value=quotes[0]['literal']
    if not re.fullmatch(r'[A-Za-z0-9_./-]+',value) or value.startswith('/') or '..' in value.split('/'):
        return None
    normalized='/'.join(p for p in value.split('/') if p and p!='.')
    return (symbol,value,normalized) if normalized else None


def classify(inspected,inventory):
    assert inspected['path']==inventory['path'], 'document identity'
    variables={tuple(v['location']):v for v in inventory['variables']}
    result=[]
    for site in inspected['sites']:
        for decl in (site['binding'] or {}).get('declarations',[]):
            reasons=[]
            for gap in decl['gap']:
                variable=variables.get(tuple(gap['location']))
                if decl['symbol'] in gap['symbols']:
                    reasons.append('intervening symbol use or declaration')
                elif not variable or variable['content']!=gap['content'] or not plain(variable):
                    reasons.append('gap outside bounded unrelated literal declarations')
            result.append(dict(parent=inspected['path'],ordinal=site['ordinal'],location=site['location'],statement=site['statement'],
                **decl,qualification='excluded-gap' if reasons else 'nonadjacent-source-shape' if decl['gap'] else 'adjacent-source-shape',
                exclusions=reasons))
    return result


def specimen_projection(inspected,inventory):
    return [[dict(symbol=r['symbol'],source_path=r['source_path'],qualification=r['qualification'],gap=len(r['gap']),scope=r['scope'])
        for r in classify(d,i)] for d,i in zip(inspected['documents'],inventory['documents'])]
