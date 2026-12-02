import argparse
import json
import os
import re
import stat
import subprocess

import prune

MAGIC = {'.rlib': b'!<arch>\n', '.rmeta': b'rust\0\0\0'}
LIBRARY_NAME = re.compile(r'lib[A-Za-z0-9_]+-[0-9a-f]{16}\.(rlib|rmeta)')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    prune.require(not subprocess.check_output(['git', 'ls-files', '-z', '--', str(prune.DATA)]),
                  'project storage contains tracked inputs')
    watched = {}
    candidates = {}
    for name in prune.INTEGRATION_ROOTS:
        build = prune.SCRATCH / name / '.app-data/target/debug'
        deps = build / 'deps'
        prune.safe_directory(deps)
        watched[build] = ({build: prune.checked_stat(build)}, {})
        for path in sorted(deps.iterdir()):
            if not LIBRARY_NAME.fullmatch(path.name):
                continue
            info = prune.checked_stat(path)
            if not stat.S_ISREG(info[0]) or info[4] != 1 or info[0] & 0o111:
                continue
            magic = MAGIC[path.suffix]
            prune.validate_file(path, info, magic)
            candidates[path] = ('rust-link-cache', info, magic, None)
    for path in prune.references(candidates):
        del candidates[path]
        print('retained referenced library', path)
    prune.require(bool(candidates), 'no verified Rust link cache candidates')
    names = {str(path).encode() for path in candidates}
    ignored = subprocess.check_output(['git', 'check-ignore', '-z', '--stdin'],
                                      input=b'\0'.join(sorted(names)) + b'\0')
    prune.require(set(ignored.rstrip(b'\0').split(b'\0')) == names, 'a cache candidate is not ignored')
    # Observe the full build directories, since a writer may hold a Cargo lock.
    prune.liveness(watched, candidates)
    print(json.dumps({'mode': 'apply' if args.apply else 'plan', 'files': len(candidates),
                      'allocated_bytes': sum(info[6] * 512 for _, info, _, _ in candidates.values())}), flush=True)
    if not args.apply:
        return
    for path, (_, expected, magic, _) in candidates.items():
        prune.require(prune.safe_file(path) == expected, f'file identity changed {path}')
        prune.validate_file(path, expected, magic)
        prune.require(prune.safe_file(path) == expected, f'file replaced before unlink {path}')
        path.unlink()
        prune.require(not os.path.lexists(path), f'file remains {path}')
    print('Verified removal and absence of every selected Rust link cache file.', flush=True)


if __name__ == '__main__':
    main()
