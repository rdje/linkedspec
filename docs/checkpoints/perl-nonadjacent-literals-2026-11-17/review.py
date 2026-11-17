"""Readonly historical recovery. --current explicitly checks current source bodies."""
import argparse
import copy
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile
import logic

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
PRIOR=Path('docs/checkpoints/perl-other-io-2026-11-17')
ADJACENT=Path('docs/checkpoints/perl-variable-literal-qualification-2026-11-17')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def archive(data,identities):
    result={}
    with tarfile.open(fileobj=io.BytesIO(data),mode='r:gz') as tar:
        for member in tar:
            assert member.isfile() and not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            assert member.name not in result, 'duplicate archive member'
            body=tar.extractfile(member).read()
            row=identities[member.name]
            assert (len(body),sha(body),stat.S_IMODE(member.mode))==(row['bytes'],row['sha256'],row['mode']), 'archive identity'
            result[member.name]=(body,row['mode'])
    assert set(result)==set(identities), 'archive population'
    return result


def git_inputs():
    records={}
    for name in ('git-inputs.json','additional-git-inputs.json'):
        for path,row in json.loads((BASE/name).read_bytes()).items():
            assert path not in records or records[path]==row
            records[path]=row
    result={}
    for path,row in records.items():
        assert not Path(path).is_absolute() and '..' not in Path(path).parts
        blob=subprocess.check_output(['git','rev-parse',row['revision']+':'+path],text=True).strip()
        assert blob==row['blob'], 'Git blob'
        body=subprocess.check_output(['git','cat-file','blob',blob])
        assert (len(body),sha(body))==(row['bytes'],row['sha256']), 'Git byte identity'
        result[path]=(body,row['mode'])
    return result


def sources_from(inputs):
    bodies={p:b for p,(b,m) in inputs.items()}
    refs=json.loads(bodies[str(PRIOR/'references.json')])
    for path,row in refs.items():
        assert (len(bodies[path]),sha(bodies[path]),inputs[path][1])==(row['bytes'],row['sha256'],row['mode']), 'inherited input identity'
    plan=json.loads(bodies[str(ADJACENT/'plan.json')])
    request=json.loads(gzip.decompress(bodies[plan['prior']+'/commands/consumers-stdin.gz']))
    ids=json.loads(bodies['docs/checkpoints/perl-consumer-roles-2026-11-16/identities.json'])
    sources={}
    for d in request['documents']:
        body=d['source'].encode()
        assert sha(body)==d['sha256']==ids[d['path']]['sha256']
        sources[d['path']]=(body,ids[d['path']]['mode'])
    assert sorted(sources)==plan['original_consumers']
    named=archive(bodies[plan['named']+'/inputs.tar.gz'],json.loads(bodies[plan['named']+'/identities.json']))
    for path in plan['named_context']:
        assert path not in sources or sources[path]==named[path]
        sources[path]=named[path]
    assert sorted(sources)==plan['sources'], 'source population'
    return plan,sources


def raw_quote(q):
    raw=q['content']
    if raw[:1] in ("'",'"') and raw[-1:]==raw[:1]:
        value=raw[1:-1]
    else:
        match=re.fullmatch(r'(?:q|qq)([^A-Za-z0-9_\s])(.*)',raw,re.S)
        assert match, 'unsupported quote wrapper'
        left,tail=match.groups()
        right={'{':'}','[':']','(':')','<':'>'}.get(left,left)
        assert tail.endswith(right), 'quote wrapper'
        value=tail[:-1]
    assert q['literal']==value, 'quoted literal identity'
    return value


def source_at(source,location,text):
    line,col,_=location
    lines=source.decode().splitlines(keepends=True)
    offset=sum(len(x) for x in lines[:line-1])+col-1
    assert source.decode()[offset:offset+len(text)]==text, 'declaration source slice'


def validate_documents(output,request):
    assert output['ppi_version']==request['ppi_version'], 'PPI version'
    assert [d['path'] for d in output['documents']]==[d['path'] for d in request['documents']], 'document population'
    for observed,expected in zip(output['documents'],request['documents']):
        assert observed['source_sha256']==expected['sha256']==sha(expected['source'].encode()), 'source body'
        assert observed['roundtrip'] and not observed['unknown_tokens'], 'roundtrip'


def channel(prefix,name):
    return gzip.decompress(Path(str(BASE/prefix)+'-'+name+'.gz').read_bytes())


def command(prefix,script,request):
    data=json.dumps(request,sort_keys=True,ensure_ascii=False).encode()
    record=json.loads(Path(str(BASE/prefix)+'.json').read_bytes())
    assert record==dict(argv=['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/script)],cwd='.',stdin_bytes=len(data),stdin_sha256=sha(data)), 'actual command'
    assert Path(str(BASE/prefix)+'-exit.txt').read_text()=='0\n' and not channel(prefix,'stderr'), 'native channels'
    output=json.loads(channel(prefix,'stdout'))
    validate_documents(output,request)
    return output


def site_contract(actual,prior):
    assert len(actual)==len(prior), 'site population'
    for d,old in zip(actual,prior):
        assert d['path']==old['path'], 'site document'
        assert len(d['sites'])==len(old['sites']), 'site population'
        for s,p in zip(d['sites'],old['sites']):
            for key in ('ordinal','class','word','raw','location','statement','role','mode','operand','handle'):
                assert s.get(key)==p.get(key), 'source site '+key


def specimen_request(rows,version):
    return dict(ppi_version=version,documents=[dict(path='specimen:'+s['id'],source=s['source'],sha256=sha(s['source'].encode())) for s in rows])


def report(current=False):
    inputs=git_inputs()
    frozen={}
    for label in ('probe','inventory','checks','review','qualified'):
        values=archive((BASE/(label+'-before.tar.gz')).read_bytes(),json.loads((BASE/(label+'-before-identities.json')).read_bytes()))
        for name,pair in values.items():
            if name.startswith(str(BASE)+'/') and name.endswith(('.py','.pl','.json')):
                if not (label=='review' and name==str(BASE/'review.py')):
                    assert Path(name).read_bytes()==pair[0] and stat.S_IMODE(Path(name).stat().st_mode)==pair[1], 'frozen instrument/input'
            if name in frozen and not (label=='qualified' and name==str(BASE/'review.py')):
                assert frozen[name]==pair, 'overlapping frozen identity'
            frozen[name]=pair
    plan,sources=sources_from(inputs)
    request=json.loads(gzip.decompress((BASE/'probe-stdin.gz').read_bytes()))
    assert request==dict(ppi_version=plan['ppi_version'],documents=[dict(path=n,source=sources[n][0].decode(),sha256=sha(sources[n][0])) for n in plan['sources']]), 'full source request'
    ids=json.loads((BASE/'sources.json').read_bytes())
    assert ids=={n:dict(bytes=len(b),sha256=sha(b),mode=m) for n,(b,m) in sources.items()}, 'source identities'
    # Probe used the same canonical serialization as the later commands.
    def captured(label,script):
        data=json.dumps(request,sort_keys=True,ensure_ascii=False).encode()
        row=json.loads((BASE/(label+'-command.json')).read_bytes())
        assert row==dict(argv=['bash','tools/project_data_run.sh','env','PERL5LIB=','PERL5OPT=','perl',str(BASE/script)],cwd='.',stdin_bytes=len(data),stdin_sha256=sha(data)), 'actual corpus command'
        assert (BASE/(label+'-exit.txt')).read_text()=='0\n' and not channel(label,'stderr')
        output=json.loads(channel(label,'stdout')); validate_documents(output,request)
        return output
    inspected=captured('probe','inspect.pl')
    inventory=captured('inventory','inventory.pl')
    old=json.loads(gzip.decompress(inputs[str(PRIOR/'commands/corpus-stdout.gz')][0]))
    site_contract(inventory['documents'],old['documents'])
    assert sum(len(d['sites']) for d in inspected['documents'])==sum(s['word']=='open' for d in inventory['documents'] for s in d['sites']), 'all open words'
    for a,b in zip(inspected['documents'],inventory['documents']):
        opens=[s for s in b['sites'] if s['word']=='open']
        assert [(s['ordinal'],s['raw_word'],s['location'],s['statement']) for s in a['sites']]==[(s['ordinal'],s['raw'],s['location'],s['statement']) for s in opens], 'all open identities'
    candidates=[]; plain_declarations=[]; operand_relations=[]; unresolved=[]
    for a,b in zip(inspected['documents'],inventory['documents']):
        for v in b['variables']:
            value=logic.plain(v)
            if value:
                source_at(sources[b['path']][0],v['location'],v['content'])
                raw_quote(next(q for q in v['quotes'] if q['content']==v['direct_children'][3]['content']))
                plain_declarations.append(dict(parent=b['path'],location=v['location'],symbol=value[0],source_path=value[1],scope=v['scope']))
        for s in b['sites']:
            if s['role'].startswith('unresolved-file-'):
                unresolved.append(dict(parent=b['path'],**s))
                for v in b['variables']:
                    if s['operand'] in v['symbols']:
                        operand_relations.append(dict(parent=b['path'],open=s['location'],operand=s['operand'],declaration=v['location'],content=v['content'],plain=logic.plain(v),scope=v['scope']))
        candidates.extend(logic.classify(a,b))
    assert len(candidates)==1 and candidates[0]['qualification']=='adjacent-source-shape', 'no new nonadjacent source binding'
    old_adj=json.loads(gzip.decompress(inputs[str(ADJACENT/'commands/corpus-stdout.gz')][0]))
    expected=[dict(parent=d['path'],ordinal=s['ordinal'],location=s['location'],statement=s['statement'],**s['binding']) for d in old_adj['documents'] for s in d['sites'] if s['matched']]
    assert len(expected)==1
    for key in ('parent','ordinal','location','statement','symbol','mode','source_path','declaration','declaration_location','parent_class'):
        assert candidates[0][key]==expected[0][key], 'adjacent preservation '+key
    target=expected[0]['path']
    targets=archive(inputs[str(ADJACENT/'targets.tar.gz')][0],json.loads(inputs[str(ADJACENT/'targets-identities.json')][0]))
    assert target in targets and inputs[target]==targets[target], 'baseline target body'
    specimens=json.loads((BASE/'specimens.json').read_bytes())
    healthy=logic.specimen_projection(command('commands/specimens-inspect','inspect.pl',specimen_request(specimens,plan['ppi_version'])),command('commands/specimens-inventory','inventory.pl',specimen_request(specimens,plan['ppi_version'])))
    assert healthy==[s['expected'] for s in specimens], 'independent specimens'
    changed=dict(specimens[0],source=specimens[0]['source'].replace("my $marker='unchanged';","$path='tests/changed.json';"))
    red=logic.specimen_projection(command('commands/write-inspect','inspect.pl',specimen_request([changed],plan['ppi_version'])),command('commands/write-inventory','inventory.pl',specimen_request([changed],plan['ppi_version'])))
    assert red!=[specimens[0]['expected']] and red[0][0]['qualification']=='excluded-gap', 'actual source write RED'
    controls=[]
    for label,mutation,oracle in (
        ('document population',lambda x:x['documents'].pop(),lambda x:validate_documents(x,request)),
        ('source body',lambda x:x['documents'][0].update(source_sha256='0'*64),lambda x:validate_documents(x,request)),
        ('site population',lambda x:next(d for d in x['documents'] if d['sites'])['sites'].pop(),lambda x:site_contract(x['documents'],old['documents'])),
        ('source site role',lambda x:next(s for d in x['documents'] for s in d['sites']).update(role='invented'),lambda x:site_contract(x['documents'],old['documents'])),
        ('source site operand',lambda x:next(s for d in x['documents'] for s in d['sites'] if 'operand' in s).update(operand='invented'),lambda x:site_contract(x['documents'],old['documents'])),
    ):
        damaged=copy.deepcopy(inventory); mutation(damaged)
        try: oracle(damaged)
        except AssertionError as e:
            assert str(e)==label,(label,str(e)); controls.append(label)
        else: raise AssertionError('control survived '+label)
    q=dict(content="'tests/input.json'",literal='tests/wrong.json')
    try: raw_quote(q)
    except AssertionError as e:
        assert str(e)=='quoted literal identity'; controls.append(str(e))
    else: raise AssertionError('quote control survived')
    r=copy.deepcopy(healthy); r[0][0]['qualification']='excluded-gap'
    assert r!=[s['expected'] for s in specimens]; controls.append('binding qualification')
    damaged=bytearray(targets[target][0]); damaged[0]^=1
    assert sha(damaged)!=sha(inputs[target][0]); controls.append('target body')
    if current:
        for name,(body,mode) in {**sources,target:targets[target]}.items():
            assert Path(name).read_bytes()==body and stat.S_IMODE(Path(name).stat().st_mode)==mode, 'current source/target identity'
    return dict(result='PASS',boundary='historical retained source forms',source_documents=len(sources),sites=sum(len(d['sites']) for d in inventory['documents']),
        open_words=sum(len(d['sites']) for d in inspected['documents']),quoted_variable_statements=sum(len(d['variables']) for d in inventory['documents']),
        bounded_literal_declarations=len(plain_declarations),new_nonadjacent_bindings=sum(r['qualification']=='nonadjacent-source-shape' for r in candidates),
        preserved_adjacent_bindings=len(candidates),unresolved_file_operands=len(unresolved),quoted_operand_relations=operand_relations,
        specimens=len(specimens),actual_changed_source='RED at both lexer exits0: intervening path write',rejected_controls=controls,
        current_inputs=len(sources)+1 if current else None,baseline=dict(path=target,bytes=len(targets[target][0]),sha256=sha(targets[target][0]),mode=targets[target][1]),
        candidates=candidates,unresolved=unresolved,plain_declarations=plain_declarations)


if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('--current',action='store_true'); args=p.parse_args()
    r=report(args.current)
    r['quoted_symbol_cooccurrences']=len(r.pop('quoted_operand_relations'))
    for k in ('candidates','unresolved','plain_declarations'): r.pop(k)
    print(json.dumps(r,sort_keys=True))
