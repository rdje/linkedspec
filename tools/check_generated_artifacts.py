#!/usr/bin/env python3
"""Reject generated destinations in Git's index, including forced additions.

Portable: Python standard library and Git. Adapt the source-controlled base in
doctrine/generated_artifacts.json and reviewed doctrine/generated_artifacts/*.json
declarations for another project.
This is a destination guard; review must also identify undeclared generators.
"""
import fnmatch
import json
import os
import posixpath
import subprocess
import sys
from pathlib import Path, PureWindowsPath

GRAMMAR_CORPUS_INPUT = 'rust/linkedspec-runtime/tests/corpus/spec_spec_*/input.spec'
GRAMMAR_SOURCE = 'specs/spec.spec'


def generated_reason(path, config):
    if path in config['paths']:
        return 'derived output'
    if any(fnmatch.fnmatchcase(path, pattern) for pattern in config['globs']):
        return 'generated destination'
    if any(fnmatch.fnmatchcase(path, pattern) for pattern in config['snapshot_globs']):
        return 'generated snapshot'
    return None


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args],
           env=dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1'))


def unique_pairs(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError('duplicate declaration key: ' + key)
        result[key] = value
    return result


def indexed_entries(root):
    entries = {}
    for raw in git(root, 'ls-files', '--stage', '-z').split(b'\0'):
        if not raw:
            continue
        header, name = raw.split(b'\t', 1)
        mode, blob, stage = header.decode('ascii').split()
        path = name.decode('utf-8', 'surrogateescape')
        if stage != '0' or path in entries:
            raise ValueError('unmerged or duplicate index entry: ' + path)
        entries[path] = mode, blob
    return entries


def declaration(root, path, entry, *, owned):
    mode, blob = entry
    if mode not in ('100644', '100755'):
        raise ValueError('declaration must be regular: ' + path)
    try:
        # Bound before reading the object: a misplaced report must not allocate
        # its entire payload merely to discover that it is not a declaration.
        size = int(git(root, 'cat-file', '-s', blob))
        if not 0 <= size <= 65536:
            raise ValueError('declaration byte bound exceeds 65536')
        raw = git(root, 'cat-file', 'blob', blob)
        if len(raw) != size:
            raise ValueError('declaration object size differs')
        config = json.loads(raw, object_pairs_hook=unique_pairs)
        fields = {'version', 'paths', 'globs', 'snapshot_globs'} | ({'owner'} if owned else set())
        if not isinstance(config, dict) or set(config) != fields:
            raise ValueError('declaration schema')
        if type(config['version']) is not int or config['version'] != 1:
            raise ValueError('unsupported declaration version')
        if owned and (not isinstance(config['owner'], str) or not config['owner'].strip()
                      or len(config['owner']) > 256 or any(c in config['owner'] for c in '\r\n\0')):
            raise ValueError('declaration owner')
        for key in ('paths', 'globs', 'snapshot_globs'):
            values = config[key]
            if not isinstance(values, list) or len(values) > 512:
                raise ValueError('declaration pattern list: ' + key)
            seen = set()
            for value in values:
                if (not isinstance(value, str) or not value or len(value) > 1024
                        or value.startswith('/') or PureWindowsPath(value).drive or '\\' in value
                        or any(c in value for c in '\r\n\0')
                        or any(part in ('', '.', '..') for part in value.split('/'))):
                    raise ValueError('declaration requires repository-relative patterns: ' + key)
                if value in seen:
                    raise ValueError('duplicate declaration pattern: ' + key)
                seen.add(value)
        return config
    except ValueError as error:
        raise ValueError('declaration ' + path + ': ' + str(error)) from error


def check(root):
    # Read immutable objects named by one index snapshot. Neither filesystem
    # discovery nor a working-tree-only change may weaken the staged policy.
    entries = indexed_entries(root)
    base = 'doctrine/generated_artifacts.json'
    if base not in entries:
        raise ValueError('base artifact declarations missing from index')
    configs = [(base, declaration(root, base, entries[base], owned=False))]
    prefix = 'doctrine/generated_artifacts/'
    for path in sorted(entries):
        if path.startswith(prefix) and path.endswith('.json'):
            if Path(path).parent.as_posix() != prefix.rstrip('/'):
                raise ValueError('declaration must be a direct source member: ' + path)
            configs.append((path, declaration(root, path, entries[path], owned=True)))
    violations = []
    for path, (mode, blob) in entries.items():
        if fnmatch.fnmatchcase(path, GRAMMAR_CORPUS_INPUT):
            target = posixpath.relpath(GRAMMAR_SOURCE, posixpath.dirname(path)).encode()
            if (mode != '120000' or int(git(root, 'cat-file', '-s', blob)) != len(target)
                    or git(root, 'cat-file', 'blob', blob) != target
                    or entries.get(GRAMMAR_SOURCE, ('',))[0] not in ('100644', '100755')):
                violations.append((path, f'use a source link to {GRAMMAR_SOURCE}'))
                continue
        for source, config in configs:
            reason = generated_reason(path, config)
            if reason:
                violations.append((path, reason + ' (' + source + ')'))
                break
    for path, reason in violations[:30]:
        print(f'generated-artifacts: FAIL {path}: {reason}', file=sys.stderr)
    if violations:
        print(f'generated-artifacts: {len(violations)} tracked outputs; remove tracking and fix the producer workflow', file=sys.stderr)
        return 1
    print('generated-artifacts: PASS index contains no declared generated outputs')
    return 0


if __name__ == '__main__':
    try:
        root = Path(subprocess.check_output(['git', 'rev-parse', '--show-toplevel']).decode().strip())
        sys.exit(check(root))
    except (ValueError, KeyError, subprocess.CalledProcessError) as error:
        print(f'generated-artifacts: FAIL {error}', file=sys.stderr)
        sys.exit(1)
