"""Readonly exact reconstruction of only this slice's new task prose."""
import hashlib
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())


def validate(current, original, record):
    assert len(original) == record['before_bytes']
    assert hashlib.sha256(original).hexdigest() == record['before_sha256'], 'exact failed-candidate source'
    reconstructed = current
    for before, after in reversed(record['changes']):
        assert reconstructed.count(after.encode()) == 1, 'exact new task fragment'
        reconstructed = reconstructed.replace(after.encode(), before.encode())
    assert reconstructed == original, 'unchanged accepted records and predecessor bodies'
    return True


def report():
    record = json.loads((BASE / 'task-record-routing.json').read_bytes())
    original = Path(record['before_path']).read_bytes()
    current = Path(record['source']).read_bytes()
    assert validate(current, original, record)
    controls = []
    candidates = [
        ('changed new goal', current.replace(b'Goal: Freeze older packs', b'Goal: Freeze later packs', 1), original, record),
        ('changed source pointer', current.replace(b'/task-record-before.md', b'/task-record-wrong.md', 1), original, record),
        ('changed protected prefix', bytes([current[0] ^ 1]) + current[1:], original, record),
        ('changed retained source', current, bytes([original[0] ^ 1]) + original[1:], record),
    ]
    for label, candidate, before, metadata in candidates:
        try:
            validate(candidate, before, metadata)
        except AssertionError as error:
            controls.append(dict(control=label, refusal=str(error)))
        else:
            raise AssertionError('surviving routing control: ' + label)
    return dict(result='PASS', scope=record['scope'], controls=controls,
                limits='New uncommitted prose only; no accepted-node contract or open-predecessor rewrite, tool/cap change, broader route44 or native admission.')


if __name__ == '__main__':
    print(json.dumps(report(), sort_keys=True))
