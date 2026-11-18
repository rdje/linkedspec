"""Repository-local evidence helpers for the bounded monitor seed."""
from datetime import datetime, timezone
import gzip
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
PRIOR = Path('docs/checkpoints/monitor-pack-recovery45-2026-11-18')
HEAD = '3e680ddb6b60ccd8bdcff04d865269cf5c22418d'
CURRENT = '20261118T092858.330138Z'
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1',
           GIT_NO_REPLACE_OBJECTS='1', LC_ALL='C')


def sha(body):
    return hashlib.sha256(body).hexdigest()


def save(name, value):
    path = BASE / name
    with path.open('x') as stream:
        stream.write(json.dumps(value, sort_keys=True, indent=2) + '\n')


def identity(path):
    assert not path.is_symlink()
    row = path.stat()
    assert stat.S_ISREG(row.st_mode) and row.st_dev == ROOT.stat().st_dev
    return {key: getattr(row, 'st_' + key) for key in
            ('mode', 'dev', 'ino', 'size', 'mtime_ns', 'ctime_ns', 'nlink', 'blocks')}


def archive(label, paths):
    identities = {}
    with tarfile.open(BASE / (label + '-inputs.tar.gz'), 'x:gz') as output:
        for path in sorted(set(paths)):
            assert not path.is_absolute() and '..' not in path.parts
            row = identity(path)
            body = path.read_bytes()
            identities[str(path)] = dict(bytes=len(body), sha256=sha(body),
                                         mode=stat.S_IMODE(row['mode']))
            output.add(path, arcname=str(path), recursive=False)
    save(label + '-input-identities.json', identities)


def run(label, argv, supplied=None, blob=None, algorithm=None):
    command = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    save(label + '-command.json', command)
    if supplied is not None:
        (BASE / (label + '-stdin.gz')).write_bytes(gzip.compress(supplied, mtime=0))
    result = subprocess.run(argv, input=supplied, capture_output=True, env=ENV)
    (BASE / (label + '-stderr.gz')).write_bytes(gzip.compress(result.stderr, mtime=0))
    if blob is None:
        (BASE / (label + '-stdout.gz')).write_bytes(gzip.compress(result.stdout, mtime=0))
    else:
        assert result.returncode == 0
        assert hashlib.new(algorithm, b'blob ' + str(len(result.stdout)).encode() +
                           b'\0' + result.stdout).hexdigest() == blob, 'exact logical stdout object'
        save(label + '-stdout-object.json', dict(git_blob=blob, algorithm=algorithm,
                                                bytes=len(result.stdout), sha256=sha(result.stdout)))
    save(label + '-result.json', dict(command, exit=result.returncode,
                                      ended_utc=datetime.now(timezone.utc).isoformat()))
    assert result.returncode == 0, 'native refusal: ' + label
    return result.stdout


def load_prior(name, filename):
    spec = importlib.util.spec_from_file_location(name, PRIOR / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module
