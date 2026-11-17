"""Retain structured focused results and declare their bounded claims once."""
from datetime import datetime, timezone
import gzip
import html
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.30.2.1'
CLAIM = Path('docs/claims') / (OWNER + '.json')
assert not CLAIM.exists()
assert not (BASE / 'focused-before.tar.gz').exists()
with tarfile.open(BASE / 'focused-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), BASE / 'review.py', BASE / 'review_links.py',
                 Path('tools/run_mdbook_local.sh'), Path('knowledge-map/scripts/gen_knowledge_map.sh'),
                 Path('docs/linkedspec-book/src/development/documentation-workflow.md')):
        archive.add(path, arcname=str(path), recursive=False)

def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '.' + channel + '.gz')).write_bytes(
            gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0, label + ' failed; original channels retained'
    return child.stdout.decode()

events_command = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py')]
links_command = ['bash', 'tools/run_python_project_data.sh', str(BASE / 'review_links.py')]
events = run('focused-events', events_command)
links = run('focused-links', links_command)
assert json.loads(events)['result'] == json.loads(links)['result'] == 'PASS'
native_gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason=(
    'Actual project producers, original before-use packets, source revisions, commands, modes and full channels are retained. '
    'The event/monitor corpus was copied after the events, without retrospective first-use credit. Complete external native/Git/Python/Perl/gh/library/cache/toolchain/OS/physical/outer-first-use/per-read/source-origin and inherited-environment closure remains4.2/SESSION5. '
    'Raw pack independent recovery remains30; original source registration/admission is not closed.'))
claims = [dict(
    name='dated-canonical-checkpoint-publication',
    statement='The exact default canonical candidate passed, normal commit hooks promoted its receipt to3e04f083, and the normal root-only push was accepted. Fresh Git/API and local refs agreed on that checkpoint; the dated actions query returned no hosted runs.',
    scope='Historical command/channel/candidate/receipt/ref observations only. No future remote guarantee, optional expanded-matrix result, source registration or native/provenance admission. The readonly reader uses accepted Git objects and retained events rather than live MEMORY/task state.',
    rederive=dict(status='checked', command=' '.join(events_command),
                  granularity='Every retained event byte/mode and the exact parent-diff/tree, receipt, normal-hook/push and dated ref boundary.', result=events.strip()),
    falsify=dict(status='checked', hypothesis='A failed gate, changed candidate fingerprint, wrong staged receipt or different SSH/API ref could be accepted as this publication.',
                 oracle='Immutable committed Git diff/tree versus actual staged patch/receipts/channels; separate fresh Git and authenticated API reads plus local refs.',
                 red_control='Actual readonly recovery rejects gate-exit, gate-fingerprint, staged-receipt, ssh-readback, api-readback and pack-scope evidence controls. These are finite evidence controls, not network/server fault injection.'),
    durability=dict(native_gap)), dict(
    name='prepush-committed-outgoing-estimate',
    statement='The dated monitor serialized1,499,665,864 non-thin bytes for committed3e04f083 against cached4683555e before transfer.',
    scope='Actual historical pre-push monitor invocation, excluding uncommitted work. The native writer is not a replay command for this old observation after origin advanced. Readonly review recovers retained metadata; it does not recompute the ignored raw pack. No negotiated wire/server/future-size claim.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py',
                  granularity='The actual dated committed/cached-origin serialized range; original producer/refs/object metadata/command/channels retained.',
                  result=(BASE / 'events/prepush-size.stdout').read_text().strip()),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30',
                 reason='The actual monitor retains streamed/stat/footer/empty-range observations and logical object tables. This leaf does not run complete independent actual-file falsification or infer wire size; that existing monitor repair owner remains active.'),
    durability=dict(native_gap)), dict(
    name='selected-manual-parent-routing-repair',
    statement='The parent manual Children field omitted existing37. The handoff adds37/new38 once, preserves the old child list and complete37 body, and resolves the selected parent/new child through the public reader.',
    scope='Only the dated parent23.4 manual field, existing37 and new38. Fresh indexed lookup alone does not establish global manual hierarchy completeness; no new checker rule or broad hierarchy audit.',
    rederive=dict(status='checked', command=' '.join(links_command),
                  granularity='Actual before/after public parent queries, new38 lookup, exact parent bytes and unchanged37 source body.', result=links.strip()),
    falsify=dict(status='checked', hypothesis='A parent missing37 or38 could be accepted as the corrected handoff.',
                 oracle='Original published parent/task source and actual public queries versus the retained after image; all old parent bytes except the selected field remain exact.',
                 red_control='Both missing37 and missing38 alterations are observed RED at their distinguishing omission checks.'),
    durability=dict(native_gap))]
CLAIM.write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
run('focused-knowledge', ['bash', 'knowledge-map/scripts/gen_knowledge_map.sh'])
run('focused-book', ['bash', 'tools/run_mdbook_local.sh', '--dest-dir', 'book'])
rendered = Path('docs/linkedspec-book/book/development/documentation-workflow.html').read_bytes()
plain = re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', rendered.decode())))
assert 'checkpoint 3e04f083 published after the default canonical gate' in plain
assert '1.49967 GB' in plain and 'unfinished admission owners stayed open' in plain
(BASE / 'book-note.html').write_bytes(rendered)
print(json.dumps(dict(result='PASS', focused='historical event/link recovery and rendered manual note',
                      published_head='3e04f0830abb0338542027d7bf2d2634c34596e7'), sort_keys=True))
