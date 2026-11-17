"""One-shot source projection; independent controls precede acceptance."""
import gzip
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
assert not (BASE / 'analysis-before.tar.gz').exists()
inputs = {str(BASE / 'qualified-corpus-stdout.gz'): dict(bytes=(BASE / 'qualified-corpus-stdout.gz').stat().st_size,
    sha256=hashlib.sha256((BASE / 'qualified-corpus-stdout.gz').read_bytes()).hexdigest(), mode=stat.S_IMODE((BASE / 'qualified-corpus-stdout.gz').stat().st_mode))}
(BASE / 'analysis-inputs.json').write_text(json.dumps(inputs, indent=2) + '\n')
paths = [BASE / 'logic.py', Path(__file__).resolve().relative_to(Path.cwd()), BASE / 'analysis-inputs.json']
with tarfile.open(BASE / 'analysis-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'analysis-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
import logic
observed = json.loads(gzip.decompress((BASE / 'qualified-corpus-stdout.gz').read_bytes()))
projection = logic.project(observed)
(BASE / 'projection.json.gz').write_bytes(gzip.compress(json.dumps(projection, sort_keys=True).encode(), mtime=0))
print(json.dumps(dict(counts=projection['counts'], unqualified=[dict(parent=r['parent'], name=r.get('definition_name'), location=r['location'],
    qualification=r['qualification'], operand=r['operand']) for r in projection['file_read_routes'] if r['qualification'] != 'adjacent-formal-open-source'][:20]), sort_keys=True))
