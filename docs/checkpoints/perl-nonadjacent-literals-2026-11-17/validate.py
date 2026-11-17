"""One-shot focused documentation validation; no canonical CI or source program."""
import gzip,hashlib,json,stat,subprocess,tarfile
from pathlib import Path
BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'validation-before.tar.gz').exists()
commands=[
 ('source-historical',['bash','tools/run_python_project_data.sh',str(BASE/'review.py')]),
 ('book',['bash','tools/run_mdbook_local.sh','--dest-dir','book']),
 ('memory',['bash','scripts/check_memory_architecture.sh']),
 ('changes',['perl','tools/roll_document_history.pl','--surface','change_history','--check']),
 ('notes',['perl','tools/roll_document_history.pl','--surface','engineering_notes','--check']),
 ('pressure',['perl','scripts/check_readme_routing_pressure.pl']),
 ('diff',['git','diff','--check']),
]
paths=[Path(__file__).resolve().relative_to(Path.cwd()),BASE/'review.py',BASE/'logic.py',Path('MEMORY.md'),Path('docs/linkedspec-book/src/development/documentation-workflow.md')]
paths += [Path(p) for p in ('tools/run_mdbook_local.sh','tools/roll_document_history.pl','scripts/check_memory_architecture.sh','scripts/check_readme_routing_pressure.pl','tools/run_python_project_data.sh','tools/project_data_env.sh','tools/project_data_run.sh')]
with tarfile.open(BASE/'validation-before.tar.gz','x:gz') as tar:
    for p in paths:tar.add(p,arcname=str(p),recursive=False)
(BASE/'validation-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
results={}
for label,argv in commands:
    (BASE/('validation-'+label+'-command.json')).write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
    r=subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    for k in ('stdout','stderr'):(BASE/('validation-'+label+'-'+k+'.gz')).write_bytes(gzip.compress(getattr(r,k),mtime=0))
    (BASE/('validation-'+label+'-exit.txt')).write_text(str(r.returncode)+'\n')
    results[label]=r.returncode
    (BASE/'validation.json').write_text(json.dumps(results,indent=2)+'\n')
    assert r.returncode==0,(label,r.stdout[-1500:].decode(errors='replace'),r.stderr[-1500:].decode(errors='replace'))
    print(label+': PASS',flush=True)
rendered=Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_text()
start=rendered.index('<p>A nonadjacent declaration pass');end=rendered.index('</p>',start)+4
paragraph=rendered[start:end]
assert '3218' in paragraph and '188' in paragraph and '122' in paragraph and '159' in paragraph
(BASE/'book-rendered-paragraph.html').write_text(paragraph+'\n')
print('rendered source boundary: PASS',flush=True)
