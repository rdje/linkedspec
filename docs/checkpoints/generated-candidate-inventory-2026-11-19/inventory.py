"""Read-only dated Git intake; candidates are never removal authority."""
import argparse
from collections import Counter, defaultdict
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[3]
REVISION = '253adfb296f5a7005fb1046da01359ea3745a7c1'
BASE = '3e04f0830abb0338542027d7bf2d2634c34596e7'
GIT_COMMAND = ('git', '--no-replace-objects', '-c', 'submodule.recurse=false')
LIMIT = 4 * 1024 * 1024
OID = re.compile(rb'(?<![0-9A-Fa-f])[0-9a-f]{40}(?![0-9A-Fa-f])')
SOURCE_SUFFIXES = frozenset(('.py', '.sh', '.pl', '.pm', '.t', '.rs', '.dart', '.jl', '.lua',
    '.md', '.json', '.jsonl', '.spec', '.toml', '.yaml', '.yml', '.lock', '.js', '.c', '.h', '.cpp', '.conf'))
SOURCE_NAMES = frozenset(('.gitignore', '.gitmodules', '.gitattributes', '.cursorrules',
                          'Makefile', 'Dockerfile', 'CMakeLists.txt'))


def require(ok, message):
    if not ok:
        raise ValueError(message)


def git(*args, env=None, allowed=(0,)):
    settings = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1')
    if env:
        settings.update(env)
    actual = subprocess.run([*GIT_COMMAND, *args], cwd=ROOT,
                            env=settings, capture_output=True)
    require(actual.returncode in allowed, 'Git command failed: ' + actual.stderr.decode(errors='replace'))
    return actual.stdout


def tree(revision):
    rows = []
    for item in git('ls-tree', '-r', '-l', '-z', revision).split(b'\0')[:-1]:
        header, raw = item.split(b'\t', 1)
        mode, kind, oid, size = header.decode().split()
        name = raw.decode('utf-8')
        require(not Path(name).is_absolute() and '..' not in Path(name).parts, 'unsafe Git path')
        require((kind == 'blob' and mode in ('100644', '100755', '120000'))
                or (kind == 'commit' and mode == '160000' and size == '-'), 'unsupported tree entry')
        rows.append(dict(path=name, mode=mode, kind=kind, oid=oid,
                         bytes=None if size == '-' else int(size)))
    return rows


def index_rows(env=None):
    rows = {}
    for item in git('ls-files', '--stage', '-z', env=env).split(b'\0')[:-1]:
        header, raw = item.split(b'\t', 1)
        mode, oid, stage = header.decode().split()
        name = raw.decode('utf-8')
        require(stage == '0' and name not in rows, 'non-unique/conflicted index')
        rows[name] = (mode, oid)
    return rows


def object_metadata(oids):
    ordered = sorted(set(oids))
    if not ordered:
        return {}
    actual = subprocess.run([*GIT_COMMAND, 'cat-file',
        '--batch-check=%(objectname) %(objecttype) %(objectsize)'], cwd=ROOT,
        env=dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1'),
        input=('\n'.join(ordered) + '\n').encode(), capture_output=True)
    require(actual.returncode == 0 and not actual.stderr, 'object metadata command failed')
    rows = actual.stdout.decode().splitlines()
    require(len(rows) == len(ordered), 'object metadata population differs')
    output = {}
    for expected, row in zip(ordered, rows, strict=True):
        oid, kind, size = row.split()
        require(oid == expected and kind in ('blob', 'tree', 'commit', 'tag'), 'object identity/type differs')
        output[oid] = dict(kind=kind, bytes=int(size))
    return output


def validate(rows, index, objects):
    names = [row['path'] for row in rows]
    require(len(names) == len(set(names)), 'duplicate tree path')
    require(set(names) == set(index), 'tree/index path population differs')
    for row in rows:
        require((row['mode'], row['oid']) == index[row['path']], 'tree/index identity differs')
        if row['kind'] == 'blob':
            require(objects[row['oid']] == dict(kind='blob', bytes=row['bytes']), 'blob size/type differs')


def controls(rows, index, objects):
    victim = next(i for i, row in enumerate(rows) if row['kind'] == 'blob')
    probes = [('missing', rows[:victim] + rows[victim + 1:], 'tree/index path population differs'),
              ('duplicate', rows + [rows[victim]], 'duplicate tree path')]
    altered = [dict(row) for row in rows]
    altered[victim]['bytes'] += 1
    probes.append(('size', altered, 'blob size/type differs'))
    result = []
    for label, specimen, expected in probes:
        try:
            validate(specimen, index, objects)
        except ValueError as error:
            require(str(error) == expected, 'unrelated control refusal')
        else:
            raise ValueError('control accepted: ' + label)
        result.append(dict(name=label, refused=expected))
    return result


def reference_scope(name):
    path = Path(name)
    return path.suffix in SOURCE_SUFFIXES or path.name in SOURCE_NAMES


def read_exact(stream, size):
    pieces = []
    remaining = size
    while remaining:
        body = stream.read(remaining)
        require(body, 'short source stream')
        pieces.append(body)
        remaining -= len(body)
    return b''.join(pieces)


def references(rows, run):
    found, skipped, scanned, total = [], [], 0, 0
    diagnostic = run / 'source-reader.stderr'
    with diagnostic.open('xb') as errors:
        process = subprocess.Popen([*GIT_COMMAND, 'cat-file', '--batch'], cwd=ROOT,
            env=dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1'),
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=errors)
        try:
            for row in rows:
                if row['mode'] not in ('100644', '100755') or not reference_scope(row['path']):
                    continue
                if row['bytes'] > LIMIT:
                    skipped.append(dict(path=row['path'], reason='above4MiB', bytes=row['bytes']))
                    continue
                process.stdin.write((row['oid'] + '\n').encode())
                process.stdin.flush()
                header = process.stdout.readline().decode().strip().split()
                require(header == [row['oid'], 'blob', str(row['bytes'])], 'source stream identity differs')
                body = read_exact(process.stdout, row['bytes'])
                require(read_exact(process.stdout, 1) == b'\n', 'source stream separator differs')
                digest = hashlib.sha1(b'blob ' + str(len(body)).encode() + b'\0' + body).hexdigest()
                require(digest == row['oid'], 'source body Git identity differs')
                if b'\0' in body:
                    skipped.append(dict(path=row['path'], reason='binary'))
                    continue
                scanned += 1
                total += len(body)
                oids = sorted({match.group().decode() for match in OID.finditer(body)})
                if oids:
                    found.append(dict(path=row['path'], source_blob=row['oid'], references=oids))
            process.stdin.close()
            require(process.wait(timeout=30) == 0, 'source stream command failed')
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait(timeout=5)
            if not process.stdin.closed:
                process.stdin.close()
            process.stdout.close()
    require(diagnostic.stat().st_size == 0, 'source stream stderr is nonempty')
    return dict(files_scanned=scanned, bytes_scanned=total, matches=found, skipped=skipped,
        suffixes=sorted(SOURCE_SUFFIXES), special_names=sorted(SOURCE_NAMES),
        limits='Selected parent-repository code/document/declaration text formats, including unclassified '
               'checkpoint JSON and historical records; literal full lowercase40-hex IDs only. Not '
               'authoredness, current executable dependencies or semantic completeness. Files above4MiB, '
               'binary bodies, other formats, abbreviated/dynamic IDs, Gitlinks and symlink targets excluded.')


def reference_oracle(rows, citations, revision):
    patterns = [':(glob)**/*' + suffix for suffix in sorted(SOURCE_SUFFIXES)]
    patterns += [':(glob)**/' + name for name in sorted(SOURCE_NAMES)]
    native = git('-c', 'grep.threads=1', 'grep', '-I', '-l', '-z', '-E',
        '(^|[^0-9A-Fa-f])[0-9a-f]{40}([^0-9A-Fa-f]|$)', revision, '--', *patterns,
        allowed=(0, 1))
    prefix = (revision + ':').encode()
    found = set()
    for item in native.split(b'\0'):
        if item:
            require(item.startswith(prefix), 'native reference prefix differs')
            found.add(item[len(prefix):].decode('utf-8'))
    excluded = {row['path'] for row in citations['skipped']}
    eligible = {row['path'] for row in rows if row['mode'] in ('100644', '100755')
                and row['bytes'] <= LIMIT and reference_scope(row['path'])} - excluded
    expected = found & eligible
    actual = {row['path'] for row in citations['matches']}

    def compare(population):
        require(population == expected, 'native reference population differs')

    compare(actual)
    require(actual, 'reference control needs an actual match')
    try:
        compare(actual - {min(actual)})
    except ValueError as error:
        require(str(error) == 'native reference population differs', 'unrelated reference refusal')
    else:
        raise ValueError('omitted reference match accepted')
    return dict(native_matching_files=len(expected), omitted_match_refused=True,
        limits='Independent native Git grep file population only; no semantic dependency or full per-ID oracle.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--require-current', action='store_true')
    parser.add_argument('--revision', default=REVISION)
    parser.add_argument('--base', default=BASE)
    args = parser.parse_args()
    os.chdir(ROOT)
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    require(not any(os.environ.get(name) for name in ('GIT_INDEX_FILE', 'GIT_OBJECT_DIRECTORY',
                'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_WORK_TREE', 'GIT_DIR', 'GIT_COMMON_DIR')),
            'inherited alternate Git view')
    require(Path(git('rev-parse', '--show-toplevel').decode().strip()).resolve() == ROOT,
            'other Git repository')
    require(git('rev-parse', '--show-object-format').strip() == b'sha1', 'unsupported object format')
    revision = git('rev-parse', '--verify', '--end-of-options', args.revision + '^{commit}').decode().strip()
    base = git('rev-parse', '--verify', '--end-of-options', args.base + '^{commit}').decode().strip()
    head = git('rev-parse', 'HEAD').decode().strip()
    index_path = (ROOT / git('rev-parse', '--git-path', 'index').decode().strip()).resolve()
    require(index_path.stat().st_dev == ROOT.stat().st_dev, 'index on different volume')
    before = index_path.read_bytes()
    if args.require_current:
        require(head == revision and not git('diff', '--cached', '--name-only'), 'not exact current activation')
    run = Path(os.environ['LINKEDSPEC_RUN_DIR']).resolve()
    require(run.is_dir() and not run.is_symlink() and run.stat().st_dev == ROOT.stat().st_dev
            and run.is_relative_to(ROOT / '.linkedspec-data/scratch/runs'), 'managed run differs')
    private = run / 'inventory-index'
    require(not private.exists(), 'private index exists')
    env = dict(GIT_INDEX_FILE=str(private))
    git('-c', 'core.splitIndex=false', '-c', 'core.sparseCheckout=false',
        '-c', 'index.sparse=false', 'read-tree', revision, env=env)
    rows = tree(revision)
    index = index_rows(env)
    objects = object_metadata(row['oid'] for row in rows if row['kind'] == 'blob')
    validate(rows, index, objects)
    if args.require_current:
        require(index_rows() == index, 'real index differs at activation')
    falsification = controls(rows, index, objects)
    first = git('rev-list', '--objects', '--no-object-names', revision, '^' + base).decode().splitlines()
    second = git('rev-list', '--objects', '--no-object-names', revision, '--not', base).decode().splitlines()
    require(len(first) == len(set(first)) and set(first) == set(second), 'outgoing traversal population differs')
    outgoing = object_metadata(first)
    counts, sizes = Counter(), Counter()
    for row in outgoing.values():
        counts[row['kind']] += 1
        sizes[row['kind']] += row['bytes']
    require(counts['commit'] == int(git('rev-list', '--count', base + '..' + revision)), 'outgoing commit count differs')
    groups = defaultdict(lambda: dict(files=0, bytes=0))
    for row in rows:
        if row['kind'] == 'blob':
            parts = Path(row['path']).parts
            group = '/'.join(parts[:3] if row['path'].startswith('docs/checkpoints/') else parts[:1])
            groups[group]['files'] += 1
            groups[group]['bytes'] += row['bytes']
    citations = references(rows, run)
    citations['oracle'] = reference_oracle(rows, citations, revision)
    require(index_path.read_bytes() == before and git('rev-parse', 'HEAD').decode().strip() == head,
            'real index or HEAD changed')
    report = dict(result='PASS', revision=revision, base=base, observed_head=head,
        tree=rows, protected_gitlinks=[row for row in rows if row['kind'] == 'commit'],
        groups=dict(sorted(groups.items())), unique_blob_count=len(objects),
        unique_blob_bytes=sum(row['bytes'] for row in objects.values()),
        tracked_blob_paths=sum(row['kind'] == 'blob' for row in rows),
        tracked_path_bytes=sum(row['bytes'] for row in rows if row['kind'] == 'blob'),
        outgoing=outgoing, outgoing_counts=dict(counts), outgoing_bytes=dict(sizes),
        references=citations, controls=falsification, real_index_preserved=True,
        require_current=args.require_current, run=run.relative_to(ROOT).as_posix(),
        limits='Dated parent Git metadata and lexical intake only; filenames are not classification. '
               'Uncompressed logical object/path sizes are not pack, wire, allocated or physical bytes. '
               'No local payload, Git tracking/history, remote or submodule implementation change.')
    print(json.dumps(report, sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
