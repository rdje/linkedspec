"""One-shot bounded helper/caller plan. Readonly recovery lives in review.py."""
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
HEAD = 'bb22b36e7497ae02f17838e3c67201598ae6b7b3'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2'
OWNER = PARENT + '.0'
NEXT = PARENT + '.1'
BOOK = 'docs/linkedspec-book/src/development/documentation-workflow.md'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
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
    (BASE / (label + '-identities.json')).write_text(json.dumps({str(p): identity(p) for p in paths}, indent=2, sort_keys=True) + '\n')


inputs = DOCS + ['COMMIT.md', 'tools/read_task_tree.pl', 'tools/update_task_tree_index.pl', 'tools/run_python_project_data.sh',
    'tools/project_data_run.sh', 'tools/project_data_env.sh', 'docs/checkpoints/perl-helper-path-plan-2026-11-17/REVIEW.md',
    'docs/checkpoints/perl-nonadjacent-literals-2026-11-17/REVIEW.md']
records = {}
for name in inputs:
    body = subprocess.check_output(['git', 'show', HEAD + ':' + name])
    records[name] = dict(revision=HEAD, blob=subprocess.check_output(['git', 'rev-parse', HEAD + ':' + name], text=True).strip(),
        bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(Path(name).stat().st_mode))
(BASE / 'git-inputs.json').write_text(json.dumps(records, indent=2, sort_keys=True) + '\n')
pack('before', sorted(BASE.glob('*.py')) + [BASE / 'git-inputs.json', Path(PART), Path('MEMORY.md')])
summary = 'Preserve the full helper/caller parent contract and all159 inherited sources. Ordered children own formal/open/call-site qualification, finite literal/root/File::Spec target paths, then reconciliation. All unmatched, library/process/generated, broader semantics and native/registration owners stay open; no new source classification or execution.'
action = 'Activate ' + NEXT + ': qualify owned file-read helper definitions, formal/open operands and direct caller sites across all159 sources; preserve anonymous/alias/namespace and unmatched forms.'
p = Path(PART)
s = p.read_text()
a = s.index('- ID: `' + OWNER + '`')
b = s.index('\n- ID:', a + 1)
node = s[a:b]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`') + '  Outcome: Parent/old nodes preserved; concrete formal1/path2/reconciliation3 owners. Evidence: docs/checkpoints/perl-helper-caller-plan-2026-11-17/REVIEW.md. No source/runtime/native admission.\n'
p.write_text(s[:a] + node + s[b:])
p = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
s = p.read_text()
s, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Helper/caller plan is focused-verified; qualify formals/call sites before finite paths. Native/registration and guard39 remain open. |', s, count=1, flags=re.M)
assert count == 1
p.write_text(s)
p = Path('ROADMAP_V2.md')
s = p.read_text()
s, count = re.subn(r'^November17 current PNT frontier:.*$', 'November17 current PNT frontier: Published checkpoint3e04f083/outcome14faadc4 and capacity38 retained. Nonadjacent source qualification is focused-verified. Helper/caller plan preserves all requirements; formal/call-site qualification precedes finite target paths and reconciliation. Broader semantics/native/registration and guard39 stay open.', s, count=1, flags=re.M)
assert count == 1
p.write_text(s)
p = Path('docs/TASK_TREE.md')
s = p.read_text()
s, n = re.subn(r'^Current frontier:.*$', 'Current frontier: Helper/caller plan focused-verified; formal/open/call-site qualification next. Published checkpoint retained; guard39 and full discovery/registration/native admission stay open.', s, count=1, flags=re.M)
assert n == 1
s, n = re.subn(r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — parent contract and all159 sources retained; formal/path/reconciliation slices own remaining helper work.', s, count=1, flags=re.M)
assert n == 1
s = s.replace('PNT: nonadjacent source slice focused-verified; helper/caller qualification next, guard39 and admission open.', 'PNT: helper/caller plan verified; formal/call-site qualification next, guard39 and admission open.')
p.write_text(s)
for name, title, text in (
    ('CHANGES.md', 'bound Perl helper/caller source qualification', summary),
    ('DEVELOPMENT_NOTES.md', 'separate helper formals from finite caller target paths', summary + ' Default plan recovery uses retained after-images and clean-base Git inputs; optional current mode is a separate pointer boundary. The earlier plan-reader drift is not repeated.')):
    p = Path(name)
    s = p.read_text()
    a = s.index('\n## ')
    p.write_text(s[:a] + '\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + text + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + s[a:])
p = Path('LIVE_ACHIEVEMENT_STATUS.md')
s = p.read_text()
for heading, text in {'Current Activity': 'PNT: helper/caller plan complete; formal/open/call-site source qualification next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    s, n = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda m: m[1] + text + '\n', s, count=1, flags=re.S)
    assert n == 1
start, end = s.index('## Recent Completions\n'), s.index('\n## History')
recent = [line for line in s[start:end].splitlines() if line.startswith('- ')]
p.write_text(s[:start] + '## Recent Completions\n\n- ' + OWNER + ' — preserved helper parent/all159; formal1/path2/reconciliation3 ordered; no source classification.\n' + '\n'.join(recent[:15]) + '\n\n' + s[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean helper/caller plan activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — bounded helper/caller plan.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + PART + '.\n' +
    '- run_state: PNT; continue after each clean commit.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; default review.py recovers retained plan images, optional --current tests that dated live boundary. Parent Goal/Acceptance and every old node remain.\n' +
    '- limits: Plan only; no new source classification, evaluated path, helper/test execution or graph/admission closure. Library/process3, generated3.1.2, broader3.2/native4.2/SESSION5 and guard39 remain owned.\n' +
    '- publication: Checkpoint3e04f083 published/outcome14faadc4 retained. Actual postbb22b36e estimate12755118 non-thin bytes/three ahead versus cached3e04f083 excludes this plan; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB, conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
p = Path(BOOK)
s = p.read_text()
marker = '\nA dated retention review can also reuse'
assert s.count(marker) == 1
text = '\nFor a file-read helper, qualify the definition, formal argument slot and open operand before resolving caller targets. A separate pass binds direct caller arguments and finite literal or root/File::Spec constructions to retained target bodies. Anonymous or aliased calls, namespace lookup, generated paths and output readbacks remain explicit until their own source and phase evidence exists. A declaration or caller argument alone does not prove a read happened.\n'
p.write_text(s.replace(marker, text + marker, 1))
argv = ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK']
r = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
(BASE / 'index-command.json').write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
for channel in ('stdout', 'stderr'):
    (BASE / ('index-' + channel + '.gz')).write_bytes(gzip.compress(getattr(r, channel), mtime=0))
(BASE / 'index-exit.txt').write_text(str(r.returncode) + '\n')
assert r.returncode == 0 and not r.stderr
pack('after-docs', [Path(name) for name in DOCS])
argv = ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT]
(BASE / 'public-query.json').write_text(json.dumps(dict(argv=argv, cwd='.'), indent=2) + '\n')
r = subprocess.run(argv, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
for channel in ('stdout', 'stderr'):
    (BASE / ('public-query-' + channel + '.gz')).write_bytes(gzip.compress(getattr(r, channel), mtime=0))
(BASE / 'public-query-exit.txt').write_text(str(r.returncode) + '\n')
assert r.returncode == 0 and not r.stderr
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T181340.641167Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-nonadjacent-commit.log').read_bytes(), mtime=0))
import review
result = review.report(True)
(BASE / 'plan-review.json').write_text(json.dumps(result, indent=2, sort_keys=True) + '\n')
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producer/before-images, retained after-docs and exact clean-base Git inputs/modes are retained; native public query and selected after-use monitor/preceding-hook metadata survive. Full external Python/Perl/Git/library/cache/toolchain/OS/inherited environment/physical/outer-first-use/per-read/source-origin custody remains4.2/SESSION5. No runtime/source classification or canonical admission.')
claims = [dict(name='bounded-helper-caller-plan-preservation', statement=summary, scope='Task contract and ordered source qualification obligations only; inherited source populations are reused, not remeasured.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Every old task node and ordered ID, exact parent Goal/Acceptance, all new children/statuses, retained frontier/pointer/live next action and actual public lookup.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='A changed parent obligation, lost old node, premature child completion, wrong frontier or dirty handoff pointer could pass.', oracle='Independent line-state node recovery versus clean bb22b36e Git source and actual retained after-images/public query.', red_control='Five separate parent-Goal/Acceptance, future-status, frontier and clean-pointer mutations reject their exact expected assertion.'), durability=gap),
    dict(name='post-nonadjacent-outgoing-estimate', statement='Actual committedbb22b36e monitor estimates12755118 non-thin bytes/three ahead versus cached published3e04f083, excluding this plan.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range with actual producer/ref/config/command/logical-object metadata; future invocation measures a new epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification remains30. Raw diagnostic pack stays ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
