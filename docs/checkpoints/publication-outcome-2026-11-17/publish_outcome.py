"""Publish the observed checkpoint handoff once; network writers stay retired."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tarfile

ROOT = Path.cwd().resolve()
SOURCE = Path(__file__).resolve().parent.relative_to(ROOT)
BASE = Path('docs/checkpoints/publication-outcome-2026-11-17')
HEAD = '3e04f0830abb0338542027d7bf2d2634c34596e7'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.30.2.1'
NEXT = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
SOURCE_LEAF = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
BOOK = 'docs/linkedspec-book/src/development/documentation-workflow.md'
CARD = 'docs/knowledge/publication-approximate-budget.md'
LINK_CARD = 'docs/knowledge/daily-artifact-log-archival-2026-11-12.md'
assert not (BASE / 'publication-before.tar.gz').exists()
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == HEAD
result = json.loads((SOURCE / 'publication-result.json').read_text())
assert result['result'] == 'PASS' and result['published_head'] == HEAD
assert result['hosted_runs'] == 0
review = (SOURCE / 'outcome-review.stdout').read_bytes()
assert json.loads(review)['result'] == 'PASS'
assert (SOURCE / 'outcome-review.stderr').read_bytes() == b''

def node(text, identity):
    start = text.index('- ID: `' + identity + '`\n')
    end = text.find('\n- ID:', start + 1)
    return text[start:end if end >= 0 else len(text)]

before_query = (SOURCE / 'parent-before.stdout').read_bytes()
assert (SOURCE / 'parent-before.stderr').read_bytes() == b''
parent_before = node(before_query.decode(), 'TYPE-REFERENCE-BOOK.1.2.23.4')
children_before = next(line for line in parent_before.splitlines() if line.startswith('  Children:'))
assert '`TYPE-REFERENCE-BOOK.1.2.23.4.37`' not in children_before
assert '- ID: `TYPE-REFERENCE-BOOK.1.2.23.4.37`\n' in before_query.decode()
with tarfile.open(BASE / 'publication-before.tar.gz', 'x:gz') as archive:
    for path in (Path(__file__).relative_to(ROOT), Path(PART), Path('tools/read_task_tree.pl'),
                 Path('tools/update_task_tree_index.pl')):
        archive.add(path, arcname=str(path), recursive=False)
names = [BOOK, CARD, LINK_CARD, 'MEMORY.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md',
         'LIVE_ACHIEVEMENT_STATUS.md', 'ROADMAP.md', 'ROADMAP_V2.md',
         'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md']
inputs = {}
for name in names:
    raw = subprocess.check_output(['git', 'ls-tree', '-z', HEAD, '--', name]).split(b'\0')[0]
    header, path = raw.split(b'\t', 1)
    mode, kind, blob = header.decode().split()
    assert kind == 'blob' and path.decode() == name
    body = subprocess.check_output(['git', 'cat-file', 'blob', blob])
    assert body == Path(name).read_bytes()
    inputs[name] = dict(revision=HEAD, blob=blob, mode=mode,
                        bytes=len(body), sha256=hashlib.sha256(body).hexdigest())
(BASE / 'publication-git-inputs.json').write_text(json.dumps(inputs, indent=2, sort_keys=True) + '\n')
bindings = []
for path in sorted(Path('docs/claims').glob('*.json')):
    for claim in json.loads(path.read_bytes())['claims']:
        leg = claim['durability']
        for item in leg.get('inputs', []):
            if item['path'] in names or item['path'] == PART:
                assert leg.get('mode') == 'historical', (path, claim['name'], item['path'])
                bindings.append(dict(record=str(path), claim=claim['name'], input=item,
                                     mode=leg['mode'], revision=leg['revision']))
(BASE / 'publication-bindings.json').write_text(json.dumps(bindings, indent=2, sort_keys=True) + '\n')
(BASE / 'review-first.stdout').write_bytes(review)
(BASE / 'review-first.stderr').write_bytes(b'')
(BASE / 'review-command.json').write_text(json.dumps(dict(
    argv=['bash', 'tools/run_python_project_data.sh', str(BASE / 'review.py')],
    cwd='.', exit=0, scope='Actual completed first readonly recovery; outer capture/input-origin gaps remain4.2/SESSION5.'), indent=2) + '\n')
for channel in ('stdout', 'stderr'):
    (BASE / ('parent-before.' + channel + '.gz')).write_bytes(
        gzip.compress((SOURCE / ('parent-before.' + channel)).read_bytes(), mtime=0))
(BASE / 'parent-before-command.json').write_text(json.dumps(dict(
    argv=['perl', 'tools/read_task_tree.pl', '--tree', 'TYPE-REFERENCE-BOOK', '--id', 'TYPE-REFERENCE-BOOK.1.2.23.4'],
    cwd='.', exit=0, scope='Actual pre-edit parent query; source retained by published Git and before-image, without retrospective outer-first-use credit.'), indent=2) + '\n')

text = Path(PART).read_text()
old = node(text, OWNER)
new = old.replace('Status: `pending`', 'Status: `completed`', 1)
new += ('  Verification tier: `focused`\n'
        '  Focused checks: Historical event recovery/six controls, selected parent routes, book/index/scope/memory/history/diff and normal hooks.\n'
        '  Canonical trigger: Next actual push; this outcome record does not inherit the published receipt.\n'
        '  Claim verification: `docs/claims/' + OWNER + '.json`\n'
        '  Tracking defect: Parent4 Children omitted existing37. Repair37/new38 once; public query and source-preservation proof in REVIEW.\n'
        '  Outcome: Published3e04f083 with canonical0/normal hooks and matching fresh Git/API/local refs; admission stays open. Evidence: docs/checkpoints/publication-outcome-2026-11-17/REVIEW.md.\n')
text = text.replace(old, new, 1)  # Own the routing repair before changing the parent.
identity = 'TYPE-REFERENCE-BOOK.1.2.23.4'
old = node(text, identity)
new = old.replace('`TYPE-REFERENCE-BOOK.1.2.23.4.36`;',
                  '`TYPE-REFERENCE-BOOK.1.2.23.4.36`, `TYPE-REFERENCE-BOOK.1.2.23.4.37`, `' + NEXT + '`;', 1)
assert old != new
text = text.replace(old, new, 1)
identity = 'TYPE-REFERENCE-BOOK.1.2.23.4.30.2'
old = node(text, identity)
text = text.replace(old, old.replace('Status: `active`', 'Status: `completed`', 1), 1)
text = text.replace('Status: `active` / director priority publication-size guard; bounded monitor30.1 focused-complete, publication30.2 pending',
                    'Status: `active` / checkpoint30.2 published; ongoing monitor and independent pack gaps remain', 1)
text = text.replace('Outcome: Preparation only; exact canonical receipt is required before landing. Push/outcome1 remains pending.',
                    'Outcome: Exact CI/normal hooks landed3e04f083; publication outcome is1.', 1)
old = node(text, SOURCE_LEAF)
new = old.replace('Status: `blocked`', 'Status: `pending`', 1)
new = re.sub(r'(?m)^  Blocker:.*$', '  Schedule: Resume after headroom38; checkpoint publication no longer blocks.', new)
text = text.replace(old, new, 1)
assert '- ID: `' + NEXT + '`\n' not in text
text += ('\n- ID: `' + NEXT + '`\n'
         '  Status: `pending`\n'
         '  Goal: Renew task collection headroom before original source work.\n'
         '  Acceptance: One existing lossless narrative data epoch; preserve all IDs/contracts/open bodies and source recovery. No cap/tool change; commit before source continuation.\n')
Path(PART).write_text(text)
summary = ('Published checkpoint3e04f083 after the exact default canonical gate and normal hooks. '
           'Fresh Git/API/local refs agree; hosted runs0 matches disabled CI. The local outgoing estimate '
           'was1499665864 bytes, not wire size. Historical event recovery and six controls pass; '
           'source discovery/registration/native admission and monitor gaps remain open.')
action = ('Activate ' + NEXT + ' and renew task narrative headroom through the existing ADR0139 data interface; '
          'then resume the original nonadjacent literal source leaf ' + SOURCE_LEAF + '.')
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'(?m)^\| 1 \| `' + re.escape(OWNER) + r'`.*$',
                     '| 1 | `' + NEXT + '` | `pending` | Published checkpoint verified; renew lossless task headroom, then original nonadjacent source work. |', path.read_text())
assert count == 1
path.write_text(text)
for name in ('ROADMAP.md', 'ROADMAP_V2.md'):
    path = Path(name)
    text, count = re.subn(r'(?m)^November17 current PNT frontier:.*$',
                         'November17 current PNT frontier: Checkpoint3e04f083 is published with exact default canonical proof, normal hooks and fresh Git/API/local equality. Renew task headroom38 before original nonadjacent source continuation; discovery/registration/native admission remains open.', path.read_text(), count=1)
    assert count == 1
    path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
text = re.sub(r'(?m)^Current frontier:.*$', 'Current frontier: Published checkpoint3e04f083 verified; renew lossless task headroom38, then original source work. Discovery/registration/native admission remains open.', text, count=1)
text = re.sub(r'(?m)^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — actual canonical receipt, normal push and fresh Git/API/local ref equality retained; ongoing admission is separate.', text, count=1)
text = re.sub(r'(?m)^(\| `TYPE-REFERENCE-BOOK` \|[^\n]*?\| `\.spec documentation / complete type and fluent reference` \| ).*?( \| \[docs/tasks/TYPE-REFERENCE-BOOK.md\].*)$',
              lambda match: match[1] + 'PNT: checkpoint published; headroom38 then original source work, with admission open.' + match[2], text)
path.write_text(text)
for name, title in [('CHANGES.md', 'publish the approximate-budget checkpoint'),
                    ('DEVELOPMENT_NOTES.md', 'retain exact publication proof and resume source work')]:
    path = Path(name)
    text = path.read_text()
    offset = text.index('\n## ')
    record = ('\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + summary +
              ' The parent manual list omitted37; this handoff repairs37/new38 using bounded public-query proof. '
              'This later focused record needs fresh canonical proof at its own next push. Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n')
    path.write_text(text[:offset] + record + text[offset:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, body in {'Current Activity': 'PNT resumes after verified publication; task headroom precedes source work.',
                      'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + body + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — canonical checkpoint3e04f083 published; fresh refs match, admission open.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean published checkpoint; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — actual checkpoint publication and retained outcome.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.\n' +
    '- run_state: PNT; publication priority satisfied.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- blockers: none requiring user input. Original source leaf is unblocked by publication and queued after task headroom.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; default review.py and review_links.py recover historical observations.\n' +
    '- publication: Canonical gate0/normal hooks/clean push; remote Git/API and local refs agreed on3e04f083 at2026-11-17T15:18:27.456175+00:00. Hosted runs0 is consistent with disabled CI.\n' +
    '- limits: This later focused record has no inherited receipt. Optional expanded matrices/source discovery/registration/native4.2/SESSION5/independent pack30 remain open. Estimate is not wire size.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume serial/shared24GB, conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
path = Path(BOOK)
text = path.read_text()
anchor = 'resume PNT afterward. Check fresh remote identity before transfer.\n'
assert text.count(anchor) == 1
path.write_text(text.replace(anchor, anchor + '\nFor example, checkpoint `3e04f083` published after the default canonical gate and\nnormal hooks using its exact receipt, at a local estimate of 1.49967 GB. Fresh\nGit and API reads agreed on `main`; the unfinished admission owners stayed open.\n', 1))
path = Path(CARD)
text = path.read_text().replace('status: director clarification received; canonical checkpoint publication next', 'status: director clarification received; dated checkpoint published')
text = text.replace('reverify: "Read the received clarification', 'evidence_update_2026_11_17: "Checkpoint3e04f083 published through exact default canonical proof and normal hooks; fresh Git/API/local refs agree. Dated proof: docs/checkpoints/publication-outcome-2026-11-17/REVIEW.md. Admission remains open."\nreverify: "Read the received clarification', 1)
text += '\nDated checkpoint3e04f083 is now published. Its actual receipt, normal push and\nfresh Git/API/local observations are retained in\n`docs/checkpoints/publication-outcome-2026-11-17/`. This is historical proof;\nfuture remote facts need fresh reads, and later commits need their own receipt.\n'
path.write_text(text)
path = Path(LINK_CARD)
text = path.read_text()
text = text.replace('reverify: "bash tools/project_data_run.sh env PYTHONPATH= python3 -P docs/checkpoints/artifact-review-2026-11-12/review.py"',
    'evidence_update_2026_11_17: "Publication outcome30.2.1 repairs the same finite routing omission for existing37/new38; actual queries and controls are retained in docs/checkpoints/publication-outcome-2026-11-17/."\nreverify:\n  - "bash tools/project_data_run.sh env PYTHONPATH= python3 -P docs/checkpoints/artifact-review-2026-11-12/review.py"\n  - "bash tools/run_python_project_data.sh docs/checkpoints/publication-outcome-2026-11-17/review_links.py"', 1)
text += '\nThe November17 publication handoff finds the same known data boundary: existing37\nwas absent from its manual parent list. Outcome30.2.1 repairs37/new38 once with\npublic-query and omission controls; no global hierarchy enforcement is inferred.\n'
path.write_text(text)
print(summary)
