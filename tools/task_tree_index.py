"""Build optional local task indexes from reviewed authored source declarations."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import stat
import subprocess
import sys

TREES = ('TYPE-REFERENCE-BOOK', 'FUTURE-PARITY-BACKLOG', 'SESSION-STARTUP-READING')
TYPE_PARTS = ('overview', 'helpers-01-39', 'helpers-40-59', 'helpers-60plus')
DIRECTORY = 'doctrine/task_partitions/'
ROOT = Path(__file__).resolve().parent.parent
ROUTES = 'doctrine/readme_stability/routes.jsonl'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def canonical(row):
    return json.dumps(row, sort_keys=True, separators=(',', ':'), ensure_ascii=False).encode() + b'\n'


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def lines(raw):
    return raw.count(b'\n') + bool(raw and not raw.endswith(b'\n'))


def safe_path(name):
    require(isinstance(name, str) and re.fullmatch(r'[A-Za-z0-9_./-]+', name)
            and not name.startswith('/') and all(p not in ('', '.', '..', '.git') for p in name.split('/')),
            'unsafe task source path')
    return name


def strict_pairs(items):
    result = {}
    for key, value in items:
        require(key not in result, 'duplicate task source key')
        result[key] = value
    return result


def keys(row, expected):
    require(isinstance(row, dict) and set(row) == set(expected), 'task source schema differs')


def source_path(tree):
    require(tree in TREES, 'unknown task tree')
    return DIRECTORY + tree + '.json'


def index_path(tree):
    require(tree in TREES, 'unknown task tree')
    return 'docs/tasks/' + tree + '.index.jsonl'


def owns(tree, partition, identity):
    require(re.fullmatch(re.escape(tree) + r'(?:\.[0-9]+)+', identity) is not None,
            'task ID is not a stable child of its tree')
    numbers = [int(value) for value in identity[len(tree) + 1:].split('.')]
    top = numbers[0]
    if tree == TREES[0]:
        match = re.match(re.escape(tree) + r'\.1\.2\.23\.3\.([0-9]+)(?:\.|$)', identity)
        owner = ('overview' if match is None else 'helpers-01-39' if int(match[1]) < 40
                 else 'helpers-40-59' if int(match[1]) < 60 else 'helpers-60plus')
        return partition == owner
    if tree == TREES[2]:
        return ((partition == '01-03' and 1 <= top <= 3)
                or (partition == '04-49' and 4 <= top <= 49)
                or (partition == '50-99' and 50 <= top <= 99))
    second = numbers[1] if len(numbers) > 1 else None
    third = numbers[2] if len(numbers) > 2 else None
    return {
        '00-08': top <= 8,
        '09': top == 9,
        '10.0-6': top == 10 and (second is None or second <= 6),
        '10.7-10': top == 10 and second is not None and second >= 7,
        '11-13': 11 <= top <= 13,
        '14.0-6.4': top == 14 and (second is None or second <= 5
                                  or (second == 6 and (third is None or third <= 4))),
        '14.6.5-8': top == 14 and second is not None and
                    (7 <= second <= 8 or (second == 6 and third is not None and third >= 5)),
        '15-24': 15 <= top <= 24,
    }.get(partition, False)


def declaration(tree, read):
    raw = read(source_path(tree))
    require(len(raw) <= 65536, 'task source declaration byte bound')
    config = json.loads(raw, object_pairs_hook=strict_pairs)
    historical = tree != TREES[0]
    keys(config, ('version', 'tree', 'authority', 'limits', 'members') +
         (('source', 'root_ranges') if historical else ()))
    require(type(config['version']) is int and config['version'] == 1 and config['tree'] == tree,
            'task source profile/version differs')
    safe_path(config['authority'])
    keys(config['limits'], ('max_member_bytes', 'max_member_lines'))
    require(config['limits'] == dict(max_member_bytes=786432, max_member_lines=5000)
            and all(type(v) is int for v in config['limits'].values()), 'task source limits differ')
    members = config['members']
    expected_count = {TREES[0]: 4, TREES[1]: 9, TREES[2]: 4}[tree]
    require(isinstance(members, list) and len(members) == expected_count, 'task source member count differs')
    names, identities, immutable = set(), set(), []
    for member in members:
        keys(member, ('id', 'path', 'mutable') +
             (('first', 'last', 'lookup_id', 'source_ranges') if historical else ()))
        identity, name = member['id'], safe_path(member['path'])
        require(isinstance(identity, str) and re.fullmatch(r'[A-Za-z0-9.-]+', identity)
                and identity not in identities and name not in names, 'duplicate or invalid task source member')
        require(name.startswith('docs/tasks/' + tree + '.') and name.endswith('.md'),
                'foreign task partition path')
        names.add(name)
        identities.add(identity)
        require(type(member['mutable']) is bool, 'task source mutability must be boolean')
        if historical:
            if member['mutable']:
                require(all(isinstance(member[k], str) and re.fullmatch(r'[0-9]+(?:\.[0-9]+)*', member[k])
                            for k in ('first', 'last')), 'invalid semantic ownership')
                require(isinstance(member['lookup_id'], str) and re.fullmatch(
                    re.escape(tree) + r'(?:\.[0-9]+)+', member['lookup_id']), 'invalid representative task ID')
            else:
                require(identity == 'history' and name == 'docs/tasks/' + tree + '.history.md'
                        and all(member[k] is None for k in ('first', 'last', 'lookup_id')),
                        'invalid immutable-history source choice')
                immutable.append(name)
            require(isinstance(member['source_ranges'], list), 'task source intervals must be a list')
        else:
            require(member['mutable'] and identity in TYPE_PARTS
                    and name == 'docs/tasks/' + tree + '.' + identity + '.md', 'TYPE source member differs')
    if historical:
        require(len(immutable) == 1, 'one immutable task history is required')
        item = config['source']
        keys(item, ('commit', 'path', 'blob', 'sha256', 'bytes', 'lines'))
        require(item['path'] == 'docs/tasks/' + tree + '.md', 'historical task source path differs')
        require(all(isinstance(item[k], str) and re.fullmatch(r'[0-9a-f]{40}', item[k])
                    for k in ('commit', 'blob'))
                and isinstance(item['sha256'], str) and re.fullmatch(r'[0-9a-f]{64}', item['sha256']),
                'invalid historical task source identity')
        require(type(item['bytes']) is int and 0 < item['bytes'] <= 4194304
                and type(item['lines']) is int and 0 < item['lines'] <= 40000,
                'historical task source bound')
        require(isinstance(config['root_ranges'], list), 'task root intervals must be a list')
    else:
        require(tuple(m['id'] for m in members) == TYPE_PARTS, 'TYPE source order differs')
    return config


def immutable_histories(read, paths):
    """Read authored history choices; never use generated indexes as authority."""
    paths = set(paths)
    selected = {name for name in paths if name.startswith(DIRECTORY) and name.endswith('.json')}
    require(selected <= {source_path(tree) for tree in TREES}, 'unknown task source declaration')
    result = set()
    for tree in TREES:
        if source_path(tree) in selected:
            config = declaration(tree, read)
            result.update(m['path'] for m in config['members'] if not m['mutable'])
    return result


def range_bytes(source_lines, spans, coverage):
    result = []
    for interval in spans:
        require(isinstance(interval, str) and re.fullmatch(r'[1-9][0-9]*-[1-9][0-9]*', interval),
                'invalid task source interval')
        start, end = map(int, interval.split('-'))
        require(start <= end <= len(source_lines), 'task source interval is outside source')
        for number in range(start, end + 1):
            require(number not in coverage, 'overlapping task source intervals')
            coverage.add(number)
        result.extend(source_lines[start - 1:end])
    return b''.join(result)


def build(tree, read, git):
    config = declaration(tree, read)
    members = config['members']
    metadata = dict(config['limits'], authority=config['authority'], part_count=len(members),
                    schema_version=1, tree=tree, type='task_tree_index')
    original, coverage = [], set()
    if 'source' in config:
        item = config['source']
        git('merge-base', '--is-ancestor', item['commit'], 'HEAD')
        specifier = item['commit'] + ':' + item['path']
        require(int(git('cat-file', '-s', specifier)) == item['bytes'], 'historical task source byte identity differs')
        require(git('rev-parse', specifier).decode().strip() == item['blob'],
                'historical task source blob identity differs')
        body = git('cat-file', 'blob', item['blob'])
        require(len(body) == item['bytes'] and lines(body) == item['lines']
                and digest(body) == item['sha256'], 'historical task source identity differs')
        original = body.splitlines(keepends=True)
        require(len(original) == item['lines'], 'historical task line framing differs')
        root = range_bytes(original, config['root_ranges'], coverage)
        metadata.update(history_path='docs/tasks/' + tree + '.history.md',
            root_path='docs/tasks/' + tree + '.md', root_source_ranges=config['root_ranges'],
            root_source_sha256=digest(root), semantic_part_count=sum(m['mutable'] for m in members),
            source_commit=item['commit'], source_path=item['path'], source_blob=item['blob'],
            source_sha256=item['sha256'], source_line_count=item['lines'], source_byte_count=item['bytes'],
            retrieval_command='perl tools/read_task_tree.pl --tree ' + tree + ' --id <stable-id>',
            update_command='perl tools/update_task_tree_index.pl --tree ' + tree)
    records = [metadata]
    for member in members:
        body = read(member['path'])
        require(len(body) <= 786432 and lines(body) <= 5000, 'task partition exceeds its bound')
        record = dict(byte_count=len(body), line_count=lines(body), mutable=member['mutable'],
                      partition_id=member['id'], path=member['path'], sha256=digest(body),
                      tree=tree, type='task_tree_part')
        if original:
            old = range_bytes(original, member['source_ranges'], coverage)
            command = ('perl tools/read_task_tree.pl --tree ' + tree + ' --id ' + member['lookup_id']
                       if member['mutable'] else "sed -n '1,160p' " + member['path'])
            record.update(prefix_start=member['first'], prefix_end=member['last'],
                          retrieval_command=command, source_ranges=member['source_ranges'],
                          source_sha256=digest(old))
        records.append(record)
    if original:
        require(coverage == set(range(1, len(original) + 1)), 'task source interval coverage differs')
    raw = b''.join(canonical(record) for record in records)
    require(len(raw) <= 16384 and lines(raw) == len(records), 'derived task index bound')
    return raw


class Snapshot:
    """One immutable index view, or a stable working view when nothing is staged."""
    def __init__(self, root=ROOT):
        self.root = Path(root).resolve()
        self.before = self.git('ls-files', '--stage', '-z')
        self.head = self.git('rev-parse', 'HEAD')
        self.entries = {}
        for row in self.before.split(b'\0'):
            if row:
                header, name = row.split(b'\t', 1)
                mode, blob, stage = header.decode().split()
                require(stage == '0', 'unmerged task source')
                self.entries[name.decode()] = (mode, blob)
        self.staged = bool(self.git('diff', '--cached', '--name-only', '-z'))
        self.paths = set(self.entries)
        self.others = b''
        if not self.staged:
            self.others = self.git('ls-files', '--others', '--exclude-standard', '-z')
            self.paths.update(self.others.decode().split('\0'))
            self.paths.discard('')
        self.cache, self.states = {}, {}
        self.batch = None

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.abort()

    def indexed_blob(self, blob):
        if self.batch is None:
            environment = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
            self.batch = subprocess.Popen(['git', '-C', str(self.root), 'cat-file', '--batch'],
                env=environment, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.batch.stdin.write(blob.encode() + b'\n')
        self.batch.stdin.flush()
        header = self.batch.stdout.readline().decode().strip().split()
        require(len(header) == 3 and header[:2] == [blob, 'blob'], 'invalid task blob response')
        size = int(header[2])
        require(0 <= size <= 1048576, 'task input byte bound')
        raw = self.batch.stdout.read(size)
        require(len(raw) == size and self.batch.stdout.read(1) == b'\n', 'truncated task blob response')
        return raw

    def git(self, *args):
        environment = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')
        result = subprocess.run(['git', '-C', str(self.root), *args], env=environment, capture_output=True)
        require(result.returncode == 0, 'task source Git read failed: ' + result.stderr.decode(errors='replace'))
        return result.stdout

    def read(self, name):
        safe_path(name)
        require(name in self.paths, 'missing authored task input: ' + name)
        if name in self.cache:
            return self.cache[name]
        if self.staged:
            mode, blob = self.entries[name]
            require(mode in ('100644', '100755'), 'indexed task source is not a regular file: ' + name)
            raw = self.indexed_blob(blob)
        else:
            path = self.root
            for piece in name.split('/'):
                path /= piece
                require(not path.is_symlink(), 'symbolic task source: ' + name)
                if path.is_dir():
                    marker = path / '.git'
                    require(not marker.is_symlink() and not marker.exists(), 'nested repository task source')
            with os.fdopen(os.open(path, os.O_RDONLY | os.O_NOFOLLOW), 'rb') as stream:
                info = os.fstat(stream.fileno())
                require(stat.S_ISREG(info.st_mode) and info.st_uid == os.getuid()
                        and info.st_dev == self.root.stat().st_dev and info.st_size <= 1048576,
                        'unsafe task source: ' + name)
                raw = stream.read(1048577)
                require(self.identity(info) == self.identity(os.fstat(stream.fileno())),
                        'task source changed during read')
            require(len(raw) <= 1048576, 'task input byte bound')
            self.states[name] = self.identity(info)
        self.cache[name] = raw
        return raw

    @staticmethod
    def identity(info):
        return tuple(getattr(info, key) for key in
                     ('st_mode', 'st_dev', 'st_ino', 'st_size', 'st_mtime_ns', 'st_ctime_ns'))

    def finish(self):
        if self.batch is not None:
            self.batch.stdin.close()
            self.batch.stdin = None
            extra, error = self.batch.communicate()
            require(self.batch.returncode == 0 and not extra and not error, 'task blob reader failed')
            self.batch = None
        for name, expected in self.states.items():
            require(self.identity((self.root / name).lstat()) == expected, 'task source changed during snapshot')
        require(self.git('ls-files', '--stage', '-z') == self.before and self.git('rev-parse', 'HEAD') == self.head,
                'task source index or HEAD changed during snapshot')
        if not self.staged:
            require(self.git('ls-files', '--others', '--exclude-standard', '-z') == self.others,
                    'working task source namespace changed during snapshot')

    def abort(self):
        if self.batch is not None:
            self.batch.kill()
            self.batch.communicate()
            self.batch = None


def publish(root, name, raw):
    pieces = safe_path(name).split('/')
    directory = os.open(root, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    temporary = None
    try:
        for piece in pieces[:-1]:
            child = os.open(piece, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=directory)
            os.close(directory)
            directory = child
            info = os.fstat(directory)
            require(info.st_dev == root.stat().st_dev and info.st_uid == os.getuid(), 'task output volume/owner differs')
            try:
                os.stat('.git', dir_fd=directory, follow_symlinks=False)
            except FileNotFoundError:
                pass
            else:
                raise ValueError('nested repository task output parent')
        name = pieces[-1]
        try:
            info = os.stat(name, dir_fd=directory, follow_symlinks=False)
        except FileNotFoundError:
            info = None
        if info is not None:
            require(stat.S_ISREG(info.st_mode) and info.st_uid == os.getuid()
                    and info.st_nlink == 1, 'unsafe task output destination')
        candidate = name + '.task-tree-update.' + secrets.token_hex(12)
        descriptor = os.open(candidate, os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
                             0o600, dir_fd=directory)
        temporary = candidate
        with os.fdopen(descriptor, 'wb') as stream:
            stream.write(raw)
            stream.flush()
            os.fsync(stream.fileno())
            os.fchmod(stream.fileno(), 0o644)
        parent = root.joinpath(*pieces[:-1])
        actual = parent.lstat()
        anchored = os.fstat(directory)
        require(stat.S_ISDIR(actual.st_mode) and (actual.st_dev, actual.st_ino) ==
                (anchored.st_dev, anchored.st_ino), 'task output parent changed before publication')
        try:
            current = os.stat(name, dir_fd=directory, follow_symlinks=False)
        except FileNotFoundError:
            current = None
        require((info is None and current is None) or
                (info is not None and current is not None and Snapshot.identity(info) == Snapshot.identity(current)),
                'task output changed before publication')
        os.replace(temporary, name, src_dir_fd=directory, dst_dir_fd=directory)
        temporary = None
        os.fsync(directory)
    finally:
        if temporary is not None:
            os.unlink(temporary, dir_fd=directory)
        os.close(directory)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--tree', choices=TREES)
    group.add_argument('--snapshot', action='store_true')
    parser.add_argument('--write', action='store_true')
    parser.add_argument('--lookup')
    args = parser.parse_args()
    require(not args.write or args.tree is not None, 'write requires one tree')
    require(args.lookup is None or (args.tree is not None and not args.write), 'lookup requires one tree without write')
    with Snapshot() as snapshot:
        if args.snapshot:
            selected = sorted(name for name in snapshot.paths
                              if (name.startswith('docs/tasks/') and name.endswith('.md'))
                              or name in (ROUTES,) + tuple(source_path(tree) for tree in TREES))
            payload = {name: base64.b64encode(snapshot.read(name)).decode() for name in selected}
            for tree in TREES:
                payload[index_path(tree)] = base64.b64encode(build(tree, snapshot.read, snapshot.git)).decode()
            snapshot.finish()
            print(json.dumps(dict(files=payload, staged=snapshot.staged, entries=snapshot.entries,
                                  others=[name for name in snapshot.others.decode().split('\0') if name],
                                  index_sha256=digest(snapshot.before), head=snapshot.head.decode().strip()),
                             separators=(',', ':')))
        else:
            raw = build(args.tree, snapshot.read, snapshot.git)
            if args.lookup is not None:
                rows = [json.loads(row) for row in raw.splitlines()][1:]
                owners = [row for row in rows if row['mutable'] and owns(args.tree, row['partition_id'], args.lookup)]
                require(len(owners) == 1, 'task ID must have exactly one semantic owner')
                body = snapshot.read(owners[0]['path'])
                require(re.search(rb'^- ID: ' + bytes([96]) + re.escape(args.lookup.encode()) +
                                  bytes([96]) + rb'\s*$', body, re.M), 'task ID is absent from its semantic owner')
                raw = body
            snapshot.finish()
            if args.write:
                publish(snapshot.root, index_path(args.tree), raw)
                print('task-tree-index: regenerated local index for ' + args.tree)
            else:
                sys.stdout.buffer.write(raw)


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, KeyError, TypeError, json.JSONDecodeError) as error:
        print('task-tree-index: FAIL: ' + str(error), file=sys.stderr)
        raise SystemExit(1)
