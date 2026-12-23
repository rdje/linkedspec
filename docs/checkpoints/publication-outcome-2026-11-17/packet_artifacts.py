"""Locate or restore the recorded November 17 publication outputs."""

import fnmatch
import json
from pathlib import Path
import stat
import subprocess

BASE = Path(__file__).resolve().parent
REPO = BASE.parents[2]
PACKET = BASE.relative_to(REPO)
LOCAL = REPO / '.linkedspec-data' / 'historical-artifacts' / PACKET
CAPTURE = 'a9e2799c5cc40965c01212fd15ee782615f33d72'
DECLARATION = REPO / 'doctrine/generated_artifacts/publication-outcome-ci.json'


def artifact_path(name):
    relative = Path(name)
    if relative.is_absolute() or '..' in relative.parts:
        raise ValueError(f'Invalid historical artifact path: {name}')
    path = LOCAL / relative
    if not path.is_file() or path.resolve() != path:
        raise SystemExit(f'Missing local historical artifact {path.relative_to(REPO)}. '
                         f'See {PACKET}/REVIEW.md to restore it.')
    return path


def git(*args):
    return subprocess.check_output(['git', *args], cwd=REPO)


def restore():
    patterns = json.loads(DECLARATION.read_bytes())['globs']
    entries = git('ls-tree', '-rz', CAPTURE, '--', str(PACKET)).split(b'\0')
    restored = 0
    checked = 0
    for entry in filter(None, entries):
        fields, encoded_name = entry.split(b'\t', 1)
        name = encoded_name.decode()
        if not any(fnmatch.fnmatchcase(name, pattern) for pattern in patterns):
            continue
        mode, kind, oid = fields.decode().split()
        if kind != 'blob' or mode not in {'100644', '100755'}:
            raise ValueError(f'Historical output is not a regular Git file: {name}')
        body = git('cat-file', 'blob', oid)
        expected_mode = int(mode, 8) & 0o777
        target = LOCAL / Path(name).relative_to(PACKET)
        if target.resolve() != target:
            raise ValueError(f'Historical output resolves outside its local path: {name}')
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.parent.stat().st_dev != REPO.stat().st_dev:
            raise ValueError(f'Historical output is off the repository volume: {name}')
        if not target.exists():
            with target.open('xb') as output:
                output.write(body)
            target.chmod(expected_mode)
            restored += 1
        if (not target.is_file() or target.read_bytes() != body or
                stat.S_IMODE(target.stat().st_mode) != expected_mode):
            raise ValueError(f'Local historical output differs from {CAPTURE}: {name}')
        checked += 1
    if not checked:
        raise ValueError('Historical publication outputs were absent from the capture commit')
    print(f'Checked {checked} historical files and restored {restored} to {LOCAL.relative_to(REPO)}.')


if __name__ == '__main__':
    restore()
