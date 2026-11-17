"""One-shot strict source qualification; never mutate either candidate tree."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import sys
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = '10c48d48f8c24fb095e047b71f29f0819177ad74'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.40'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==HEAD
assert not (BASE/'qualification-before.tar.gz').exists()
paths = [Path(__file__).resolve().relative_to(Path.cwd()),Path('tools/task_narrative.py'),Path('tools/migrate_task_narrative.py'),
    Path('tools/read_task_narrative.py'),Path('tools/run_python_project_data.sh'),Path('tools/project_data_run.sh'),
    Path('tools/project_data_env.sh'),Path('docs/tasks/MEDIUM-IMPACT.md'),Path('docs/tasks/PHASE6-DOCUMENTATION.md'),
    Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md'),Path('MEMORY.md')]
with tarfile.open(BASE/'qualification-before.tar.gz','x:gz') as packed:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev==Path.cwd().stat().st_dev
        packed.add(path,arcname=str(path),recursive=False)
(BASE/'qualification-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
sys.path.insert(0,'tools')
import task_narrative as native


def all_ids(body):
    return [m[1].decode() for m in re.finditer(rb'^[ \t]*- ID: `([^`\n]+)`\n',body,re.M)]


def proposal(body,tree):
    assert body.count(b'## Current Frontier\n')==1
    content,tail=body.split(b'## Current Frontier\n',1)
    prefix,nodes=native.nodes(body)
    selected=[]
    result=prefix
    labels=set()
    for key,node in nodes.items():
        values=native.fields(node)
        rendered=node
        if re.match(rb'  Status: `(done|completed|closed|superseded)`',values.get('Status',b'')) and b'  Narrative:' not in node and b'  Narrative epoch:' not in node:
            candidate=native.compact_epoch(node,tree,key,OWNER)
            if len(candidate)<len(node):
                selected.append(key)
                rendered=candidate
                labels.update(label for label in values if label not in native.CORE)
        result+=rendered
    result+=b'## Current Frontier\n'+tail
    return result,selected,sorted(labels)


reports={}
for tree in ('MEDIUM-IMPACT','PHASE6-DOCUMENTATION'):
    path=Path('docs/tasks')/(tree+'.md')
    body=path.read_bytes()
    assert subprocess.check_output(['git','show',HEAD+':'+str(path)])==body
    projected,selected,labels=proposal(body,tree)
    before_ids=all_ids(body.split(b'## Current Frontier\n')[0])
    after_ids=all_ids(projected.split(b'## Current Frontier\n')[0])
    lost=[key for key in before_ids if key not in after_ids]
    (BASE/(tree+'-proposal.md.gz')).write_bytes(gzip.compress(projected,mtime=0))
    reports[tree]=dict(source_path=str(path),before_bytes=len(body),after_bytes=len(projected),saved_bytes=len(body)-len(projected),
        before_all_ids=before_ids,after_all_ids=after_ids,lost_ids=lost,selected=selected,noncore_labels=labels,
        source_sha256=hashlib.sha256(body).hexdigest(),source_blob=subprocess.check_output(['git','rev-parse',HEAD+':'+str(path)],text=True).strip())
    assert path.read_bytes()==body
assert reports['MEDIUM-IMPACT']['lost_ids']==['MEDIUM-IMPACT.3.4.1','MEDIUM-IMPACT.3.4.4']
assert not reports['PHASE6-DOCUMENTATION']['lost_ids'] and reports['PHASE6-DOCUMENTATION']['noncore_labels']==['Verification']
parent=b'- ID: `EPOCH-CONTROL.1`\n  Status: `done`\n  Goal: keep parent\n  Acceptance: keep contracts\n  Children: `EPOCH-CONTROL.1.1`\n  Verification: '+b'historical observation '*40+b'\n\n'
child=b'- ID: `EPOCH-CONTROL.1.1`\n  Status: `done`\n  Goal: keep child\n  Acceptance: child contract survives\n\n'
nested=parent+b''.join(b'  '+line for line in child.splitlines(keepends=True))+b'## Current Frontier\nnone\n'
flat=parent+child+b'## Current Frontier\nnone\n'
controls={}
for label,body in (('nested',nested),('flat',flat)):
    projected,selected,labels=proposal(body,'EPOCH-CONTROL')
    controls[label]=dict(source=body.decode(),projected=projected.decode(),before_ids=all_ids(body),after_ids=all_ids(projected),
        preserved=all_ids(body)==all_ids(projected))
assert not controls['nested']['preserved'] and controls['flat']['preserved']
(BASE/'nested-id-controls.json').write_text(json.dumps(controls,indent=2,sort_keys=True)+'\n')
result=dict(owner=OWNER,source_commit=HEAD,candidates=reports,selected_tree='PHASE6-DOCUMENTATION',
    nested_intake=dict(repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.41',actual_source_unchanged=True,
        root='nodes() recognizes only column-zero IDs; compact_epoch retains only fields from that parent span and omits indented child definitions.',
        actual_lost_ids=reports['MEDIUM-IMPACT']['lost_ids'],controlled_nested='RED',controlled_flat='GREEN',
        pending='Guard/recovery repair and retained-epoch audit stay41-owned. MEDIUM is excluded; no actual epoch migration of it occurs.'),
    limits='Pure proposals only. No capacity/migration/public-query/native or fresh documentation/runtime admission yet.')
(BASE/'qualification.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
print(json.dumps(dict(selected_tree=result['selected_tree'],proposed_saved_bytes=reports['PHASE6-DOCUMENTATION']['saved_bytes'],
    unsafe_medium_lost_ids=reports['MEDIUM-IMPACT']['lost_ids'],actual_sources_unchanged=True,nested='RED',flat='GREEN'),sort_keys=True))
