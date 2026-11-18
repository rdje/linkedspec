"""Publish the completed capacity slice and its owned finite-route follow-up."""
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
HEAD = '4f721495bfd12cc40f58c6d9545c0050d0711ef6'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.43'
NEXT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.1'
FOLLOWUP = 'TYPE-REFERENCE-BOOK.1.2.23.4.44'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
CARD = Path('docs/knowledge/ten-commentary-task-epochs.md')
DOCS = [Path(name) for name in ('MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md',
        'ROADMAP_V2.md', 'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl')] + [PART, BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'publication-before.tar.gz').exists(), 'one-shot publication'
paths = [Path(__file__).relative_to(ROOT), BASE / 'REVIEW.md', BASE / 'review.py', BASE / 'historical-stdout.gz',
         BASE / 'current-stdout.gz', BASE / 'historical-result.json', BASE / 'current-result.json'] + DOCS
ids = {}
with tarfile.open(BASE / 'publication-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        ids[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'publication-before-identities.json').write_text(json.dumps(ids, sort_keys=True, indent=2) + '\n')
results = {}
for label, current in [('historical', False), ('current', True)]:
    assert json.loads((BASE / (label + '-result.json')).read_bytes())['exit'] == 0
    result = json.loads(gzip.decompress((BASE / (label + '-stdout.gz')).read_bytes()))
    assert result['result'] == 'PASS' and result['current_boundary'] is current
    results[label] = result
assert results['historical']['rejected_controls'] == results['current']['rejected_controls']


def nodes(text):
    starts = list(re.finditer(r'^- ID: `([^`]+)`\n', text, re.M))
    return {match[1]: text[match.start():starts[index + 1].start() if index + 1 < len(starts) else len(text)]
            for index, match in enumerate(starts)}


old = nodes(subprocess.check_output(['git', 'show', HEAD + ':' + str(PART)], text=True))
text = PART.read_text()
current = nodes(text)
assert [key for key in current if key != FOLLOWUP] == list(old), 'complete old ID order'
for key, body in old.items():
    if key != OWNER:
        assert current[key] == body, 'unchanged old node body'
for field in ('Goal', 'Acceptance'):
    pattern = r'^  ' + field + r': .*$'
    assert re.findall(pattern, current[OWNER], re.M) == re.findall(pattern, old[OWNER], re.M), 'owner contract'
assert 'Status: `pending`' in current[FOLLOWUP] and 'before helper/caller expansion' in current[FOLLOWUP]
start = text.index('- ID: `' + OWNER + '`')
end = text.index('\n- ID:', start + 1)
node = text[start:end]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node += '  Outcome: Ten source epochs/52 IDs/37 commentary pointers/9383 bytes/62 public queries/80 controls PASS. Scope-bearing Conformance source unchanged; finite-route capacity44 scheduled. Evidence: docs/checkpoints/task-capacity43-2026-11-18/REVIEW.md.\n'
PART.write_text(text[:start] + node + text[end:])
summary = 'Ten independently qualified commentary-only data epochs preserve52 IDs/all current contracts/open bodies/prefixes/tails;37 pointers renew9383 bytes. All62 public original-source queries and80 controls pass. Scope-bearing Conformance stays unchanged; further safe capacity is owned44. Historical audits/tests/retirements/reading remain historical; no tool/cap or native admission change.'
action = 'Activate ' + NEXT + ': qualify root/reference/write/shadow/phase source anchors before conditional path interpretation. Preserve all inherited cohorts; capacity follow-up44 precedes helper/caller expansion or an earlier unsafe-fit slice.'
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Capacity43 verified; root source anchors next. Further capacity44 and all broader admission owners remain open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November18 current PNT frontier:.*$', 'November18 current PNT frontier: Published checkpoint3e04f083 retained. Capacity43 is focused-verified; root source anchors precede conditional constructions/reconciliation/helper paths. Finite-route follow-up44 is scheduled. Legacy8, guards39/41 and broader semantic/native/registration admission remain open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Capacity43 verified; root source anchors next. Further capacity44, legacy8, guards39/41 and full semantic/native/registration admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — ten source epochs/52 IDs/37 pointers/9383 bytes/62 queries/80 controls; excluded scopes unchanged and capacity44 owned.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: capacity43 verified; root source anchors next, further capacity44 and broader admission owners open. '
path.write_text(text.replace(rows[0], '|'.join(cells), 1))
for name, title in [('CHANGES.md', 'retain ten commentary-only task epochs within existing limits'), ('DEVELOPMENT_NOTES.md', 'own further task capacity while preserving scope-bearing records')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-18 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: ten-source task capacity verified; root source anchors next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — ten sources/52 IDs/37 pointers/9383 bytes/62 queries/80 controls; Conformance unchanged, further capacity44 owned.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean capacity43 activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — ten commentary-only task epochs.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + str(PART) + '.\n' +
    '- run_state: PNT; continue after each clean commit unless the director pauses.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; readonly review.py, optional --current. Ten source epochs/52 IDs/37 pointers/9383 bytes/62 queries/80 controls; excluded Conformance bytes/mode unchanged.\n' +
    '- limits: Historical audits/tests/retirements/reading are data, not fresh proof. No new fixture/runtime/binding/native/registration admission. Resource33 alternatives/projected15079 fixed-label bytes are not joint/future capacity;44 owns a further safe route.\n' +
    '- publication: Checkpoint3e04f083 published. Post4f actual64561756 non-thin bytes/eleven ahead versus cached3e04 excludes43; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- continuity: Root/direct/helper paths, legacy8, guards39/41 and broader3.2/4.2/SESSION5 remain. Only this repo writable; submodules black boxes. Same-volume/shared24GB/conservative workers. Last retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
text = BOOK.read_text()
marker = '\nFor this bounded source shape, an unrelated literal declaration'
assert text.count(marker) == 1
paragraph = '''
Ten further task-data epochs retain 52 IDs and move 37 closed verification narratives behind exact-source pointers, renewing 9,383 current-text bytes. All governing fields, open bodies, prefixes and complete frontier sections remain exact. Every original source and node is recoverable through the public reader; all 62 queries and 80 preservation controls pass. For example:

```bash
bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree DOC-CODEBASE-ALIGNMENT --epoch TYPE-REFERENCE-BOOK.1.2.23.4.43.1 --id DOC-CODEBASE-ALIGNMENT.1
```

The strict route moves verification narrative only. The conformance-reading source also contains source scopes and reading records, so it stays unchanged, with no new reading credit. The retained resource scan found 33 alternative proposals at one shared prototype label, totaling 15,079 projected bytes. That sum is not joint capacity or a future allowance. Further safe capacity has an owner and schedule before expansion requires it; historical fields need explicit contract and consumer qualification before another route can move them. Existing limits remain fixed. These data changes establish neither fresh runtime results nor complete native input custody.
'''
BOOK.write_text(text.replace(marker, paragraph + marker, 1))
CARD.write_text('''---
id: ten-commentary-task-epochs
title: Ten commentary-only epochs retain contracts and own finite-route capacity
answers:
  - "where are the ten capacity43 task epochs qualified"
  - "why was conformance reading narrative excluded from capacity43"
  - "who owns further capacity beyond the strict Verification-only route"
date: 2026-11-18
status: focused data preservation; further capacity44 and native custody remain open
tags: [tasks, archive, capacity, contracts, provenance]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.43; docs/checkpoints/task-capacity43-2026-11-18/REVIEW.md"
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/task-capacity43-2026-11-18/review.py"
---

Ten distinct epochs preserve 52 IDs and all governing fields/open bodies/prefixes/tails; 37 closed verification narratives move behind exact original-source pointers. Actual reduction is 9,383 bytes. Ten native migrations, 62 public source/node queries and 80 preservation controls pass. Default recovery is historical; optional --current compares the ten targets/manifests and unchanged excluded source. Historical audits, tests, retirements and reading counts are data, with no new runtime/feature/native admission.

CONFORMANCE-SOURCE-READING remains unchanged because its additional Scope and reading/provenance fields exceed this conservative route. The actual retained projector's pure counterfactual is RED at the independent commentary guard. The saved input cohort has 33 separately qualified alternatives at one shared prototype label, totaling 15,079 projected bytes; it is not joint, future or exhaustive capacity. TYPE-REFERENCE-BOOK.1.2.23.4.44 owns a verified further route after root source anchors and before helper/caller expansion, or earlier if safe slice headroom is insufficient. Any shared-tool/contract repair needs canonical ownership; no cap increase. Guards39/41, legacy8 and full namespace/native/physical custody4.2/SESSION5 remain open.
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
assert run('public-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT]) == PART.read_bytes(), 'public next owner'
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261118T020843.865866Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-root-plan-commit.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producers/oracle/tool/wrappers, retained resource input cohort, source/mode identities and per-call selected-cohort/catalogue/declared-target inputs survive before their logical uses. Actual native commands/results/full channels and exact original queries survive. Outer channels and selected monitor/normal metadata are copied after use. Full wildcard namespace, Git index/existence selection, Python/toolchain/library/cache/OS/environment, physical/per-read/outer-first-use and source-origin custody remains4.2/SESSION5. No application program/helper executes or new source-reading/runtime admission follows.')
claims = [dict(name='ten-commentary-only-task-data-epochs', statement=summary,
    scope='Exact ten source-bound data epochs. Only closed Verification narrative is moved; governing fields, complete open bodies, prefix and tail remain. Conformance source stays unchanged. Resource33 alternatives share a prototype label and do not provide joint/future capacity;44 owns further safe routes.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Every original/current task ID/contract/body boundary, actual native epoch/query channel, resource alternative and excluded scope-bearing source.', result=json.dumps(results['historical'], sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Field loss, changed IDs/manifests/pointers/open bodies or dropped source tails could pass; scope-bearing narrative could be treated as verification-only data.', oracle='Independent raw-line field/boundary recovery against exact pinned Git sources, complete public original-source/node outputs and untouched excluded source.', red_control='80 distinguishing artifact corruptions reject. Actual retained projector on the scope-bearing counterfactual is RED at the commentary guard; no real excluded source is mutated.'), durability=gap),
    dict(name='post-root-plan-outgoing-estimate', statement='Committed4f721495b estimates64561756 non-thin bytes/eleven ahead versus cached published3e04, excluding43.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range and actual producer/ref/config/command/logical-object metadata; future calls measure another epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Independent actual-file pack falsification remains30; raw diagnostic pack remains ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(dict(result='PASS', owner=OWNER, next_owner=NEXT, ids=results['historical']['ids'], selected=results['historical']['selected'],
                      renewed_bytes=results['historical']['renewed_bytes'], public_queries=results['historical']['public_queries'],
                      rejected_controls=len(results['historical']['rejected_controls'])), sort_keys=True))
