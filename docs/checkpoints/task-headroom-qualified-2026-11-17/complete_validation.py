"""Retain the rendering assertion refusal and finish the focused selection."""
from datetime import datetime, timezone
import difflib
import gzip
import json
from pathlib import Path
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
assert not (BASE / 'completion-before.tar.gz').exists()
book = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
source = BASE / 'record_validation.py'
before = source.read_text()
old_book = book.read_text()
with tarfile.open(BASE / 'completion-before.tar.gz', 'x:gz') as archive:
    for path in [Path(__file__).relative_to(ROOT), source, book, BASE / 'REVIEW.md']:
        archive.add(path, arcname=str(path), recursive=False)
assert (BASE / 'validation-book-result.json').exists()
assert not (BASE / 'validation-memory-command.json').exists()
assert json.loads((BASE / 'validation-book-result.json').read_text())['exit'] == 0
(BASE / 'original-render-assertion-refusal.json').write_text(json.dumps(dict(
    exit=1, observed_exception='AssertionError',
    statement="assert '26,685 becomes 23,730' in plain",
    source='record_validation.py:57; original source frozen in validation-before.tar.gz',
    channel_boundary='Outer tool traceback observed; no separate native outer-channel capture. Nested commands retain native channels.',
    cause='The producer expected a presentation phrase absent from the actual from26685 to23730 book paragraph; native book build exited0.'), indent=2) + '\n')
old = 'The qualified Phase6 documentation epoch keeps nine ordered IDs and every CORE field, one complete unselected body and the15683-byte frontier/tail. Eight commentary pointers renew2955 current-text bytes, from26685 to23730; ten public source/node queries recover exact original bytes. Its May documentation audit and tests remain historical.'
new = 'The qualified Phase6 documentation epoch keeps nine ordered IDs, every CORE field, one complete unselected body and the full 15,683-byte frontier and tail. Eight commentary pointers reduce the current text from 26,685 to 23,730 bytes, freeing 2,955 bytes under the existing limits. Ten public source and node queries recover the exact original bytes. Its May documentation audit and tests remain historical.'
assert old_book.count(old) == 1
updated = old_book.replace(old, new)
old = 'A pure MEDIUM projection drops two indented child definitions while preserving their parent references; a flat control preserves the same declared IDs.'
new = 'A pure MEDIUM projection drops the indented child definitions `MEDIUM-IMPACT.3.4.1` and `MEDIUM-IMPACT.3.4.4` while preserving their parent references; a flat control preserves the same declared IDs.'
assert updated.count(old) == 1
updated = updated.replace(old, new).replace('owned by Task41.', 'owned by task 41.')
book.write_text(updated)
# Preserve completed checks and their original native channels. Rebuild the
# changed book, then run only the remaining publication checks.
start = before.index("for label, suffix in [('historical', []), ('current', ['--current'])]:")
end = before.index("run('validation-book'", start)
corrected = before[:start] + before[end:]
corrected = corrected.replace("validation-before.tar.gz", "completion-validation-before.tar.gz")
corrected = corrected.replace("assert '26,685 becomes 23,730' in plain", "assert 'from 26,685 to 23,730 bytes' in plain")
corrected = corrected.replace("'validation-book'", "'completion-validation-book'")
corrected = corrected.replace("BASE / 'book-note.html'", "BASE / 'completion-book-note.html'")
target = BASE / 'record_completion_checks.py'
assert not target.exists()
target.write_text(corrected)
(BASE / 'completion-producer.diff').write_text(''.join(difflib.unified_diff(before.splitlines(True), corrected.splitlines(True),
    fromfile=str(source), tofile=str(target), n=0)))
(BASE / 'completion-book.diff').write_text(''.join(difflib.unified_diff(old_book.splitlines(True), updated.splitlines(True),
    fromfile=str(book), tofile=str(book), n=0)))
argv = ['bash', 'tools/run_python_project_data.sh', str(target)]
record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'completion-command.json').write_text(json.dumps(record, indent=2) + '\n')
child = subprocess.run(argv, capture_output=True)
for channel in ('stdout', 'stderr'):
    (BASE / ('completion-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
(BASE / 'completion-result.json').write_text(json.dumps(record, indent=2) + '\n')
assert child.returncode == 0, child.stderr.decode(errors='replace')
print(child.stdout.decode(), end='')
