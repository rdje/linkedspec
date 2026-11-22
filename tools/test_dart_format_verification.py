"""Exercise the Dart gate's real formatter and source-preservation boundary."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
GATE = ROOT / 'tools/run_dart_local.sh'
WRAPPER = ROOT / 'tools/run_dart_project_data.sh'


def dart_sources():
    names = subprocess.check_output(
        ['git', 'ls-files', '-z', '--', 'dart'], cwd=ROOT,
    ).decode().split('\0')
    return {
        name: hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
        for name in names if name and (ROOT / name).is_file()
    }


def require_unchanged(before, label):
    after = dart_sources()
    changed = sorted(name for name in before.keys() | after.keys()
                     if before.get(name) != after.get(name))
    if changed:
        raise AssertionError(f'{label} changed tracked Dart sources: {changed}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--complete', action='store_true',
                        help='also execute every real Dart gate stage')
    args = parser.parse_args()
    real_dart = shutil.which(os.environ.get('LINKEDSPEC_DART_CMD', 'dart'))
    if not real_dart:
        raise RuntimeError('Dart command is unavailable')
    base_env = dict(os.environ, LINKEDSPEC_DART_CMD=real_dart)
    before = dart_sources()
    scratch_parent = ROOT / '.linkedspec-data/scratch'
    if scratch_parent.is_symlink() or not scratch_parent.resolve().is_relative_to(ROOT):
        raise RuntimeError('formatter scratch must stay inside the repository')
    scratch_parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='dart-format-', dir=scratch_parent) as name:
        scratch = Path(name)
        if scratch.stat().st_dev != ROOT.stat().st_dev:
            raise RuntimeError('formatter fixtures crossed the repository volume')
        fixture = scratch / 'fixture.dart'
        argv_record = scratch / 'formatter-argv.txt'
        proxy = scratch / 'dart-format-proxy'
        proxy.write_text('''#!/usr/bin/env python3
import json
import os
from pathlib import Path
import subprocess
import sys
args = sys.argv[1:]
if args and args[0] == 'format':
    if args[-1] != '.':
        raise SystemExit('unexpected gate formatter target')
    Path(os.environ['LINKEDSPEC_FORMAT_PROBE_ARGV']).write_text(json.dumps(args))
    result = subprocess.run([os.environ['LINKEDSPEC_FORMAT_PROBE_DART'],
        *args[:-1], os.environ['LINKEDSPEC_FORMAT_PROBE_FIXTURE']])
    raise SystemExit(result.returncode)
if args and args[0] == 'analyze':
    print('FORMAT_PROBE_REACHED_ANALYZER', flush=True)
    raise SystemExit(67)
raise SystemExit('unexpected stage before analyzer boundary')
''')
        proxy.chmod(0o755)
        probe_env = dict(base_env, LINKEDSPEC_DART_CMD=str(proxy),
                         LINKEDSPEC_FORMAT_PROBE_DART=real_dart,
                         LINKEDSPEC_FORMAT_PROBE_FIXTURE=str(fixture),
                         LINKEDSPEC_FORMAT_PROBE_ARGV=str(argv_record))

        fixture.write_text("void main(){print('fixture');}\n")
        drift = fixture.read_bytes()
        result = subprocess.run(['bash', str(GATE)], cwd=ROOT, env=probe_env,
                                capture_output=True, text=True)
        if result.returncode != 1:
            raise AssertionError(f'drift must fail at formatting: {result.returncode}\n'
                                 f'{result.stdout}\n{result.stderr}')
        if fixture.read_bytes() != drift:
            raise AssertionError('gate formatter rewrote the unformatted fixture')
        if 'FORMAT_PROBE_REACHED_ANALYZER' in result.stdout:
            raise AssertionError('drift reached a later gate stage')

        subprocess.run(['bash', str(WRAPPER), 'format', str(fixture)], cwd=ROOT,
                       env=base_env, check=True, capture_output=True, text=True)
        formatted = fixture.read_bytes()
        if formatted == drift:
            raise AssertionError('drift fixture was already formatted')
        result = subprocess.run(['bash', str(GATE)], cwd=ROOT, env=probe_env,
                                capture_output=True, text=True)
        if result.returncode != 67 or 'FORMAT_PROBE_REACHED_ANALYZER' not in result.stdout:
            raise AssertionError(f'formatted fixture did not pass formatting:\n'
                                 f'{result.stdout}\n{result.stderr}')
        if fixture.read_bytes() != formatted:
            raise AssertionError('gate formatter rewrote the formatted fixture')

        # Reuse the transported production argv against the real package too.
        format_args = json.loads(argv_record.read_text())
        subprocess.run(['bash', str(WRAPPER), *format_args], cwd=ROOT / 'dart',
                       env=base_env, check=True)
        require_unchanged(before, 'focused formatter proof')
        print('dart-format-verification: PASS drift fails without writes; formatted '
              'fixture passes; actual package bytes unchanged', flush=True)

    if args.complete:
        result = subprocess.run(['bash', str(GATE)], cwd=ROOT, env=base_env)
        require_unchanged(before, 'complete Dart gate')
        if result.returncode:
            raise SystemExit(result.returncode)
        print('dart-format-verification: PASS complete Dart gate; tracked package '
              'bytes unchanged', flush=True)


if __name__ == '__main__':
    main()
