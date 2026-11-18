"""One-shot documentation publication; readonly recovery is review_final.py."""
import gzip
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.1.1.1.1.1.1.1.1.1.1.3.1.1.2.2.2.1.2.1'
CLEANUP = 'TYPE-REFERENCE-BOOK.1.2.23.4.45'
assert not (BASE / 'publication.json').exists()
result = json.loads(gzip.decompress((BASE / 'final-review-stdout.gz').read_bytes()))
assert result['result'] == 'PASS' and result['current_boundary'] is True
summary = 'All159 sources/322 I/O sites/52 unbound candidates retain655547 tokens/817218 nodes/51989 symbols/1002 opaque source gaps. Nine specimens/source RED/13 controls/current159 PASS.'
record = dict(version=1, owner=OWNER, claims=[dict(
    name='root-source-anchors', statement=summary,
    scope='Fixed source-model cohort only; no application execution, path/binding/callee/reached IO, fixture/native or registration admission.',
    rederive=dict(status='checked', command=f'bash tools/run_python_project_data.sh {BASE}/review_final.py',
                  granularity='Every original source/site/candidate, token/ancestor/raw gap, native specimen/source-change input and exact byte/mode boundary.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Token content could cover all source, or wrong-source oracle, dropped anchors and flattened scopes could pass.',
                 oracle='Original source slices/Git identities, authored actual source-change and scope expectations plus complete inherited populations.',
                 red_control='Original token-roundtrip exit255 retained; corrected actual changed-source symbol oracle RED at native exit0;13 controls reject, including healthy-span shadow lineage.'),
    durability=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',
                    reason='Actual owned instruments/logical source cohorts retained before each use, with original refused epochs and full native commands/requests/exits/channels. Full native/toolchain/library/cache/OS, physical/per-read/outer-first-use and source-origin custody remains4.2/SESSION5. No inspected application/helper executes.'))])
Path(f'docs/claims/{OWNER}.json').write_text(json.dumps(record, indent=2) + '\n')
for filename, title, body in [
    ('CHANGES.md', 'retain Perl root source anchors before path interpretation', summary + ' Distinct refused instruments remain retained. No binding/path/runtime/fixture admission. Safe cleanup45 is next under the director request.'),
    ('DEVELOPMENT_NOTES.md', 'keep raw source gaps and actual oracle inputs explicit', 'PPI token/statement content omits heredoc bodies, as the existing source-token card records. The refused roundtrip instrument is preserved; distinct companions retain1002 opaque source gaps. The source-mutation oracle must inspect actual changed request text. The final authored shadow-lineage control rejects despite healthy source bytes/spans. Full native/physical custody remains4.2/SESSION5.')]:
    path = Path(filename)
    text = path.read_text()
    pos = text.index('\n## ')
    path.write_text(text[:pos] + f'\n## 2026-11-18 — {title}\n\n{OWNER}: {body} Evidence: `{BASE}/REVIEW.md`.\n' + text[pos:])
Path('MEMORY.md').write_text(f'''# MEMORY

- activation_commit: `da7db44740b3ccef5b4a2394a95843281b7b2fa6` — clean root-anchor activation; derive current HEAD from Git.
- latest_completed_leaf: `{OWNER}` — root source anchors; all bindings unqualified.
- active_work_unit: `{OWNER}` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.
- run_state: PNT; continue after each clean commit unless the director pauses.
- next_action: Activate {CLEANUP}: measure and safely remove regenerable .linkedspec-data/Rust artifacts requested by director. Then resume conditional root paths {OWNER.rsplit('.',1)[0]}.2; capacity44 precedes helper expansion or earlier unsafe fit.
- in_flight_uncommitted: none; no required background job.
- evidence: {BASE}/REVIEW.md; readonly review_final.py, optional --current. All159/322/52 preserved; nine specimens/source RED/13 controls/current159 pass. Original two instrument refusals retained.
- limits: Static tokens/ancestors and opaque source gaps only. Every binding/path/callee/reached-IO remains unqualified. No fixture/native/registration admission. Full semantic3.2/native4.2/SESSION5 and legacy8/guards39/41 remain open.
- publication: Published checkpoint3e04f083 remains; no new outgoing measurement or canonical receipt. Future pushes need exact canonical proof.
- storage: Director reports321.5GB total,231.6GB mixed project data/39.5GB Rust; cleanup45 owns fresh measurements/safe deletion. Last review2026-11-17T10:26:54.898807+00:00 removed nothing. Same-volume/shared24GB/serial workers; other repos read-only/submodules black boxes.
''')
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
history = text[text.index('## History'):]
rows = [line for line in text.splitlines() if line.startswith('- TYPE-')][:15]
path.write_text(f'''# LIVE ACHIEVEMENT STATUS

## Current Activity

PNT: root source anchors focused-verified; director-requested safe artifact cleanup next.

## Latest Completed Slice

{OWNER} — {summary} Every binding remains unqualified. Both refused instruments remain exact.

## Next Action

Activate {CLEANUP}: independently measure .linkedspec-data/Rust and remove only provably regenerable artifacts; then resume conditional root paths2. Capacity44/legacy8/guards39/41 and full semantic/native/registration remain open.

## Recent Completions

- {OWNER} — static source anchors; nine specimens/source RED/13 controls; no binding admission.
''' + '\n'.join(rows) + '\n\n' + history)
for filename in ('ROADMAP_V2.md', 'docs/TASK_TREE.md'):
    path = Path(filename)
    lines = path.read_text().splitlines()
    lines[2] = 'Current PNT frontier: Root source anchors focused-verified; director-requested safe artifact cleanup45 next, then conditional root constructions/reconciliation. Capacity44, legacy8, guards39/41 and broader semantic/native/registration remain open.'
    path.write_text('\n'.join(lines) + '\n')
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
lines = path.read_text().splitlines()
lines = [f'| 1 | `{CLEANUP}` | `pending` | Director-requested safe artifact cleanup after clean root anchors; then resume conditional root paths2. |' if line.startswith('| 1 |') else line for line in lines]
path.write_text('\n'.join(lines) + '\n')
path = Path('docs/linkedspec-book/src/development/documentation-workflow.md')
text = path.read_text()
pos = text.index('Collection and index limits are separate contracts.')
text = text[:pos] + '''The root source view now preserves every original source, I/O site and initializer candidate with exact token and ancestor addresses. It keeps declaration/reference scopes, possible write syntax, phase blocks, caller/environment syntax and file-label/CWD distinctions visible. All bindings remain unqualified. For example, the two declarations below have the same spelling but different scopes:

```perl
my $root = 'outer';
{ my $root = 'inner'; open my $fh, '<', $root; }
```

PPI token and statement `content` omit heredoc bodies; document `serialize` preserves the full source. Keep raw source gaps explicitly opaque alongside token spans. A generated string or heredoc can contain later executable text, so token counts do not establish an absence of effects. Nine inert specimens, an actual changed-source RED and corruption controls qualify these source views. The source-change oracle checks actual request text, and a shadow-lineage control rejects even with healthy source spans. Conditional constructions and application execution remain separate work.

''' + text[pos:]
path.write_text(text)
(BASE / 'publication.json').write_text(json.dumps(dict(result='PASS', scope='Source-proof publication; selected landing checks and normal hooks remain.'), indent=2) + '\n')
