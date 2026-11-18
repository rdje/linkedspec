"""Actual decoder, resource-ordering and whole-source falsification controls."""
import copy
import gzip
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
paths = [BASE / name for name in ('controls.py', 'recover.py', 'recover_qualified.py', 'codec_qualified.py', 'qualified/manifest.json', 'manifest.json')]
ids = {}
with tarfile.open(BASE / 'control-inputs.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'control-input-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

import recover
import recover_qualified as reader

manifest = json.loads((BASE / 'qualified/manifest.json').read_bytes())
record = next(row for row in manifest['records'].values() if row['kind'] == 'recipe')
part = Path(record['part']).read_bytes()
encoded = part[record['offset']:record['offset'] + record['encoded_bytes']]
model = json.loads(gzip.decompress(encoded))
body = reader.dictionary(model['dictionary_oid'], manifest['object_format'])
assert reader.inverse(model, body) == recover.inverse(model, body)
controls = []


def refuses(label, operation):
    try:
        operation()
    except (AssertionError, ValueError, KeyError) as error:
        controls.append(dict(control=label, refusal=str(error)))
    else:
        raise AssertionError('surviving control: ' + label)


damaged = copy.deepcopy(model)
operation = next(op for op in damaged['operations'] if op[0] == 'copy')
operation[1] = -1
refuses('negative copy', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
operation = next(op for op in damaged['operations'] if op[0] == 'copy')
operation[1] = len(body)
refuses('outside copy', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
operation = next(op for op in damaged['operations'] if op[0] == 'copy')
operation[2] = True
refuses('Boolean copy length', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
damaged['operations'].pop()
refuses('operation omission', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
operation = next(op for op in damaged['operations'] if op[0] == 'copy')
operation[1] = max(0, operation[1] - 1) if operation[1] else 1
refuses('in-bounds wrong copy', lambda: reader.inverse(damaged, body))
damaged_body = bytes([body[0] ^ 1]) + body[1:]
refuses('dictionary identity', lambda: reader.inverse(model, damaged_body))
damaged_record = dict(record, part='private', offset=0, encoded_bytes=len(encoded) + 1,
                      encoded_sha256=reader.sha(encoded + b'!'))
refuses('coherent trailing recipe bytes', lambda: reader.decode(damaged_record, {'private': encoded + b'!'}, lambda oid: body))
damaged_record = dict(record, part='private', offset=0, encoded_bytes=len(encoded), encoded_sha256='0' * 64)
refuses('encoded payload corruption', lambda: reader.decode(damaged_record, {'private': encoded}, lambda oid: body))

# Real native Git calls under a deliberately small private cap distinguish an
# after-fetch limit from a true before-body preflight. No large object is read.
oid = subprocess.check_output(['git', 'rev-parse', 'HEAD:README.md'], text=True).strip()
native_run = subprocess.run
observations = []


def observed_run(argv, *args, **kwargs):
    result = native_run(argv, *args, **kwargs)
    observations.append(dict(argv=argv, supplied=kwargs.get('input', b'').decode('ascii'), exit=result.returncode,
                             stdout_bytes=len(result.stdout), stdout_sha256=hashlib.sha256(result.stdout).hexdigest(),
                             stderr=result.stderr.decode(errors='replace')))
    return result


old_limit, new_limit = recover.MAX_RANGE, reader.MAX_RANGE
try:
    subprocess.run = observed_run
    recover.MAX_RANGE = reader.MAX_RANGE = 8
    try:
        recover.dictionary(oid, manifest['object_format'])
    except AssertionError:
        pass
    else:
        raise AssertionError('old private cap did not refuse')
    old_calls = list(observations)
    assert any(row['argv'][2] == 'blob' for row in old_calls), 'observed old body fetch before limit'
    observations.clear()
    try:
        reader.dictionary(oid, manifest['object_format'])
    except AssertionError as error:
        assert str(error) == 'dictionary declared size'
    else:
        raise AssertionError('new private cap did not refuse')
    new_calls = list(observations)
    assert new_calls and not any(row['argv'][2] == 'blob' for row in new_calls), 'preflight prevents body fetch'
finally:
    subprocess.run = native_run
    recover.MAX_RANGE, reader.MAX_RANGE = old_limit, new_limit
result = dict(result='PASS', controls=controls, resource_ordering=dict(
    private_cap_bytes=8, dictionary_oid=oid, original='RED: body fetched before cap', qualified='GREEN: metadata refusal before body',
    original_native_calls=old_calls, qualified_native_calls=new_calls,
    limits='Existing README blob under an eight-byte private cap; not a measured 64MiB oversized-body test.'))
(BASE / 'controls-result.json').write_text(json.dumps(result, sort_keys=True, indent=2) + '\n')
for name in ('', 'qualified/'):
    proof = reader.verify(BASE / name, originals=True)
    target = BASE / ('reader-current-' + ('qualified' if name else 'original') + '.json')
    target.write_text(json.dumps(proof, sort_keys=True, indent=2) + '\n')
    print(json.dumps(proof, sort_keys=True), flush=True)
print(json.dumps(dict(result='PASS', controls=len(controls), resource_ordering='original RED / qualified GREEN')), flush=True)
