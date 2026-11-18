"""One-shot publication of the verified cleanup and its honest limits."""
from datetime import datetime, timezone
import gzip
import json
from pathlib import Path
import shutil

BASE = Path(__file__).resolve().parent.relative_to(Path.cwd())
OWNER = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.0'
NEXT = 'TYPE-REFERENCE-BOOK.1.2.23.4.45.1'
assert not (BASE / 'publication.json').exists()
result = json.loads(gzip.decompress((BASE / 'current-stdout.gz').read_bytes()))
assert result['result'] == 'PASS' and result['current_boundary'] is True
summary = 'Removed1410 closed/unbound compiler-cache inodes:6585719947 logical/6588628992 allocated metadata bytes;25720 other entries retained. Rust6 passes with both old caches unavailable. Eight outside-link losses independently qualified; selected inodes original-exact, retained post-Rust stat identities exact. Twelve private/ten transition/five recovery controls pass; roots restored/no quarantine. Recreated cache retained; no physical/APFS net-space or full native claim.'
telemetry = Path('.linkedspec-data/push-monitor/20261118T065634.561792Z')
(BASE / 'telemetry').mkdir()
for path in telemetry.iterdir():
    if path.is_file() and path.suffix not in ('.pack', '.idx', '.rev'):
        shutil.copy2(path, BASE / 'telemetry' / path.name)
monitor = json.loads((telemetry / 'result.json').read_bytes())
gap = dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.2',
           reason='Owned instruments/logical metadata inputs are retained before each phase; actual native commands/results/full Rust channels and after-use executable copy survive. Original disposable payload bytes are intentionally not archived. Full native/toolchain/library/cache/OS, physical/per-read/outer-first-use and source-origin custody remains4.2/SESSION5. Unrelated lsof process metadata is not retained; boundary proof is same-user only. No exact obsolete-build reproduction or full native admission.')
record = dict(version=1, owner=OWNER, claims=[dict(
    name='guarded-incremental-cache-disposal', statement=summary,
    scope='Exact named two-root population, original selected inode cohort and qualified retained metadata epochs. No physical/APFS free-space causality, exact disposed payload replay, other-user/future/concurrent-adversary liveness, cold bootstrap or whole Rust suite.',
    rederive=dict(status='checked', command=f'bash tools/run_python_project_data.sh {BASE}/review.py',
                  granularity='Each original entry/selected closed inode/header/hash observation, retained transition, actual removal journal/final namespace and native six-test/liveness input-output.', result=json.dumps(result, sort_keys=True)),
    falsify=dict(status='checked', hypothesis='Partial links, executable disguises, missed bindings/activity, metadata drift or an unperformed/incomplete disposal could be reported as safe.',
                 oracle='Actual public-compiler fixtures, a real open alias and outside-link removal, original/post-Rust/final namespaces, native Rust6 with old caches absent, and independent recorded-fate recovery.',
                 red_control='Actual open-alias refusal; executed metadata-only model RED; original retained-stat RED before qualification. Twelve private/ten transition controls and five independent artifact corruptions reject at their intended boundaries.'), durability=gap),
    dict(name='post-source-anchor-outgoing-estimate', statement=f'Committed fc5966eaa estimates{monitor["estimated_non_thin_pack_bytes"]} non-thin bytes/{monitor["ahead"]} ahead versus cached3e04, excluding cleanup.',
         scope=monitor['limits'], rederive=dict(status='checked', command='bash tools/run_python_project_data.sh docs/checkpoints/publication-size-monitor-2026-11-12/measure.py', granularity='Dated committed/cached-ref range and actual retained producer/ref/config/command/logical-object metadata.', result=json.dumps(monitor, sort_keys=True)),
         falsify=dict(status='gap', repair_owner='TYPE-REFERENCE-BOOK.1.2.23.4.30', reason='Independent actual-pack falsification remains30; raw diagnostic pack remains ignored on this volume. Recovery45.1 precedes older-pack disposal.'), durability=gap)])
Path(f'docs/claims/{OWNER}.json').write_text(json.dumps(record, indent=2) + '\n')
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.overview.md')
text = path.read_text()
text = text.replace('- ID: `' + OWNER + '`\n  Status: `active`', '- ID: `' + OWNER + '`\n  Status: `completed`', 1)
marker = '\n- ID: `' + NEXT + '`'
pos = text.index(marker)
text = text[:pos] + f'''  Verification tier: `focused`
  Focused checks: Exact metadata/link/header/binding/liveness quarantine and current Rust6;12 private/10 transition/5 independent recovery controls, final namespace/current review, rendered book, Knowledge/scope/memory/history/whitespace and normal hooks.
  Canonical trigger: Final clean push; no shared storage policy/tool/runtime/dependency change.
  Claim verification: `docs/claims/{OWNER}.json`
  Outcome:1410 names/inodes/6585719947 logical/6588628992 allocated metadata bytes;25720 retained entries. Rust6 PASS; eight retained outside-link losses qualified, selected original-exact, post-Rust retained identity exact, roots restored/no quarantine. Recreated cache retained. Evidence: {BASE}/REVIEW.md.
''' + text[pos:]
path.write_text(text)
Path('docs/ARTIFACT_CLEANUP.md').write_text('# Latest artifact cleanup\n\n- Date: ' + datetime.now(timezone.utc).isoformat() + '\n- Summary: ' + OWNER + ': ' + summary + ' Evidence: ' + str(BASE) + '/REVIEW.md. Older monitor packs/source/proof views remain retained;45.1 is next.\n')
Path('MEMORY.md').write_text(f'''# MEMORY

- activation_commit: `fc5966eaab3f88abaa5133ffd6d1612b3544c2d6` — clean cleanup45.0 activation; derive current HEAD from Git.
- latest_completed_leaf: `{OWNER}` — guarded incremental-cache disposal.
- active_work_unit: `{OWNER}` (completed); task_owner: docs/tasks/TYPE-REFERENCE-BOOK.overview.md.
- run_state: PNT; continue after each clean commit unless the director pauses.
- next_action: Activate {NEXT}: qualify exact safe recovery of older monitor packs before disposal/consolidation; preserve native30/4.2 and all original bytes until independently verified. Then45.2 reconciliation and conditional root paths2; capacity44 before helper expansion/unsafe fit.
- in_flight_uncommitted: none; no required background job. Both original cache paths restored, all quarantine absent; recreated cache retained at .linkedspec-data/verification/compiler-cleanup45-recreated-0.
- evidence: {BASE}/REVIEW.md; readonly review.py, optional --current.1410 selected/25720 retained; Rust6/12 private/10 transition/5 recovery controls PASS. Eight external-link losses qualified without changing original payload stat identity.
- limits:6588628992 allocated metadata bytes, not physical/APFS net reclamation; original disposable bytes not archived. One warm Rust target only. Full native/per-read/physical/source-origin custody4.2/SESSION5 and broader semantic/registration remain open.
- publication: Post-fc5966eaa111358663 non-thin bytes/13 ahead versus cached3e04 excludes cleanup; raw current pack retained. No wire/server/future-size promise. Future pushes need exact canonical proof.
- continuity: Root source anchors complete/all bindings unqualified; conditional root paths2/reconciliation3/helper paths, legacy8/guards39/41 remain. Only LinkedSpec writable/submodules black boxes; same-volume/shared24GB/serial jobs. Latest cleanup recorded2026-11-18.
''')
for filename, title in [('CHANGES.md', 'dispose of inactive closed compiler-cache groups'), ('DEVELOPMENT_NOTES.md', 'qualify retained outside-link loss before compiler-cache disposal')]:
    path = Path(filename)
    text = path.read_text()
    pos = text.index('\n## ')
    path.write_text(text[:pos] + f'\n## 2026-11-18 — {title}\n\n{OWNER}: {summary} Evidence: `{BASE}/REVIEW.md`.\n' + text[pos:])
path = Path('LIVE_ACHIEVEMENT_STATUS.md')
text = path.read_text()
history = text[text.index('## History'):]
rows = [line for line in text.splitlines() if line.startswith('- TYPE-')][:15]
path.write_text(f'''# LIVE ACHIEVEMENT STATUS

## Current Activity

PNT: safe compiler-cache disposal verified; older monitor-pack recovery next.

## Latest Completed Slice

{OWNER} — {summary}

## Next Action

Activate {NEXT}: preserve original monitor bytes until exact independent recovery is proven. Then45.2 reconciliation/conditional root paths2. Larger proof/source views remain lifecycle24/native4.2 owned.

## Recent Completions

- {OWNER} —1410 selected/25720 retained; Rust6/12 private/10 transition/5 recovery controls, restored roots/no quarantine.
''' + '\n'.join(rows) + '\n\n' + history)
for filename in ('ROADMAP_V2.md', 'docs/TASK_TREE.md'):
    path = Path(filename)
    lines = path.read_text().splitlines()
    lines[2] = 'Current PNT frontier: Compiler-cache cleanup45.0 verified; exact safe recovery of older monitor packs45.1 next, then45.2/conditional root constructions. Capacity44, legacy8, guards39/41 and broader semantic/native/registration remain open.'
    path.write_text('\n'.join(lines) + '\n')
path = Path('docs/tasks/TYPE-REFERENCE-BOOK.md')
lines = path.read_text().splitlines()
path.write_text('\n'.join(f'| 1 | `{NEXT}` | `pending` | Qualify exact safe monitor-pack recovery before removal; compiler45.0 verified, then45.2/conditional root paths2. |' if line.startswith('| 1 |') else line for line in lines) + '\n')
path = Path('docs/linkedspec-book/src/development/local-ci-and-regression.md')
text = path.read_text()
anchor = 'Existing project-owned data outside the repository filesystem is migration input, not a supported cache location.'
assert text.count(anchor) == 1
text = text.replace(anchor, '''An explicitly requested November18 cleanup removes only inactive, unbound, fully closed compiler-cache groups from the two current incremental directories. Opaque compiler headers, payload hashes, all-mode claim bindings and successful alias-aware process inspection qualify the selection. Both old caches are quarantined before one offline Rust target passes all six tests. The actual disposal removes 1,410 inodes totaling 6,588,628,992 allocated metadata bytes and retains 25,720 other entries; those totals do not establish physical/APFS free-space causality. Original disposable bytes are not archived. A cache recreated during verification remains retained separately.

A passing rebuild can remove outside hardlinks of a retained cache inode. In this cleanup, eight files keep their mode, device, inode, size, modification time and allocated blocks while link count decreases and ctime changes. A same-volume hardlink control distinguishes that transition from payload or selected-inode movement. The post-Rust retained metadata epoch is sealed before disposal, independently reconciled afterward, and both original roots are restored with no quarantine residue. Older monitor packs and larger source/proof views stay retained until their own recovery obligations are resolved.

''' + anchor)
path.write_text(text)
(BASE / 'publication.json').write_text(json.dumps(dict(result='PASS', summary=summary, next=NEXT), indent=2) + '\n')
