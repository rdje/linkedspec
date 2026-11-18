"""Create a preflighted, bounded reader without rewriting earlier epochs."""
from pathlib import Path

BASE = Path(__file__).resolve().parent
source = (BASE / 'recover.py').read_text()
start = source.index('def dictionary(oid, algorithm):')
end = source.index('\n\ndef decode(', start)
source = source[:start] + '''def dictionary(oid, algorithm):
    import os
    import re
    assert algorithm in ('sha1', 'sha256')
    assert re.fullmatch('[0-9a-f]{' + str(hashlib.new(algorithm).digest_size * 2) + '}', oid), 'canonical Git object identity'
    environment = dict(os.environ, GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
    metadata = subprocess.run(['git', 'cat-file', '--batch-check=%(objecttype) %(objectsize)'],
                              input=(oid + '\\n').encode(), capture_output=True, env=environment)
    fields = metadata.stdout.split()
    assert metadata.returncode == 0 and len(fields) == 2 and fields[0] == b'blob' and fields[1].isdigit(), 'available dictionary metadata'
    size = int(fields[1])
    assert 0 <= size <= MAX_RANGE, 'dictionary declared size'
    result = subprocess.run(['git', 'cat-file', 'blob', oid], capture_output=True, env=environment)
    assert result.returncode == 0 and len(result.stdout) == size, 'available bounded Git dictionary'
    body = result.stdout
    assert hashlib.new(algorithm, b'blob ' + str(len(body)).encode() + b'\\0' + body).hexdigest() == oid, 'Git blob identity'
    return body
''' + source[end:]
start = source.index('    parts = {}\n', source.index('def verify('))
end = source.index('    reachable = ', start)
source = source[:start] + '''    from collections import OrderedDict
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
''' + source[end:]
target = BASE / 'recover_qualified.py'
assert not target.exists()
target.write_text(source)
print('Created reader with dictionary preflight and four-part bounded cache.')
