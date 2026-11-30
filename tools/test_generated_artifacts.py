#!/usr/bin/env python3
"""Exercise indexed declarations with private indexes, objects and worktree views."""
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASE = 'doctrine/generated_artifacts.json'
SHARD = 'doctrine/generated_artifacts/guard-fixture.json'
OUTPUT = 'tools/generated_artifact_guard_fixture/output.json'


def main():
    assert os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the project-data wrapper'
    run = Path(os.environ['LINKEDSPEC_RUN_DIR'])
    assert run.is_relative_to(ROOT) and run.stat().st_dev == ROOT.stat().st_dev
    index = Path(subprocess.check_output(['git', 'rev-parse', '--git-path', 'index'], cwd=ROOT).decode().strip())
    index = (ROOT / index).resolve()
    objects = Path(subprocess.check_output(['git', 'rev-parse', '--git-path', 'objects'], cwd=ROOT).decode().strip())
    objects = (ROOT / objects).resolve()
    assert objects.stat().st_dev == ROOT.stat().st_dev, 'object store is off volume'
    git_dir = subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir'], cwd=ROOT).decode().strip()
    before = index.read_bytes()
    checks = 0
    try:
        with tempfile.TemporaryDirectory(prefix='artifact-guard-', dir=run) as directory:
            scratch = Path(directory)
            alternate = scratch / 'index'
            shutil.copyfile(index, alternate)
            private_objects = scratch / 'objects'
            (private_objects / 'info').mkdir(parents=True)
            relative_objects = os.path.relpath(objects, private_objects)
            assert '\n' not in relative_objects, 'unsupported newline in object-store path'
            (private_objects / 'info/alternates').write_text(relative_objects + '\n')
            env = dict(os.environ, GIT_INDEX_FILE=str(alternate),
                       GIT_OBJECT_DIRECTORY=str(private_objects), PYTHONDONTWRITEBYTECODE='1',
                       GIT_OPTIONAL_LOCKS='0', GIT_NO_LAZY_FETCH='1')
            env.pop('GIT_ALTERNATE_OBJECT_DIRECTORIES', None)

            def git(*args, data=None):
                return subprocess.check_output(['git', *args], cwd=ROOT, env=env, input=data)

            def stage(path, body, mode='100644'):
                blob = git('hash-object', '-w', '--stdin', data=body).decode().strip()
                git('update-index', '--add', '--cacheinfo', f'{mode},{blob},{path}')

            def remove(path):
                git('update-index', '--force-remove', '--', path)

            def check(success, reason=None, view=None):
                nonlocal checks
                command = (['bash', 'scripts/check_generated_artifacts.sh'] if view is None else
                           [sys.executable, '-P', str(ROOT / 'tools/check_generated_artifacts.py')])
                result = subprocess.run(command, cwd=ROOT, env=env if view is None else view,
                                        capture_output=True, text=True)
                assert (result.returncode == 0) == success, (
                    f'guard expected success={success}; native={result.returncode}\n' + result.stdout + result.stderr)
                if reason:
                    assert reason in result.stderr, result.stderr
                checks += 1

            check(True)
            output = scratch / 'generated-output.bin'
            output.write_bytes(b'regeneratable output\n')
            relative = output.relative_to(ROOT).as_posix()
            git('add', '--force', '--', relative)
            check(False, relative)
            remove(relative)
            stage('tools/authored_artifact_guard_fixture.py', b'# Authored source fixture\n')
            check(True)

            grammar = 'rust/linkedspec-runtime/tests/corpus/spec_spec_minimal_rule/input.spec'
            target = os.path.relpath(ROOT / 'specs/spec.spec', (ROOT / grammar).parent)
            stage(grammar, (ROOT / 'specs/spec.spec').read_bytes())
            check(False, 'use a source link to specs/spec.spec')
            stage(grammar, b'../input.spec', mode='120000')
            check(False, 'use a source link to specs/spec.spec')
            stage(grammar, target.encode(), mode='120000')
            check(True)

            # Re-add previously tracked factory and reference-scope outputs in
            # an isolated index to verify their destination guards.
            factory_declaration = 'doctrine/generated_artifacts/private_factory_observations.json'
            factory = (ROOT / factory_declaration).read_bytes()
            stage(factory_declaration, factory)
            factory_view = scratch / 'factory-worktree'
            factory_view.mkdir()
            (factory_view / '.gitignore').write_bytes((ROOT / '.gitignore').read_bytes())
            factory_env = dict(env, GIT_DIR=git_dir, GIT_WORK_TREE=str(factory_view))
            forced_paths = json.loads(factory)['paths'] + [
                'doctrine/readme_stability/reference-scope/index.jsonl',
                'doctrine/readme_stability/reference-scope/nested/page.jsonl',
            ]
            for path in forced_paths:
                target = factory_view / path
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(b'regeneratable output fixture\n')
                subprocess.run(['git', 'check-ignore', '--no-index', '--', path],
                               cwd=factory_view, env=factory_env, check=True, capture_output=True)
                subprocess.run(['git', 'add', '--force', '--', path], cwd=factory_view,
                               env=factory_env, check=True, capture_output=True)
                check(False, path)
                remove(path)
            check(True)

            declaration = dict(version=1, owner='artifact-guard test', paths=[],
                               globs=['tools/generated_artifact_guard_fixture/*'], snapshot_globs=[])
            stage(SHARD, json.dumps(declaration).encode())
            stage(OUTPUT, b'{"generated": true}\n')
            check(False, OUTPUT)  # The predecessor ignores this indexed shard and accepts the output.
            remove(OUTPUT)
            check(True)

            # A private worktree view offers weaker files. The exact same index
            # must still reject the output; no second Git repository is created.
            view = scratch / 'worktree'
            (view / 'doctrine/generated_artifacts').mkdir(parents=True)
            weak = dict(version=1, paths=[], globs=[], snapshot_globs=[])
            (view / BASE).write_text(json.dumps(weak))
            (view / SHARD).write_text(json.dumps(dict(weak, owner='weaker worktree')))
            stage(OUTPUT, b'generated again\n')
            check(False, OUTPUT, dict(env, GIT_DIR=git_dir, GIT_WORK_TREE=str(view)))
            remove(OUTPUT)

            malformed = []
            for key, value in (('version', True), ('owner', ''), ('paths', ['../outside']),
                               ('paths', ['C:/absolute']),
                               ('globs', ['/absolute']), ('globs', 'not a list'),
                               ('globs', ['same', 'same']), ('unknown', 1)):
                candidate = dict(declaration)
                candidate[key] = value
                malformed.append(json.dumps(candidate).encode())
            malformed.append(b'{"version":1,"version":1,"owner":"test","paths":[],"globs":[],"snapshot_globs":[]}')
            for body in malformed:
                stage(SHARD, body)
                check(False, SHARD)
            stage(SHARD, json.dumps(declaration).encode(), '120000')
            check(False, 'regular')
            stage(SHARD, json.dumps(declaration).encode() + b' ' * 65536)
            check(False, 'bound')
            remove(SHARD)
            check(True)
    finally:
        assert index.read_bytes() == before, 'the test changed the real index'
    print(f'generated-artifacts-test: PASS {checks} checks; forced-add RED, authored-source GREEN, '
          'indexed shards, weaker-worktree refusal, malformed declarations and real-index preservation; '
          'fixture objects use managed storage')


if __name__ == '__main__':
    main()
