#!/usr/bin/env python3
"""Exercise the real index guard with a forced ignored output and authored source."""
import os
import shutil
import subprocess
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent


def main():
    assert os.environ.get('LINKEDSPEC_RUN_ACTIVE') == '1', 'use the project-data wrapper'
    run = Path(os.environ['LINKEDSPEC_RUN_DIR'])
    assert run.is_relative_to(ROOT) and run.stat().st_dev == ROOT.stat().st_dev
    index = Path(subprocess.check_output(['git', 'rev-parse', '--git-path', 'index'], cwd=ROOT).decode().strip())
    index = (ROOT / index).resolve()
    before = index.read_bytes()
    with tempfile.TemporaryDirectory(prefix='artifact-guard-', dir=run) as directory:
        scratch = Path(directory)
        alternate = scratch / 'index'
        shutil.copyfile(index, alternate)
        env = dict(os.environ, GIT_INDEX_FILE=str(alternate), PYTHONDONTWRITEBYTECODE='1')

        def check(success, reason=None):
            result = subprocess.run(['bash', 'scripts/check_generated_artifacts.sh'], cwd=ROOT, env=env,
                                    capture_output=True, text=True)
            assert (result.returncode == 0) == success, result.stdout + result.stderr
            if reason:
                assert reason in result.stderr, result.stderr

        check(True)
        output = scratch / 'generated-output.bin'
        output.write_bytes(b'regeneratable output\n')
        relative = str(output.relative_to(ROOT))
        subprocess.run(['git', 'add', '--force', '--', relative], cwd=ROOT, env=env, check=True)
        check(False, relative)
        subprocess.run(['git', 'update-index', '--force-remove', '--', relative], cwd=ROOT, env=env, check=True)
        # The declaration matches destination semantics, not size or all binary data.
        blob = subprocess.check_output(['git', 'hash-object', '-w', '--stdin'], cwd=ROOT, env=env,
                                       input=b'# Authored source fixture\n').decode().strip()
        subprocess.run(['git', 'update-index', '--add', '--cacheinfo',
                        f'100644,{blob},tools/authored_artifact_guard_fixture.py'], cwd=ROOT, env=env, check=True)
        check(True)
    assert index.read_bytes() == before, 'the test changed the real index'
    print('generated-artifacts-test: PASS baseline, forced-add RED, authored-source GREEN, real-index preservation')


if __name__ == '__main__':
    main()
