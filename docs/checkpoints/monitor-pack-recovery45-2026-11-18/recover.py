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
    result = subprocess.run(['git', 'cat-file', 'blob', oid], capture_output=True,
                            env=dict(__import__('os').environ, GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1'))
    assert result.returncode == 0 and len(result.stdout) <= MAX_RANGE, 'available bounded Git dictionary'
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
    parts = {}
    for row in manifest['parts']:
        path = Path(row['path'])
        assert path.is_relative_to(base) and path.is_file() and not path.is_symlink()
        body = path.read_bytes()
        assert len(body) == row['bytes'] and sha(body) == row['sha256'], 'payload part identity'
        parts[row['path']] = body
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
