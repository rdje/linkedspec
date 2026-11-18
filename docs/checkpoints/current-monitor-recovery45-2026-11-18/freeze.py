"""One-shot fixed current-input fingerprint, without changing the original."""
import hashlib
import json
from pathlib import Path
import subprocess
from evidence import BASE, CURRENT, ENV, HEAD, archive, identity, save

assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True, env=ENV).strip() == HEAD
path = Path('.linkedspec-data/push-monitor') / CURRENT / 'outgoing-estimate.pack'
inputs = list(BASE.glob('*.py')) + [BASE / 'PLAN.md', path.parent / 'result.json']
inputs += [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh',
                                  'tools/project_data_env.sh', 'tools/host_ram_usage.sh')]
archive('freeze', inputs)
before = identity(path)
receipt = json.loads((path.parent / 'result.json').read_bytes())
assert receipt['head'] == HEAD
with path.open('rb') as source:
    digest = hashlib.file_digest(source, 'sha256').hexdigest()
assert identity(path) == before
assert (before['size'], digest) == (1100581449, '28f8198b1a1035272680c7a9a6aa6c7ef8acc322fd8ce26d2435af93a4f77328')
assert (receipt['estimated_non_thin_pack_bytes'], receipt['pack_sha256']) == (before['size'], digest)
row = dict(path=str(path), bytes=before['size'], sha256=digest, identity=before)
save('cohort.json', dict(activation=HEAD, sources=[row], excluded_packs=[], bytes=before['size'], selected=str(path)))
print(json.dumps(dict(result='PASS', source=str(path), bytes=before['size'])), flush=True)
