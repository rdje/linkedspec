"""Effective semantic corruptions and live-source ordering control for the seed."""
import copy
import gzip
import json
from pathlib import Path
from evidence import BASE, PRIOR, archive, load_prior, save, sha

archive('control', list(BASE.glob('*.py')) + [BASE / name for name in
        ('PLAN.md', 'cohort.json', 'manifest.json', 'dictionary-inputs.json')]
        + [PRIOR / 'recover_qualified.py'])
reader = load_prior('control_inverse', 'recover_qualified.py')
manifest = json.loads((BASE / 'manifest.json').read_bytes())
record = next(row for row in manifest['records'].values() if row['kind'] == 'recipe')
part = Path(record['part']).read_bytes()
encoded = part[record['offset']:record['offset'] + record['encoded_bytes']]
model = json.loads(gzip.decompress(encoded))
body = reader.dictionary(model['dictionary_oid'], manifest['object_format'])
assert reader.inverse(model, body) == reader.decode(record, {record['part']: part}, lambda oid: body)
controls = []


def refuses(label, operation):
    try:
        operation()
    except (AssertionError, ValueError, KeyError) as error:
        controls.append(dict(control=label, refusal=str(error)))
    else:
        raise AssertionError('surviving control: ' + label)


for label, replacement in [('negative copy', -1), ('outside copy', len(body))]:
    damaged = copy.deepcopy(model)
    next(op for op in damaged['operations'] if op[0] == 'copy')[1] = replacement
    refuses(label, lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
next(op for op in damaged['operations'] if op[0] == 'copy')[2] = True
refuses('Boolean copy length', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
damaged['operations'].pop()
refuses('operation omission', lambda: reader.inverse(damaged, body))
damaged = copy.deepcopy(model)
operation = next(op for op in damaged['operations'] if op[0] == 'copy')
replacement = operation[1] - 1 if operation[1] else operation[1] + 1
assert replacement >= 0 and replacement + operation[2] <= len(body), 'effective in-bounds control'
operation[1] = replacement
refuses('in-bounds wrong copy', lambda: reader.inverse(damaged, body))
refuses('dictionary identity', lambda: reader.inverse(model, bytes([body[0] ^ 1]) + body[1:]))
damaged_record = dict(record, part='private', offset=0, encoded_bytes=len(encoded) + 1,
                      encoded_sha256=sha(encoded + b'!'))
refuses('coherent trailing recipe bytes', lambda: reader.decode(damaged_record, {'private': encoded + b'!'}, lambda oid: body))
damaged_record = dict(record, part='private', offset=0, encoded_sha256='0' * 64)
refuses('encoded payload corruption', lambda: reader.decode(damaged_record, {'private': encoded}, lambda oid: body))

source = manifest['sources'][0]
first = [manifest['records'][key] for key in source['ranges'][:2]]
assert len(first) == 2
pieces = [reader.decode(row, {row['part']: Path(row['part']).read_bytes()},
                         lambda oid: reader.dictionary(oid, manifest['object_format'])) for row in first]
with Path(source['path']).open('rb') as original:
    prefix = original.read(sum(map(len, pieces)))
assert b''.join(pieces) == prefix, 'healthy source order'
assert b''.join(reversed(pieces)) != prefix, 'effective valid-range reorder RED'
save('controls-result.json', dict(result='PASS', controls=controls,
                                  ordering=dict(healthy='GREEN', valid_range_reorder='RED against original bytes',
                                                original_sha256=source['sha256'], original_modified=False)))
print(json.dumps(dict(result='PASS', corruptions=len(controls), valid_range_reorder='RED')), flush=True)
