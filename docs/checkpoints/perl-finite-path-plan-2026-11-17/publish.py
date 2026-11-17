"""One-shot finite-path plan publication; use review.py for readonly recovery."""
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
HEAD = 'b91855c990d271efcd01b8ea9e09e6c22bb243f9'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2'
OWNER = PARENT + '.0'
NEXT = PARENT + '.1'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
BOOK = 'docs/linkedspec-book/src/development/documentation-workflow.md'
DOCS = ['MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md', 'ROADMAP_V2.md',
        'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', PART, 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl', BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'before.tar.gz').exists(), 'one-shot publisher'


def identity(path):
    body = path.read_bytes()
    assert not path.is_symlink() and path.stat().st_dev == Path.cwd().stat().st_dev
    return dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))


def pack(label, paths):
    with tarfile.open(BASE / (label + '.tar.gz'), 'x:gz') as packed:
        for path in paths:
            packed.add(path, arcname=str(path), recursive=False)
    (BASE / (label + '-identities.json')).write_text(json.dumps({str(path): identity(path) for path in paths}, indent=2, sort_keys=True) + '\n')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    result = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(result, channel), mtime=0))
    record.update(exit=result.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert result.returncode == 0, label + ' failed; native channels retained'
    return result.stdout


inputs = DOCS + ['COMMIT.md', 'tools/read_task_tree.pl', 'tools/update_task_tree_index.pl', 'tools/run_python_project_data.sh',
                 'tools/project_data_run.sh', 'tools/project_data_env.sh',
                 'docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md',
                 'docs/knowledge/perl-read-helper-source-relations.md',
                 'docs/checkpoints/perl-helper-caller-plan-2026-11-17/REVIEW.md']
records = {}
for name in inputs:
    entry = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', name])
    metadata, path = entry[:-1].split(b'\t')
    mode, kind, blob = metadata.split()
    assert path.decode() == name and kind == b'blob'
    body = subprocess.check_output(['git', 'cat-file', 'blob', blob.decode()])
    records[name] = dict(revision=HEAD, blob=blob.decode(), bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=int(mode, 8) & 0o777)
(BASE / 'git-inputs.json').write_text(json.dumps(records, indent=2, sort_keys=True) + '\n')
pack('before', sorted(BASE.glob('*.py')) + [BASE / 'git-inputs.json', Path(PART), Path('MEMORY.md')])

summary = 'Preserve the finite-path parent and every old task contract. Ordered slices own direct-open constructions, helper/caller target candidates and complete reconciliation. Inherited source/site/helper populations and all unresolved/generated/semantic/native limits remain; this plan executes no inspected helper and resolves no path.'
action = 'Activate ' + NEXT + ': qualify finite direct-open literal/root/File::Spec constructions and exact retained targets; preserve every inherited source/site and unresolved IO role.'
path = Path(PART)
text = path.read_text()
start = text.index('- ID: `' + OWNER + '`')
end = text.index('\n- ID:', start + 1)
node = text[start:end]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node += '  Outcome: Contracts/cohorts preserved; direct1/helper2/reconciliation3 ordered. Evidence: docs/checkpoints/perl-finite-path-plan-2026-11-17/REVIEW.md.\n'
path.write_text(text[:start] + node + text[end:])

path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Finite-path plan verified; direct-open paths next. Semantic/native admission and guards39/41 remain open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November17 current PNT frontier:.*$', 'November17 current PNT frontier: Published checkpoint3e04f083 retained. Finite-path plan preserves direct-open/helper-caller/reconciliation obligations after qualified source/helper work. Direct-open paths next; broader semantics/native/registration and guards39/41 remain open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Finite-path plan verified; direct-open constructions next. Published checkpoint retained; guards39/41 and full discovery/registration/native admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — parent/old contracts preserved; direct-open, helper/caller and reconciliation obligations ordered.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: finite-path plan verified; direct-open paths next, guards39/41 and semantic/native admission open. '
text = text.replace(rows[0], '|'.join(cells), 1)
path.write_text(text)
for name, title in [('CHANGES.md', 'bound finite Perl path qualification'), ('DEVELOPMENT_NOTES.md', 'keep finite path candidates separate from evaluated IO')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: finite-path plan complete; direct-open source constructions next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — finite path contracts preserved; direct1/helper2/reconciliation3 ordered.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean finite-path plan activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — bounded finite-path plan.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + PART + '.\n' +
    '- run_state: PNT; continue after each clean commit.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; default review.py reads retained after-images; optional --current checks that dated live boundary. Parent/old contracts remain exact.\n' +
    '- limits: Inherited159 sources/322 IO sites/helper and caller cohorts unchanged; no new path classification, evaluated value, callee, reached IO or graph/native/registration admission. Library/process, generated/inline, broader3.2 and native4.2/SESSION5 stay open.\n' +
    '- publication: Checkpoint3e04f083 published. Actual postb91855c9 estimate17582401 non-thin bytes/six ahead versus cached3e04 excludes this plan; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- continuity: Capacity40 preserves PHASE6 source; guards39/41 and legacy reconciliation8 remain scheduled. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB and conservative workers.\n')
path = Path(BOOK)
text = path.read_text()
marker = '\nFor a file-read helper, qualify the definition'
assert text.count(marker) == 1
paragraph = '\nFinite path qualification proceeds in separate source passes. First retain each direct open’s literal or root/File::Spec construction, conditions and target bytes and mode. Then relate constructed helper operands and finite caller candidates to the qualified formal slots, preserving missing or list-expanded arguments. Reconcile every original source and IO site, including output, generated and unresolved roles. A finite source candidate does not establish an evaluated path, resolved callee or reached read.\n'
path.write_text(text.replace(marker, paragraph + marker, 1))
run('index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
pack('after-docs', [Path(name) for name in DOCS])
run('public-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT])
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T214246.085376Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/task-headroom40-commit.log').read_bytes(), mtime=0))
import review
result = review.report(True)
(BASE / 'plan-review.json').write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producers/before-images, retained after-docs, clean-base Git identities/modes and public-query channels survive. Selected preceding normal/monitor metadata is copied after use. Complete external/native/transitive/cache/toolchain/OS/inherited-environment/physical/outer-first-use/per-read/source-origin custody remains4.2/SESSION5. No source classification or admission.')
claims = [dict(name='finite-path-plan-preservation', statement=summary, scope='Task-contract preservation and ordered obligations only. Prior source/site/helper populations are inherited contract data, not new measurements.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Every old ordered ID/node, exact parent Goal/Acceptance, ordered children/statuses, retained frontier/pointer/live action and actual public stable-ID lookup.', result=json.dumps(review.report(False), sort_keys=True)),
    falsify=dict(status='checked', hypothesis='A changed parent obligation, lost old node, prematurely completed child, wrong frontier or dirty pointer could pass.', oracle='Independent line-state node and clean-base Git comparison against retained plan images and actual public lookup.', red_control='Five changed Goal/Acceptance/future-status/frontier/clean-pointer controls reject at their named assertions.'), durability=gap),
    dict(name='post-qualified-capacity-outgoing-estimate', statement='Actual committedb91855c9 estimates17582401 non-thin bytes/six ahead versus cached published3e04, excluding this plan.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range with actual producer/ref/config/command/logical-object metadata; later invocation measures a new epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification remains30. Raw diagnostic pack stays ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
