"""One-shot bounded seed encoder. No original is moved, changed or removed."""
from collections import OrderedDict
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
from evidence import BASE, ENV, HEAD, PRIOR, archive, identity, load_prior, run, save, sha

WORK = Path('.linkedspec-data/verification/monitor-cohort-seed45')
PART_LIMIT = 31 * 1024 * 1024
PAYLOAD_LIMIT = 768 * 1024 * 1024
PIECE = 1024 * 1024

assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], env=ENV, text=True).strip() == HEAD
assert not WORK.exists() and not (BASE / 'manifest.json').exists()
inputs = list(BASE.glob('*.py')) + [BASE / 'PLAN.md', BASE / 'cohort.json']
inputs += [PRIOR / name for name in ('codec_qualified.py', 'recover_qualified.py')]
inputs += [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh',
                                  'tools/project_data_env.sh', 'tools/host_ram_usage.sh')]
archive('encode', inputs)
codec = load_prior('seed_codec', 'codec_qualified.py')
inverse = load_prior('seed_inverse', 'recover_qualified.py')
assert int(run('memory', ['bash', 'tools/host_ram_usage.sh']).strip()) <= 75, 'insufficient native headroom'
cohort = json.loads((BASE / 'cohort.json').read_bytes())
assert cohort['activation'] == HEAD and len(cohort['sources']) == 52
for row in cohort['sources']:
    assert identity(Path(row['path'])) == row['identity'], 'frozen source movement'
source = next(row for row in cohort['sources'] if row['path'] == cohort['selected'])
path = Path(source['path'])
algorithm = run('object-format', ['git', 'rev-parse', '--show-object-format']).decode().strip()
assert algorithm in ('sha1', 'sha256')
reachable = {line.split()[0] for line in run('reachable', ['git', 'rev-list', '--objects', HEAD]).decode().splitlines()}
WORK.mkdir()
target = WORK / 'selected'
run('index', ['git', 'index-pack', '--threads=1', '--index-version=2', '-o', str(target) + '.idx', str(path)])
Path(str(target) + '.pack').symlink_to(os.path.relpath(path.resolve(), target.parent.resolve()))
output = run('verify', ['git', 'verify-pack', '-v', str(target) + '.idx'])
hints = {}
for line in output.decode().splitlines():
    fields = line.split()
    if fields and re.fullmatch(r'[0-9a-f]{40,64}', fields[0]):
        offset = int(fields[4])
        assert 0 < offset < source['bytes'] and offset not in hints
        hints[offset] = (fields[0], fields[1])
assert hints, 'public native segmentation available'

cache = OrderedDict()
dictionaries = {}
records, parts, ranges = {}, [], []
part_body = bytearray()
part_name = None
stored_bytes = 0


def dictionary(oid):
    if oid in cache:
        value = cache.pop(oid)
        cache[oid] = value
        return value
    if oid not in dictionaries:
        fields = run('metadata-' + oid, ['git', 'cat-file', '--batch-check=%(objecttype) %(objectsize)'],
                     supplied=(oid + '\n').encode()).split()
        assert len(fields) == 2 and fields[0] == b'blob' and fields[1].isdigit(), 'dictionary metadata'
        size = int(fields[1])
        if size > codec.MAX_DICTIONARY:
            dictionaries[oid] = dict(skipped='declared size', bytes=size)
            return None
        body = run('dictionary-' + oid, ['git', 'cat-file', 'blob', oid], blob=oid, algorithm=algorithm)
        assert len(body) == size, 'declared dictionary length'
        dictionaries[oid] = dict(bytes=size, sha256=sha(body))
    elif 'skipped' in dictionaries[oid]:
        return None
    else:
        body = inverse.dictionary(oid, algorithm)
        assert len(body) == dictionaries[oid]['bytes'] and sha(body) == dictionaries[oid]['sha256']
    value = (body, codec.anchors(body))
    cache[oid] = value
    while len(cache) > 2:
        cache.popitem(last=False)
    return value


def close_part():
    global part_body, part_name, stored_bytes
    if part_name is not None:
        with (BASE / part_name).open('xb') as output:
            output.write(part_body)
        parts.append(dict(path=str(BASE / part_name), bytes=len(part_body), sha256=sha(part_body)))
        stored_bytes += len(part_body)
    part_body, part_name = bytearray(), None


def store(raw, oid, kind):
    global part_name
    key = sha(raw)
    if key in records:
        return key
    encoded, representation = raw, 'literal'
    if len(raw) >= codec.MIN_RANGE and kind == 'blob' and oid in reachable:
        value = dictionary(oid)
        if value is not None:
            body, anchors = value
            operations = codec.recipe(raw, body, anchors)
            if operations is not None:
                model = dict(version=1, dictionary_oid=oid, dictionary_sha256=sha(body),
                             raw_bytes=len(raw), raw_sha256=key, operations=operations)
                assert inverse.inverse(model, body) == raw, 'independent range inverse'
                text = json.dumps(model, separators=(',', ':')).encode()
                assert len(text) <= inverse.MAX_RECIPE, 'recipe bound'
                candidate = gzip.compress(text, mtime=0)
                if len(candidate) < len(raw):
                    encoded, representation = candidate, 'recipe'
    assert stored_bytes + len(part_body) + len(encoded) <= PAYLOAD_LIMIT, '768MiB payload cap; originals intact'
    if part_name is None or len(part_body) + len(encoded) > PART_LIMIT:
        close_part()
        part_name = 'payload-' + str(len(parts)).zfill(3) + '.part'
    records[key] = dict(kind=representation, part=str(BASE / part_name), offset=len(part_body),
                        encoded_bytes=len(encoded), encoded_sha256=sha(encoded), raw_bytes=len(raw), raw_sha256=key)
    part_body.extend(encoded)
    return key


boundaries = [0, *sorted(hints), source['bytes']]
last_progress = 0
digest = hashlib.sha256()
with path.open('rb') as stream:
    for start, end in zip(boundaries, boundaries[1:]):
        assert stream.tell() == start and end > start
        oid, kind = hints.get(start, (None, None))
        remaining = end - start
        while remaining:
            raw = stream.read(min(PIECE, remaining))
            assert raw and len(raw) <= remaining, 'complete raw piece'
            digest.update(raw)
            remaining -= len(raw)
            ranges.append(store(raw, oid, kind))
        if end - last_progress >= 64 * 1024 * 1024:
            last_progress = end
            print(json.dumps(dict(through=end, unique_ranges=len(records),
                                  payload_bytes=stored_bytes + len(part_body))), flush=True)
    assert not stream.read(1) and digest.hexdigest() == source['sha256'], 'complete original source identity'
close_part()
for row in cohort['sources']:
    assert identity(Path(row['path'])) == row['identity'], 'original preserved after encoding'
for row in cohort['excluded_packs']:
    assert identity(Path(row['path'])) == row['identity'], 'excluded pack movement'
save('preservation.json', dict(result='PASS', original_stat_identities=52,
                                excluded_stat_identities=len(cohort['excluded_packs'])))
save('dictionary-inputs.json', dictionaries)
save('manifest.json', dict(version=1, activation=HEAD, object_format=algorithm,
                           sources=[dict(source, ranges=ranges)], records=records, parts=parts))
result = inverse.verify(BASE, originals=True)
result.pop('limits')
result['limits'] = 'One selected frozen source; census is not full-cohort recovery. Payload excludes metadata and existing Git dictionary bodies. No native/physical/source-origin or disposal admission.'
save('encoding-result.json', result)
print(json.dumps(result, sort_keys=True), flush=True)
