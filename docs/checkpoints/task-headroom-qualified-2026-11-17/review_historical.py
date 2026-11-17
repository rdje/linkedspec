"""Readonly independent epoch preservation and nested-node intake recovery."""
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

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
TREE='PHASE6-DOCUMENTATION'
OWNER='TYPE-REFERENCE-BOOK.1.2.23.4.40'
HEAD='10c48d48f8c24fb095e047b71f29f0819177ad74'
TARGET='docs/tasks/'+TREE+'.md'
CORE=('Status','Goal','Acceptance','Dependencies','Children','Parent','Verification tier','Focused checks','Canonical trigger',
    'Claim verification','Commit','Commit subject','Planned verification tier','Planned focused checks','Planned canonical trigger',
    'Planned claim verification','Superseded by')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def archive(label,identity_name):
    ids=json.loads((BASE/identity_name).read_bytes())
    rows={}
    with tarfile.open(BASE/(label+'.tar.gz'),'r:gz') as packed:
        for member in packed:
            assert member.isfile() and member.name not in rows
            assert not Path(member.name).is_absolute() and '..' not in Path(member.name).parts
            body=packed.extractfile(member).read()
            row=ids[member.name]
            assert (len(body),sha(body),stat.S_IMODE(member.mode))==(row['bytes'],row['sha256'],row['mode']),'archive identity'
            rows[member.name]=(body,row['mode'])
    assert set(rows)==set(ids),'archive population'
    return rows


def split(body):
    assert body.count(b'## Current Frontier\n')==1,'frontier marker'
    content,tail=body.split(b'## Current Frontier\n')
    all_ids=re.findall(rb'^[ \t]*- ID: `([^`\n]+)`\n',content,re.M)
    matches=list(re.finditer(rb'^- ID: `([^`\n]+)`\n',content,re.M))
    ids=[m[1] for m in matches]
    assert all_ids==ids and len(set(ids))==len(ids),'complete flat ID population'
    rows={m[1].decode():content[m.start():matches[i+1].start() if i+1<len(matches) else len(content)] for i,m in enumerate(matches)}
    return content[:matches[0].start()],rows,b'## Current Frontier\n'+tail


def fields(node):
    rows=[]
    for line in node.splitlines(keepends=True)[1:]:
        match=re.match(rb'^  ([A-Za-z][A-Za-z /()-]*):',line)
        if match:
            rows.append((match[1].decode(),line))
        elif line.startswith((b'    ',b'\t')):
            assert rows,'continuation before field'
            rows[-1]=(rows[-1][0],rows[-1][1]+line)
        else:
            assert not line.strip(),'unqualified source node content'
    return rows


def preservation(before,after,manifest):
    prefix,old,tail=split(before)
    new_prefix,current,new_tail=split(after)
    assert list(old)==list(current),'ordered ID population'
    assert prefix==new_prefix,'prefix'
    assert tail==new_tail,'frontier and full tail'
    assert manifest['source_commit']==HEAD and manifest['source_path']==TARGET,'manifest source'
    assert manifest['sha256']==sha(before) and manifest['bytes']==len(before),'source hash'
    selected=set(manifest['selected'])
    assert len(selected)==len(manifest['selected']) and selected<=set(old),'manifest selection'
    for key,node in old.items():
        source_fields=fields(node)
        for label in CORE:
            assert sum(name==label for name,value in source_fields)<=1,'duplicate source contract'
        if key not in selected:
            assert current[key]==node,'complete unselected body'
            continue
        assert set(name for name,value in source_fields)-set(CORE)=={'Verification'},'selected commentary only'
        current_fields=fields(current[key])
        for label in CORE:
            assert [value for name,value in current_fields if name==label]==[value for name,value in source_fields if name==label],'current contract '+label
        pointer=(f'  Narrative epoch: `{OWNER}`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py '
            f'--tree {TREE} --epoch {OWNER} --id {key}`.\n\n').encode()
        expected=node.splitlines(keepends=True)[0]+b''.join(value for name,value in source_fields if name in CORE)+pointer
        assert current[key]==expected,'exact selected pointer'
    return old,selected,tail


def report(current=False):
    epoch=archive('epoch-before','epoch-inputs.json')
    qualified=archive('qualification-before','qualification-identities.json')
    recovered=archive('review-before','review-identities.json')
    historical=archive('historical-before','historical-identities.json')
    for rows in (epoch,qualified,recovered,historical):
        for name,pair in rows.items():
            if name.startswith(str(BASE)+'/') and name.endswith('.py'):
                assert (Path(name).read_bytes(),stat.S_IMODE(Path(name).stat().st_mode))==pair,'frozen producer'
    before=epoch[TARGET][0]
    assert subprocess.check_output(['git','show',HEAD+':'+TARGET])==before,'Git source bytes'
    after=gzip.decompress((BASE/'target-after.md.gz').read_bytes())
    manifest=json.loads((BASE/'epoch-manifest.json').read_bytes())
    blob=subprocess.check_output(['git','rev-parse',HEAD+':'+TARGET],text=True).strip()
    assert manifest['source_blob']==blob,'source blob'
    old,selected,tail=preservation(before,after,manifest)
    result=json.loads((BASE/'epoch-result.json').read_bytes())
    assert result['before_bytes']==len(before) and result['after_bytes']==len(after)
    assert result['renewed_bytes']==len(before)-len(after)==2955
    assert result['selected']==len(selected)==8 and result['ids']==len(old)==9
    query_rows=json.loads((BASE/'queries.json').read_bytes())
    assert [row['id'] for row in query_rows]==[None,*old],'public query population'
    for item in query_rows:
        label=item['label']
        expected=before if item['id'] is None else old[item['id']]
        output=gzip.decompress((BASE/(label+'-stdout.gz')).read_bytes())
        assert output==expected and item['bytes']==len(output) and item['sha256']==sha(output),'public exact source query'
        assert not gzip.decompress((BASE/(label+'-stderr.gz')).read_bytes())
        assert json.loads((BASE/(label+'-result.json')).read_bytes())['exit']==0
    qualification=json.loads((BASE/'qualification.json').read_bytes())
    medium=qualified['docs/tasks/MEDIUM-IMPACT.md'][0]
    assert sha(medium)==qualification['candidates']['MEDIUM-IMPACT']['source_sha256']
    proposal=gzip.decompress((BASE/'MEDIUM-IMPACT-proposal.md.gz').read_bytes())
    definitions=lambda body: re.findall(rb'^[ \t]*- ID: `([^`\n]+)`\n',body.split(b'## Current Frontier\n')[0],re.M)
    lost=[key.decode() for key in definitions(medium) if key not in definitions(proposal)]
    assert lost==['MEDIUM-IMPACT.3.4.1','MEDIUM-IMPACT.3.4.4'],'actual nested definition loss'
    controls=json.loads((BASE/'nested-id-controls.json').read_bytes())
    assert not controls['nested']['preserved'] and controls['flat']['preserved']
    assert definitions(controls['nested']['source'].encode())!=definitions(controls['nested']['projected'].encode())
    assert definitions(controls['flat']['source'].encode())==definitions(controls['flat']['projected'].encode())
    assert gzip.decompress((BASE/'medium-after.md.gz').read_bytes())==medium,'excluded MEDIUM source unchanged'
    rejected=[]
    for label in ('source hash','manifest selection'):
        damaged=copy.deepcopy(manifest)
        if label=='source hash':damaged['sha256']='0'*64
        else:damaged['selected'].append(damaged['selected'][0])
        try:preservation(before,after,damaged)
        except AssertionError as error:
            assert str(error)==label;rejected.append(label)
        else:raise AssertionError('surviving control '+label)
    for label,damaged in (
        ('frontier and full tail',after+b'lost historical tail\n'),
        ('ordered ID population',after.replace(b'- ID: `PHASE6-DOCUMENTATION.1`',b'- ID: `PHASE6-DOCUMENTATION.999`',1)),
        ('current contract Goal',after.replace(b'  Goal: `Inventory documentation coverage:',b'  Goal: `Wrong documentation coverage:',1)),
        ('exact selected pointer',after.replace((b'--id PHASE6-DOCUMENTATION.1`'),b'--id PHASE6-DOCUMENTATION.999`',1)),
        ('complete unselected body',after.replace(b'  Goal: `Maintain project documentation at production quality.`',b'  Goal: `Changed project documentation at production quality.`',1)),
    ):
        assert damaged!=after
        try:preservation(before,damaged,manifest)
        except AssertionError as error:
            assert str(error)==label,(label,str(error));rejected.append(label)
        else:raise AssertionError('surviving control '+label)
    if current:
        assert Path('docs/tasks/MEDIUM-IMPACT.md').read_bytes()==medium,'current excluded-source boundary'
        assert (Path(TARGET).read_bytes(),stat.S_IMODE(Path(TARGET).stat().st_mode))==(after,epoch[TARGET][1]),'current epoch target'
        assert Path('docs/history/task-narrative-epochs/'+OWNER+'.json').read_bytes()==(BASE/'epoch-manifest.json').read_bytes(),'current manifest'
    return dict(result='PASS',boundary='retained task-data epoch',tree=TREE,ids=len(old),selected=len(selected),unselected=len(old)-len(selected),
        public_queries=len(query_rows),tail_bytes=len(tail),renewed_bytes=len(before)-len(after),rejected_controls=rejected,
        current_boundary=current,nested_intake=dict(unsafe_tree='MEDIUM-IMPACT',lost_ids=lost,source_unchanged=True,
            nested='RED',flat='GREEN',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.41'),
        limits='No fresh May documentation audit/test/runtime/parity or physical/native/full input-origin admission. Guard/history audit41 remains pending; unsafe source excluded.')


if __name__=='__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--current',action='store_true');args=parser.parse_args()
    print(json.dumps(report(args.current),sort_keys=True))
