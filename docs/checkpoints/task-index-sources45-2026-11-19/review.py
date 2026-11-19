"""Qualify authored task-index inputs without changing any live consumer or output."""
import copy
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess

ROOT = Path(__file__).resolve().parents[3]
ACTIVATION = 'd63748aa652c45cec286e2e7346920207344df4c'
TREES = ('TYPE-REFERENCE-BOOK', 'FUTURE-PARITY-BACKLOG', 'SESSION-STARTUP-READING')
ENV = dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def canonical(row):
    return json.dumps(row, sort_keys=True, separators=(',', ':')).encode() + b'\n'


def pairs(items):
    result = {}
    for key, value in items:
        require(key not in result, 'duplicate declaration key')
        result[key] = value
    return result


def keys(row, expected):
    require(isinstance(row, dict) and set(row) == set(expected), 'source declaration schema')


def safe(name):
    require(isinstance(name, str) and re.fullmatch(r'[A-Za-z0-9_./-]+', name)
            and not name.startswith('/') and all(p not in ('', '.', '..', '.git') for p in name.split('/')),
            'unsafe source path')
    cursor = ROOT
    for part in name.split('/'):
        cursor /= part
        require(not cursor.is_symlink(), 'symbolic source path')
    return cursor


def read(name):
    path = safe(name)
    before = path.stat()
    require(stat.S_ISREG(before.st_mode) and before.st_dev == ROOT.stat().st_dev
            and before.st_uid == os.getuid(), 'source must be regular, owned and on repository volume')
    raw = path.read_bytes()
    after = path.stat()
    require(all(getattr(before, k) == getattr(after, k) for k in
                ('st_mode', 'st_dev', 'st_ino', 'st_size', 'st_mtime_ns', 'st_ctime_ns')),
            'source changed during read')
    return raw


def git(*args):
    result = subprocess.run(['git', '-C', str(ROOT), *args], env=ENV, capture_output=True)
    require(result.returncode == 0, 'read-only Git command failed')
    return result.stdout


def count(raw):
    return len(raw.splitlines(keepends=True))


def ranges(lines, selections, coverage):
    result = b''
    require(isinstance(selections, list), 'source ranges must be a list')
    for item in selections:
        require(isinstance(item, str) and re.fullmatch(r'[1-9][0-9]*-[1-9][0-9]*', item),
                'invalid source interval')
        start, end = map(int, item.split('-'))
        require(start <= end <= len(lines), 'source interval outside authored body')
        for number in range(start, end + 1):
            require(number not in coverage, 'source range overlap')
            coverage.add(number)
        result += b''.join(lines[start - 1:end])
    return result


def rebuild(config, read_body=read):
    historical = config.get('tree') != 'TYPE-REFERENCE-BOOK'
    keys(config, ('version', 'tree', 'authority', 'limits', 'members') +
         (('source', 'root_ranges') if historical else ()))
    tree = config['tree']
    require(config['version'] == 1 and type(config['version']) is int and tree in TREES,
            'source profile/version')
    keys(config['limits'], ('max_member_bytes', 'max_member_lines'))
    require(config['limits'] == dict(max_member_bytes=786432, max_member_lines=5000),
            'source limit contract')
    safe(config['authority'])
    members = config['members']
    require(isinstance(members, list) and members and len(members) <= 9, 'source member bound')
    meta = dict(config['limits'], authority=config['authority'], part_count=len(members),
                schema_version=1, tree=tree, type='task_tree_index')
    coverage, source_lines = set(), []
    if historical:
        source = config['source']
        keys(source, ('commit', 'path', 'blob', 'sha256', 'bytes', 'lines'))
        require(all(isinstance(source[k], str) and re.fullmatch(r'[0-9a-f]{40}', source[k])
                    for k in ('commit', 'blob')), 'source Git identity')
        require(isinstance(source['sha256'], str) and re.fullmatch(r'[0-9a-f]{64}', source['sha256']),
                'source SHA256 identity')
        safe(source['path'])
        git('merge-base', '--is-ancestor', source['commit'], 'HEAD')
        body = git('show', source['commit'] + ':' + source['path'])
        require(git('rev-parse', source['commit'] + ':' + source['path']).decode().strip() == source['blob']
                and digest(body) == source['sha256'] and len(body) == source['bytes']
                and count(body) == source['lines'], 'historical source identity differs')
        source_lines = body.splitlines(keepends=True)
        root = ranges(source_lines, config['root_ranges'], coverage)
        history = [m['path'] for m in members if m['mutable'] is False]
        require(len(history) == 1, 'one authored immutable-history choice required')
        meta.update(history_path=history[0], root_path='docs/tasks/' + tree + '.md',
                    root_source_ranges=config['root_ranges'], root_source_sha256=digest(root),
                    semantic_part_count=sum(m['mutable'] is True for m in members),
                    source_commit=source['commit'], source_path=source['path'], source_blob=source['blob'],
                    source_sha256=source['sha256'], source_line_count=source['lines'],
                    source_byte_count=source['bytes'],
                    retrieval_command='perl tools/read_task_tree.pl --tree ' + tree + ' --id <stable-id>',
                    update_command='perl tools/update_task_tree_index.pl --tree ' + tree)
    rows, names, identities = [meta], set(), set()
    for member in members:
        keys(member, ('id', 'path', 'mutable') +
             (('first', 'last', 'lookup_id', 'source_ranges') if historical else ()))
        name = member['path']
        require(isinstance(member['id'], str) and member['id'] not in identities and name not in names,
                'duplicate source member')
        names.add(name)
        identities.add(member['id'])
        require(type(member['mutable']) is bool, 'authored mutability must be boolean')
        body = read_body(name)
        require(count(body) <= 5000 and len(body) <= 786432, 'current source member bound')
        row = dict(byte_count=len(body), line_count=count(body), mutable=member['mutable'],
                   partition_id=member['id'], path=name, sha256=digest(body), tree=tree, type='task_tree_part')
        if historical:
            payload = ranges(source_lines, member['source_ranges'], coverage)
            lookup = member['lookup_id']
            if member['mutable']:
                require(isinstance(lookup, str) and re.fullmatch(re.escape(tree) + r'(?:\.[0-9]+)+', lookup),
                        'authored representative lookup')
                command = 'perl tools/read_task_tree.pl --tree ' + tree + ' --id ' + lookup
            else:
                require(lookup is None and member['first'] is None and member['last'] is None,
                        'history has no semantic lookup')
                command = "sed -n '1,160p' " + name
            row.update(prefix_start=member['first'], prefix_end=member['last'],
                       retrieval_command=command, source_ranges=member['source_ranges'],
                       source_sha256=digest(payload))
        rows.append(row)
    if historical:
        require(coverage == set(range(1, len(source_lines) + 1)), 'authored source coverage differs')
    return b''.join(canonical(row) for row in rows)


def main():
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed project-data wrapper')
    temporary = Path(os.environ['TMPDIR']).resolve()
    require(temporary.is_relative_to(ROOT) and temporary.stat().st_dev == ROOT.stat().st_dev,
            'run storage must stay on repository volume')
    git('merge-base', '--is-ancestor', ACTIVATION, 'HEAD')
    index = (ROOT / git('rev-parse', '--git-path', 'index').decode().strip()).resolve()
    index_before = digest(index.read_bytes())
    results, controls, witness = [], [], {}
    for tree in TREES:
        name = 'doctrine/task_partitions/' + tree + '.json'
        raw = read(name)
        config = json.loads(raw, object_pairs_hook=pairs)
        output_name = 'docs/tasks/' + tree + '.index.jsonl'
        expected = git('show', ACTIVATION + ':' + output_name)

        def checked(candidate, reader=read):
            actual = rebuild(candidate, reader)
            require(actual == expected, 'reconstructed output differs from pinned existing index')
            return actual

        actual = checked(config)
        paths = [output_name, 'docs/tasks/' + tree + '.md'] + [m['path'] for m in config['members']]
        for path in paths:
            body = read(path)
            mode, kind, blob = git('ls-tree', ACTIVATION, '--', path).decode().split()[:3]
            require(kind == 'blob' and body == git('cat-file', 'blob', blob)
                    and stat.S_IMODE(safe(path).stat().st_mode) == (int(mode, 8) & 0o777),
                    'existing authored/output witness differs')
            witness[path] = (digest(body), stat.S_IMODE(safe(path).stat().st_mode))

        def refuses(label, candidate, reader=read):
            try:
                checked(candidate, reader)
            except ValueError as error:
                controls.append(dict(tree=tree, control=label, refusal=str(error)))
            else:
                raise ValueError('surviving source/output fault: ' + label)

        missing = copy.deepcopy(config)
        missing['members'].pop(0)
        refuses('missing authored member', missing)
        changed = copy.deepcopy(config)
        changed['members'][0]['mutable'] = False
        refuses('changed authored mutability', changed)
        first = config['members'][0]['path']
        refuses('changed current member body', config,
                lambda path: read(path) + (b'CONTROL\n' if path == first else b''))
        if 'source' in config:
            changed = copy.deepcopy(config)
            changed['source']['sha256'] = '0' * 64
            refuses('wrong expected historical source identity', changed)
            changed = copy.deepcopy(config)
            changed['members'][0]['source_ranges'].append(changed['members'][0]['source_ranges'][0])
            refuses('overlapping authored source ranges', changed)

        lookups = 0
        for member in config['members']:
            if not member['mutable']:
                continue
            body = read(member['path'])
            lookup = member.get('lookup_id')
            if lookup is None:
                match = re.search(rb'^- ID: ' + bytes([96]) + rb'(' + tree.encode() +
                                  rb'(?:\.[0-9]+)+)' + bytes([96]), body, re.M)
                require(match is not None, 'missing representative child ID')
                lookup = match[1].decode()
            result = subprocess.run(['perl', 'tools/read_task_tree.pl', '--tree', tree, '--id', lookup],
                                    cwd=ROOT, env=ENV, capture_output=True)
            require(result.returncode == 0 and not result.stderr and result.stdout == body,
                    'existing public lookup differs')
            lookups += 1
        require(read(name) == raw, 'authored declaration changed during qualification')
        results.append(dict(tree=tree, authored_declaration_sha256=digest(raw),
                            output_bytes=len(actual), output_sha256=digest(actual),
                            output_records=count(actual), existing_public_lookups=lookups))
    require(all((digest(read(name)), stat.S_IMODE(safe(name).stat().st_mode)) == identity
                for name, identity in witness.items()), 'existing witness changed')
    require(digest(index.read_bytes()) == index_before, 'real Git index changed')
    print(json.dumps(dict(result='PASS', activation=ACTIVATION, source_profiles=results,
                          controls=controls, existing_witnesses=len(witness),
                          existing_sources_outputs_and_real_index_unchanged=True,
                          producer_sha256=digest(Path(__file__).read_bytes()),
                          limits='Source preparation only; no live producer/consumer change, untracking or new full admission.'),
                     indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
