"""Publish the completed structural slice and its bounded next steps once."""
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
HEAD = '7f7f263e0efa3002e266f27fe70e709c298c263e'
PARENT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1'
OWNER = PARENT + '.0'
NEXT = PARENT + '.1'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
DOCS = [Path(name) for name in ('MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md',
        'ROADMAP_V2.md', 'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', 'docs/tasks/TYPE-REFERENCE-BOOK.index.jsonl')] + [PART, BOOK]
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
assert not (BASE / 'publication-before.tar.gz').exists(), 'one-shot publisher'
paths = [Path(__file__).relative_to(Path.cwd()), BASE / 'REVIEW.md', BASE / 'review.py'] + DOCS
identities = {}
with tarfile.open(BASE / 'publication-before.tar.gz', 'x:gz') as archive:
    for path in paths:
        body = path.read_bytes()
        identities[str(path)] = dict(bytes=len(body), sha256=hashlib.sha256(body).hexdigest(), mode=stat.S_IMODE(path.stat().st_mode))
        archive.add(path, arcname=str(path), recursive=False)
(BASE / 'publication-before-identities.json').write_text(json.dumps(identities, indent=2, sort_keys=True) + '\n')
import review
result = review.report(False)


def node_map(text):
    starts = list(re.finditer(r'^- ID: `([^`]+)`\n', text, re.M))
    return {match[1]: text[match.start(): starts[index + 1].start() if index + 1 < len(starts) else len(text)]
            for index, match in enumerate(starts)}


old = node_map(subprocess.check_output(['git', 'show', HEAD + ':' + str(PART)], text=True))
text = PART.read_text()
current = node_map(text)
children = [PARENT + '.' + str(number) for number in range(4)]
assert [key for key in current if key not in children] == list(old), 'old ID order'
for key, body in old.items():
    if key != PARENT:
        assert current[key] == body, 'old task body'
for field in ('Goal', 'Acceptance'):
    pattern = r'^  ' + field + r': .*?$'
    assert re.findall(pattern, old[PARENT], re.M) == re.findall(pattern, current[PARENT], re.M), 'parent contract'
assert all('Status: `pending`' in current[key] for key in children[1:])
start = text.index('- ID: `' + OWNER + '`')
end = text.index('\n- ID:', start + 1)
node = text[start:end]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node += '  Outcome: 159/IO322/fullStmt322/operand192/Variable-family10128;88579 source spans/eight specimens/source RED/ten corruptions/current159 PASS. Original count refusal and qualified companion retained. Evidence: docs/checkpoints/perl-direct-paths-2026-11-18/REVIEW.md.\n'
PART.write_text(text[:start] + node + text[end:])
summary = 'Preserve all159 sources/322 inherited IO and helper fields. Add full322 statement trees/192 bounded operands/10128 Variable-family nodes;88579 leaf spans/eight authored specimens/changed-source RED/ten corruptions pass. Refine direct-open work into structure0/closed expressions1/root qualification2/reconciliation3. No finite path or native/semantic admission.'
action = 'Activate ' + NEXT + ': qualify closed literal/concatenation/public-constructor source expressions and retained target bytes/modes; preserve root/phase/alias conditions and every inherited source/site.'
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Structural source slice verified; closed expression targets next. Root/scope, semantic/native and guard39/41 owners remain open. |', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('ROADMAP_V2.md')
text, count = re.subn(r'^November18 current PNT frontier:.*$', 'November18 current PNT frontier: Published checkpoint3e04f083 retained. Direct-open structural inventory0 is focused-verified; closed expressions/targets1, root/scope2 and reconciliation3 remain before helper/caller paths. Legacy8, guards39/41 and broader semantic/native/registration admission stay open.', path.read_text(), count=1, flags=re.M)
assert count == 1
path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
for pattern, replacement in (
    (r'^Current frontier:.*$', 'Current frontier: Direct-open source structure verified; closed expression targets next. Root/scope, legacy8, guards39/41 and full semantic/native/registration admission remain open.'),
    (r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — inherited159/322 exact; full statement/operand/Variable-family structure and source controls verified.'),
):
    text, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    assert count == 1
rows = [line for line in text.splitlines() if line.startswith('| `TYPE-REFERENCE-BOOK` |')]
assert len(rows) == 1
cells = rows[0].split('|')
assert len(cells) == 7
cells[4] = ' PNT: direct-open structure verified; closed expressions next, root/scope and all broader admission owners open. '
path.write_text(text.replace(rows[0], '|'.join(cells), 1))
for name, title in [('CHANGES.md', 'qualify direct-open structural source data'), ('DEVELOPMENT_NOTES.md', 'separate Variable-family trees from standalone initializers')]:
    path = Path(name)
    text = path.read_text()
    start = text.index('\n## ')
    path.write_text(text[:start] + '\n## 2026-11-18 — ' + title + '\n\n' + OWNER + ': ' + summary + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[start:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, value in {'Current Activity': 'PNT: direct-open structural source qualification complete; closed expressions/targets next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + value + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — full322 statements/192 operands/10128 Variable-family nodes; source controls pass, finite paths remain.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean direct-open structural activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — direct-open structural source inventory.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + str(PART) + '.\n' +
    '- run_state: PNT; continue after each clean commit unless the director pauses.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; readonly review.py, optional --current. Original fields exact; full322 statements/192 operands/10128 Variable-family nodes;88579 spans/eight specimens/source RED/ten corruptions.\n' +
    '- limits: PPI Variable-family includes an inner argument statement; original count refusal and qualified companion survive. No finite path/value/callee/target/reached-IO or native/registration admission. Closed1/root2/reconciliation3 and broader3.2/4.2/SESSION5 remain open.\n' +
    '- publication: Checkpoint3e04f083 published. Actual post7f7 estimate44405651 non-thin bytes/eight ahead versus cached3e04 excludes this slice; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- continuity: Legacy8 and guards39/41 remain scheduled. Only this repository writable; submodules black boxes. Same-volume/shared24GB and conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
text = BOOK.read_text()
marker = '\nFor this bounded source shape, an unrelated literal declaration'
assert text.count(marker) == 1
paragraph = '''
Retain the complete source statement as well as a bounded open-operand projection. The direct-open structural pass keeps all 159 sources and 322 inherited IO/helper records, adds full statement trees for all 322 sites and operand trees for 192 opens, and retains 10,128 PPI Variable-family nodes with their containers and previous peers. Eight inert specimens, a real changed-source RED, 88,579 leaf source-span checks and ten evidence corruptions qualify this structure. Closed expressions, source roots and target bodies remain separate work.

PPI's Variable-family node count does not count standalone initializer statements. In `open(my $fh, '<', $path)`, PPI1.270 returns an inner Variable statement containing `my $fh, '<', $path` under the argument list. Keep that container and raw text before treating a node as `my $path = ...`. A controlled bare `open my $fh, '<', '0' || 'fallback.json';` also shows why the full statement matters: the inherited bounded operand view keeps the first quoted term while the full tree retains the operator and fallback. These are source views, with no evaluated argument or reached-read claim.
'''
BOOK.write_text(text.replace(marker, paragraph + marker, 1))
Path('docs/knowledge/perl-direct-open-source-structure.md').write_text('''---
id: perl-direct-open-source-structure
title: Full direct-open trees preserve argument-list Variable nodes and source boundaries
answers:
  - "where are the complete Perl direct-open source trees retained"
  - "does a PPI Variable-family count mean standalone initializer statements"
  - "why preserve a full open statement beside the bounded operand"
date: 2026-11-18
status: focused structural proof; closed expressions/root/target and semantic/native admission open
tags: [perl, ppi, source, io, provenance]
evidence: "''' + OWNER + '; ' + str(BASE / 'REVIEW.md') + '''"
reverify: "bash tools/run_python_project_data.sh ''' + str(BASE / 'review.py') + '''"
---

All159 original sources and322 IO/helper observations remain exact. Full322 statement trees,192 bounded operand trees and10128 PPI Variable-family nodes retain source/container/peer identity. Independent88579 leaf spans, eight inert specimens, real changed-source RED and ten evidence corruptions pass. Default recovery is historical; --current checks159 source bodies/modes/locality.

PPI1.270 includes the inner my-filehandle argument statement of a parenthesized open in the Variable family. The original expected2 count refuses actual3; a distinct qualified companion checks the exact argument-list container/text/location. It does not refresh old observations. Full statement trees also retain the controlled bare-open boolean operator/fallback beyond the inherited operand projection. Neither view proves evaluated argument/path values, actual callee, reached IO or target origins. Closed1/root2/reconciliation3 and broader3.2/native4.2/SESSION5 stay open.
''')


def run(label, argv):
    record = dict(argv=argv, cwd='.', started_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-command.json')).write_text(json.dumps(record, indent=2) + '\n')
    child = subprocess.run(argv, capture_output=True)
    for channel in ('stdout', 'stderr'):
        (BASE / (label + '-' + channel + '.gz')).write_bytes(gzip.compress(getattr(child, channel), mtime=0))
    record.update(exit=child.returncode, ended_utc=datetime.now(timezone.utc).isoformat())
    (BASE / (label + '-result.json')).write_text(json.dumps(record, indent=2) + '\n')
    assert child.returncode == 0 and not child.stderr, label + ' failed; actual channels retained'
    return child.stdout


run('index', ['perl', 'tools/update_task_tree_index.pl', '--tree', 'TYPE-REFERENCE-BOOK'])
query = run('public-query', ['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', NEXT])
assert query == PART.read_bytes(), 'public stable-ID owner'
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T234916.217656Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/task-capacity42-commit-retry.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producers, source requests/previous outputs/Git mode identities, structural/qualified/control inputs and separate native commands/full channels survive before their uses. The first outer oracle assertion was observed without separately captured full outer channels. Complete Perl/PPI/Python/library/cache/toolchain/OS/inherited environment, physical/outer-first-use/per-read/source-origin custody remains4.2/SESSION5. Selected monitor/preceding normal metadata is copied after use. No inspected program or helper executes.')
claims = [dict(name='direct-open-structural-source-inventory', statement=summary,
    scope='Fixed159-source structural population only; exact source views and PPI Variable-family nodes, not standalone initializer or evaluated-path counts. Parent requirements stay unchanged and remaining path work is explicitly owned.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'), granularity='Every current/historical source Git identity/mode, inherited site/helper field, new statement/operand/declaration source structure, native source controls and source spans.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Lost sources/sites, altered structural coordinates/container/peer/region/preview or unchanged-source assumptions could pass.', oracle='Independent authored source specimens and token-to-original-source spans, complete prior-field comparisons and exact retained Git bodies.', red_control='Actual constructor-root source edit rejects the authored expectation at native exits0; ten separate evidence corruptions reject. Original Variable-family count failure and exact list-container qualification are retained.'), durability=gap),
    dict(name='post-capacity-outgoing-estimate', statement='Actual committed7f7f263e estimates44405651 non-thin bytes/eight ahead versus cached published3e04, excluding this slice.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range and actual producer/ref/config/command/logical-object metadata; a future invocation measures another epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification stays30. Raw diagnostic pack remains ignored on this volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(dict(result='PASS', **{key: result[key] for key in ('documents', 'sites', 'full_statements', 'operand_trees', 'variable_family_nodes', 'checked_leaf_source_spans')}), sort_keys=True))
