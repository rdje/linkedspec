"""One-shot helper source publication. Never replay writers; use qualified recovery."""
import gzip
import hashlib
import json
from pathlib import Path
import re
import shutil
import stat
import tarfile

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
HEAD = '48daa024ba9b51ca45dec54499f3a377d34bfd3a'
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.1'
NEXT = OWNER[:-1] + '2'
PART = 'docs/tasks/TYPE-REFERENCE-BOOK.overview.md'
BOOK = 'docs/linkedspec-book/src/development/documentation-workflow.md'
DOCS = ['MEMORY.md', 'LIVE_ACHIEVEMENT_STATUS.md', 'CHANGES.md', 'DEVELOPMENT_NOTES.md', 'ROADMAP_V2.md',
    'docs/TASK_TREE.md', 'docs/tasks/TYPE-REFERENCE-BOOK.md', PART, BOOK]
assert not (BASE / 'publication-before.tar.gz').exists(), 'one-shot publication'
paths = [Path(p) for p in DOCS] + [Path(__file__).resolve().relative_to(Path.cwd())]
with tarfile.open(BASE / 'publication-before.tar.gz', 'x:gz') as packed:
    for path in paths:
        packed.add(path, arcname=str(path), recursive=False)
(BASE / 'publication-before-identities.json').write_text(json.dumps({str(p): dict(bytes=p.stat().st_size,
    sha256=hashlib.sha256(p.read_bytes()).hexdigest(), mode=stat.S_IMODE(p.stat().st_mode)) for p in paths}, indent=2, sort_keys=True) + '\n')
import review_qualified
result = review_qualified.report(False)
summary = 'Retained159 sources/322 IO sites:128 file-read source routes,83 named read-helper definitions,81 adjacent-formal and one direct-argument relation. All342 matching Words remain:83 declarations/14 keys/243 same-source named call forms/two without a bounded formal relation. Of243 caller relations,172 have a syntactically scalar prefix and71 remain missing/list-expansion unqualified. Twelve source specimens plus phase control, actual formal-swap RED, nine evidence controls/promotion RED and current159 pass. No evaluated path, callee, phase or runtime/admission closure.'
action = 'Activate ' + NEXT + ': resolve finite literal/root/File::Spec paths for direct opens and qualified helper caller groups, including constructed packet body; retain all unknown cardinality, namespace, alias and phase origins. Split before implementation if needed.'
p = Path(PART)
s = p.read_text()
a = s.index('- ID: `' + OWNER + '`')
b = s.index('\n- ID:', a + 1)
node = s[a:b]
assert 'Status: `active`' in node
node = node.replace('Status: `active`', 'Status: `completed`')
node = re.sub(r'^  Instrument issue \(owned now\):.*$', '  Instrument corrections (fixed): Native pos/null versus renamed location/opcode oracle; original source-head RED versus Scheduled isa-Sub/qualified-reader GREEN. Old sources/channels remain; no source-data/hash refresh. Details in Evidence.', node, flags=re.M)
node += '  Outcome: 159/IO322/read128/defs83/formal82/Words342/callForms243/scalar172/unqualified71;12 specimens+phase, source RED, nine controls/promotion RED/current159 PASS. Evidence: docs/checkpoints/perl-read-helper-sites-2026-11-17/REVIEW.md. Finite paths2 next; no native/semantic admission.\n'
p.write_text(s[:a] + node + s[b:])
p = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
s = p.read_text()
s, n = re.subn(r'^\| 1 \|.*$', '| 1 | `' + NEXT + '` | `pending` | Helper/formal/caller source forms focused-verified; finite target paths next. Broader semantics/native/registration and guard39 stay open. |', s, count=1, flags=re.M)
assert n == 1
p.write_text(s)
p = Path('ROADMAP_V2.md')
s = p.read_text()
s, n = re.subn(r'^November17 current PNT frontier:.*$', 'November17 current PNT frontier: Published checkpoint3e04f083/outcome14faadc4 and capacity38 retained. Helper/formal/caller source slice is focused-verified across all159; finite target paths follow. Unqualified cardinality/constructed packet/phase sources remain explicit. Broader semantics/native/registration and guard39 stay open.', s, count=1, flags=re.M)
assert n == 1
p.write_text(s)
p = Path('docs/TASK_TREE.md')
s = p.read_text()
s, n = re.subn(r'^Current frontier:.*$', 'Current frontier: Helper/formal/caller source forms focused-verified; finite target paths next. Published checkpoint retained; guard39 and full semantic/native/registration admission stay open.', s, count=1, flags=re.M)
assert n == 1
s, n = re.subn(r'^Latest PNT slice:.*$', 'Latest PNT slice: ' + OWNER + ' — full159/IO322,83 read definitions/82 formal routes/243 source call forms; unknowns preserved.', s, count=1, flags=re.M)
assert n == 1
old = 'PNT: helper/caller plan verified; formal/call-site qualification next, guard39 and admission open.'
assert s.count(old) == 1
p.write_text(s.replace(old, 'PNT: helper source slice verified; finite target paths next, guard39 and admission open.'))
for name, title, text in (
    ('CHANGES.md', 'qualify Perl read-helper formal and caller source forms', summary),
    ('DEVELOPMENT_NOTES.md', 'retain argument groups and phase-family boundaries', summary + ' Source groups do not establish evaluated arguments or dispatch. A native0 pos collision returned null locations; exact rename/opcode/source oracle repairs the extractor. Original reader wrongly required sub at every Sub-family source head; actual two BEGIN entries and a controlled Scheduled isa-Sub query qualify the reader, with original RED retained. Preliminary/direct-argument extension and every producer epoch remain distinct.')):
    p = Path(name)
    s = p.read_text()
    a = s.index('\n## ')
    p.write_text(s[:a] + '\n## 2026-11-17 — ' + title + '\n\n' + OWNER + ': ' + text + ' Evidence: `' + str(BASE / 'REVIEW.md') + '`.\n' + s[a:])
p = Path('LIVE_ACHIEVEMENT_STATUS.md')
s = p.read_text()
for heading, text in {'Current Activity': 'PNT: read-helper source relations qualified; finite target paths next.', 'Latest Completed Slice': OWNER + ' — ' + summary, 'Next Action': action}.items():
    s, n = re.subn(r'(## ' + heading + r'\n\n).*?(?=\n## )', lambda m: m[1] + text + '\n', s, count=1, flags=re.S)
    assert n == 1
start, end = s.index('## Recent Completions\n'), s.index('\n## History')
recent = [line for line in s[start:end].splitlines() if line.startswith('- ')]
p.write_text(s[:start] + '## Recent Completions\n\n- ' + OWNER + ' — full159/IO322/defs83/formal82/callForms243;12 specimens+phase/source RED/nine controls/current159; finite paths next.\n' + '\n'.join(recent[:15]) + '\n\n' + s[end:])
Path('MEMORY.md').write_text('# MEMORY\n\n' +
    '- activation_commit: `' + HEAD + '` — clean helper-site activation; derive current HEAD from Git.\n' +
    '- latest_completed_leaf: `' + OWNER + '` — bounded helper/formal/caller source qualification.\n' +
    '- active_work_unit: `' + OWNER + '` (completed); task_owner: ' + PART + '.\n' +
    '- run_state: PNT; continue after each clean commit.\n- next_action: ' + action + '\n' +
    '- in_flight_uncommitted: none; no required background job.\n' +
    '- evidence: ' + str(BASE / 'REVIEW.md') + '; use readonly review_qualified.py, optional --current. Original review.py is the retained source-head RED. Counts159/IO322/read128/defs83/formal82/Words342/callForms243/scalar172/unqualified71;12 specimens+phase/source RED/nine controls/promotion RED/current159.\n' +
    '- limits: Source forms/groups only. No evaluated arguments/paths, resolved callee/phase or runtime/admission. Constructed packet/path2, library/process3, generated3.1.2, broader3.2/native4.2/SESSION5 and guard39 stay owned.\n' +
    '- publication: Checkpoint3e04f083 published/outcome14faadc4 retained. Actual post48daa024 estimate13600490 non-thin bytes/four ahead versus cached3e04f083 excludes this slice; independent pack30/native4.2 remain open. Future pushes need exact canonical proof.\n' +
    '- locality: Only this repository writable; submodules black boxes. Same-volume/shared24GB, serial. Latest retention review2026-11-17T10:26:54.898807+00:00 removed nothing.\n')
p = Path(BOOK)
s = p.read_text()
marker = '\nA dated retention review can also reuse'
assert s.count(marker) == 1
text = '''
The bounded read-helper source pass retains all159 files and322 IO sites. Its128 file-read source routes include83 named read-helper definitions:81 adjacent formal/open relations, one direct `$_[0]` operand and one constructed operand retained for path resolution. The other45 read sites have no named-helper context. The seven observed helper-name tails delimit this source vocabulary; unknown library and generated loaders remain separate.

| Matching source words | Disposition |
| --- | --- |
| 83 declarations and14 hash keys | Retained as source words, without call credit |
| 243 same-source named call forms | Retained with formal slots and comma-separated source groups |
| Two words without a bounded formal relation | Constructed helper operand remains for the next path stage |

Of the243 caller relations,172 have a syntactically scalar prefix;71 remain unqualified for missing arguments or possible list expansion. For example, `read_file($path)` preserves a scalar source group, while `read_file(@paths)` requires expansion evidence. `read_file(File::Spec->catfile($root, 'tests', 'input.json'))` retains a constructed group for later target resolution. These source forms establish neither evaluated argument values/counts nor actual callee dispatch or reached IO. An actual formal-slot swap can reject a source oracle while the lexer still exits0.

Validate instrument payloads as well as exit status. A location helper named `pos` selected Perl's regex-position operation and returned null; an independent source-location oracle and opcode trace exposed it. Renaming that helper restored the expected locations. Preserve the original result and new instrument epoch rather than replacing old hashes.

A PPI Sub-family query also returns scheduled blocks. In PPI1.270, two retained `BEGIN` entries and a controlled example are `PPI::Statement::Scheduled` objects satisfying the Sub predicate. Keep those unnamed phase entries separate from named helper declarations. The controlled `BEGIN` body remains inert during inspection. Full source slices preserve heredoc payloads even when token content does not; a payload spelling a helper call is not automatically a source Word call.
'''
p.write_text(s.replace(marker, '\n' + text + marker, 1))
command = 'bash tools/run_python_project_data.sh ' + str(BASE / 'review_qualified.py')
entries = [
('perl-read-helper-source-relations', 'Perl read-helper source relations keep argument groups separate from values',
 ['where are the83 Perl read helper definitions qualified', 'does a same-source Perl helper call prove its callee', 'how are implicit Perl argument file operands tracked', 'does a comma group prove one evaluated Perl argument'],
 'Focused source grammar over159 files/322 IO sites,83 read definitions/82 formal routes and243 named call forms. All342 vocabulary Words survive. Source prefixes172/unqualified71 remain distinct. Twelve source specimens, formal-swap RED, nine evidence controls/current159 and phase qualification pass.',
 'The earlier [[perl-other-io-source-forms]] cohort remains intact. Eighty-one adjacent tuple/leading-shift formal routes and one direct $_[0] route qualify source syntax. The packet helper constructs its operand and stays path2-owned;45 other read sites retain their non-named context. The243 same-source forms are source relations, never resolved callees or evaluated argument values. Their172 syntactically scalar prefixes and71 missing/list-expansion-unqualified relations preserve raw groups and guards. All83 declaration Words,14 hash keys and two words without a bounded formal relation remain. Unknown namespace/alias/phase/custom-library/generated semantics remain3/3.1.2/3.2/native4.2-owned.'),
('perl-source-location-helper-pos-collision', 'A Perl location helper name can select the native pos operation',
 ['why did the Perl helper extractor return null locations at exit0', 'where is the pos versus source_position opcode diagnosis', 'does a successful source probe exit prove its location payload'],
 'Original lexer native0/empty stderr returns null custom locations; summary refuses before qualification. Native diagnostic/opcode/source oracles distinguish pos from entersub and exact rename restores [1,1,1].',
 'The original producer names its helper pos, and unqualified calls select the regex-position operation. A tiny native diagnostic returns null for pos and [1,1,1] for source_position; B::Concise shows the distinct operations. A separate PPI source-location oracle is old-null RED/new-location GREEN at both exits0. The renamed producer is frozen before its use. Original source/channels, failed summary and every later epoch remain; no old hash/result is refreshed. This is an evidence-instrument correction, not a LinkedSpec application defect or native-custody admission.'),
('ppi-sub-query-scheduled-source-heads', 'PPI Sub-family retrieval includes scheduled BEGIN entries',
 ['why did Perl helper body recovery reject BEGIN', 'does a PPI Sub query return only named function declarations', 'how are scheduled source blocks kept out of the read helper count'],
 'Actual scalar_numeric_contract.t/scalar_text_contract.t BEGIN heads plus controlled BEGIN/sub input yield Scheduled isa-Sub versus named Sub. Original reader RED and qualified GREEN/promotion RED are retained.',
 'PPI1.270 returns the two retained BEGIN entries through find(PPI::Statement::Sub). A public-class probe records PPI::Statement::Scheduled and a true isa-Sub predicate for both actual bodies and an inert controlled BEGIN. The original reader falsely requires sub at every source head. Qualified recovery verifies each exact source head and requires sub for named helpers; the two unnamed phase entries survive without helper credit. Promoting a scheduled row to a named helper is RED. All source observations and roles stay unchanged. Phase execution and generated/inline/source-origin/native closure remain3.1.2/3.2/4.2/SESSION5.')]
for identifier, title, answers, evidence, body in entries:
    header = '---\nid: ' + identifier + '\ntitle: ' + title + '\nanswers:\n'
    header += ''.join('  - ' + json.dumps(a) + '\n' for a in answers)
    header += 'date: 2026-11-17\nstatus: focused source/evidence qualification; semantic and native admission open\ntags: [perl, ppi, helpers, source, provenance]\n'
    header += 'evidence: ' + json.dumps(OWNER + '; ' + str(BASE / 'REVIEW.md') + '. ' + evidence) + '\n'
    header += 'reverify: ' + json.dumps(command) + '\n---\n\n'
    Path('docs/knowledge/' + identifier + '.md').write_text(header + body + '\n')
telemetry = BASE / 'telemetry'
telemetry.mkdir()
for path in Path('.linkedspec-data/push-monitor/20261117T184850.328196Z').iterdir():
    if path.name in ('outgoing-estimate.pack', 'pack-stderr.log'):
        continue
    assert path.is_file() and not path.is_symlink()
    shutil.copy2(path, telemetry / path.name)
size = json.loads((telemetry / 'result.json').read_bytes())
(BASE / 'preceding-normal.log.gz').write_bytes(gzip.compress(Path('.linkedspec-data/perl-helper-caller-plan-commit.log').read_bytes(), mtime=0))
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2', reason='Actual project producers/source requests/modes, frozen old/qualified instrument epochs, all native lexer/diagnostic/control channels and exact clean-base Git inputs remain recoverable. Original summary refusal is retained by source/native null fields and observed exception, without a separate full original outer channel capture. Selected telemetry/preceding hook log are copied after use. Full external Perl/PPI/Python/debugger/library/cache/toolchain/OS/inherited environment/outer-first-use/per-read/source-origin/physical and inherited custody remain4.2/SESSION5; no runtime or canonical admission.')
claims = [dict(name='bounded-read-helper-source-relations', statement=summary, scope='Only retained159-source bounded syntax,83 named definitions/82 formal routes and243 source call forms. Source groups do not establish actual argument expansion/count/value, dispatch, phase, complete graph or reached IO.',
    rederive=dict(status='checked', command=command, granularity='Every159 source and322 previous IO identity, each definition/body/formal/open/caller/guard/group, all342 vocabulary Words and retained unknowns; exact source slices and modes.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.2', reason='Twelve independent source oracles, actual formal-swap RED, prior IO ledger, typed phase/source-location oracles and nine artifact controls qualify the bounded grammar. Full independent Perl/list expansion/prototype/namespace/callee/alias/phase semantics remain broader3.2; constructed packet and finite caller paths remain2.'), durability=gap),
    dict(name='helper-source-and-instrument-controls', statement='Twelve source specimens plus scheduled control pass; actual formal swap is RED at lexer0. Nine evidence controls and scheduled-to-helper promotion reject. Original pos/null versus renamed location GREEN and original source-head reader RED versus qualified recovery GREEN remain distinct.', scope='Retained exact project instruments, source data and declared independent source expectations only.',
    rederive=dict(status='checked', command=command, granularity='Every controlled source/changed formal request, original/renamed location and opcode, both actual plus controlled Scheduled class observations, original reader refusal and separate altered-evidence victims.', result=json.dumps(dict(source_specimens=12, phase_control=1, formal_swap=result['actual_formal_swap'], position=result['position_correction'], source_head=result['source_head_qualification'], controls=result['rejected_controls'], promotion=result['scheduled_promotion_control']), sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Wrong formal slots, list-expansion assumptions, anonymous/guarded/duplicate/package/method/key/namespace contexts, null locations or scheduled blocks could be admitted as equivalent named helper evidence.', oracle='Independent manually declared source forms, actual formal-slot swap, native pos/entersub diagnostic, exact source locations and public Scheduled isa-Sub/class counterexamples; retained prior IO ledger.', red_control='Formal-slot swap/native0, original null location/native0, original source-head reader1, nine distinct altered-evidence assertions and scheduled-row promotion each produce observed RED.'), durability=gap),
    dict(name='post-helper-plan-outgoing-estimate', statement='Actual committed48daa024 monitor estimates13600490 non-thin bytes/four ahead versus cached published3e04f083, excluding this slice.', scope=size['limits'],
    rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-origin range, retained producer/ref/config/command/logical-object metadata. Future invocation measures a new epoch.', result=json.dumps(size, sort_keys=True)),
    falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Stream/stat/footer/empty-range metadata retained; independent actual-file falsification remains30. Raw pack stays ignored on this repository volume.'), durability=gap)]
Path('docs/claims/' + OWNER + '.json').write_text(json.dumps(dict(version=1, owner=OWNER, claims=claims), indent=2) + '\n')
print(json.dumps(result, sort_keys=True))
