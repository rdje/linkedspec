"""One-shot epoch closeout and owned unsafe-candidate intake."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import shutil
import stat
import tarfile

BASE=Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER='TYPE-REFERENCE-BOOK.1.2.23.4.40'
HEAD='10c48d48f8c24fb095e047b71f29f0819177ad74'
NEXT='TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2'
PART=Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
BOOK=Path('docs/linkedspec-book/src/development/documentation-workflow.md')
assert not (BASE/'publication-before.tar.gz').exists()
paths=[Path(__file__).resolve().relative_to(Path.cwd()),PART,BOOK]+[Path(p) for p in
    ('MEMORY.md','LIVE_ACHIEVEMENT_STATUS.md','CHANGES.md','DEVELOPMENT_NOTES.md','ROADMAP_V2.md','docs/TASK_TREE.md','docs/tasks/TYPE-REFERENCE-BOOK.md')]
with tarfile.open(BASE/'publication-before.tar.gz','x:gz') as packed:
    for path in paths:packed.add(path,arcname=str(path),recursive=False)
(BASE/'publication-identities.json').write_text(json.dumps({str(p):dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(),mode=stat.S_IMODE(p.stat().st_mode)) for p in paths},indent=2,sort_keys=True)+'\n')
import review_historical
result=review_historical.report(False)
summary='PHASE6-DOCUMENTATION epoch preserves9 ordered IDs/all CORE, one full unselected body, prefix and entire15683-byte frontier/tail. Eight commentary pointers reduce26685 to23730 bytes, renewing2955. All ten public queries, independent seven controls and current target/manifest check pass. MEDIUM projection loses two indented definitions; source unchanged, excluded and guard/history audit41 owned. Original May claims stay historical.'
action='Activate '+NEXT+': split direct-open, helper construction and finite caller paths safely before implementation; preserve all159 sources and current unqualified/phase/native owners.'
s=PART.read_text();a=s.index('- ID: `'+OWNER+'`');b=s.index('\n- ID:',a+1);node=s[a:b]
assert 'Status: `active`' in node
node=node.replace('Status: `active`','Status: `completed`')+'  Outcome: PHASE6 9 IDs/all CORE/root body/full15683 tail;8 pointers renew2955 bytes. Native0/ten queries/seven controls/current check pass. MEDIUM unchanged/excluded;41 owns nested loss. Evidence: docs/checkpoints/task-headroom-qualified-2026-11-17/REVIEW.md.\n'
s=s[:a]+node+s[b:]
a=s.index('- ID: `TYPE-REFERENCE-BOOK.1.2.23.4.41`');node=s[a:]
node+='  Reproduction/impact: Pure MEDIUM projection removes definitions .3.4.1/.3.4.4 while retaining parent references; column-zero nodes() omits indented children. Actual source unchanged. Evidence: qualification.json/nested-id-controls.json under task-headroom-qualified-2026-11-17.\n'
s=s[:a]+node
# Preserve the existing legacy-reconciliation goal; add encountered documentary symptoms.
a=s.index('- ID: `TYPE-REFERENCE-BOOK.8`');b=s.index('\n- ID:',a+1);node=s[a:b]
node=node.replace('exact related index/history projections and this owner.','`docs/tasks/MEDIUM-IMPACT.md`, `docs/tasks/PHASE6-DOCUMENTATION.md`, exact related index/history projections and this owner.')
node+='  Additional intake40: MEDIUM/PHASE6 done leaves retain pending Commit fields; MEDIUM primary-versus-side-channel statements conflict. Preserve dated values until relevant Git/verification audit; no runtime conclusion or backfill is claimed.\n'
s=s[:a]+node+s[b:];PART.write_text(s)
p=Path('docs/tasks/TYPE-REFERENCE-BOOK.md');s=p.read_text();s,n=re.subn(r'^\| 1 \|.*$',
    '| 1 | `'+NEXT+'` | `pending` | Capacity40 focused-verified; finite-path split resumes. Guard39/41 and broader admission remain open. |',s,count=1,flags=re.M);assert n==1;p.write_text(s)
p=Path('ROADMAP_V2.md');s=p.read_text();s,n=re.subn(r'^November17 current PNT frontier:.*$',
    'November17 current PNT frontier: Checkpoint3e04f083 published; source10c48d48 and capacity40 focused-verified. Safe PHASE6 epoch renews2955 text bytes; MEDIUM nested-definition loss is excluded/owned41. Finite-path decomposition resumes; legacy metadata8, guard39/41 and semantic/native/registration admission remain open.',s,count=1,flags=re.M);assert n==1;p.write_text(s)
p=Path('docs/TASK_TREE.md');s=p.read_text()
s,n=re.subn(r'^Current frontier:.*$','Current frontier: Capacity40 focused-verified; finite-path split resumes. Published checkpoint retained; guard39/41 and full semantic/native/registration admission stay open.',s,count=1,flags=re.M);assert n==1
s,n=re.subn(r'^Latest PNT slice:.*$','Latest PNT slice: '+OWNER+' — safe PHASE6 epoch preserves all contracts/source queries; unsafe MEDIUM projection is excluded/owned41.',s,count=1,flags=re.M);assert n==1
s=s.replace('PNT: helper source slice verified; finite target paths next, guard39 and admission open.','PNT: capacity40 verified; finite paths next, guard39/41 and admission open.');p.write_text(s)
for name,title,body in (
    ('CHANGES.md','renew qualified task capacity without nested contract loss',summary),
    ('DEVELOPMENT_NOTES.md','qualify every task definition before narrative extraction',summary+' Root-only ID inventories miss indented definitions. The pure MEDIUM projection and nested/flat distinguishing controls are retained; no MEDIUM migration occurs. Default historical reader uses retained after-images; optional current mode is separate. Legacy commit/status contradictions route to8 without changing old claims.')):
    p=Path(name);s=p.read_text();a=s.index('\n## ');p.write_text(s[:a]+'\n## 2026-11-17 — '+title+'\n\n'+OWNER+': '+body+' Evidence: `'+str(BASE/'REVIEW.md')+'`.\n'+s[a:])
p=Path('LIVE_ACHIEVEMENT_STATUS.md');s=p.read_text()
for heading,body in {'Current Activity':'PNT: qualified capacity renewed; finite-path split next.','Latest Completed Slice':OWNER+' — '+summary,'Next Action':action}.items():
    s,n=re.subn(r'(## '+heading+r'\n\n).*?(?=\n## )',lambda m:m[1]+body+'\n',s,count=1,flags=re.S);assert n==1
start,end=s.index('## Recent Completions\n'),s.index('\n## History');recent=[line for line in s[start:end].splitlines() if line.startswith('- ')]
p.write_text(s[:start]+'## Recent Completions\n\n- '+OWNER+' — PHASE6 9/8 pointers/ten queries/seven controls/2955 bytes; unsafe nested MEDIUM excluded,41 owns repair/audit.\n'+'\n'.join(recent[:15])+'\n\n'+s[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n'+
    '- activation_commit: `'+HEAD+'` — clean qualified-capacity activation; derive current HEAD from Git.\n'+
    '- latest_completed_leaf: `'+OWNER+'` — source-qualified PHASE6 narrative epoch.\n'+
    '- active_work_unit: `'+OWNER+'` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.\n'+
    '- run_state: PNT; continue after each clean commit.\n- next_action: '+action+'\n'+
    '- in_flight_uncommitted: none; no required background job.\n'+
    '- evidence: '+str(BASE/'REVIEW.md')+'; use readonly review_historical.py, optional --current. PHASE6 9 IDs/all CORE/root body/full15683 tail;8 pointers/2955 bytes/ten queries/seven controls.\n'+
    '- limits: Original May audit/tests remain historical; no runtime/parity/physical/native admission. MEDIUM is unchanged; pure projection loses .3.4.1/.3.4.4, guard/history audit41/P2 precedes affected epochs. Legacy contradictions8 and dependency guard39 remain scheduled.\n'+
    '- publication: Checkpoint3e04f083 published; source10c48d48 committed. Actual post10c estimate15579787 non-thin bytes/five ahead versus cached3e04 excludes40. Independent size30/native4.2/SESSION5 remain open; future push needs exact canonical proof.\n'+
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB, conservative workers. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
s=BOOK.read_text();marker='\nThe closed staged-parsing tree uses the same source-retaining interface:';assert s.count(marker)==1
paragraph='\nThe qualified Phase6 documentation epoch keeps nine ordered IDs and every CORE field, one complete unselected body and the15683-byte frontier/tail. Eight commentary pointers renew2955 current-text bytes, from26685 to23730; ten public source/node queries recover exact original bytes. Its May documentation audit and tests remain historical. Recover the complete source with `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree PHASE6-DOCUMENTATION --epoch TYPE-REFERENCE-BOOK.1.2.23.4.40 --all`.\n\nInventory indented task definitions as well as column-zero IDs before extracting narrative. A pure MEDIUM projection drops two indented child definitions while preserving their parent references; a flat control preserves the same declared IDs. That source remains unchanged and excluded. Guard/recovery repair and retained-epoch impact audit are owned by Task41. The current Phase6 source has only flat definitions and dated Verification commentary outside CORE. No finding here establishes that an earlier accepted epoch lost data; the impact audit remains open.\n'
BOOK.write_text(s.replace(marker,paragraph+marker,1))
command='bash tools/run_python_project_data.sh '+str(BASE/'review_historical.py')
for identifier,title,answers,text in (
    ('phase6-task-narrative-headroom','Qualified Phase6 narrative extraction preserves its original documentation record',
     ['where is the original Phase6 documentation task source','does the Phase6 epoch prove a new book audit'],
     'PHASE6-DOCUMENTATION keeps9 ordered IDs/all CORE, the full unselected root, exact prefix and15683-byte frontier/tail. Eight pointers reduce26685 to23730 bytes, renewing2955 text bytes; all ten public queries and seven preservation controls pass. Original May1007-test and documentation observations remain historical. Default recovery uses archived after-images; --current checks the dated target/manifest and excluded-source boundary. No runtime/parity/native/physical reclamation claim.'),
    ('task-epoch-indented-node-boundary','Task narrative projection must reject or retain indented node definitions',
     ['can a task narrative epoch drop indented child definitions','why was MEDIUM excluded from capacity renewal','who owns the indented task epoch guard and impact audit'],
     'The actual pure MEDIUM-IMPACT projection loses definitions MEDIUM-IMPACT.3.4.1 and MEDIUM-IMPACT.3.4.4. nodes() recognizes only column-zero definitions; compact_epoch keeps the recognized parent CORE fields while the indented child bodies are omitted. A nested controlled source is RED and its flat spelling is GREEN. The real source stays unchanged; no MEDIUM migration occurs. Task41 owns guard/recovery repair and an audit of retained epochs for lost contracts, P2 after feature coverage and before affected epochs. No past accepted loss is asserted by this intake. Current40 uses a separately qualified flat Phase6 source.')):
    header='---\nid: '+identifier+'\ntitle: '+title+'\nanswers:\n'+''.join('  - '+json.dumps(a)+'\n' for a in answers)
    header+='date: 2026-11-17\nstatus: focused data qualification; shared guard and impact audit41 pending\ntags: [tasks, archives, preservation, provenance]\n'
    header+='evidence: '+json.dumps(OWNER+'; '+str(BASE/'REVIEW.md'))+'\nreverify: '+json.dumps(command)+'\n---\n\n'
    Path('docs/knowledge/'+identifier+'.md').write_text(header+text+'\n')
for name,origin in (('activation-pressure-stdout.gz','.linkedspec-data/task-pressure-10c-report.json'),
    ('activation-pressure-stderr.gz','.linkedspec-data/task-pressure-10c-stderr.log'),
    ('preceding-normal.log.gz','.linkedspec-data/perl-read-helper-commit.log')):
    (BASE/name).write_bytes(gzip.compress(Path(origin).read_bytes(),mtime=0))
shutil.copy2('.linkedspec-data/task-pressure-10c-command.json',BASE/'activation-pressure-command.json')
telemetry=BASE/'telemetry';telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T202414.998608Z').iterdir():
    if path.name not in ('outgoing-estimate.pack','pack-stderr.log'):
        assert path.is_file() and not path.is_symlink();shutil.copy2(path,telemetry/path.name)
size=json.loads((telemetry/'result.json').read_bytes())
gap=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',reason='Project producers, selected before/after images, all declared epoch manifests/current targets, exact Git source and public native command channels survive. Pressure/monitor/preceding-hook metadata copied after use; full external Python/Perl/Git/library/cache/toolchain/OS/inherited environment/physical/outer-first-use/per-read/source-origin custody remains4.2/SESSION5. No fresh May audit/runtime/parity, physical reclamation or native admission.')
claims=[dict(name='qualified-phase6-task-epoch',statement=summary,scope='Only current task text capacity and exact retained Phase6 source/contracts/queries. May observations stay historical.',
    rederive=dict(status='checked',command=command,granularity='Every9 ordered ID/CORE, complete root body, prefix/full15683-byte tail, eight exact pointers, source Git/blob/body/mode and ten public queries.',result=json.dumps(result,sort_keys=True)),
    falsify=dict(status='checked',hypothesis='A lost/changed ID, contract, unselected body, tail, source identity, selection or pointer could pass.',oracle='Independent line-state contract recovery versus exact native after-image/Git source and public queries; every definition inventoried without indentation assumptions.',red_control='Seven source-hash/selection/tail/ID/Goal/pointer/unselected-body corruptions reject at their named assertions.'),durability=gap),
    dict(name='indented-node-projection-intake',statement='Pure MEDIUM projection drops two indented definitions; actual source stays unchanged. Nested source control is RED while flat spelling is GREEN. Guard/recovery and retained-epoch audit41 remain pending.',scope='One actual source projection and one distinguishing formatting control pair, with no MEDIUM target mutation or claim of past accepted loss.',
    rederive=dict(status='checked',command=command,granularity='Exact original/proposed MEDIUM definitions, both known lost IDs, nested/flat source and output, source unchanged snapshot and root code location.',result=json.dumps(result['nested_intake'],sort_keys=True)),
    falsify=dict(status='checked',hypothesis='Every declared task ID survives the existing projection, or the apparent loss is an unrelated invalid invocation.',oracle='Whitespace-tolerant ID-definition oracle versus native nodes()/compact_epoch outputs, with nested/flat controlled source differing only in node layout.',red_control='Actual MEDIUM .3.4.1/.3.4.4 are absent after projection; nested control loses its child while flat control preserves both. No actual source file is mutated.'),durability=gap),
    dict(name='activation-task-capacity-pressure',statement='Canonical clean10c report records12581668 task-collection bytes under12582912, leaving1244 before this activation.',scope='Dated clean committed snapshot only; this epoch and its continuity changes are excluded.',
    rederive=dict(status='checked',command='perl scripts/check_readme_routing_pressure.pl --report',granularity='Actual canonical task_evidence surface report and unchanged adopted aggregate contract; historical clean10c input tree remains recoverable through Git.',result='task_evidence files123/lines103966/bytes12581668; cap12582912; remaining1244'),
    falsify=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.18.2',reason='Canonical forty mutation classes pass, but this capacity slice does not supply independent full member-by-member reaggregation/falsification of the dated report. Broader routing/pressure admission remains18.2.'),durability=gap),
    dict(name='post-helper-source-outgoing-estimate',statement='Actual committed10c48d48 estimates15579787 non-thin bytes/five ahead against cached published3e04f083, excluding40.',scope=size['limits'],
    rederive=dict(status='checked',command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py',granularity='Dated committed/cached-origin range with original producer/ref/config/command/logical-object metadata; future invocation measures a new epoch.',result=json.dumps(size,sort_keys=True)),
    falsify=dict(status='gap',repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30',reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification remains30. Raw diagnostic pack stays ignored on this repository volume.'),durability=gap)]
Path('docs/claims/'+OWNER+'.json').write_text(json.dumps(dict(version=1,owner=OWNER,claims=claims),indent=2)+'\n')
print(json.dumps(result,sort_keys=True))
