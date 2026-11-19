"""Run the six documented historical readers without SDK/native replay."""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[3]
AUDIT = ROOT / 'docs/checkpoints/generated-loader-monitors265-2026-11-19/audit.py'


def main():
    os.chdir(ROOT)
    if os.environ.get('LINKEDSPEC_RUN_ACTIVE') != '1':
        raise ValueError('use managed wrapper')
    spec = importlib.util.spec_from_file_location('loader_monitor_audit', AUDIT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    commands = [[f'docs/checkpoints/{name}-2026-11-16/{reader}']
                for name, _, _, reader in module.CASES]
    commands.append(['docs/checkpoints/lua-ordinary-loader-qualification-2026-11-16/probe.py', '--review'])
    results = []
    for arguments in commands:
        actual = subprocess.run([sys.executable, '-P', *arguments], capture_output=True, cwd=ROOT)
        if actual.returncode != 0 or actual.stderr:
            raise ValueError(f'{arguments}: exit{actual.returncode}, stderr={actual.stderr!r}')
        record = json.loads(actual.stdout)
        if record['result'] != 'PASS':
            raise ValueError('reader did not pass: ' + arguments[0])
        results.append(dict(arguments=arguments, exit=actual.returncode, stderr='',
            stdout=actual.stdout.decode(), sha256=hashlib.sha256(actual.stdout).hexdigest()))
    print(json.dumps(dict(result='PASS', readers=results,
        limits='Historical static readers and retained inert Lua header probe only; no SDK/native replay.'),
        sort_keys=True, indent=2))


if __name__ == '__main__':
    main()
