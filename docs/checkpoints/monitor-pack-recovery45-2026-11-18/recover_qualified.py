"""Independent bounded COPY/literal inverse. Default verification is read-only."""
import base64
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import zlib

MAX_RANGE = 64 * 1024 * 1024
MAX_RECIPE = 8 * 1024 * 1024


def sha(body):
    return hashlib.sha256(body).hexdigest()


def inverse(model, dictionary):
    assert model['version'] == 1
    assert len(dictionary) <= MAX_RANGE and sha(dictionary) == model['dictionary_sha256'], 'dictionary identity'
    expected = model['raw_bytes']
    assert type(expected) is int and 0 <= expected <= MAX_RANGE
    output = bytearray()
    for operation in model['operations']:
        assert isinstance(operation, list) and operation
        if operation[0] == 'copy':
            assert len(operation) == 3 and all(type(value) is int for value in operation[1:]), 'copy types'
            offset, count = operation[1:]
            assert offset >= 0 and count > 0 and offset + count <= len(dictionary), 'copy bounds'
            assert len(output) + count <= expected, 'output bound'
            output.extend(dictionary[offset:offset + count])
        else:
            assert operation[0] == 'literal' and len(operation) == 2, 'known operation'
            body = base64.b64decode(operation[1], validate=True)
            assert len(output) + len(body) <= expected, 'literal output bound'
            output.extend(body)
    result = bytes(output)
    assert len(result) == expected and sha(result) == model['raw_sha256'], 'raw inverse identity'
    return result


def dictionary(oid, algorithm):
    import os
    import re
    assert algorithm in ('sha1', 'sha256')
    assert re.fullmatch('[0-9a-f]{' + str(hashlib.new(algorithm).digest_size * 2) + '}', oid), 'canonical Git object identity'
    environment = dict(os.environ, GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
    metadata = subprocess.run(['git', 'cat-file', '--batch-check=%(objecttype) %(objectsize)'],
                              input=(oid + '\n').encode(), capture_output=True, env=environment)
    fields = metadata.stdout.split()
    assert metadata.returncode == 0 and len(fields) == 2 and fields[0] == b'blob' and fields[1].isdigit(), 'available dictionary metadata'
    size = int(fields[1])
    assert 0 <= size <= MAX_RANGE, 'dictionary declared size'
    result = subprocess.run(['git', 'cat-file', 'blob', oid], capture_output=True, env=environment)
    assert result.returncode == 0 and len(result.stdout) == size, 'available bounded Git dictionary'
    body = result.stdout
    assert hashlib.new(algorithm, b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest() == oid, 'Git blob identity'
    return body


def decode(record, parts, body_provider):
    part = parts[record['part']]
    start, count = record['offset'], record['encoded_bytes']
    assert type(start) is int and type(count) is int and start >= 0 and count >= 0 and start + count <= len(part), 'payload range'
    encoded = part[start:start + count]
    assert sha(encoded) == record['encoded_sha256'], 'encoded identity'
    if record['kind'] == 'literal':
        raw = encoded
    else:
        assert record['kind'] == 'recipe', 'known representation'
        decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
        text = decoder.decompress(encoded, MAX_RECIPE + 1)
        assert len(text) <= MAX_RECIPE and decoder.eof and not decoder.unconsumed_tail and not decoder.unused_data, 'bounded recipe stream'
        model = json.loads(text)
        raw = inverse(model, body_provider(model['dictionary_oid']))
    assert len(raw) == record['raw_bytes'] and sha(raw) == record['raw_sha256'], 'decoded range identity'
    return raw


def verify(base, originals=False):
    manifest = json.loads((base / 'manifest.json').read_bytes())
    from collections import OrderedDict
    import os
    import stat
    part_rows = {row['path']: row for row in manifest['parts']}
    assert len(part_rows) == len(manifest['parts']), 'unique payload parts'

    class Parts:
        def __init__(self):
            self.cache = OrderedDict()

        def __getitem__(self, name):
            assert name in part_rows, 'known payload part'
            if name in self.cache:
                body = self.cache.pop(name)
                self.cache[name] = body
                return body
            row = part_rows[name]
            path = Path(name)
            assert not path.is_absolute() and '..' not in path.parts and path.parent == base, 'confined payload part'
            fd = os.open(path, os.O_RDONLY | os.O_NOFOLLOW)
            try:
                info = os.fstat(fd)
                assert stat.S_ISREG(info.st_mode) and info.st_dev == Path.cwd().stat().st_dev, 'local regular payload'
                assert info.st_size == row['bytes'] and 0 <= info.st_size <= 31 * 1024 * 1024, 'bounded payload part'
                with os.fdopen(fd, 'rb', closefd=False) as stream:
                    body = stream.read(row['bytes'] + 1)
                assert len(body) == row['bytes'] and sha(body) == row['sha256'], 'payload part identity'
            finally:
                os.close(fd)
            self.cache[name] = body
            while len(self.cache) > 4:
                self.cache.popitem(last=False)
            return body

    parts = Parts()
    reachable = {line.split()[0] for line in gzip.decompress((base / 'reachable-stdout.gz').read_bytes()).decode().splitlines()}
    cache = {}

    def provider(oid):
        assert oid in reachable, 'activation-reachable dictionary'
        if oid not in cache:
            if len(cache) >= 4:
                cache.pop(next(iter(cache)))
            cache[oid] = dictionary(oid, manifest['object_format'])
        return cache[oid]

    outputs = []
    for source in manifest['sources']:
        digest, count = hashlib.sha256(), 0
        original = Path(source['path']).open('rb') if originals else None
        try:
            for identifier in source['ranges']:
                raw = decode(manifest['records'][identifier], parts, provider)
                if original:
                    assert original.read(len(raw)) == raw, 'independent original byte equality'
                digest.update(raw)
                count += len(raw)
            assert not original or not original.read(1), 'original EOF'
        finally:
            if original:
                original.close()
        assert count == source['bytes'] and digest.hexdigest() == source['sha256'], 'complete source inverse'
        outputs.append(dict(path=source['path'], bytes=count, sha256=digest.hexdigest()))
    return dict(result='PASS', sources=outputs, unique_ranges=len(manifest['records']),
                recipe_ranges=sum(row['kind'] == 'recipe' for row in manifest['records'].values()),
                payload_bytes=sum(row['bytes'] for row in manifest['parts']), original_comparison=originals,
                limits='Two named opaque-byte cases only. No whole-cohort/future savings, native pack validity, physical/source-origin custody or disposal admission.')


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument('--originals', action='store_true')
    args = parser.parse_args()
    base = Path(__file__).resolve().parent.relative_to(Path.cwd())
    print(json.dumps(verify(base, args.originals), sort_keys=True))
