#!/usr/bin/env python3
"""Reject generated destinations in Git's index, including forced additions.

Portable: Python standard library and Git. Adapt only the source-controlled
declarations in doctrine/generated_artifacts.json for another project.
This is a destination guard; review must also identify undeclared generators.
"""
import fnmatch
import json
import subprocess
import sys
from pathlib import Path


def generated_reason(path, config):
    if path in config['paths']:
        return 'derived output'
    if any(fnmatch.fnmatchcase(path, pattern) for pattern in config['globs']):
        return 'generated destination'
    if any(fnmatch.fnmatchcase(path, pattern) for pattern in config['snapshot_globs']):
        return 'generated snapshot'
    return None


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args])


def check(root):
    # Read declarations from the same index as the files being checked. A
    # working-tree-only change cannot weaken the candidate's policy.
    config = json.loads(git(root, 'show', ':doctrine/generated_artifacts.json'))
    if config['version'] != 1:
        raise ValueError('unsupported generated-artifact declarations')
    violations = []
    for raw in git(root, 'ls-files', '-z').split(b'\0'):
        if raw:
            path = raw.decode('utf-8', 'surrogateescape')
            reason = generated_reason(path, config)
            if reason:
                violations.append((path, reason))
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
