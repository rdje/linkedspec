"""Publish the completed six-source data slice without replaying its writers."""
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

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = 'b22c39a0620024b49561a883de44048bf8afc310'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.42'
NEXT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
BOOK = 'docs/linkedspec-book/src/development/documentation-workflow.md'
DOCS = ['MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md', 'ROADMAP_V2.md',
        'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', PART, 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl', BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'qualified-publication-before.tar.gz').exists(), 'one-shot publisher'
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'REVIEW.md', BASE / 'review_qualified.py',
         BASE / 'legacy-intake.json', BASE / 'epoch-results.json'] + [Path(name) for name in DOCS]
identities = {}
with tarfile.open(BASE / 'qualified-publication-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'qualified-publication-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
import review_qualified
result = review_qualified.report(False)
assert (result['ids'], result['selected'], result['renewed_bytes'], result['public_queries'], len(result['rejected_controls'])) == (33, 25, 9649, 39, 48)
summary = 'Six source-qualified data epochs preserve33 IDs/all CORE, complete unselected bodies/prefixes/tails;25 commentary pointers renew9649 bytes and39 source queries recover exact originals. Independent48 controls pass. Original audits/tests remain historical; wildcard/native custody4.2, legacy8 and guards39/41 remain open.'
action = 'Activate ' + NEXT + ': qualify finite direct-open literal/root/File::Spec source constructions and exact retained targets; preserve every inherited source/site and unresolved IO role.'
path = Path(PART)
text = path.read_text()
start = text.index('- ID: `' + OWNER + '`')
node = text[start:]
assert node.count('- ID:') == 1 and 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node += ('  Verification tier: `focused`\n'
         '  Focused checks: Six independent source/contract/query recoveries and48 controls; index/book/Knowledge/scope/memory/history/pressure and normal hooks.\n'
         '  Canonical trigger: Final clean push; no shared tool/cap/runtime/policy change.\n'
         '  Claim verification: `docs/claims/' + OWNER + '.json`\n'
         '  Outcome: 6 sources/33 IDs/25 pointers/9649 bytes/39 queries/48 controls PASS. Reader-name refusal corrected with original evidence retained; legacy8/wildcard4.2 scheduled. Evidence: docs/checkpoints/task-capacity-six-2026-11-17/REVIEW.md.\n')
text = text[:start] + node
marker = '  Added ownership Perl-named includes:'
start = text.index(marker)
end = text.index('\n\n- ID:', start)
addition = '\n  Added ownership42: verify_epochs() source scans docs/tasks/*.md beyond the declared epoch-target cohort. Six data-epoch snapshots retain tools/catalogues/known targets but do not establish before-use custody for that entire wildcard namespace. Own complete actual membership/body/mode/selection and prospective first-use/native/source-origin closure with SESSION5 after feature coverage and before admission/final publication. Original scope stays qualified; no retrospective credit or data-loss/runtime conclusion. Evidence: task-capacity-six-2026-11-17/REVIEW.md.'
text = text[:end] + addition + text[end:]
start = text.index('- ID: `TYPE-REFERENCE-BOOK.8`')
end = text.index('\n- ID:', start + 1)
legacy = text[start:end]
assert '  Goal: Reconcile the exact legacy documentation task-status contradictions encountered during intake.' in legacy, 'legacy owner Goal'
old = ', exact related index/history projections and this owner.'
assert legacy.count(old) == 1
intake = json.loads((BASE / 'legacy-intake-qualified.json').read_bytes())
extra_paths = ''.join(', `docs/tasks/' + tree + '.md`' for tree in intake['sources'])
legacy = legacy.replace(old, extra_paths + old)
legacy += '  Additional intake42: Six exact source cases in task-capacity-six-2026-11-17/legacy-intake.json extend this scheduled reconciliation: active roots/pending leaves versus done frontiers, stale Commit fields, table structure, example-count units, dated LS004 status and retired scope supersession. Preserve dated values until relevant Git/verification audit; do not reopen retired plugin migration or infer missing runtime work.\n'
text = text[:start] + legacy + text[end:]
path.write_text(text)
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Capacity42 verified; direct-open paths next. Semantic/native admission and guards39/41 remain open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November17 current PNT frontier:.*$', 'November17 current PNT frontier: Published checkpoint3e04f083 retained. Finite-path plan and six qualified data epochs42 are focused-verified; direct-open constructions next. Legacy8, guards39/41, wider native-input4.2 and semantic/registration admission remain open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Capacity42 verified; finite direct-open qualification next. Published checkpoint retained; legacy8, guards39/41 and full discovery/semantic/native/registration admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — six qualified historical source epochs preserve all contracts/queries; wider input custody4.2 and legacy8 explicitly owned.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: capacity42 verified; direct-open paths next, legacy8/guards39/41 and native/semantic admission open. '
path.write_text(text.replace(rows[0], '|'.join(cells), 1))
for name, title in [('CHANGES.md', 'preserve six historical task sources within existing limits'), ('DEVELOPMENT_NOTES.md', 'separate task-data recovery from wildcard input custody')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: six-source task capacity renewal complete; finite direct-open source qualification next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — six source epochs/33 IDs/25 pointers/39 queries/48 controls; wider4.2/legacy8 remain open.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean six-source capacity activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — qualified six-source data epochs.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + PART + '.\n' +
    '- run_state: PNT; continue after each clean commit.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; use readonly review_qualified.py, optional --current. Six original sources/33 IDs/all CORE/full bodies/prefixes/tails,25 pointers/9649 bytes/39 queries/48 controls.\n' +
    '- limits: Original audits/tests/retirement/publications remain historical. Wildcard task-namespace before-use custody explicitly stays4.2/SESSION5; legacy8 and guards39/41 remain scheduled. No new runtime/semantic/native/registration admission.\n' +
    '- publication: Checkpoint3e04f083 published. Actual postb22 estimate18445356 non-thin bytes/seven ahead versus cached3e04 excludes42; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB and conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
path = Path(BOOK)
text = path.read_text()
marker = '\nThe qualified Phase6 documentation epoch keeps'
assert text.count(marker) == 1
paragraph = '\nSeveral independently qualified sources can use separate data epochs under one capacity task. The six-source renewal keeps 33 IDs and every CORE field, complete unselected bodies, prefixes and full frontiers. Twenty-five commentary pointers free 9,649 current-text bytes; all 39 original-source/node queries and 48 preservation controls pass. Original audits, tests, retirement decisions and publication claims remain historical.\n\n| Historical source | Data epoch suffix | IDs kept | Pointers | Bytes freed |\n| --- | --- | --- | --- | --- |\n'
for row in result['sources']:
    paragraph += '| `' + row['tree'] + '` | `' + row['epoch'].removeprefix('TYPE-REFERENCE-BOOK.1.2.23.4') + '` | ' + str(row['ids']) + ' | ' + str(row['selected']) + ' | ' + str(row['renewed_bytes']) + ' |\n'
paragraph += '\nFor example, recover the complete method-migration source with `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree METHOD-LIKE-DSL-MIGRATION --epoch TYPE-REFERENCE-BOOK.1.2.23.4.42.1 --all`. A data epoch preserves even contradictory old status fields; legacy reconciliation task 8 must audit their relevant Git/verification history separately. This does not reopen the retired plugin migration. The global pointer guard also scans the wider task namespace; complete before-use custody of that wildcard population remains native-input task 4.2, beyond these scoped data snapshots.\n'
path.write_text(text.replace(marker, paragraph + marker, 1))
card = '''---
id: six-source-task-data-epoch-boundary
title: Separate task data epochs preserve source identity without complete namespace custody
answers:
  - "can one capacity task retain several source data epochs"
  - "does an epoch snapshot prove custody of the whole task namespace"
  - "where are the six historical task sources recovered"
date: 2026-11-17
status: focused historical data proof; wider namespace custody4.2 and legacy8 open
tags: [tasks, archives, provenance, locality]
evidence: "TYPE-REFERENCE-BOOK.1.2.23.4.42; docs/checkpoints/task-capacity-six-2026-11-17/REVIEW.md"
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/task-capacity-six-2026-11-17/review_qualified.py"
---

The existing numeric epoch labels42.1–42.6 identify six independent data sources, not new task children. One owning leaf42 retains all33 IDs/CORE, full unselected bodies/prefixes/tails and39 public source queries;25 commentary pointers renew9649 bytes under unchanged limits. Forty-eight independent corruptions reject. All original audits/tests/publications/retirement remain historical; old contradictions stay legacy8-owned.

The retained verify_epochs source loops over docs/tasks/*.md to detect unregistered pointers. Per-call tool/catalogue/declared-target/cohort snapshots do not prove before-use custody of that complete wildcard namespace. Native-input4.2/SESSION5 must close actual membership/body/mode/selection and native/physical/first-use/source-origin edges prospectively; no retrospective credit follows from Git availability. Guards39/41 remain open. Default recovery is historical; --current checks the dated targets/manifests.
'''
Path('docs/knowledge/six-source-task-data-epoch-boundary.md').write_text(card)
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T222748.790241Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-finite-path-plan-commit.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Scoped actual project producers/source bodies/modes, per-operation catalogue/declared-target/cohort snapshots and native/public-query channels are retained. They do not establish before-use custody of the whole docs/tasks/*.md wildcard namespace. Complete external/native/transitive/cache/toolchain/OS/inherited-environment/per-read/physical/outer-first-use/source-origin closure remains4.2/SESSION5. Original reader failure remains; qualified source is distinct. Selected preceding normal/monitor metadata is copied after use.')
claims = [dict(name='six-source-data-preservation', statement=summary, scope='Six exact historical data sources and their current accepted projection only; no fresh audit/test/retirement/publication/runtime conclusion or full namespace/native admission.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review_qualified.py'), granularity='Every ordered ID/CORE field/full unselected body/prefix/tail, source Git/blob/mode/bytes, separate native manifests/queries and exact byte reductions.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Lost source identity, altered selection/prefix/tail/ID/Goal/pointer/unselected body could pass the data recovery.', oracle='Independent complete line-state definition/field recovery versus retained Git sources, actual data after-images and all native public queries.', red_control='Eight reason-sensitive corruptions reject for each of six sources (48 actual assertions); original ledger-name reader failure is separately retained and corrected without changing evidence.'), durability=gap),
    dict(name='post-finite-path-plan-outgoing-estimate', statement='Actual committedb22c39a0 estimates18445356 non-thin bytes/seven ahead against cached published3e04, excluding42.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range and actual producer/ref/config/command/logical-object metadata; future invocation measures another epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification remains30. Raw diagnostic pack stays ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(dict(result='PASS', ids=result['ids'], selected=result['selected'], renewed_bytes=result['renewed_bytes'], public_queries=result['public_queries'], rejected_controls=len(result['rejected_controls'])), sort_keys=True))
