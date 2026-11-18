"""Freeze and publish a bounded root plan without changing runtime or policy."""
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import re
import shutil
import stat
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
HEAD = '29c37e2bcec737788e7aebf5df774b40ebc7acf1'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2'
OWNER, ANCHORS = PARENT + '.0', PARENT + '.1'
CAPACITY = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
CARD = Path('docs/knowledge/task-evidence-capacity-and-type-index-guard.md')
DOCS = [Path(name) for name in ('MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md',
        'ROADMAP_V2.md', 'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl')] + [PART, BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'before.tar.gz').exists(), 'one-shot root-plan publication'


def snapshot(label, paths):
    ids = {}
    with tarfile.open(BASE / (label + '.tar.gz'), 'x:gz') as archive:
        for path in sorted(set(paths)):
            body = path.read_bytes()
            ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
            archive.add(path, arcname=str(path), recursive=False)
    (BASE / (label + '-identities.json')).write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')


references = {}
for path in DOCS:
    metadata, name = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', str(path)])[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert kind == b'blob' and name.decode() == str(path)
    body = subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()])
    references[str(path)] = dict(revision=HEAD, blob=blob.decode(), mode=int(mode, 8) & 0o777,
                                 bytes=len(body), sha256=hashlib.sha256(body).hexdigest())
(BASE / 'git-inputs.json').write_text(json.dumps(references, sort_keys=True, indent=2) + '\n')
inputs = list(BASE.glob('*.py')) + [BASE / 'REVIEW.md', BASE / 'git-inputs.json'] + DOCS + [
    Path('tools/task_narrative.py'), Path('tools/check_task_narrative.py'), Path('tools/read_task_tree.pl'),
    Path('tools/update_task_tree_index.pl'), Path('tools/run_python_project_data.sh'), Path('tools/project_data_run.sh'),
    Path('tools/project_data_env.sh'), Path('scripts/check_task_tree_metadata.sh'),
    Path('doctrine/readme_stability/routes.jsonl'), Path('README_POLICY.md'), Path('TOOLBOX.md')]
inputs += [Path('docs/tasks/TYPE-REFERENCE-BOOK.' + kind + '.md') for kind in ('helpers-01-39', 'helpers-40-59', 'helpers-60plus')]
snapshot('before', inputs)
import review
previous = subprocess.check_output(['git', 'cat-file', 'blob', references[str(PART)]['blob']])
old_ids, old = review.nodes(previous)
text = PART.read_text()
new_ids, current = review.nodes(text.encode())
additions = [PARENT + '.' + str(index) for index in range(4)] + [CAPACITY]
assert [key for key in new_ids if key not in additions] == old_ids, 'complete old order'
assert [key for key in new_ids if key not in old] == additions, 'ordered new plan/capacity IDs'
for key in old_ids:
    if key != PARENT:
        assert old[key] == current[key], 'unchanged old node body'
for field in ('Goal', 'Acceptance'):
    assert re.findall(r'^  ' + field + r': .*$', old[PARENT], re.M) == re.findall(r'^  ' + field + r': .*$', current[PARENT], re.M), 'parent contract'
guard = review.index_guard(review.unpack('before'))
start, end = text.index('- ID: `' + OWNER + '`'), text.index('\n- ID:', text.index('- ID: `' + OWNER + '`') + 1)
node = text[start:end]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node += '  Outcome: Parent contracts/all old bodies/ordered children preserved; capacity43 precedes anchors1. Existing TYPE index guard accepts retained input and rejects canonical oversize. Evidence: docs/checkpoints/perl-root-qualification-plan-2026-11-18/REVIEW.md.\n'
PART.write_text(text[:start] + node + text[end:])
summary = 'Preserve root-parent contracts and every old ordered node/body; split plan0/source anchors1/conditional constructions2/reconciliation3, with capacity43 first. Existing TYPE index guard independently accepts the retained index and rejects canonical oversize at its exact bound. No new path/binding/fixture or runtime admission.'
action = 'Activate ' + CAPACITY + ': renew bounded task capacity with independently retained closed-source epochs, then resume source anchors ' + ANCHORS + '; preserve every contract and avoid unsafe guard39/41 routes.'
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + CAPACITY + '` | `pending` | Root plan verified; renew capacity before source anchors ' + ANCHORS + '. Conditional construction and all broader admission owners remain open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November18 current PNT frontier:.*$', 'November18 current PNT frontier: Published checkpoint3e04f083 retained. Direct structure/closed-expression outcomes remain focused. Root plan orders capacity43/source anchors1/conditional constructions2/reconciliation3 before direct reconciliation/helper paths. Legacy8, guards39/41 and broader semantic/native/registration admission remain open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Root plan verified; capacity43 precedes source anchors and conditional constructions. Legacy8, guards39/41 and full semantic/native/registration admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — root contracts/old nodes preserved, capacity then anchors/constructions/reconciliation; existing index cap independently verified.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: root plan verified; capacity43 then source anchors, conditional constructions and all broader admission owners. '
path.write_text(text.replace(rows[0], '|'.join(cells), 1))
for name, title in [('CHANGES.md', 'bound root qualification and preserve the existing index guard'), ('DEVELOPMENT_NOTES.md', 'separate root context from conditional path interpretation')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-18 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: root plan verified; capacity43 before source anchors and conditional interpretation.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — root plan/contracts preserved; capacity43 first; existing TYPE index cap GREEN/oversize RED.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean root-plan activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — bounded root plan and existing index guard.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + str(PART) + '.\n' +
    '- run_state: PNT; continue after each clean commit unless the director pauses.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; readonly review.py, optional --current. Full parent/old-node preservation and controlled plan recovery; existing TYPE index cap rejects canonical oversize.\n' +
    '- limits: Prior159/322/52/33 remain scoped historical source/target observations. No new binding/root/phase/callee/application-value/reached-IO/native/registration admission. Root/direct/helper paths and broader3.2/4.2/SESSION5 remain.\n' +
    '- publication: Checkpoint3e04f083 published. Post29c actual63003605 non-thin bytes/ten ahead versus cached3e04 excludes this plan; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- continuity: Legacy8 and guards39/41 remain scheduled. TYPE index has its own existing16KiB metadata bound. Only this repo writable; submodules black boxes. Same-volume/shared24GB/conservative workers. Last retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
text = BOOK.read_text()
marker = '\nFor this bounded source shape, an unrelated literal declaration'
assert text.count(marker) == 1
paragraph = '''
Capture root context before interpreting a constructed path. Retain the source file label and working directory assumptions, the declaration and reference scopes, intervening writes or shadowing, phase, and caller conditions. Then model finite conditional constructions and retain their candidate files. Generated scratch paths, environment-derived paths and output readbacks keep their separate origins. Reconciliation preserves every earlier source, I/O site and unresolved case; this sequence does not grant application-runtime or fixture-registration credit.

Collection and index limits are separate contracts. The TYPE task index is outside the task-evidence aggregate member patterns, while the existing task-metadata checker independently requires its canonical five records to fit 16,384 bytes. A retained-input control accepts the real index and rejects a canonical five-record oversized input at that exact bound. Existing limits and checker behavior remain unchanged; task narrative capacity is renewed before the next source-anchor slice.
'''
BOOK.write_text(text.replace(marker, paragraph + marker, 1))
CARD.write_text('''---
id: task-evidence-capacity-and-type-index-guard
title: Task aggregate headroom and the TYPE index have independent bounds
answers:
  - "which files count toward the task_evidence byte budget"
  - "why is TYPE-REFERENCE-BOOK index bounded outside task aggregate members"
  - "where is the canonical five-record TYPE index size guard enforced"
date: 2026-11-18
status: retained registry/checker epoch; existing guard verified without policy changes
tags: [tasks, metadata, capacity, doctrine, provenance]
evidence: "''' + OWNER + '; ' + str(BASE / 'REVIEW.md') + '''"
reverify: "bash tools/run_python_project_data.sh ''' + str(BASE / 'review.py') + '''"
---

The canonical registry is doctrine/readme_stability/routes.jsonl. Its task_evidence members are docs/tasks/*.md plus the FUTURE-PARITY-BACKLOG and SESSION-STARTUP-READING JSONL indexes. The aggregate sums raw bytes of the unique expanded resulting-tree members; it does not include every member_limits key. scripts/check_readme_routing_pressure.pl::expand_members/measure_surface define that selection. Diagnose changing headroom from those exact members, without raising the existing cap.

TYPE-REFERENCE-BOOK.index.jsonl is absent from that aggregate. tools/task_narrative.py::current separately requires canonical JSON, five records and at most 16,384 bytes. scripts/check_task_tree_metadata.sh invokes that existing task-narrative checker. A frozen-source/input probe accepts the actual index/parts and rejects a canonical five-record oversize specifically at TYPE index bound. No repository input is mutated and no missing-guard repair is needed. The retained root plan schedules bounded capacity renewal before source anchors; broader source/native/physical custody remains4.2/SESSION5.
''')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' failed; full channels retained'
    return child.stdout


run('index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
assert run('public-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', CAPACITY]) == PART.read_bytes(), 'public next owner'
snapshot('after-docs', DOCS + [CARD])
result = review.report(False)
(BASE / 'plan-result.json').write_text(json.dumps(result, sort_keys=True, indent=2) + '\n')
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261118T013356.173765Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-closed-commit.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producer, existing checker/registry/index/parts, wrappers, activated before-images and logical clean Git identities/modes are retained before plan semantics. Exact after-documents and native query channels survive. Selected monitor/normal metadata is copied after use. Complete Python/Perl/toolchain/library/cache/OS/environment, physical/per-read/outer-first-use and source-origin custody remains4.2/SESSION5. No application program/helper executes and no native admission follows.')
claims = [dict(name='bounded-root-plan-and-existing-type-index-guard', statement=summary,
    scope='Retained root-plan contracts/ordered task bodies and the exact existing metadata-function/input epoch. Index control uses an in-memory adapter only; no runtime, policy, cap or fixture changes.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Every old task ID/body and parent contract, ordered future children/capacity schedule, handoff/public owner and existing five-record index cap.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Root refinement could drop old contracts or change future status/order/frontier; omission from aggregate membership could leave the TYPE index unbounded.', oracle='Exact pinned Git predecessor bodies and independent authored handoff/child conditions; actual existing metadata function on retained canonical index/parts.', red_control='Eight distinguishing plan corruptions reject; canonical five-record oversize rejects specifically at TYPE index bound while the actual input is GREEN.'), durability=gap),
    dict(name='post-closed-expression-outgoing-estimate', statement='Committed29c37e2bc estimates63003605 non-thin bytes/ten ahead versus cached published3e04, excluding this plan.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range and actual producer/ref/config/command/logical-object metadata; future calls measure another epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Independent actual-file pack falsification remains30; raw diagnostic pack remains ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
