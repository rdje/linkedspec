"""One-shot exact presentation delta; original producer/result stay retained."""
import difflib,gzip,hashlib,json,stat,subprocess,tarfile
from pathlib import Path
BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
p=BASE/'review.py';before=p.read_text()
assert not (BASE/'qualified-before.tar.gz').exists()
a="    inspected=command('probe-command','inspect.pl',request) if False else None\n"
assert before.count(a)==1
s=before.replace(a,'')
s=s.replace("for label in ('probe','inventory','checks','review'):","for label in ('probe','inventory','checks','review','qualified'):")
s=s.replace("                assert Path(name).read_bytes()==pair[0] and stat.S_IMODE(Path(name).stat().st_mode)==pair[1], 'frozen instrument/input'", "                if not (label=='review' and name==str(BASE/'review.py')):\n                    assert Path(name).read_bytes()==pair[0] and stat.S_IMODE(Path(name).stat().st_mode)==pair[1], 'frozen instrument/input'")
s=s.replace("            if name in frozen:\n                assert frozen[name]==pair, 'overlapping frozen identity'", "            if name in frozen and not (label=='qualified' and name==str(BASE/'review.py')):\n                assert frozen[name]==pair, 'overlapping frozen identity'")
s=s.replace("    for k in ('candidates','unresolved','plain_declarations'): r.pop(k)","    r['quoted_symbol_cooccurrences']=len(r.pop('quoted_operand_relations'))\n    for k in ('candidates','unresolved','plain_declarations'): r.pop(k)")
assert s!=before
p.write_text(s)
(BASE/'reader-presentation.diff').write_text(''.join(difflib.unified_diff(before.splitlines(keepends=True),s.splitlines(keepends=True),fromfile='original/review.py',tofile='qualified/review.py')))
(BASE/'reader-delta.json').write_text(json.dumps(dict(original_sha256=hashlib.sha256(before.encode()).hexdigest(),qualified_sha256=hashlib.sha256(s.encode()).hexdigest(),scope='Remove one unused dead expression; gate retained original and new instrument epochs; bound CLI output only. Computation and full first result remain unchanged.'),indent=2)+'\n')
paths=[p,Path(__file__).resolve().relative_to(Path.cwd()),BASE/'reader-presentation.diff',BASE/'reader-delta.json']
with tarfile.open(BASE/'qualified-before.tar.gz','x:gz') as tar:
    for path in paths: tar.add(path,arcname=str(path),recursive=False)
(BASE/'qualified-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
argv=['bash','tools/run_python_project_data.sh',str(BASE/'review.py'),'--current']
(BASE/'qualified-command.json').write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
r=subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
for k in ('stdout','stderr'):(BASE/('qualified-'+k+'.gz')).write_bytes(gzip.compress(getattr(r,k),mtime=0))
(BASE/'qualified-exit.txt').write_text(str(r.returncode)+'\n')
assert r.returncode==0 and not r.stderr,r.stderr.decode()
old=json.loads(gzip.decompress((BASE/'first-review-stdout.gz').read_bytes()))
old['quoted_symbol_cooccurrences']=len(old.pop('quoted_operand_relations'))
new=json.loads(r.stdout)
assert new==old,'presentation delta changed a result'
(BASE/'reader-qualification.json').write_text(json.dumps(dict(result='PASS',first_exit=0,qualified_exit=0,exact_result_after_presentation_delta=True),indent=2)+'\n')
print(r.stdout.decode(),end='')
