"""Run the actual current-byte reader against two in-memory input corruptions.

Actual target bytes and original observation files stay unchanged. Unexpected
writes are refused, so a faulty reader cannot publish a control as real evidence.
"""
import json
from pathlib import Path
import runpy
import sys

reader = Path(__file__).with_name('adjudicate.py')
original_loads, original_open = json.loads, Path.open
for mode, expected in (
    ('payload', 'replacement payload changed'),
    ('inode', 'logical stat change requires separate qualification'),
):
    altered = False
    def load(raw, *args, **kwargs):
        global altered
        value = original_loads(raw, *args, **kwargs)
        if not altered and isinstance(value, dict) and set(value) == {'first_metadata', 'last_metadata', 'payload_sha256'}:
            altered = True
            if mode == 'payload':
                name = sorted(value['payload_sha256'])[0]
                value['payload_sha256'][name] = '0' * 64
            else:
                name = sorted(value['last_metadata'])[0]
                value['last_metadata'][name]['st_ino'] += 1
        return value
    def read_only(path, mode='r', *args, **kwargs):
        if any(flag in mode for flag in 'wax+'):
            raise RuntimeError('control attempted to publish output')
        return original_open(path, mode, *args, **kwargs)
    json.loads, Path.open = load, read_only
    prior_argv = sys.argv
    sys.argv = [str(reader)]
    try:
        try:
            runpy.run_path(str(reader), run_name='__main__')
        except ValueError as error:
            if not altered or expected not in str(error):
                raise
            print(mode + ' corruption RED at actual reader: ' + str(error))
        else:
            raise RuntimeError('control passed: ' + mode)
    finally:
        sys.argv = prior_argv
        json.loads, Path.open = original_loads, original_open
print('adjudication controls PASS; actual target and observation files unchanged')
