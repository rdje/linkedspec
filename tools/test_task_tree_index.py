"""Exercise native task-index staging and forced-add boundaries in one Git repo."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess

ROOT = Path(__file__).resolve().parent.parent
BASE = 'fa808b5042afabca693f710f5feee1e66ad22c8b'
TREES = ('TYPE-REFERENCE-BOOK', 'FUTURE-PARITY-BACKLOG', 'SESSION-STARTUP-READING')
CONSUMERS = (
    'capability_conformance/repeated_action_result_contract.json',
    'capability_conformance/semantic_introspection_contract.json',
    'tools/check_capability_conformance.pl',
    'tools/check_diagnostic_output_contract.py',
    'tools/check_duplicate_regex_slot_identity_contract.py',
    'tools/check_generated_source_contract.pl',
    'tools/check_logical_helper_contract.py',
    'tools/check_native_spec_resolution_contract.pl',
    'tools/check_repeated_action_result_contract.py',
    'tools/check_root_rule_selection_contract.py',
    'tools/check_semantic_introspection_contract.py',
)


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def real_git(*args):
    result = subprocess.run(['git', '-C', str(ROOT), *args], capture_output=True,
                            env=dict(os.environ, GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1'))
    require(result.returncode == 0, 'read-only source Git command failed')
    return result.stdout


def main():
    require(os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use managed wrapper')
    run = Path(os.environ['TMPDIR']).resolve()
    require(run.is_relative_to(ROOT) and run.stat().st_dev == ROOT.stat().st_dev, 'unsafe fixture storage')
    view = run / 'task-index-staged-view'
    view.mkdir()
    private_objects = run / 'task-index-objects'
    private_objects.mkdir()
    git_dir = Path(real_git('rev-parse', '--absolute-git-dir').decode().strip())
    actual_objects = Path(real_git('rev-parse', '--git-path', 'objects').decode().strip())
    actual_index = Path(real_git('rev-parse', '--git-path', 'index').decode().strip())
    if not actual_objects.is_absolute():
        actual_objects = ROOT / actual_objects
    if not actual_index.is_absolute():
        actual_index = ROOT / actual_index
    index_before = digest(actual_index.read_bytes())
    private_index = run / 'task-index-private-index'
    shutil.copy2(actual_index, private_index)
    environment = dict(os.environ, GIT_DIR=str(git_dir), GIT_WORK_TREE=str(view),
        GIT_INDEX_FILE=str(private_index), GIT_OBJECT_DIRECTORY=str(private_objects),
        GIT_ALTERNATE_OBJECT_DIRECTORIES=str(actual_objects), GIT_OPTIONAL_LOCKS='0',
        GIT_NO_LAZY_FETCH='1', GIT_NO_REPLACE_OBJECTS='1')

    def native(arguments):
        return subprocess.run(arguments, cwd=view, env=environment, capture_output=True)

    def git(*args):
        result = native(['git', '-c', 'core.hooksPath=/dev/null', '-c', 'gc.auto=0',
                         '-c', 'maintenance.auto=false', '-C', str(view), *args])
        require(result.returncode == 0, 'private Git operation failed: ' + result.stderr.decode())
        return result.stdout

    names = {'.gitignore', 'tools/task_tree_index.py', 'tools/TaskTreeInputs.pm',
        'tools/read_task_tree.pl', 'tools/update_task_tree_index.pl', 'tools/check_generated_artifacts.py',
        'scripts/check_task_tree_partitions.pl', 'doctrine/readme_stability/routes.jsonl',
        'doctrine/generated_artifacts/task-indexes.json'}
    names.update(CONSUMERS)
    names.update(str(path.relative_to(ROOT)) for path in (ROOT / 'docs/tasks').glob('*.md'))
    for tree in TREES:
        names.add('doctrine/task_partitions/' + tree + '.json')
    if (ROOT / '.gitattributes').exists():
        names.add('.gitattributes')
    witness = {}
    for name in sorted(names):
        source = ROOT / name
        require(source.is_file() and not source.is_symlink() and source.stat().st_dev == ROOT.stat().st_dev,
                'unsafe fixture source')
        target = view / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target)
        witness[name] = (digest(source.read_bytes()), stat.S_IMODE(source.stat().st_mode))
    generated = ['docs/tasks/' + tree + '.index.jsonl' for tree in TREES]
    output_bytes = {}
    git('add', '--', *sorted(names))
    git('update-index', '--force-remove', '--', *generated)
    # Make the private staged view independent of the outer index. The
    # comment leaves the ignore rules and the authored task inputs intact.
    ignore_file = view / '.gitignore'
    ignore_bytes = ignore_file.read_bytes()
    ignore_file.write_bytes(ignore_bytes + b'\n# Private task-index staged control\n')
    git('add', '--', '.gitignore')
    ignore_file.write_bytes(ignore_bytes)
    require(b'.gitignore' in git('diff', '--cached', '--name-only', '-z').split(b'\0'),
            'private fixture lacks a staged source control')
    absent_lookups = 0
    for tree, name in zip(TREES, generated):
        result = native(['python3', '-I', '-B', 'tools/task_tree_index.py', '--tree', tree])
        require(result.returncode == 0 and not result.stderr, 'absent-output source generation failed')
        records = [json.loads(row) for row in result.stdout.splitlines()]
        require(records[0]['tree'] == tree, 'generated metadata identifies the wrong tree')
        for row in records[1:]:
            body = git('show', ':' + row['path'])
            require(row['sha256'] == digest(body) and row['byte_count'] == len(body)
                    and row['line_count'] == body.count(b'\n') + bool(body and not body.endswith(b'\n')),
                    'generated member identity differs from actual indexed blob')
            if row['mutable']:
                match = re.search(rb'^- ID: ' + bytes([96]) + rb'(' + tree.encode() +
                                  rb'(?:\.[0-9]+)+)' + bytes([96]), body, re.M)
                require(match is not None, 'no representative stable child')
                lookup = native(['perl', 'tools/read_task_tree.pl', '--tree', tree, '--id', match[1].decode()])
                require(lookup.returncode == 0 and not lookup.stderr and lookup.stdout == body,
                        'absent-output staged lookup differs from indexed source')
                absent_lookups += 1
        output_bytes[name] = result.stdout
    require(all(not (view / name).exists() for name in generated), 'lookup materialized an output')
    for tree, name in zip(TREES, generated):
        for payload in (None, b'NOT AN INDEX\n'):
            if payload is not None:
                (view / name).write_bytes(payload)
            result = native(['perl', 'tools/update_task_tree_index.pl', '--tree', tree])
            require(result.returncode == 0 and not result.stderr and (view / name).read_bytes() == output_bytes[name]
                    and stat.S_IMODE((view / name).stat().st_mode) == 0o644,
                    'native regeneration depends on an old output')
    marker = view / 'docs/.git'
    marker.mkdir()  # Empty boundary marker only; no Git repository is initialized.
    try:
        refused = native(['perl', 'tools/update_task_tree_index.pl', '--tree', TREES[0]])
        require(refused.returncode == 1 and b'nested repository task output parent' in refused.stderr,
                'nested output boundary did not reject specifically: ' + refused.stderr.decode())
        require(all((view / name).read_bytes() == output_bytes[name] for name in generated),
                'nested-boundary refusal changed output')
    finally:
        marker.rmdir()

    def guard(expected):
        result = native(['python3', '-I', '-B', 'tools/check_generated_artifacts.py'])
        require(result.returncode == expected, 'artifact guard outcome differs: ' +
                result.stdout.decode(errors='replace') + result.stderr.decode(errors='replace'))
        return result

    guard(0)
    enforced = []
    temporary_outputs = [name + '.task-tree-update.control' for name in generated]
    for name in temporary_outputs:
        (view / name).write_bytes(b'generated temporary control\n')
    for name in generated + temporary_outputs:
        ordinary = native(['git', '-c', 'core.hooksPath=/dev/null', 'add', '--', name])
        require(ordinary.returncode != 0, 'ordinary addition did not honor ignore rule')
        git('add', '--force', '--', name)
        rejected = guard(1)
        require(name.encode() in rejected.stdout + rejected.stderr, 'guard did not identify forced output')
        git('update-index', '--force-remove', '--', name)
        guard(0)
        enforced.append(dict(path=name, ordinary_exit=ordinary.returncode, forced_guard_sequence=[0, 1, 0]))
        if name in temporary_outputs:
            (view / name).unlink()

    type_path = view / 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
    type_body = type_path.read_bytes()
    baseline = native(['python3', '-I', '-B', 'tools/task_tree_index.py', '--tree', TREES[0]])
    require(baseline.returncode == 0 and not baseline.stderr and baseline.stdout == output_bytes[generated[0]],
            'private staged source baseline differs')
    match = re.search(rb'^- ID: ' + bytes([96]) + rb'(' + TREES[0].encode() +
                      rb'(?:\.[0-9]+)+)' + bytes([96]), type_body, re.M)
    require(match is not None, 'no TYPE representative ID')
    type_path.write_bytes(type_body + b'LOCAL ONLY CONTROL\n')
    current = native(['python3', '-I', '-B', 'tools/task_tree_index.py', '--tree', TREES[0]])
    lookup = native(['perl', 'tools/read_task_tree.pl', '--tree', TREES[0], '--id', match[1].decode()])
    require(current.returncode == 0 and not current.stderr and current.stdout == baseline.stdout,
            'generator used unstaged local source')
    require(lookup.returncode == 0 and not lookup.stderr and lookup.stdout == type_body,
            'public lookup used unstaged local source')
    type_path.write_bytes(type_body)

    future_name = 'docs/tasks/FUTURE-PARITY-BACKLOG.00-08.md'
    future_path = view / future_name
    future_body = future_path.read_bytes()
    match = re.search(rb'^- ID: ' + bytes([96]) + rb'(FUTURE-PARITY-BACKLOG\.0)' +
                      bytes([96]) + rb'[^\n]*\n', future_body, re.M)
    require(match is not None, 'no original FUTURE child')
    identity = match[1].decode()
    bad = future_body[:match.start()] + future_body[match.end():]
    require(bad != future_body, 'ineffective staged source fault')
    future_path.write_bytes(bad)
    git('add', '--', future_name)
    future_path.write_bytes(future_body)  # Healthy working text hides the staged loss from the old gate.
    old_script = view / 'scripts/check_old_task_tree_partitions.pl'
    old_script.write_bytes(real_git('show', BASE + ':scripts/check_task_tree_partitions.pl'))
    registry_name = 'doctrine/readme_stability/routes.jsonl'
    registry_path = view / registry_name
    current_registry = registry_path.read_bytes()
    unrelated_tasks = run / 'unrelated-task-files'
    unrelated_tasks.mkdir()
    try:
        # The old worktree gate applies a historical store-wide limit. Give it
        # the historical registry and only the task family it checks for lost IDs.
        # Both gate runs read the same private index and the same FUTURE content.
        for path in sorted(future_path.parent.glob('*.md')):
            if not path.name.startswith('FUTURE-PARITY-BACKLOG.'):
                path.rename(unrelated_tasks / path.name)
        registry_path.write_bytes(real_git('show', BASE + ':' + registry_name))
        old = native(['perl', 'scripts/check_old_task_tree_partitions.pl'])
    finally:
        registry_path.write_bytes(current_registry)
        for path in unrelated_tasks.iterdir():
            path.rename(future_path.parent / path.name)
        old_script.unlink()
    require(old.returncode == 0 and not old.stderr, 'old working-source gate baseline differs: ' + old.stderr.decode())
    rejected = native(['perl', 'scripts/check_task_tree_partitions.pl'])
    require(rejected.returncode == 1 and identity.encode() in rejected.stderr
            and b'lost during partitioning' in rejected.stderr,
            'staged missing-ID control did not reject specifically: ' + rejected.stderr.decode())
    git('add', '--', future_name)
    restored = native(['perl', 'scripts/check_task_tree_partitions.pl'])
    require(restored.returncode == 0 and not restored.stderr, 'healthy staged restoration refused: ' + restored.stderr.decode())

    for name, identity_pair in witness.items():
        require((digest((ROOT / name).read_bytes()), stat.S_IMODE((ROOT / name).stat().st_mode)) == identity_pair,
                'real authored source changed')
        require((digest((view / name).read_bytes()), stat.S_IMODE((view / name).stat().st_mode)) == identity_pair,
                'private authored fixture was not restored')
    for name in generated:
        require((view / name).read_bytes() == output_bytes[name], 'local generated output changed')
    require(digest(actual_index.read_bytes()) == index_before, 'real index changed')
    print(json.dumps(dict(result='PASS', forced_add=enforced,
        absent_output_public_lookups=absent_lookups, native_regenerated_families=len(TREES),
        nested_output_repository_refused=True,
        staged_generator_and_lookup_ignore_local_change=True,
        staged_missing_id=dict(id=identity, old_working_gate_exit=0, new_staged_gate_exit=1, restored_exit=0),
        authored_witnesses=len(witness), real_index_and_sources_unchanged=True,
        view=view.relative_to(ROOT).as_posix(), producer_sha256=digest(Path(__file__).read_bytes())),
        indent=2, sort_keys=True))


if __name__ == '__main__':
    main()
