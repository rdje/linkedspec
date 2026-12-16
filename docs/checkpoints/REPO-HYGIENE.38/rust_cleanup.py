"""Remove the idle Cargo build target after validating its checkout boundary."""

import json
from pathlib import Path
import runpy
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[3]
TARGET = Path('rust/target')
GUARD = Path('docs/checkpoints/rust-target-cleanup45-2026-11-18/cleanup.py')


def main():
    if Path.cwd().resolve() != ROOT or sys.argv[1:] not in ([], ['--apply']):
        raise SystemExit('Run from the LinkedSpec root with optional --apply.')
    guard = runpy.run_path(str(GUARD))
    require = guard['require']
    require(not subprocess.check_output(['git', 'ls-files', '-z', '--', TARGET]),
            'Cargo target contains a tracked entry')
    subprocess.run(['git', 'check-ignore', '-q', '--', TARGET], check=True)
    guard['idle'](TARGET)
    before = guard['census'](TARGET)
    require(before['outside_link_inodes'] == 0, 'Cargo target has external hardlinks')
    admitted = {'.rustc_info.json', 'CACHEDIR.TAG', 'debug', 'release', 'test-workspaces', 'tmp'}
    require({path.name for path in TARGET.iterdir()} <= admitted, 'unexpected Cargo target entry')
    require((TARGET / '.rustc_info.json').is_file() and
            (TARGET / 'debug/.cargo-lock').is_file(), 'missing Cargo build metadata')
    print(json.dumps({'rust_target_before': before}, sort_keys=True), flush=True)
    if not sys.argv[1:]:
        return
    require(guard['census'](TARGET) == before, 'Cargo target changed before cleanup')
    guard['idle'](TARGET)
    subprocess.run(['bash', 'tools/run_cargo_local.sh', 'clean', '--manifest-path',
                    'rust/Cargo.toml', '--target-dir', ROOT / TARGET], check=True)
    require(not TARGET.exists() and not TARGET.is_symlink(), 'Cargo target still exists')
    print(json.dumps({'removed_allocated_file_bytes': before['allocated_file_bytes'],
                      'removed_names': before['names'], 'target_absent': True}))


if __name__ == '__main__':
    main()
