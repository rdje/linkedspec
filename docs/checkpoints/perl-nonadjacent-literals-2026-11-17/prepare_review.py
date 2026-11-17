"""One-shot before-use archive for readonly recovery and additional Git inputs."""
import hashlib,json,stat,subprocess,tarfile
from pathlib import Path
BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD='193cf737dc4de027728146ab7bbdf7687cf2d0a7'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==HEAD
assert not (BASE/'review-before.tar.gz').exists()
names=['docs/checkpoints/perl-other-io-2026-11-17/commands/corpus-stdout.gz']
a='docs/checkpoints/perl-variable-literal-qualification-2026-11-17/'
names += [a+n for n in ('commands/corpus-stdout.gz','targets.tar.gz','targets-identities.json')]
names += ['docs/checkpoints/PERL-PRIVATE-FACTORY-CAPTURE.3.1.6.0.1-native.json']
records={}
for name in names:
    p=Path(name); body=p.read_bytes()
    assert subprocess.check_output(['git','show',HEAD+':'+name])==body
    records[name]=dict(bytes=len(body),sha256=hashlib.sha256(body).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode),revision=HEAD,
        blob=subprocess.check_output(['git','rev-parse',HEAD+':'+name],text=True).strip())
(BASE/'additional-git-inputs.json').write_text(json.dumps(records,sort_keys=True,indent=2)+'\n')
paths=sorted(BASE.glob('*.py'))+[BASE/'additional-git-inputs.json',BASE/'sources.json',BASE/'source-controls.json']
with tarfile.open(BASE/'review-before.tar.gz','x:gz') as tar:
    for p in paths: tar.add(p,arcname=str(p),recursive=False)
(BASE/'review-before-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},sort_keys=True,indent=2)+'\n')
