"""Check or remove the exact ignored copies and finished CI logs reviewed in .44."""

import argparse
import gzip
import hashlib
import json
from pathlib import Path
import runpy
import subprocess


ROOT = Path(__file__).resolve().parents[3]
DATA = Path('.linkedspec-data')
VERIFICATION = DATA / 'verification'
CHECKPOINT = Path('docs/checkpoints')
PORTABLE = CHECKPOINT / 'type-aggregate-codeblocks/admission/portable'
NUMERIC = CHECKPOINT / 'rust-numeric-boundaries'
GUARD = runpy.run_path(str(CHECKPOINT / 'REPO-HYGIENE.38/copies_cleanup.py'))
REQUIRE = GUARD['require']
LOGS = (
    'artifact-relocation-45.3.9-canonical.log',
    'mdbook-no-size-limit-ce6c65b3-canonical-puc54.log',
    'slice-closeout-60.3-canonical-ast-approved.log',
    'task-store-18-canonical-reference.log',
)


def retained_bytes(path):
    return subprocess.check_output(['git', 'cat-file', 'blob', f'HEAD:{path}'])


def verify(path, digest, mode=None):
    GUARD['ignored'](path)
    info = GUARD['regular'](path)
    REQUIRE(GUARD['sha'](path) == digest, f'copy differs: {path}')
    REQUIRE(mode is None or info.st_mode & 0o7777 == mode, f'copy mode differs: {path}')
    GUARD['idle_file'](path)
    return info


def plan():
    directory = VERIFICATION / 'type-aggregate-portable-chunks'
    manifest = json.loads(retained_bytes(PORTABLE / 'manifest.json'))
    copies = {directory / name: PORTABLE / name for name in ('manifest.json', 'preparation.json.gz')}
    for member in manifest['objects']:
        for part in member['parts']:
            path = Path(part['path'])
            copies[directory / member['sha256'] / path.name] = path

    selected = {}
    for copy, retained in copies.items():
        if copy.exists() or copy.is_symlink():
            selected[copy] = verify(copy, hashlib.sha256(retained_bytes(retained)).hexdigest())

    for artifact, record in (('numeric55-historical-cli', 'before-cli-binary.json'),
                             ('numeric55-function-cli', 'current-cli-binary.json')):
        copy = VERIFICATION / artifact
        if copy.exists() or copy.is_symlink():
            expected = json.loads(retained_bytes(NUMERIC / record))['artifact']
            compressed = b''.join(retained_bytes(part['path']) for part in expected['parts'])
            raw = gzip.decompress(compressed)
            digest = hashlib.sha256(raw).hexdigest()
            REQUIRE(len(raw) == expected['bytes'] and digest == expected['sha256'],
                    f'retained executable differs: {artifact}')
            selected[copy] = verify(copy, digest, expected['mode'])

    for name in LOGS:
        path = DATA / 'logs' / name
        if path.exists() or path.is_symlink():
            GUARD['ignored'](path)
            info = GUARD['regular'](path)
            with path.open('rb') as stream:
                REQUIRE(stream.readline().startswith(b'[ci] repo root: '), f'unexpected log: {path}')
                stream.seek(max(0, info.st_size - 4096))
                REQUIRE(stream.read().endswith(b'[ci] local CI gate passed\n'), f'incomplete log: {path}')
            GUARD['idle_file'](path)
            selected[path] = info
    return selected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    REQUIRE(Path.cwd().resolve() == ROOT, 'run from the LinkedSpec root')
    selected = plan()
    if args.apply:
        for path, info in selected.items():
            GUARD['idle_file'](path)
            GUARD['remove_file'](path, info)
    print(json.dumps({'applied': args.apply, 'files': len(selected),
                      'allocated_file_bytes': sum(info.st_blocks * 512 for info in selected.values())}))


if __name__ == '__main__':
    main()
