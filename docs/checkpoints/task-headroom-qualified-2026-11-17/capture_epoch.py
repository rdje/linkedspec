"""One-shot existing data epoch; source-qualified before any target mutation."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import re
import stat
import subprocess
import tarfile

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD='10c48d48f8c24fb095e047b71f29f0819177ad74'
OWNER='TYPE-REFERENCE-BOOK.1.2.23.4.40'
TREE='PHASE6-DOCUMENTATION'
TARGET=Path('docs/tasks')/(TREE+'.md')
MANIFEST=Path('docs/history/task-narrative-epochs')/(OWNER+'.json')
assert not (BASE/'epoch-before.tar.gz').exists() and not MANIFEST.exists()
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==HEAD
qualification=json.loads((BASE/'qualification.json').read_bytes())
selected=qualification['candidates'][TREE]
before=TARGET.read_bytes()
assert hashlib.sha256(before).hexdigest()==selected['source_sha256']
assert not selected['lost_ids'] and selected['noncore_labels']==['Verification']
assert re.findall(rb'^[ \t]*- ID:',before,re.M)==re.findall(rb'^- ID:',before,re.M), 'indented task definitions excluded'
paths=[Path(__file__).resolve().relative_to(Path.cwd()),TARGET,BASE/'qualification.json',
    Path('tools/task_narrative.py'),Path('tools/migrate_task_narrative.py'),Path('tools/read_task_narrative.py'),
    Path('tools/update_task_tree_index.pl'),Path('tools/run_python_project_data.sh'),Path('tools/project_data_run.sh'),
    Path('tools/project_data_env.sh'),Path('MEMORY.md'),Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')]
for path in sorted(Path('docs/history/task-narrative-epochs').glob('*.json')):
    row=json.loads(path.read_bytes())
    paths.extend([path,Path(row['source_path'])])
paths=list(dict.fromkeys(paths))
with tarfile.open(BASE/'epoch-before.tar.gz','x:gz') as packed:
    for path in paths:
        assert not path.is_symlink() and path.stat().st_dev==Path.cwd().stat().st_dev
        packed.add(path,arcname=str(path),recursive=False)
(BASE/'epoch-inputs.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
(BASE/'target-before.md.gz').write_bytes(gzip.compress(before,mtime=0))


def run(label,argv):
    record=dict(argv=argv,cwd='.',started_utc=datetime.now(timezone.utc).isoformat())
    (BASE/(label+'-command.json')).write_text(json.dumps(record,indent=2)+'\n')
    child=subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    for channel in ('stdout','stderr'):
        (BASE/(label+'-'+channel+'.gz')).write_bytes(gzip.compress(getattr(child,channel),mtime=0))
    record.update(exit=child.returncode,ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE/(label+'-result.json')).write_text(json.dumps(record,indent=2)+'\n')
    assert child.returncode==0 and not child.stderr,(label,child.stderr.decode())
    return child.stdout


p=Path('MEMORY.md');text=p.read_text();text=re.sub(r'(?m)^- in_flight_uncommitted:.*$',
    '- in_flight_uncommitted: Owned40 PHASE6 epoch in progress; inspect target/manifest/native channels before any retry. MEDIUM unchanged and excluded;41 owns nested guard.',text);p.write_text(text)
run('migration',['bash','tools/run_python_project_data.sh','tools/migrate_task_narrative.py','--apply','--epoch',OWNER,'--tree',TREE,'--source-commit',HEAD])
after=TARGET.read_bytes();manifest=MANIFEST.read_bytes();row=json.loads(manifest)
assert row['selected']==sorted(selected['selected']) and row['source_commit']==HEAD
assert len(before)-len(after)==selected['saved_bytes']
(BASE/'target-after.md.gz').write_bytes(gzip.compress(after,mtime=0))
(BASE/'epoch-manifest.json').write_bytes(manifest)
content=before.split(b'## Current Frontier\n',1)[0]
starts=list(re.finditer(rb'^- ID: `([^`\n]+)`\n',content,re.M))
nodes={m[1].decode():content[m.start():starts[i+1].start() if i+1<len(starts) else len(content)] for i,m in enumerate(starts)}
queries=[]
prefix=['bash','tools/run_python_project_data.sh','tools/read_task_narrative.py','--tree',TREE,'--epoch',OWNER]
for i,key in enumerate([None,*nodes]):
    label='query-'+str(i).zfill(3)
    output=run(label,prefix+(['--all'] if key is None else ['--id',key]))
    assert output==(before if key is None else nodes[key]),'exact public source/node query'
    queries.append(dict(label=label,id=key,bytes=len(output),sha256=hashlib.sha256(output).hexdigest()))
(BASE/'queries.json').write_text(json.dumps(queries,indent=2)+'\n')
p=Path('MEMORY.md');text=p.read_text();text=re.sub(r'(?m)^- in_flight_uncommitted:.*$',
    '- in_flight_uncommitted: Owned40 PHASE6 data epoch/public queries complete; independent preservation, nested intake41, docs/book/claims and normal commit remain.',text);p.write_text(text)
result=dict(owner=OWNER,tree=TREE,source_commit=HEAD,before_bytes=len(before),after_bytes=len(after),
    renewed_bytes=len(before)-len(after),ids=len(nodes),selected=len(row['selected']),public_queries=len(queries),mode=stat.S_IMODE(TARGET.stat().st_mode),
    source_sha256=hashlib.sha256(before).hexdigest(),after_sha256=hashlib.sha256(after).hexdigest(),manifest_sha256=hashlib.sha256(manifest).hexdigest(),
    limits='Task text capacity only. Original May documentation/test claims remain historical. No fresh doc audit, runtime/parity, physical reclamation or native/full input-origin admission. MEDIUM remains unchanged;41 guard/history audit pending.')
(BASE/'epoch-result.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
print(json.dumps(result,sort_keys=True))
