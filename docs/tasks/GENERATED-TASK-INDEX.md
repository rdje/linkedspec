# Generated task indexes

- Tree ID: GENERATED-TASK-INDEX
- Status: `done`
- Priority: P1 source/index prerequisite completed; next migration remains TYPE45.3-owned.
- Related owner: TYPE-REFERENCE-BOOK.1.2.23.4.45.3; resume cohort45.3.2 after clean landing.

The TYPE index is a verified generated output: all1294 bytes at161e58079
reproduce from authored code constants and the four task parts. In an isolated
fixture with every authored input unchanged, the original updater succeeds0
with its index present and fails2 when only that output is absent. This repair replaces that bootstrap and preserves all required source metadata.

The task aggregate had43 bytes headroom at activation. Do not update the tracked generated
TYPE index to make room for this repair. The first leaf uses existing source-bound
task admission data on an unpartitioned tree; keep TYPE parts/index unchanged.

- ID: `GENERATED-TASK-INDEX`
  Status: `done`
  Goal: Retain authored task partition inputs and regenerate every task index outside Git.
  Acceptance: Preserve every ID/current contract/public lookup and unique source input; declare ignored outputs and enforce actual forced-add refusal. Repair fresh-clone and staged-source workflows before untracking. Retain historical/source-reference gaps and other-repository boundaries.
  Children: `GENERATED-TASK-INDEX.0`, `GENERATED-TASK-INDEX.1`

- ID: `GENERATED-TASK-INDEX.0`
  Status: `done`
  Goal: Renew task headroom using an existing Git-source admission contract, without new proof snapshots.
  Scope: docs/checkpoints/task-index-capacity45-2026-11-19/PLAN.md
  Acceptance: Preserve all IDs, every non-Verification byte, open/unselected bodies, prefix/tail and original public queries. Store only authored selection/source-pin input metadata; reports/copies stay ignored. Keep all shared tools/limits and TYPE parts/index unchanged.
  Verification tier: `focused`
  Focused checks: Independent source/projection oracle, distinguishing preservation faults, existing native epoch validator/public queries, unchanged-index witness and doc/normal gates.
  Canonical trigger: Final clean push; this leaf applies an existing data contract only. Index infrastructure belongs to.1.
  Claim verification: `docs/claims/GENERATED-TASK-INDEX.0.json`
  Verification: docs/checkpoints/task-index-capacity45-2026-11-19/REVIEW.md;142 IDs/59 fields/34168 bytes, eight preservation refusals/two native negatives,59 original-node queries plus whole source and native1169 PASS. TYPE parts/index and shared tools unchanged; no generated snapshot.1 owns bootstrap gap.

- ID: `GENERATED-TASK-INDEX.1`
  Status: `done`
  Priority: P1 immediately after.0, before further TYPE-part changes or cohort45.3.2.
  Goal: Separate authored partition inputs from regenerated task indexes and remove verified output tracking.
  Acceptance: Qualify all three index families and retain unique metadata as source inputs. Bootstrap absent outputs; derive staged validation from staged sources; preserve bounds, lookup/format and historical contracts. Ignore/untrack verified indexes, prove real forced-add rejection and native regeneration with authored sources preserved.
  Planned verification tier: canonical after the complete index feature is implemented.
  Planned focused checks: Small source/config/generator/consumer checks per implementation slice; split safe children if needed.
  Planned canonical trigger: Exact staged full CI after complete integration, before index admission/publication; normal hooks mandatory.
  Planned claim verification: none: Owned source/derived split and verified missing-output bootstrap gap; declare actual controls at activation.
  Children: `GENERATED-TASK-INDEX.1.0`, `GENERATED-TASK-INDEX.1.1`

- ID: `GENERATED-TASK-INDEX.1.0`
  Status: `done`
  Goal: Retain the authored partition choices and historical source constraints required to regenerate all three index families.
  Scope: docs/checkpoints/task-index-sources45-2026-11-19/PLAN.md
  Acceptance: Classify fields against actual generator/checker contracts; retain only required authored configuration and expected source identities. Independently rebuild all dated index bytes from these inputs and authored parts. Preserve existing tools, indexes, task parts and public lookup; generated reports/copies stay ignored.
  Verification tier: `focused`
  Focused checks: Complete three-family reconstruction, source/input mutation refusals, unchanged-source/index witness and doc/normal gates.
  Canonical trigger: No live producer/consumer/schema changes in this source-preparation leaf. Complete integration.1.1 and final clean push require canonical CI.
  Claim verification: `docs/claims/GENERATED-TASK-INDEX.1.0.json`
  Verification: docs/checkpoints/task-index-sources45-2026-11-19/REVIEW.md; three exact output reconstructions20 records/10094 bytes,15 existing public lookups,13 refusals,23 unchanged source/output witnesses and real index PASS. Source configuration only; integration remains.1.1.

- ID: `GENERATED-TASK-INDEX.1.1`
  Status: `done`
  Goal: Integrate source-driven task-index regeneration and consumers, then untrack verified outputs.
  Scope: docs/checkpoints/task-index-integration45-2026-11-19/PLAN.md
  Acceptance: Complete parent.1 bootstrap/staged-source/bounds/lookup/immutable-history/ignore/forced-add/regeneration contract. Keep authored partition and source-identity constraints; no generated index enters Git.
  Verification tier: `canonical`
  Focused checks: Native absent-output bootstrap and source-derived bytes; staged-versus-working source controls; stable lookup/bounds/immutable history; actual private-index forced additions and preserved authored inputs. Small changed-surface checks during implementation; one exact-candidate full CI after complete integration.
  Canonical trigger: Complete task-index producer/consumer/hook/doctrine integration and verified output untracking, then normal commit; final clean push also requires canonical proof.
  Claim verification: `docs/claims/GENERATED-TASK-INDEX.1.1.json`
  Verification: docs/checkpoints/task-index-integration45-2026-11-19/REVIEW.md; native15 absent-output lookups/three regenerations/six real force-add0-1-0 controls, staged missing-ID old0/new1/restored0,146 witnesses, dependent37/60/1169/4280 checks and historical714/14/14/12 plus31 source denials PASS. Exact staged canonical receipt and normal hooks are mandatory before landing.
  Findings: The source-preparation.1.0 fifteen existing native lookups were not independently faulted. Preserve that historical gap under TYPE4.2 when closing this workflow repair; new consumer controls do not retroactively prove the old observation.
  Findings: Confirmed staged-source defect: in a complete private candidate, old FUTURE gate0 accepts the indexed loss of FUTURE-PARITY-BACKLOG.0 while local text is healthy. Working-file/index reads are the cause. New staged-source gate1 identifies the lost ID; restoring the indexed body gives0. Owned and fixed here; final source/canonical admission remains pending.

## Acceptance Checklist — GENERATED-TASK-INDEX.1.1

- [x] **REPRODUCE / ISSUE** — Native task tools show all15 old lookups fail2 when only generated outputs are absent; old FUTURE gate0 accepts staged loss of FUTURE-PARITY-BACKLOG.0 behind healthy working text. Recipes: docs/checkpoints/task-index-integration45-2026-11-19/REVIEW.md.
- [x] **ROOT CAUSE (WHY + WHERE)** — WHY: outputs were treated as bootstrap/owner authority and working text concealed the staged set. WHERE: original tools/update_task_tree_index.pl read_index, tools/read_task_tree.pl read_index, scripts/check_task_tree_partitions.pl read_bytes, and generated-index history scans in claim/reference owner readers. Tool-backed old0/new1/restored0 distinguishes the source mechanism.
- [x] **FIX** — Authored declarations retain input choices; tools/task_tree_index.py and TaskTreeInputs.pm derive optional v1 indexes from immutable staged blobs or a checked working view. Metadata/owner/narrative consumers share source authority; ignore/indexed guards cover indexes and atomic temporaries.
- [x] **ADDRESSED (verified)** — Focused native PASS:15 absent-output lookups, three absent/stale regenerations, six actual forced-add guard0/1/0 sequences, local/staged masking and missing-ID old0/new1/restored0. Exactly three entries/10094 bytes untracked with local bodies/modes and20 inputs unchanged.
- [x] **NO REGRESSION** — scripts/check_task_tree_metadata.sh constituent checks PASS37/60/1169/4280; narrative22 denials, claim-cache/reference/closed-marker controls PASS. Historical714/14/14/12 plus31 new source falsifiers PASS. Canonical receipt remains mandatory for landing; these are focused results.
- [x] **LOCKSTEP** — ADR0141, agent/commit/task guidance, public book, Knowledge Map sources, claims and live records are aligned; source inputs remain tracked and no generated output is staged. git diff --check PASS. Remaining TYPE45.3 classification/publication and TYPE4.2 historical gaps retain owners.

## Current Frontier

None. Resume TYPE-REFERENCE-BOOK.1.2.23.4.45.3.2 under its own tree after a clean landing.

No other repository or submodule may be amended. Source-reference repair before
publishing remains with TYPE45.3; no published rewrite is authorized.
