"""Create a distinct encoder epoch from exact earlier public observations."""
from pathlib import Path

BASE = Path(__file__).resolve().parent
source = (BASE / 'produce.py').read_text()


def change(old, new):
    global source
    assert source.count(old) == 1, old
    source = source.replace(old, new, 1)


change("BASE = Path(__file__).resolve().parent.relative_to(ROOT)", "PARENT = Path(__file__).resolve().parent.relative_to(ROOT)\nBASE = PARENT / 'qualified'")
change("assert not WORK.exists() and not (BASE / 'before.tar.gz').exists()\nWORK.mkdir()", "assert WORK.is_dir() and not BASE.exists()\nBASE.mkdir()")
change("paths = sorted(BASE.glob('*.py')) + [BASE / 'PLAN.md']", "paths = [PARENT / name for name in ('produce_qualified.py', 'prepare_qualified.py', 'codec_qualified.py', 'recover.py', 'PLAN.md', 'source-before.json', 'object-format-stdout.gz', 'reachable-stdout.gz', 'verify-0-stdout.gz', 'verify-1-stdout.gz', 'index-0-result.json', 'index-1-result.json', 'verify-0-result.json', 'verify-1-result.json')]")
change('import codec\nimport recover', 'import codec_qualified as codec\nimport recover\nfrom collections import OrderedDict\ndictionary_cache = OrderedDict()')
change("algorithm = run('object-format', ['git', 'rev-parse', '--show-object-format']).decode().strip()", "algorithm = gzip.decompress((PARENT / 'object-format-stdout.gz').read_bytes()).decode().strip()")
change("reachable = {line.split()[0] for line in run('reachable', ['git', 'rev-list', '--objects', HEAD]).decode().splitlines()}", "(BASE / 'reachable-stdout.gz').write_bytes((PARENT / 'reachable-stdout.gz').read_bytes())\nreachable = {line.split()[0] for line in gzip.decompress((BASE / 'reachable-stdout.gz').read_bytes()).decode().splitlines()}")
start = source.index("        size = int(run('size-' + oid")
end = source.index("    assert len(encoded) <= PART_LIMIT", start)
source = source[:start] + '''        if oid in dictionary_cache:
            body, index = dictionary_cache.pop(oid)
            dictionary_cache[oid] = (body, index)
        else:
            cache = WORK / (oid + '.body')
            assert cache.is_file() and not cache.is_symlink(), 'earlier observed Git body available'
            body = cache.read_bytes()
            assert len(body) <= codec.MAX_DICTIONARY
            assert hashlib.new(algorithm, b'blob ' + str(len(body)).encode() + b'\\0' + body).hexdigest() == oid, 'same Git dictionary identity'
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
''' + source[end:]
start = source.index("    target = WORK / ('pack-' + str(index))")
end = source.index('    hints = {}', start)
source = source[:start] + "    output = gzip.decompress((PARENT / ('verify-' + str(index) + '-stdout.gz')).read_bytes())\n" + source[end:]
change('            ranges.append(store(raw, oid, kind))', "            for piece in range(0, len(raw), 1024 * 1024):\n                ranges.append(store(raw[piece:piece + 1024 * 1024], oid, kind))")
(BASE / 'produce_qualified.py').write_text(source)
print('Created distinct content-anchor encoder; earlier refused coverage remains exact.')
