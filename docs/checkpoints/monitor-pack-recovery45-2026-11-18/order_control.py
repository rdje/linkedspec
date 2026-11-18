"""Independent live-original oracle distinguishes valid ranges in wrong order."""
import hashlib
import json
from pathlib import Path
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
paths = [BASE / name for name in ('order_control.py', 'recover_qualified.py', 'qualified/manifest.json', 'source-before.json')]
ids = {}
with tarfile.open(BASE / 'order-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'order-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
import recover_qualified as reader

manifest = json.loads((BASE / 'qualified/manifest.json').read_bytes())
source = manifest['sources'][0]
first, second = source['ranges'][:2]
assert first != second
records = manifest['records']
parts = {records[key]['part']: Path(records[key]['part']).read_bytes() for key in (first, second)}
assert all(records[key]['kind'] == 'literal' for key in (first, second))
decoded = [reader.decode(records[key], parts, lambda oid: (_ for _ in ()).throw(AssertionError('unexpected dictionary'))) for key in (first, second)]
with Path(source['path']).open('rb') as stream:
    assert stream.read(len(decoded[0]) + len(decoded[1])) == b''.join(decoded), 'healthy original order'
with Path(source['path']).open('rb') as stream:
    try:
        assert stream.read(len(decoded[1])) == decoded[1], 'live original byte order'
    except AssertionError as error:
        refusal = str(error)
    else:
        raise AssertionError('valid-range reorder survived')
(BASE / 'order-result.json').write_text(json.dumps(dict(result='PASS', oracle='Live original bytes, not the producer manifest alone',
    healthy_order='GREEN', valid_range_reorder='RED: ' + refusal,
    original_path=source['path'], original_sha256=source['sha256'], original_modified=False), indent=2) + '\n')
print('Healthy source order GREEN; two valid ranges reordered RED; originals unchanged.')
