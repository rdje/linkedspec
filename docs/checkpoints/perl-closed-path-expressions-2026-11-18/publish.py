"""Publish the qualified closed-expression slice and next root owner once."""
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
HEAD = 'b248ad01041bd09dd2bd777850b4b6a4bc14acf0'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1'
OWNER, NEXT = PARENT + '.1', PARENT + '.2'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
DOCS = [Path(name) for name in ('MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md',
        'ROADMAP_V2.md', 'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl')] + [PART, BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'publication-before.tar.gz').exists(), 'one-shot publication'
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'REVIEW.md', BASE / 'review.py', BASE / 'historical-stdout.gz',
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
assert results['historical']['evidence_controls'] == results['current']['evidence_controls']


def nodes(text):
    starts = list(re.finditer(r'^- ID: `([^`]+)`\n', text, re.M))
    return {match[1]: text[match.start(): starts[index + 1].start() if index + 1 < len(starts) else len(text)]
            for index, match in enumerate(starts)}


old = nodes(subprocess.check_output(['git', 'show', HEAD + ':' + str(PART)], text=True))
text = PART.read_text()
current = nodes(text)
assert list(current) == list(old), 'complete old ID order'
for key, body in old.items():
    if key != OWNER:
        assert current[key] == body, 'other task bodies'
for field in ('Goal', 'Acceptance'):
    assert re.findall(r'^  ' + field + r': .*$', current[OWNER], re.M) == re.findall(r'^  ' + field + r': .*$', old[OWNER], re.M), 'owner contract'
start, end = text.index('- ID: `' + OWNER + '`'), text.index('\n- ID:', text.index('- ID: `' + OWNER + '`') + 1)
node = text[start:end]
assert 'Status: `active`' in node and 'Status: `pending`' in current[NEXT]
node = node.replace('Status: `active`', 'Status: `completed`')
node += '  Outcome: Exact159/IO322/open192;closed direct34(input32/output2),52 unbound spelling candidates/one closed initializer/no corpus constructor request. Conditional targets33 equal earlier32+baseline bytes/modes;12 specimens/source RED/11 controls/current pass. Evidence: docs/checkpoints/perl-closed-path-expressions-2026-11-18/REVIEW.md.\n'
PART.write_text(text[:start] + node + text[end:])
summary = 'Preserve159 sources/322 IO/open192. Closed direct34(input32/output2),52 unbound initializer candidates/one closed/no corpus constructor request;33 conditional targets equal earlier32+baseline bytes/modes. Twelve inert specimens, actual source RED and11 evidence controls/current pass. No new fixture coverage or binding/root/native/registration admission.'
action = 'Activate ' + NEXT + ': qualify source root/declaration/scope anchors, writes/shadowing/phase/caller conditions and finite conditional target candidates; preserve every source/site and unresolved form.'
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Closed source expressions/conditional targets verified; root/scope next, all broader semantic/native/registration and guard owners open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November18 current PNT frontier:.*$', 'November18 current PNT frontier: Published checkpoint3e04f083 retained. Direct-open structure0 and closed expressions/conditional targets1 are focused-verified. Root/scope2 and reconciliation3 remain before helper/caller paths; legacy8, guards39/41 and broader semantic/native/registration admission stay open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Closed source expressions/conditional targets verified; root/scope next. Legacy8, guards39/41 and full semantic/native/registration admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — exact159/322;closed34/candidates52/conditional targets33 equal earlier32+baseline;12 specimens/11 controls.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: closed expressions/conditional targets verified; root/scope next, all broader admission owners open. '
path.write_text(text.replace(rows[0], '|'.join(cells), 1))
for name, title in [('CHANGES.md', 'qualify closed path expressions and historical target identities'), ('DEVELOPMENT_NOTES.md', 'keep closed source expressions separate from variable bindings')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-18 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: closed source expressions/conditional targets verified; root/scope qualification next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — closed34/candidates52/conditional targets33;12 specimens/source RED/11 controls; all binding/root admission open.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean closed-expression activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — closed source expressions and conditional target files.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + str(PART) + '.\n' +
    '- run_state: PNT; continue after each clean commit unless the director pauses.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; readonly review.py, optional --current. Exact159/322/open192;closed34(input32/output2),52 unbound candidates/one closed initializer/33 historical targets;12 specimens/11 controls/source RED.\n' +
    '- limits: No new fixture coverage. All variable bindings/root/phase/callee/application-value/reached-IO/native/registration admission remain open. Root2/direct reconciliation3/helper paths and broader3.2/4.2/SESSION5 remain.\n' +
    '- publication: Checkpoint3e04f083 published. Postb248 actual59065784 non-thin bytes/nine ahead versus cached3e04 excludes this slice; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- continuity: Legacy8 and guards39/41 remain scheduled. Only this repository writable; submodules black boxes. Same-volume/shared24GB, one intensive job/conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
text = BOOK.read_text()
marker = '\nFor this bounded source shape, an unrelated literal declaration'
assert text.count(marker) == 1
paragraph = '''
Closed source expressions still need separate binding and root evidence. The bounded expression pass preserves159 sources/322 IO sites/192 opens and models restricted ASCII quotes, grouping, concatenation and public `File::Spec->catfile/catdir` with closed scalar arguments. For example, these spellings name the same conditional repository file under the recorded public constructor on Darwin:

```perl
use File::Spec ();
my $concatenated = 'tests/' . ('fixtures/' . 'nested_handler_error.json');
my $constructed = File::Spec->catfile('tests', 'fixtures', 'nested_handler_error.json');
```

The actual corpus has34 closed direct source expressions:32 inputs and two outputs. Among52 same-source initializer-spelling candidates, only one is closed; every variable binding remains unqualified. No corpus constructor request is closed under this bounded model. The33 conditional target files exactly match the earlier32 literal inputs plus one historical baseline, including bytes and modes. Twelve inert specimens, an actual changed-source RED and eleven evidence corruptions pass. This strengthens the existing source qualification without adding fixture coverage or proving a successful application run.

`File::Spec->catfile($repo_root, 'tests', 'cases.json')` still needs root/scope/phase qualification. Matching a scalar name elsewhere in the file does not resolve that binding. Output paths supply no input-body credit, and every relative lookup retains its repository-working-directory assumption. Bare-open `||`, interpolation, escapes, unknown roots, expanded lists and nested constructors remain unqualified. No inspected program/helper executes during these source checks; the separate public constructor probe does execute the recorded File::Spec API.
'''
BOOK.write_text(text.replace(marker, paragraph + marker, 1))
Path('docs/knowledge/perl-closed-path-expression-boundaries.md').write_text('''---
id: perl-closed-path-expression-boundaries
title: Closed Perl source expressions retain historical targets without binding credit
answers:
  - "where are closed Perl literal concatenation and constructor path expressions qualified"
  - "do the33 conditional Perl targets add new fixture coverage"
  - "does a closed initializer resolve its same-source scalar binding"
date: 2026-11-18
status: focused source model; root scope semantic native and registration admission open
tags: [perl, ppi, paths, constructors, fixtures, provenance]
evidence: "''' + OWNER + '; ' + str(BASE / 'REVIEW.md') + '''"
reverify: "bash tools/run_python_project_data.sh ''' + str(BASE / 'review.py') + '''"
---

All159 sources/322 IO/open192 remain exact. Bounded closed expressions34 comprise32 input and two output spellings. All52 same-source initializer candidates stay unbound; one expression is closed and no corpus constructor request is closed under this model. The33 conditional targets exactly equal the earlier32 literal files plus one historical baseline, including bytes/modes. No new fixture coverage or application-runtime result follows.

Twelve authored inert specimens use actual PPI and public File::Spec probes (recorded Darwin/Perl v5.34.1/File::Spec3.80). Real changed-source RED at native exits0, original-source leaf checks and eleven evidence controls pass. Bare-open boolean truncation cannot gain closed-path credit. Relative lookup assumes repository CWD; root2 must qualify it. Unknown/interpolated/escaped/list-expanded/nested-constructor forms remain unqualified. All binding/scope/phase/callee/reached-IO, broader3.2/native4.2/SESSION5 and registration owners remain open. Default recovery is historical; optional --current checks159 sources/33 targets.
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
assert run('public-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT]) == PART.read_bytes(), 'exact public next owner'
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261118T004933.978015Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-direct-structure-commit.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Owned producer/model/oracle/specimen/probe/wrapper/source/result inputs are frozen before their logical semantic uses; actual child requests/commands/exits/full channels and conditional target bytes/Git identities survive. Recovery binds its reader and earlier target metadata. Outer capture and preceding normal/monitor copies occur after use. Complete Perl/PPI/Python/File::Spec/library/toolchain/cache/OS/environment, physical/per-read/outer-first-use and source-origin custody remains4.2/SESSION5; no application program/helper executes.')
claims = [dict(name='closed-expression-source-model-and-conditional-targets', statement=summary,
    scope='Fixed159-source/322-site epoch, all192 open records and52 same-source scalar-spelling candidates. Closed source expressions are conditional models; all variable bindings/root/scope/phase/callee/reached-IO remain unqualified. Targets exactly match historical32+baseline; no additional fixture coverage.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Each source/site identity and source expression/candidate, native specimen/constructor input-output, all33 target bodies/modes and the exact earlier target union.', result=json.dumps(results['historical'], sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Lost IO or declaration candidates, promoted bindings/output files, truncated boolean operands, wrong constructor outputs or altered target bytes/modes could pass.', oracle='Independent authored source expectations and original-source leaf checks; full inherited IO identities and earlier32+baseline target identities.', red_control='Actual changed-source constructor root rejects authored expectation at native PPI/constructor exits0. Eleven distinguishing evidence corruptions reject at named assertions.'), durability=gap),
    dict(name='post-structure-outgoing-estimate', statement='Committed b248ad010 estimates59065784 non-thin bytes/nine ahead versus cached published3e04, excluding this slice.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range and actual producer/ref/config/command/logical-object metadata; future calls measure another epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Independent actual-file pack falsification remains30; raw diagnostic pack stays ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(dict(result='PASS', owner=OWNER, next_owner=NEXT, focused_result=results['historical']), sort_keys=True))
