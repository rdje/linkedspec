"""Publish the verified data epoch and owned dependency-field intake once."""
import gzip
import json
import os
from pathlib import Path
import re
import shutil
import tarfile

ROOT = Path.cwd().resolve()
BASE = Path(__file__).resolve().parent.relative_to(ROOT)
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.38'
NEXT = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.1'
HEAD = '14faadc4af41ef84216ebe7001a1eb68c3ce06da'
PART = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
CLAIM = Path('docs/claims') / (OWNER + '.json')
assert not CLAIM.exists()
assert not (BASE / 'publication-before.tar.gz').exists()
reviews = json.loads((BASE / 'reviews.json').read_text())
assert all(value['result'] == 'PASS' for value in reviews.values())
result = json.loads((BASE / 'epoch-result.json').read_text())
assert result['renewed_bytes'] == 6521
names = ['CHANGES.md', 'DEVELOPMENT_NOTES.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'MEMORY.md',
         'ROADMAP.md', 'ROADMAP_V2.md', 'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md',
         str(PART), str(BOOK)]
with tarfile.open(BASE / 'publication-before.tar.gz', 'x:gz') as archive:
    for path in [Path(__file__).relative_to(ROOT), *(Path(name) for name in names)]:
        archive.add(path, arcname=str(path), recursive=False)
bindings = []
for path in sorted(Path('docs/claims').glob('*.json')):
    for claim in json.loads(path.read_bytes())['claims']:
        leg = claim['durability']
        for item in leg.get('inputs', []):
            if item['path'] in names or item['path'] == 'docs/tasks/MDBOOK-VARIANT-AGNOSTIC.md':
                assert leg.get('mode') == 'historical', (path, claim['name'], item['path'])
                bindings.append(dict(record=str(path), claim=claim['name'], input=item,
                                     mode=leg['mode'], revision=leg['revision']))
(BASE / 'publication-bindings.json').write_text(json.dumps(dict(
    timing='After owned activation/qualification/data epoch, before this book/live-doc publication; no retrospective timing credit.',
    historical_bindings=bindings), indent=2, sort_keys=True) + '\n')
telemetry = json.loads(Path('.linkedspec-data/publication-outcome-post-size.stdout').read_text())
assert telemetry['head'] == HEAD and telemetry['estimated_non_thin_pack_bytes'] == 7490489
monitor = Path(telemetry['evidence'])
(BASE / 'monitor').mkdir()
for path in sorted(monitor.iterdir()):
    if path.name == 'outgoing-estimate.pack':
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, BASE / 'monitor' / path.name)
(BASE / 'monitor-outer.stdout').write_bytes(Path('.linkedspec-data/publication-outcome-post-size.stdout').read_bytes())
(BASE / 'monitor-outer.stderr').write_bytes(Path('.linkedspec-data/publication-outcome-post-size.stderr').read_bytes())
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason=(
    'Actual project producer bodies/modes, retained source revisions/blobs, before-images, all declared epoch manifests/current target inputs, native commands/full channels and readonly controls are retained. '
    'Full external Python/Git/library/cache/toolchain/OS/inherited-environment/physical/outer-first-use/per-read/source-origin closure remains4.2/SESSION5. '
    'Monitor metadata is copied after use; raw diagnostic pack stays ignored and independent actual-file falsification remains30. No fresh book audit, runtime/parity or native admission.'))
claims = [dict(
    name='closed-book-task-narrative-epoch',
    statement='The existing data interface preserves8 ordered IDs/all CORE fields, two complete unselected bodies, prefix and the entire18599-byte frontier/tail. Six closed narratives gain exact source pointers;31804 becomes25283 bytes, renewing6521. All nine public source/node queries and ten independent preservation controls pass.',
    scope='Only MDBOOK-VARIANT-AGNOSTIC task data at retained14faadc4 and this epoch. Original June book observations stay historical; no fresh variant audit, behavior, physical reclamation or upload-size claim.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review.py'),
                  granularity='Whole original source, every ordered ID/CORE field, both complete unselected bodies, every selected pointer, exact prefix/full tail/mode and each actual public query.',
                  result=json.dumps(reviews['review'], sort_keys=True)),
    falsify=dict(status='checked', hypothesis='A lost/changed ID, contract, unselected body, frontier, source identity/mode, selected pointer or selection could be accepted.',
                 oracle='Independent line-state reconstruction and retained Git source versus actual public writer/query observations; no production parser is imported by readonly recovery.',
                 red_control='Ten reason-sensitive source-hash, source-blob, mode, tail, changed/duplicate Goal, pointer, unselected-body, manifest-selection and duplicate-ID controls reject.'),
    durability=dict(gap)), dict(
    name='legacy-dependency-field-projection-intake',
    statement='Actual retained REPO-ROOT-PATH-PORTABILITY.1.1 loses Depends on during the pure closed-node projection and returns observed RED1. Changing only that field spelling to canonical Dependencies yields GREEN0 and preserves it. The actual source remains unchanged; this candidate is excluded and shared guard repair is owned by39.',
    scope='One original closed node and one field-spelling control at retained tool/source bytes. This is a pending guard defect/intake, not a completed shared repair or an exhaustive alias policy. Current38 selects a different source with only Verification commentary outside CORE.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh ' + str(BASE / 'review_dependency.py'),
                  granularity='Exact original/canonical input and actual rendered output, source Git identity, actual exits/full channels and the one changed spelling.',
                  result=json.dumps(reviews['review-dependency'], sort_keys=True)),
    falsify=dict(status='checked', hypothesis='The legacy dependency declaration survives projection, or its absence reflects an unrelated invalid invocation.',
                 oracle='Actual native compact_epoch output versus the original declaration; the single-spelling canonical control distinguishes field selection from unrelated failure.',
                 red_control='The original preservation assertion actually exits1 with dependency contract removed; the canonical-only spelling control exits0 with the declaration retained.'),
    durability=dict(gap)), dict(
    name='postpublication-outgoing-estimate',
    statement='The actual post-leaf monitor estimates7490489 non-thin bytes for committed14faadc4 against cached published3e04f083.',
    scope='Historical actual monitor invocation only; uncommitted work excluded. Current refs later advance, so its writer is not a replay command for this old result. No fresh remote, negotiated wire/server or future-size claim.',
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py',
                  granularity='Actual dated committed/cached-origin serialized range, with original producer/config/ref/object metadata and command/channels retained.',
                  result=json.dumps(telemetry, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30',
                 reason='Stream/stat/footer/empty-range metadata remains retained; this data slice does not run complete independent actual-file falsification. Raw pack stays on this repository volume outside Git.'),
    durability=dict(gap))]
CLAIM.write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
text = PART.read_text()
start = text.index('- ID: `' + OWNER + '`\n')
end = text.index('\n- ID:', start + 1)
node = text[start:end].replace('Status: `active`', 'Status: `completed`', 1)
node = re.sub(r'(?m)^  Progress:.*\n?', '', node)
node += '  Outcome: MDBOOK8 IDs/all CORE/two bodies/full18599-byte tail preserved;6 pointers renew6521 bytes. Native0/nine public queries/readonly10 controls/current target check pass. Alias RED/control GREEN is owned39. Evidence: docs/checkpoints/task-headroom-closed-2026-11-17/REVIEW.md.\n'
PART.write_text(text[:start] + node + text[end:])
summary = ('Existing MDBOOK-VARIANT-AGNOSTIC epoch preserves8 IDs/all CORE/two complete bodies/full18599-byte tail; '
           'six pointers renew6521 current-text bytes. All nine public queries, independent ten-control recovery and current target/manifest check pass. '
           'The actual legacy dependency alias RED/canonical GREEN is excluded here and owned by pending39; no shared tool, cap, runtime or original book-proof change.')
action = 'Activate ' + NEXT + ': qualify nonadjacent fixed literal declarations across the retained159-source cohort; keep other helper/generated/native/registration owners open.'
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
text, count = re.subn(r'(?m)^\| 1 \| `' + re.escape(OWNER) + r'`.*$',
                     '| 1 | `' + NEXT + '` | `pending` | Capacity38 is focused-verified; resume original nonadjacent literal qualification. Legacy dependency guard39 remains scheduled. |', path.read_text())
assert count == 1
path.write_text(text)
for name in ('ROADMAP.md', 'ROADMAP_V2.md'):
    path = Path(name)
    text, count = re.subn(r'(?m)^November17 current PNT frontier:.*$',
                         'November17 current PNT frontier: Published checkpoint3e04f083/outcome14faadc4 retained. Capacity38 is focused-verified through the existing MDBOOK narrative epoch; original nonadjacent source work resumes. Legacy dependency guard39 is scheduled before affected epochs; discovery/registration/native admission stays open.', path.read_text(), count=1)
    assert count == 1
    path.write_text(text)
path = Path('docs/TASK_TREE.md')
text = path.read_text()
text = re.sub(r'(?m)^Current frontier:.*$', 'Current frontier: Capacity38 focused-verified; original nonadjacent source qualification resumes. Published checkpoint retained; guard39 and full discovery/registration/native admission stay open.', text, count=1)
text = re.sub(r'(?m)^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — exact MDBOOK narrative epoch/public queries/preservation; legacy field-loss intake is owned39.', text, count=1)
text = re.sub(r'(?m)^(\| `TYPE-REFERENCE-BOOK` \|[^\n]*?\| `\.spec documentation / complete type and fluent reference` \| ).*?( \| \[docs/tasks/TYPE-REFERENCE-BOOK.md\].*)$',
              lambda match: match[1] + 'PNT: capacity38 verified; original source work resumes, guard39 and admission open.' + match[2], text)
path.write_text(text)
for name, title in [('CHANGES.md', 'renew closed book-task narrative capacity'),
                    ('DEVELOPMENT_NOTES.md', 'qualify exact epoch fields and own legacy dependency loss')]:
    path = Path(name)
    text = path.read_text()
    offset = text.index('\n## ')
    path.write_text(text[:offset] + '\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + summary +
                    ' Larger source proposals and the actual failed legacy-field preservation probe remain intact; current writer uses only qualified canonical contract fields. '
                    'Guard39 is P2 after agreed coverage, earlier before any epoch needing that legacy dependency spelling. Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + text[offset:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
for heading, body in {'Current Activity': 'PNT: original nonadjacent source qualification after verified publication and capacity renewal.',
                      'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    text, count = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda match: match[1] + body + '\n', text, count=1, flags=re.S)
    assert count == 1
start, end = text.index('## Recent Completions\n'), text.index('\n## History')
recent = [line for line in text[start:end].splitlines() if line.startswith('- ')]
path.write_text(text[:start] + '## Recent Completions\n\n- ' + OWNER + ' — exact MDBOOK epoch renews6521 text bytes; alias guard39 owned; original source next.\n' + '\n'.join(recent[:15]) + '\n\n' + text[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean publication-outcome activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — qualified MDBOOK task-narrative epoch.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.\n' +
    '- run_state: PNT; original source work resumes after this clean capacity handoff.\n' +
    '- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- blockers: No user decision required. Legacy Depends on loss is owned39/P2 before affected epochs; current38 excluded that input.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; default review.py is historical, --current checks the frozen target/manifest; review_dependency.py recovers actual RED1/GREEN0.\n' +
    '- publication: Checkpoint3e04f083 is published; outcome14faadc4 is committed. New focused records do not inherit its receipt; actual future pushes need exact canonical proof.\n' +
    '- limits: No new book audit/runtime/parity/physical reclamation or native admission. Source/helper/generated/registration/native4.2/SESSION5 and independent pack30 stay open.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB, conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
text = BOOK.read_text()
anchor = '\n\n## Public book\n'
assert text.count(anchor) == 1
addition = '''

The later book-framing task epoch preserves all eight IDs and canonical contract
fields, two complete unselected bodies and the full 18,599-byte frontier/tail.
Six closed narratives gain source pointers; 31,804 becomes 25,283 current-text
bytes. All nine source/node queries and ten independent corruption controls pass.
Recover the dated source with:

```bash
bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree MDBOOK-VARIANT-AGNOSTIC --epoch TYPE-REFERENCE-BOOK.1.2.23.4.38 --all
```

Original chapter counts and audit dates remain historical. This renews task text
under the existing limits; it supplies no new book audit or runtime admission.
Candidate qualification must also inspect contract labels: the current projection
keeps its canonical field set. An actual older `Depends on` declaration disappears,
while the canonical `Dependencies` control survives. Capacity38 excludes that
input; shared guard repair is owned by39 before any epoch needing the legacy
spelling. The retained diagnostic does not claim that repair is implemented.
'''
BOOK.write_text(text.replace(anchor, addition + anchor, 1))
print(summary)
