"""One-shot, non-destructive two-pack prototype through public Git APIs."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
PARENT = Path(__file__).resolve().parent.relative_to(ROOT)
BASE = PARENT / 'qualified'
WORK = Path('.linkedspec-data/verification/monitor-pack-prototype45')
HEAD = '08e40f997d93e20128cf1ce22edfe531dbd3c344'
SOURCES = [Path('.linkedspec-data/push-monitor/' + name + '/outgoing-estimate.pack') for name in
           ('20261118T020843.865866Z', '20261118T065634.561792Z')]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert WORK.is_dir() and not BASE.exists()
BASE.mkdir()
paths = [PARENT / name for name in ('produce_qualified.py', 'prepare_qualified.py', 'codec_qualified.py', 'recover.py', 'PLAN.md', 'source-before.json', 'object-format-stdout.gz', 'reachable-stdout.gz', 'verify-0-stdout.gz', 'verify-1-stdout.gz', 'index-0-result.json', 'index-1-result.json', 'verify-0-result.json', 'verify-1-result.json')]
paths += [Path(name) for name in ('tools/run_python_project_data.sh', 'tools/project_data_run.sh', 'tools/project_data_env.sh', 'tools/host_ram_usage.sh')]
paths += [path.parent / 'result.json' for path in SOURCES]
ids = {}
with tarfile.open(BASE / 'before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')

import codec_qualified as codec
import recover
from collections import OrderedDict
dictionary_cache = OrderedDict()

ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1', LC_ALL='C')


def save(name, value):
    assert not (BASE / name).exists()
    (BASE / name).write_text(json.dumps(value, sort_keys=True, indent=2) + '\n')


def run(label, argv):
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    child = subprocess.run(argv, capture_output=True, env=ENV)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    save(label + '-result.json', dict(command, exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat()))
    assert child.returncode == 0, label + ' native refusal; full channels retained'
    return child.stdout


used = int(run('memory', ['bash', 'tools/host_ram_usage.sh']).strip())
assert used <= 75, 'need headroom for one bounded native worker'
algorithm = gzip.decompress((PARENT / 'object-format-stdout.gz').read_bytes()).decode().strip()
assert algorithm in ('sha1', 'sha256')
(BASE / 'reachable-stdout.gz').write_bytes((PARENT / 'reachable-stdout.gz').read_bytes())
reachable = {line.split()[0] for line in gzip.decompress((BASE / 'reachable-stdout.gz').read_bytes()).decode().splitlines()}
source_rows = []
for path in SOURCES:
    assert path.is_file() and not path.is_symlink() and path.stat().st_dev == ROOT.stat().st_dev
    before = path.stat()
    with path.open('rb') as stream:
        digest = hashlib.file_digest(stream, 'sha256').hexdigest()
    report = json.loads((path.parent / 'result.json').read_bytes())
    assert digest == report['pack_sha256'] and before.st_size == report['estimated_non_thin_pack_bytes']
    source_rows.append(dict(path=str(path), bytes=before.st_size, sha256=digest,
                            identity=[before.st_mode, before.st_dev, before.st_ino, before.st_size, before.st_mtime_ns, before.st_ctime_ns, before.st_nlink]))
save('source-before.json', source_rows)

records, parts, sources = {}, [], []
part_body = bytearray()
part_name = None
PART_LIMIT = 31 * 1024 * 1024


def close_part():
    global part_body, part_name
    if part_name is not None:
        (BASE / part_name).write_bytes(part_body)
        parts.append(dict(path=str(BASE / part_name), bytes=len(part_body), sha256=recover.sha(part_body)))
    part_body, part_name = bytearray(), None


def store(raw, oid, kind):
    global part_name
    key = recover.sha(raw)
    if key in records:
        return key
    encoded, representation = raw, 'literal'
    if len(raw) >= codec.MIN_RANGE and kind == 'blob' and oid in reachable:
        if oid in dictionary_cache:
            body, index = dictionary_cache.pop(oid)
            dictionary_cache[oid] = (body, index)
        else:
            cache = WORK / (oid + '.body')
            assert cache.is_file() and not cache.is_symlink(), 'earlier observed Git body available'
            body = cache.read_bytes()
            assert len(body) <= codec.MAX_DICTIONARY
            assert hashlib.new(algorithm, b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest() == oid, 'same Git dictionary identity'
            index = codec.anchors(body)
            dictionary_cache[oid] = (body, index)
            while len(dictionary_cache) > 2:
                dictionary_cache.popitem(last=False)
        operations = codec.recipe(raw, body, index)
        if operations is not None:
            model = dict(version=1, dictionary_oid=oid, dictionary_sha256=recover.sha(body),
                         raw_bytes=len(raw), raw_sha256=key, operations=operations)
            assert recover.inverse(model, body) == raw, 'independent range inverse'
            text = json.dumps(model, separators=(',', ':')).encode()
            assert len(text) <= recover.MAX_RECIPE
            candidate = gzip.compress(text, mtime=0)
            if len(candidate) < len(raw):
                encoded, representation = candidate, 'recipe'
    assert len(encoded) <= PART_LIMIT, 'bounded payload part; original preserved'
    if part_name is None or len(part_body) + len(encoded) > PART_LIMIT:
        close_part()
        part_name = 'payload-' + str(len(parts)).zfill(3) + '.part'
    records[key] = dict(kind=representation, part=str(BASE / part_name), offset=len(part_body),
                        encoded_bytes=len(encoded), encoded_sha256=recover.sha(encoded), raw_bytes=len(raw), raw_sha256=key)
    part_body.extend(encoded)
    return key


for index, row in enumerate(source_rows):
    path = Path(row['path'])
    output = gzip.decompress((PARENT / ('verify-' + str(index) + '-stdout.gz')).read_bytes())
    hints = {}
    for line in output.decode().splitlines():
        fields = line.split()
        if fields and re.fullmatch(r'[0-9a-f]{40,64}', fields[0]):
            offset = int(fields[4])
            assert 0 < offset < row['bytes'] and offset not in hints
            hints[offset] = (fields[0], fields[1])
    assert hints
    boundaries = [0, *sorted(hints), row['bytes']]
    ranges = []
    with path.open('rb') as stream:
        for start, end in zip(boundaries, boundaries[1:]):
            assert stream.tell() == start and 0 < end - start <= codec.MAX_DICTIONARY
            raw = stream.read(end - start)
            assert len(raw) == end - start
            oid, kind = hints.get(start, (None, None))
            for piece in range(0, len(raw), 1024 * 1024):
                ranges.append(store(raw[piece:piece + 1024 * 1024], oid, kind))
        assert not stream.read(1)
    after = path.stat()
    assert [after.st_mode, after.st_dev, after.st_ino, after.st_size, after.st_mtime_ns, after.st_ctime_ns, after.st_nlink] == row['identity'], 'unchanged original source'
    sources.append(dict(row, ranges=ranges))
    print(json.dumps(dict(source=str(path), original_bytes=row['bytes'], unique_ranges=len(records), recipes=sum(r['kind'] == 'recipe' for r in records.values()))), flush=True)
close_part()
save('manifest.json', dict(version=1, activation=HEAD, object_format=algorithm, sources=sources, records=records, parts=parts))
actual = recover.verify(BASE, originals=True)
save('prototype-result.json', actual)
print(json.dumps(actual, sort_keys=True), flush=True)
