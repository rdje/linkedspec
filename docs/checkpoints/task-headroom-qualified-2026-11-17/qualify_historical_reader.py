"""One-shot historical-boundary correction before publication; original reader retained."""
import difflib
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE/'historical-before.tar.gz').exists()
old=(BASE/'review.py').read_text()
new=old.replace("    recovered=archive('review-before','review-identities.json')\n    for rows in (epoch,qualified,recovered):",
    "    recovered=archive('review-before','review-identities.json')\n    historical=archive('historical-before','historical-identities.json')\n    for rows in (epoch,qualified,recovered,historical):")
needle="    assert Path('docs/tasks/MEDIUM-IMPACT.md').read_bytes()==medium,'excluded MEDIUM source unchanged'"
assert new.count(needle)==1
new=new.replace(needle,"    assert gzip.decompress((BASE/'medium-after.md.gz').read_bytes())==medium,'excluded MEDIUM source unchanged'")
new=new.replace("    if current:\n        assert (Path(TARGET)","    if current:\n        assert Path('docs/tasks/MEDIUM-IMPACT.md').read_bytes()==medium,'current excluded-source boundary'\n        assert (Path(TARGET)")
(BASE/'review_historical.py').write_text(new)
(BASE/'historical-reader.diff').write_text(''.join(difflib.unified_diff(old.splitlines(keepends=True),new.splitlines(keepends=True),fromfile='original/review.py',tofile='historical/review.py',n=0)))
medium=Path('docs/tasks/MEDIUM-IMPACT.md').read_bytes()
assert medium==subprocess.check_output(['git','show','10c48d48f8c24fb095e047b71f29f0819177ad74:docs/tasks/MEDIUM-IMPACT.md'])
(BASE/'medium-after.md.gz').write_bytes(gzip.compress(medium,mtime=0))
paths=[BASE/'review_historical.py',BASE/'historical-reader.diff',BASE/'medium-after.md.gz',Path(__file__).resolve().relative_to(Path.cwd())]
with tarfile.open(BASE/'historical-before.tar.gz','x:gz') as packed:
    for path in paths:packed.add(path,arcname=str(path),recursive=False)
(BASE/'historical-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
results={}
for label,script,args in (('old-current','review.py',['--current']),('historical','review_historical.py',[]),('new-current','review_historical.py',['--current'])):
    argv=['bash','tools/run_python_project_data.sh',str(BASE/script),*args]
    (BASE/(label+'-command.json')).write_text(json.dumps(dict(argv=argv,cwd='.'),indent=2)+'\n')
    r=subprocess.run(argv,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    for channel in ('stdout','stderr'):
        (BASE/(label+'-'+channel+'.gz')).write_bytes(gzip.compress(getattr(r,channel),mtime=0))
    (BASE/(label+'-exit.txt')).write_text(str(r.returncode)+'\n')
    assert r.returncode==0 and not r.stderr,r.stderr.decode()
    results[label]=json.loads(r.stdout)
assert results['old-current']==results['new-current']
old_result=results['old-current'].copy();old_result['current_boundary']=False
assert old_result==results['historical']
(BASE/'historical-reader-qualification.json').write_text(json.dumps(dict(result='PASS',old_and_new_current_equal=True,
    historical_only_boundary_flag_differs=True,actual_medium_snapshot_unchanged=True),indent=2)+'\n')
print(json.dumps(results['historical'],sort_keys=True))
