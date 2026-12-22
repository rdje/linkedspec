"""Review and remove generated outputs from the reviewed local namespaces."""

import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import re
import runpy
import shutil
import stat
import subprocess


CHECKPOINT = Path('docs/checkpoints')
OUTPUTS = runpy.run_path(str(CHECKPOINT / 'REPO-HYGIENE.37/outputs.py'))
GUARD = OUTPUTS['guard']
require = GUARD['require']
DATA = Path('.linkedspec-data')
OLD_TARGET = DATA / 'scratch/ls004-adoption26/pre-adoption-rust-target/debug'
RECREATED = DATA / 'verification/compiler-cleanup45-recreated-0'
CURRENT_BOOK = Path('docs/linkedspec-book/book')
OBJECT = bytes.fromhex('cffaedfe0c0000010000000001000000')
LLVM = (b'BC\xc0\xde', bytes.fromhex('dec0170b'))
ARCHIVE = b'!<arch>\n'
METADATA = b'rust\0\0\0'
CACHE = b'RSIC'


def files_beneath_incremental(root):
    for crate in OUTPUTS['children'](root):
        for session in OUTPUTS['children'](crate):
            for path in session.iterdir():
                if path.suffix == '.o':
                    yield path, (OBJECT, *LLVM)
                elif path.suffix == '.rmeta':
                    yield path, (METADATA,)
                elif path.name in GUARD['RUST_CACHE_FILES']:
                    yield path, (CACHE,)


def compiler_paths():
    builds = [DATA / 'scratch' / name / '.app-data/target/debug'
              for name in GUARD['INTEGRATION_ROOTS']]
    builds.extend((DATA / 'rgx-adoption-2162/probe-target/debug', OLD_TARGET))
    for build in builds:
        GUARD['safe_file'](build / '.cargo-lock')
        yield from files_beneath_incremental(build / 'incremental')
        deps = build / 'deps'
        GUARD['safe_directory'](deps)
        for path in deps.iterdir():
            if re.fullmatch(r'lib\w+-[a-f0-9]{16}\.(rlib|rmeta)', path.name):
                yield path, (ARCHIVE,) if path.suffix == '.rlib' else (METADATA,)
            elif path.name.endswith('.rcgu.o'):
                yield path, (OBJECT, *LLVM)
    yield from files_beneath_incremental(RECREATED)


def compiler_files():
    for path, signatures in compiler_paths():
        info = GUARD['checked_stat'](path)
        if not stat.S_ISREG(info[0]) or info[4] != 1 or info[0] & 0o111:
            continue
        with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), 'rb') as stream:
            require(GUARD['identity'](os.fstat(stream.fileno())) == info, f'file changed: {path}')
            prefix = stream.read(max(map(len, signatures)))
        magic = next((signature for signature in signatures if prefix.startswith(signature)), None)
        if magic is not None:
            yield path, ('compiler', info, magic, None)


def bound_inputs():
    for path in subprocess.check_output(['git', 'ls-files', 'docs/claims/*.json'], text=True).splitlines():
        record = json.loads(Path(path).read_text())
        for claim in record['claims']:
            for item in claim['durability'].get('inputs', ()):
                if item['path'].startswith(str(DATA) + '/'):
                    yield Path(item['path'])


def selection():
    require((CURRENT_BOOK / 'index.html').is_file(), 'current book render is missing')
    require(not subprocess.check_output(['git', 'ls-files', '-z', '--', DATA]), 'tracked project data')
    books = {}
    for root in OUTPUTS['render_roots']():
        try:
            directories, files = GUARD['book_inventory'](root)
        except (ValueError, OSError):
            continue
        if directories[root][7] < (CURRENT_BOOK / 'index.html').stat().st_mtime_ns:
            books[root] = (directories, files)
    files = dict(compiler_files())
    readers = OUTPUTS['reader_references'](set(books) | set(files)) | set(bound_inputs())
    files = {path: value for path, value in files.items() if not any(
        path == reader or reader in path.parents for reader in readers)}
    books = {root: value for root, value in books.items() if not any(
        root == reader or root in reader.parents or reader in root.parents for reader in readers)}
    ignored = {os.fsencode(p) for p in set(files) | set(books)}
    if ignored:
        checked = subprocess.check_output(['git', 'check-ignore', '-z', '--stdin'],
                                          input=b'\0'.join(sorted(ignored)) + b'\0')
        require(set(checked.rstrip(b'\0').split(b'\0')) == ignored, 'unignored candidate')
    return books, files


def report(books, files):
    rows = [('compiler', str(path), value[1]) for path, value in files.items()]
    for directories, entries in books.values():
        rows.extend(('render directory', str(path), value) for path, value in directories.items())
        rows.extend(('render', str(path), value) for path, value in entries.items())
    digest = hashlib.sha256(json.dumps(sorted(rows), separators=(',', ':')).encode()).hexdigest()
    sizes, counts = Counter(), Counter()
    for kind, _, info in rows:
        if kind != 'render directory':
            counts[kind] += 1
            sizes[kind] += info[6] * 512
    print(json.dumps({'plan': digest, 'files': counts, 'allocated_file_bytes': sizes,
                      'book_roots': len(books)}, sort_keys=True), flush=True)
    return digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    options = parser.add_mutually_exclusive_group()
    options.add_argument('--apply-plan', metavar='SHA256')
    options.add_argument('--check-held-file', action='store_true')
    args = parser.parse_args()
    require(Path.cwd() == Path(__file__).resolve().parents[3], 'run from the LinkedSpec root')
    books, files = selection()
    watched = {root: ({root: GUARD['checked_stat'](root)}, {}) for root in (OLD_TARGET, RECREATED)}
    if args.check_held_file:
        with next(iter(files)).open('rb'):
            try:
                GUARD['liveness']({**books, **watched}, files)
            except ValueError as error:
                require('active project artifact:' in str(error), f'unexpected refusal: {error}')
                print('Held compiler file refused.')
                return
        raise ValueError('liveness check accepted an open candidate')
    GUARD['liveness']({**books, **watched}, files)
    digest = report(books, files)
    if args.apply_plan is None:
        return
    require(args.apply_plan == digest, 'selection changed since review')
    require(shutil.rmtree.avoids_symlink_attacks, 'confined removal unavailable')
    for root, inventory in books.items():
        require(GUARD['book_inventory'](root) == inventory, f'render tree changed: {root}')
        shutil.rmtree(root)
        require(not os.path.lexists(root), f'render remains: {root}')
    for path, (_, identity, magic, _) in files.items():
        require(GUARD['safe_file'](path) == identity, f'file changed: {path}')
        GUARD['validate_file'](path, identity, magic)
        require(GUARD['safe_file'](path) == identity, f'file changed: {path}')
        path.unlink()
        require(not os.path.lexists(path), f'file remains: {path}')
    print('Every selected artifact is absent.')


if __name__ == '__main__':
    main()
