import argparse
from collections import defaultdict
import hashlib
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess

ROOT = Path.cwd().resolve()
DATA = Path('.linkedspec-data')
SCRATCH = DATA / 'scratch'
DEVICE = ROOT.stat().st_dev
UID = os.getuid()
REPOSITORIES = {'.git', '.hg', '.svn'}
BOOK_SUFFIXES = {'.html', '.css', '.js', '.json', '.svg', '.png', '.ico', '.woff', '.woff2', '.ttf', '.txt', '.gz', '.webp', '.webmanifest', '.map'}
INTEGRATION_ROOTS = (
    'backend-integration22/clean-consumer',
    'backend-integration22/unlocked-consumer',
    'backend-integration83/public-interface/consumer',
)
PACK_STAMPS = (
    '20261118T183807.200057Z', '20261118T122906.796899Z',
    '20261118T121254.218524Z', '20261118T121708.602767Z',
)
RUST_CACHE_FILES = {'dep-graph.bin', 'query-cache.bin', 'work-products.bin'}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def identity(entry):
    return (entry.st_mode, entry.st_dev, entry.st_ino, entry.st_uid,
            entry.st_nlink, entry.st_size, entry.st_blocks,
            entry.st_mtime_ns, entry.st_ctime_ns)


def checked_stat(path):
    value = path.lstat()
    require(value.st_dev == DEVICE and value.st_uid == UID, f'foreign entry {path}')
    return identity(value)


def safe_directory(path):
    require(path.is_relative_to(DATA) and '..' not in path.parts, f'unsafe path {path}')
    for directory in [path, *path.parents][:-1]:
        value = checked_stat(directory)
        require(stat.S_ISDIR(value[0]), f'unsafe directory {directory}')
        require(not any(os.path.lexists(directory / marker) for marker in REPOSITORIES),
                f'repository boundary {directory}')


def safe_file(path):
    safe_directory(path.parent)
    value = checked_stat(path)
    require(stat.S_ISREG(value[0]) and value[4] == 1, f'unsafe file {path}')
    return value


def validate_file(path, expected, magic, digest=None):
    with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), 'rb') as handle:
        require(identity(os.fstat(handle.fileno())) == expected, f'file changed {path}')
        require(handle.read(len(magic)) == magic, f'unexpected header {path}')
        if digest is not None:
            handle.seek(0)
            require(hashlib.file_digest(handle, 'sha256').hexdigest() == digest,
                    f'pack receipt mismatch {path}')
        require(identity(os.fstat(handle.fileno())) == expected, f'file changed while reading {path}')


def raise_walk_error(error):
    raise error


def book_inventory(path):
    safe_directory(path)
    directories = {path: checked_stat(path)}
    files = {}
    for parent, subdirectories, leaf_names in os.walk(path, onerror=raise_walk_error):
        for name in sorted(subdirectories + leaf_names):
            child = Path(parent) / name
            require(name not in REPOSITORIES, f'embedded repository {child}')
            value = checked_stat(child)
            if stat.S_ISDIR(value[0]):
                directories[child] = value
            else:
                require(stat.S_ISREG(value[0]) and value[4] == 1, f'unsafe book file {child}')
                require(child.suffix in BOOK_SUFFIXES or name == '.nojekyll', f'unexpected book file {child}')
                files[child] = value
    require({path / name for name in ('index.html', 'print.html', '404.html')} <= files.keys(), 'book markers missing')
    require(any(p.name.startswith('searchindex-') for p in files), 'missing generated search data')
    with (path / 'index.html').open('rb') as index:
        require(b'Book generated using mdBook' in index.read(4096), f'missing mdBook marker {path}')
    return directories, files


def book_roots():
    roots = list(DATA.iterdir())
    for work in SCRATCH.iterdir():
        if work.is_symlink() or not work.is_dir() or any(os.path.lexists(work / marker) for marker in REPOSITORIES):
            continue
        roots.extend(path for path in work.iterdir() if path.name == 'book')
    return sorted(path for path in roots if path.name != 'book-native-payload-version'
                  and path.is_dir() and not path.is_symlink() and (path / 'index.html').is_file()
                  and (path / 'print.html').is_file() and (path / '404.html').is_file()
                  and any(path.glob('searchindex-*')))


def references(paths):
    items = list(paths)
    if not items:
        return set()
    command = ['rg', '-l', '-F', '-f', '-', 'docs', 'tools', 'scripts', 'doctrine', 'MEMORY.md', 'ROADMAP.md']
    result = subprocess.run(command, input=''.join(f'{path}\n' for path in items),
                            capture_output=True, text=True)
    require(result.returncode in (0, 1) and not result.stderr, 'incomplete retained reader search')
    named = set()
    for filename in result.stdout.splitlines():
        body = Path(filename).read_bytes()
        named.update(path for path in items if str(path).encode() in body)
    return named


def candidates():
    books, files = {}, {}
    roots = book_roots()
    named = references(roots)
    for root in roots:
        if root in named:
            print('retained referenced render', root)
            continue
        try:
            books[root] = book_inventory(root)
        except (OSError, ValueError) as error:
            print('retained render', root, str(error))

    for name in INTEGRATION_ROOTS:
        root = SCRATCH / name / '.app-data/target/debug/incremental'
        safe_directory(root)
        for path in sorted(root.glob('*/*/*.bin')):
            if path.name not in RUST_CACHE_FILES:
                continue
            known = safe_file(path)
            require(not (known[0] & 0o111), f'executable cache candidate {path}')
            validate_file(path, known, b'RSIC')
            files[path] = ('rust-incremental', known, b'RSIC', None)

    raw_bases = [DATA / 'push-monitor' / stamp for stamp in PACK_STAMPS]
    named_raw = references(raw_bases)
    latest = json.loads((DATA / 'push-monitor-v2/latest.json').read_bytes())
    for base in raw_bases:
        path = base / 'outgoing-estimate.pack'
        if base in named_raw or latest.get('raw_pack_path') == str(path):
            print('retained referenced pack', path)
            continue
        record = json.loads((base / 'result.json').read_bytes())
        require(record['evidence'] == str(base), f'wrong estimate receipt {base}')
        for field in ('head', 'cached_origin_main'):
            subprocess.run(['git', 'cat-file', '-e', record[field] + '^{commit}'], check=True)
        known = safe_file(path)
        require(known[5] == record['estimated_non_thin_pack_bytes'], f'wrong pack size {path}')
        validate_file(path, known, b'PACK', record['pack_sha256'])
        files[path] = ('monitor-pack', known, b'PACK', record['pack_sha256'])
    return books, files


def liveness(books, files):
    book_prefixes = tuple(root.as_posix() for root in books)
    rust_prefixes = tuple((SCRATCH / name / '.app-data/target/debug/incremental').as_posix()
                          for name in INTEGRATION_ROOTS)
    prefixes = tuple(str(ROOT / path) for path in book_prefixes + rust_prefixes)
    all_files = {path: record[1] for path, record in files.items()}
    all_directories = {}
    for directories, entries in books.values():
        all_files.update(entries)
        all_directories.update(directories)
    identities = {(record[1], record[2]) for record in list(all_files.values()) + list(all_directories.values())}
    names = {str(ROOT / path) for path in all_files}
    result = subprocess.run(['/usr/sbin/lsof', '-nP', '-u', str(UID), '-F0pfnDi'], capture_output=True)
    require(result.returncode == 0 and not result.stderr, 'incomplete same-user lsof observation')
    active = []
    current = {}

    def inspect():
        pathname = current.get('n', '')
        device, inode = current.get('D'), current.get('i')
        indexed = device and inode and (int(device, 16), int(inode)) in identities
        if indexed or pathname in names or any(pathname == root or pathname.startswith(root + '/') for root in prefixes):
            active.append(pathname)

    for part in result.stdout.split(b'\0'):
        field = part.lstrip(b'\n')
        if not field:
            continue
        key, value = chr(field[0]), os.fsdecode(field[1:])
        if key in ('p', 'f'):
            inspect()
            current = {}
        elif key in ('n', 'D', 'i'):
            current[key] = value
    inspect()
    require(not active, f'active project artifact: {active[:4]}')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--apply', action='store_true')
    args = parser.parse_args()
    require(Path(subprocess.check_output(['git', 'rev-parse', '--show-toplevel'], text=True).strip()).resolve() == ROOT,
            'run from the LinkedSpec root')
    require(not subprocess.check_output(['git', 'ls-files', '-z', '--', str(DATA)]), 'project storage contains tracked inputs')
    books, files = candidates()
    names = {str(path).encode() for path in {*books, *files}}
    require(bool(names), 'no verified candidate paths')
    ignored = subprocess.check_output(['git', 'check-ignore', '-z', '--stdin'], input=b'\0'.join(sorted(names)) + b'\0')
    require(set(ignored.rstrip(b'\0').split(b'\0')) == names, 'a candidate is not ignored')
    liveness(books, files)
    summary = defaultdict(lambda: {'files': 0, 'allocated_bytes': 0})

    def record(kind, rows):
        summary[kind]['files'] += len(rows)
        summary[kind]['allocated_bytes'] += sum(value[6] * 512 for value in rows)

    for _, entries in books.values():
        record('mdbook', list(entries.values()))
    for kind, known, _, _ in files.values():
        record(kind, [known])
    print(json.dumps({'mode': 'apply' if args.apply else 'plan', 'book_roots': len(books), 'files': summary}, sort_keys=True), flush=True)
    if not args.apply:
        return
    require(shutil.rmtree.avoids_symlink_attacks, 'this runtime lacks confined tree removal')
    for root, inventory in books.items():
        require(book_inventory(root) == inventory, f'render tree changed {root}')
        shutil.rmtree(root)
        require(not os.path.lexists(root), f'render tree remains {root}')
    for path, (_, known, magic, digest) in files.items():
        require(safe_file(path) == known, f'file identity changed {path}')
        validate_file(path, known, magic, digest)
        require(safe_file(path) == known, f'file replaced before unlink {path}')
        path.unlink()
        require(not os.path.lexists(path), f'file remains {path}')
    print('Verified removal and absence of every selected output.', flush=True)


if __name__ == '__main__':
    main()
