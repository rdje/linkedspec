#!/usr/bin/env python3
"""Replay one unpublished linear range without declared generated destinations.

Use only after verifying the declaration's paths are outputs. Keeps the real
index and all working files unchanged. Never publishes or rewrites the base.
Reports retain the old/new mapping in ignored repository-local storage. Run
from the primary checkout without Git directory/index/object-store overrides.
"""
import argparse
import importlib.util
import json
import os
import re
import subprocess
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def require_supported_references(git, tree, commits):
    """Refuse later admission/claim captures that this one-time repair cannot rebind."""
    paths = git('ls-tree', '-r', '--name-only', tree, '--',
                'docs/claims', 'doctrine/generated_artifact_ci.json').decode().splitlines()
    for path in paths:
        if not path.endswith('.json'):
            continue
        record = json.loads(git('show', f'{tree}:{path}'))
        if path == 'doctrine/generated_artifact_ci.json':
            references = [record.get('activation_commit')]
        else:
            references = [claim['durability'].get('revision')
                          for claim in record.get('claims', [])]
        require(not any(revision in commits for revision in references),
                f'history repair requires an explicit source-reference migration for {path}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base', required=True)
    parser.add_argument('--expected-head', required=True)
    parser.add_argument('--output', required=True)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    overrides = ('GIT_DIR', 'GIT_COMMON_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE',
                 'GIT_OBJECT_DIRECTORY', 'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_NAMESPACE')
    require(not any(os.environ.get(name) for name in overrides),
            'Git namespace overrides are forbidden for a history repair')

    def git(*argv, raw=None, env=None):
        return subprocess.check_output(['git', '-C', str(root), *argv], input=raw, env=env)

    def oid(rev):
        return git('rev-parse', '--verify', rev).decode().strip()

    metadata = root / '.git'
    require(metadata.is_dir() and not metadata.is_symlink(), 'use the primary project checkout')
    require(Path(git('rev-parse', '--show-toplevel').decode().strip()).resolve() == root,
            'Git worktree does not belong to this project')
    require(Path(git('rev-parse', '--absolute-git-dir').decode().strip()).resolve() == metadata,
            'Git metadata does not belong to this project')
    require(not git('ls-files', '--unmerged'), 'resolve the unmerged index before repairing history')
    base, head = oid(args.base), oid('HEAD')
    require(head == args.expected_head, 'HEAD moved; review the repair again')
    require(base == oid('origin/main'), 'only the cached unpublished range is allowed')
    git('merge-base', '--is-ancestor', base, head)
    commits = git('rev-list', '--reverse', f'{base}..{head}').decode().splitlines()
    require_supported_references(git, head, set(commits))
    branch = git('symbolic-ref', 'HEAD').decode().strip()
    relative = Path(args.output)
    require(not relative.is_absolute() and '..' not in relative.parts, 'output must be repository-relative')
    require(relative.parts and relative.parts[0] == '.linkedspec-data', 'output must be managed local data')
    output = root / relative
    for parent in (output, *output.parents):
        if parent == root:
            break
        require(not parent.is_symlink(), 'repair storage must not follow symlinks')
    require(not output.exists(), 'do not overwrite a prior rewrite report')
    output.mkdir(parents=True)
    require(output.stat().st_dev == root.stat().st_dev, 'repair output is off the repository volume')
    spec = importlib.util.spec_from_file_location('artifacts', root / 'tools/check_generated_artifacts.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    config = json.loads((root / 'doctrine/generated_artifacts.json').read_text())
    mapping, report = {base: base}, []
    index_env = dict(os.environ, GIT_INDEX_FILE=str(output / 'index'))
    original_index = git('rev-parse', '--git-path', 'index').decode().strip()
    original_index = (root / original_index).resolve()
    before_index = original_index.read_bytes()

    def entries(revision):
        return {row.split(b'\t', 1)[1]: row.split(b'\t', 1)[0]
                for row in git('ls-tree', '-r', '-z', revision).split(b'\0') if row}

    for old in commits:
        raw = git('cat-file', 'commit', old)
        headers, message = raw.split(b'\n\n', 1)
        fields = {}
        for line in headers.splitlines():
            key, value = line.split(b' ', 1)
            require(key in (b'tree', b'parent', b'author', b'committer'), 'unsupported commit header')
            require(key not in fields, 'merge or duplicate header; split the repair')
            fields[key] = value
        parent = fields[b'parent'].decode()
        require(parent in mapping, 'range is not linear')
        old_entries = entries(old)
        removed = [p for p in old_entries if module.generated_reason(os.fsdecode(p), config)]
        git('read-tree', old, env=index_env)
        if removed:
            git('update-index', '--force-remove', '-z', '--stdin', raw=b'\0'.join(removed)+b'\0', env=index_env)
        removed_set = set(removed)
        expected = {p: entry for p, entry in old_entries.items() if p not in removed_set}
        rebound = []
        # Epoch manifests are authoritative source pointers, not proof output.
        # Rebind unpublished ancestors while preserving their exact source blob.
        for name in expected:
            if name == b'MEMORY.md':
                body = git('show', f'{old}:MEMORY.md')
                match = re.search(rb'(?m)^- activation_commit: `([0-9a-f]{40})`', body)
                require(match, 'missing activation pointer')
                prior_activation = match[1].decode()
                require(prior_activation == parent, 'activation pointer is not the commit parent')
                body = body[:match.start(1)] + mapping[parent].encode() + body[match.end(1):]
                blob = git('hash-object', '-w', '--stdin', raw=body).decode().strip()
                mode = expected[name].split(b' ', 1)[0].decode()
                git('update-index', '--cacheinfo', f'{mode},{blob},MEMORY.md', env=index_env)
                expected[name] = f'{mode} blob {blob}'.encode()
                continue
            if not (name.startswith(b'docs/history/task-narrative-epochs/') and name.endswith(b'.json')):
                continue
            row = json.loads(git('show', f'{old}:{os.fsdecode(name)}'))
            prior = row.get('source_commit')
            if prior not in mapping or mapping[prior] == prior:
                continue
            source = git('rev-parse', f'{mapping[prior]}:{row["source_path"]}').decode().strip()
            require(source == row['source_blob'], 'epoch source bytes changed')
            row['source_commit'] = mapping[prior]
            body = (json.dumps(row, sort_keys=True, separators=(',', ':'), ensure_ascii=False)+'\n').encode()
            blob = git('hash-object', '-w', '--stdin', raw=body).decode().strip()
            mode = expected[name].split(b' ', 1)[0].decode()
            git('update-index', '--cacheinfo', f'{mode},{blob},{os.fsdecode(name)}', env=index_env)
            expected[name] = f'{mode} blob {blob}'.encode()
            rebound.append(os.fsdecode(name))
        tree = git('write-tree', env=index_env).decode().strip()
        require(entries(tree) == expected, 'a retained source entry changed')
        commit_env = dict(os.environ)
        for role in ('author', 'committer'):
            match = re.fullmatch(rb'(.*) <([^>]*)> (\d+ [+-]\d{4})', fields[role.encode()])
            require(match, 'unsupported identity')
            for name, value in zip(('NAME', 'EMAIL', 'DATE'), match.groups()):
                commit_env[f'GIT_{role.upper()}_{name}'] = value.decode()
        new = git('commit-tree', tree, '-p', mapping[parent], raw=message, env=commit_env).decode().strip()
        mapping[old] = new
        report.append({'old': old, 'new': new, 'removed_entries': len(removed), 'rebound_epoch_pointers': rebound})
    require(original_index.read_bytes() == before_index, 'real index moved')
    require(oid('HEAD') == head and oid('origin/main') == base, 'refs moved during repair')
    (output / 'mapping.json').write_text(json.dumps(report, indent=2)+'\n')
    git('update-ref', '-m', 'Remove verified generated artifacts from unpublished history', branch, mapping[head], head)
    print(json.dumps({'base_unchanged': base, 'old_head': head, 'new_head': mapping[head],
                      'commits': len(report), 'retained_sources_exact_except_rebound_epoch_and_activation_pointers': True,
                      'real_index_unchanged': True, 'report': str(relative / 'mapping.json')}))


if __name__ == '__main__':
    main()
