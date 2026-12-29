# REPO-HYGIENE: Repository hygiene — .gitignore and untrack artifacts

## Metadata

- Tree ID: `REPO-HYGIENE`
- Status: `active` / .24.1/.24.2 complete; remaining checker/residue work scheduled
- Roadmap lane: `Overall roadmap — repository maintenance`
- Created: `2026-06-16`
- Last updated: `2026-12-27`
- Owner: repo-local workflow

## Goal

Keep tool/local artifacts out of version control, safely reclaim generated build/cache space when needed, and keep
the durable handoff state current.

## Non-Goals

- Does not change product language behavior; maintenance may repair test-fixture lifetime and generated-report
  guards, with focused proof and canonical acceptance for shared workflows.
- Does not delete source, fixtures, checked-in docs, or any user-authored working-tree content.
- Does not remove the `rgx/` submodule.

## Acceptance Criteria

- Preserve live repo ownership, ignored generated output and the RGX gitlink.
- Verify safe removal and update live docs through `COMMIT.md`.
- Earlier setup and acceptance: `0c24ea396:docs/tasks/REPO-HYGIENE.md`.

## Task Tree

- ID: `REPO-HYGIENE`
  Status: `in_progress`
  Goal: `Repository hygiene — ignore local artifacts and safely reclaim generated caches`
  Children: `REPO-HYGIENE.1` through `REPO-HYGIENE.48`.

- ID: `REPO-HYGIENE.48`
  Status: `done`
  Activation commit: `cf3819c69bf51efe4ad44be97121b18680ad9e70`.
  Goal: Reclaim unused LinkedSpec build and scratch artifacts after the December 29 disk report.
  Acceptance: Measure the candidate paths. Remove only ignored, idle and demonstrably regenerable products. Preserve source, recovery inputs, active work and caches required by offline workflows. Verify removal and record what can be rebuilt.
  Verification tier: `focused`
  Focused checks: Scoped `du`, Git ignore/index and repository-boundary checks, permitted host open-file and Cargo-lock checks, verified mdBook layouts, exact abandoned-run marker and group checks, gzip round-trip and residue, locked offline Cargo metadata and book rendering.
  Canonical trigger: Next clean publication boundary. This records local disposal of ignored artifacts.
  Claim verification: none: Exact disposal and recovery checks from a dated local cleanup, with changing volume totals kept out of the acceptance record.
  Outcome: Removed `rust/target`, superseded rendered books, and the abandoned `pre-commit.ECakLF` scratch run. The same-volume Cargo dependency store, current mdBook render, and worktree recovery remain available. Historical fixture readers and monitor packs retain their original paths.
  Recover the archived logs with `gzip -dk` on `.linkedspec-data/scratch/backend-integration22/clean-bootstrap.log.gz` or `.linkedspec-data/scratch/backend-integration83/public-interface/bootstrap.log.gz`. Their decompressed SHA-256 digests match the original logs. Build Rust again with the standard locked offline Cargo workflow. Render the book with `bash tools/run_mdbook_local.sh`.
  Commit: `REPO-HYGIENE.48: record December 29 idle artifact cleanup`.

- ID: `REPO-HYGIENE.47`
  Status: `pending`
  Goal: Retire Git tracking of regeneratable Unicode rule-label classifier outputs.
  Issue: `unicode_case/generate_unicode_rule_label_contract.py` names tracked generated destinations including `perl/LinkedSpec/UnicodeXIDContinue.pm` and `unicode_case/unicode_rule_label_regex_class.txt`. Runtime entry points and the neutral contract checker currently consume these outputs.
  Acceptance: Inventory the producer's outputs and retain the pinned input data, source recipes and canonical contract. Regenerate products into ignored same-volume storage, verify fresh-checkout runtime and test entry points, remove current output tracking and reject forced additions. Preserve published Git history.
  Priority: After current product defects unless a normal entry point requires this migration.

- ID: `REPO-HYGIENE.46`
  Status: `done`
  Activation commit: `5c9dc0f0a954887e2bbc29deb22aa0ba414fe678`.
  Goal: Reclaim the verified idle artifacts from the director's December 27 disk cleanup request and record their disposition.
  Acceptance: Check ownership, liveness and recovery before removing any build output, completed replay, duplicate checkout or log. Verify the cleaned paths, locked offline dependency resolution and the exact published CI receipt.
  Verification tier: `focused`
  Focused checks: Scoped allocated-size checks, Git and nested repository boundaries, open files and inodes, archive member identity, secondary index reconstruction, residue, locked offline Cargo metadata and the committed CI receipt.
  Canonical trigger: Next clean push.
  Claim verification: none: Dated local disposal and exact recovery and residue observations.
  Outcome: Removed idle primary Cargo products before and after canonical CI, archive-identical objective replays, intermediate compiler files and completed logs without maintained readers. Retired the secondary Perl worktree after comparing its product blobs with main and verifying exact reconstruction of its staged index. Its branch and ignored recovery copy retain the source needed to reconstruct the checkout. Offline Cargo metadata and the receipt for the published revision pass. `.26` retains historical reader custody.
  Recovery: `.linkedspec-data/scratch/perl-worktree-preservation.xwbBRgnS` holds the base commit, binary-capable staged patch, archive of ignored files and checksums for `codex/perl-action-result-scope-20261226`.
  Commit: `REPO-HYGIENE.46: record verified idle artifact cleanup`.

- ID: `REPO-HYGIENE.45`
  Status: `done`
  Activation commit: `5b46f5bd1b987e51d39eb52c8ecceb0fc96bc41b`.
  Goal: Remove the disposable standalone RGX replay checkout after director authorization.
  Acceptance: Confirm the exact ignored clone, clean detached revision, isolated Git storage and idle process state. Verify absence and the same registered submodule revision after deletion.
  Verification tier: `focused`
  Focused checks: Git root and status, open-file check, same-volume removal, residue and registered RGX pin.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact paths, process state and Git identities.
  Outcome: Removed only `.linkedspec-data/rgx-adoption-2162/exact-replay/vendor/rgx` after the director authorized that exact disposable checkout. Git reported a clean detached `bd49eab4`, a separate Git directory, and no local branch or stash. `lsof -nP +D` reported no open files. The clone is absent, the standalone Cargo lockfile remains, and `rgx/` and the Gitlink still resolve to `bd49eab4`.
  Commit: `REPO-HYGIENE.45: remove the completed RGX replay checkout`.

- ID: `REPO-HYGIENE.44`
  Status: `done`
  Activation commit: `300a954d31b894cce774d931f16273c5d10246a6`.
  Goal: Reclaim idle build outputs and verified copies in the mixed local data directory after the requested disk review.
  Acceptance: Verify Cargo target and each disposable copy against its owner and producer. Preserve the active hosted run, local receipts, offline dependency resolution, historical readers, distinct source versions and other repositories.
  Verification tier: `focused`
  Focused checks: Local volume, Git boundaries, process liveness, allocation accounting, committed-byte comparison, residue and offline Cargo metadata.
  Canonical trigger: Next clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.44.json`
  Outcome: Removed 16,244,690,944 allocated file bytes from the idle Cargo target, verified copies, completed replay fixtures and superseded logs. Offline metadata matched and all selected files were absent. The independent hosted run continued. This pass retained the older candidate patches and the separate RGX replay checkout. `.45` records the separately authorized disposition of that checkout.
  Commit: `REPO-HYGIENE.44: clean idle CI outputs and verified copies`.

- ID: `REPO-HYGIENE.43`
  Status: `done`
  Goal: Reclaim due, idle LinkedSpec build output and the superseded Rust test log.
  Acceptance: Preserve source inputs, dependency stores, historical readers and current book output.
  Verification tier: `focused`
  Focused checks: Target inode and allocation census, liveness, residue, locked offline resolution and book.
  Canonical trigger: Next clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.43.json`
  Verification: Guarded Cargo clean and exact log unlink removed 10,992,136,192 allocated bytes. No file residue. Offline metadata matched byte for byte.
  Commit: `REPO-HYGIENE.43: reclaim idle generated build output`.

- ID: `REPO-HYGIENE.42`
  Status: `done`
  Goal: Record the 500-commit push cadence after the approved fast-forward.
  Acceptance: Document the ahead-count trigger and the early byte budget.
  Verification tier: `focused`
  Focused checks: Remote SHA, policy, book and documentation checks.
  Canonical trigger: Next clean push.
  Claim verification: none: Publication policy and ref identity.
  Verification: Remote `a4eabffcd` confirmed; the rendered book retains both triggers.
  Commit: `REPO-HYGIENE.42: set the normal push cadence to 500 commits`.

- ID: `REPO-HYGIENE.41`
  Status: `done`
  Activation commit: `c5a090a43bc08376f847385af98771d94f696e88`.
  Goal: Reclaim idle output after canonical CI on the director's renewed cleanup request.
  Acceptance: Preserve the verification receipt, toolchain inputs, and retained readers.
  Verification tier: `focused`
  Focused checks: Cargo target allocation and liveness, receipt, exact log census, offline metadata, residue, and book render.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.41.json`
  Verification: Cargo removal and offline resolution PASS. Four logs removed. Receipt and current book preserved.
  Commit: `REPO-HYGIENE.41: reclaim post-CI build artifacts`.

- ID: `REPO-HYGIENE.40`
  Status: `done`
  Activation commit: `d5ee2d614df357459711f14a43fc891802efd254`.
  Goal: Reclaim verified idle generated output after the director's storage request.
  Acceptance: Preserve authored data, dependency stores, live readers, and nested repositories.
  Verification tier: `focused`
  Focused checks: Cargo output provenance, liveness, allocation, residue, and book render.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.40.json`
  Verification: Held-file refusal, per-inode allocation, residue and offline Cargo PASS. See `docs/checkpoints/REPO-HYGIENE.40/REVIEW.md`.
  Commit: `REPO-HYGIENE.40: remove idle local build artifacts`.

- ID: `REPO-HYGIENE.39`
  Status: `done`
  Goal: Retire the ignored Perl and Rust substitution test logs from this session.
  Acceptance: Verify same-volume files, ignored paths, ownership and absence.
  Verification tier: `focused`
  Focused checks: Exact log census, residue, book and commit checks.
  Canonical trigger: Final clean push.
  Claim verification: none: Routine disposal of known test output.
  Verification: Ownership, ignore, idle and residue PASS.
  Commit: `REPO-HYGIENE.39: clear completed substitution test logs`.

- ID: `REPO-HYGIENE.38`
  Status: `done`
  Activation commit: `67e2bb0d5edbb89e6c3d32ca575f17a7671d4812`.
  Goal: Verify artifact cleanup.
  Review: `docs/checkpoints/REPO-HYGIENE.38/REVIEW.md`.
  Verification tier: `focused`
  Focused checks: Cargo identity and liveness, independent du, offline CLI build, exact copy oracles, guarded removal controls, residue, and book render.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.38.json`
  Verification: PASS.
  Commit: `REPO-HYGIENE.38: reclaim verified local artifacts`.

- ID: `REPO-HYGIENE.37`
  Status: `done`
  Activation commit: `cdb5c9299114ed671c6f60743913eb8fc8582fbd`.
  Goal: Reclaim idle Rust and mixed local output without losing sources or crossing repositories.
  Acceptance: Check ownership, liveness, independent allocation, offline rebuild, CLI and residue.
  Verification tier: `focused`
  Focused checks: Cargo, CLI, guards, book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.37.json`
  Verification: Offline tests and CLI pass. Allocation drift blocked first disposal. Recheck, stable hashes, idle guards, residue and book pass. Preserve nested repositories and .26 readers.
  Commit: `REPO-HYGIENE.37: reclaim idle Rust and review outputs`.

- ID: `REPO-HYGIENE.36`
  Status: `done`
  Activation commit: `5c14e61dabe8a316cd705a31efaec4b839ddd809`.
  Goal: Retire provably idle superseded review books on December 10.
  Acceptance: Preserve current renders and reusable caches. Verify exact generated layout, liveness and residue.
  Verification tier: `focused`
  Focused checks: Held file, independent allocation count, residue and book inclusion.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.36.json`
  Verification: Removed 17 roots. Independent count, held-file control, residue, retained hashes and book render pass. Retained Rust compiler caches.
  Commit: `REPO-HYGIENE.36: retire superseded December 10 review books`.

- ID: `REPO-HYGIENE.35`
  Status: `done`
  Activation commit: `226f9dacb351e5fdc88e2e11b8ff827aa9e4313e`.
  Goal: Retire idle superseded December 9 review books.
  Acceptance: Verify generated layout, retained readers, liveness and residue.
  Verification tier: `focused`
  Focused checks: Held file, independent allocation count, residue and book inclusion.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.35.json`
  Verification: Guarded removal and retained-reader proof in the claim record.
  Commit: `REPO-HYGIENE.35: retire superseded December 9 review books`.

- ID: `REPO-HYGIENE.34`
  Status: `done`
  Activation commit: `5d83c355c7eb3b91fb7d0b9e8df73d8b9337c210`.
  Goal: Retire idle superseded December 8 review books.
  Acceptance: Verify layout, readers, liveness and residue.
  Verification tier: `focused`
  Focused checks: Held file, independent allocation count, residue and book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.34.json`
  Verification: Exact counts and retained-reader proof in the claim record.
  Commit: `REPO-HYGIENE.34: retire superseded December 8 review books`.

- ID: `REPO-HYGIENE.33`
  Status: `done`
  Activation commit: `825c4b4a08d1e397b560129dacd49535f60ec98e`.
  Goal: Retire idle superseded review books on December 7.
  Acceptance: Use exact generated roots, retained-reader and liveness guards, then prove absence and current-book preservation.
  Verification tier: `focused`
  Focused checks: Held-file refusal, independent allocation count, residue and book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.33.json`
  Verification: Removed 23 idle renders. Current book and sibling entries pass.
  Commit: `REPO-HYGIENE.33: retire superseded December 7 review books`.

- ID: `REPO-HYGIENE.32`
  Status: `done`
  Activation commit: `0c24ea3960fe2a9bb2e5e7f527913212f2011934`.
  Goal: Address the renewed 142.3 GB cleanup request with exact disposable targets.
  Verification tier: `focused`
  Focused checks: Identity and liveness guards, independent allocation count, residue and book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.32.json`
  Verification: Removed 24 superseded renders and the isolated repro build, 735,604,736 allocated bytes. Current book, Rust CLI and retained evidence pass.
  Commit: `REPO-HYGIENE.32: reclaim superseded local review outputs`.

- ID: `REPO-HYGIENE.31`
  Status: `done`
  Activation commit: `119ce89e7538af90717d1e30ed2329f9ac20484e`.
  Goal: Retire obsolete December 5 review-book renders and refresh the daily record.
  Verification tier: `focused`
  Focused checks: Held-file refusal, independent stat, exact plan, residue and book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.31.json`
  Verification: Six reviewed roots removed. Current render identities and sibling names match.
  Commit: `REPO-HYGIENE.31: retire superseded December 5 book renders`.

- ID: `REPO-HYGIENE.30`
  Status: `done`
  Goal: Retire obsolete review book renders and refresh the daily record.
  Acceptance: Preserve current and named renders; remove only the reviewed idle generated roots.
  Verification tier: `focused`
  Focused checks: Reader and liveness guards, independent stat, residue and book.
  Canonical trigger: Final clean push.
  Claim verification: `docs/claims/REPO-HYGIENE.30.json`
  Verification: Held-file refusal, exact 14-root disposal, retained entries and rendered record pass.
  Commit: `REPO-HYGIENE.30: retire superseded review book renders`

- ID: `REPO-HYGIENE.29`
  Status: `done`
  Activation commit: `13cd3db79b3ddb7a2040da9f5e31c037cc329724`.
  Goal: Retire `.linkedspec-data/lua-startup-reading-2.1.{3..20}/book` and refresh the daily record.
  Verification tier: `focused`
  Focused checks: Reader and Git checks, held-file lsof control, exact inventory, residue and mdBook.
  Canonical trigger: Push.
  Claim verification: `docs/claims/REPO-HYGIENE.29.json`
  Acceptance: Remove only idle generated roots and preserve current and historical readers. Replace the stale `.2.1.3` startup pointer with `MEMORY.md`.
  Verification: Removed 18 roots and 1,620 files (481,599,488 allocated bytes). Held-file refusal, apply digest, residue, retained view and regeneration pass.
  Commit: `REPO-HYGIENE.29: retire superseded Lua review renders`

- ID: `REPO-HYGIENE.28`
  Status: `done`
  Activation commit: `ad78563a865bd041a4ee871c2f327da66525dd61`.
  Goal: Update the GitHub About description for `rdje/linkedspec` and align the book overview.
  Intake, acceptance, and exact published description: `46152b3fa:docs/tasks/REPO-HYGIENE.md`.
  Verification tier: `focused`
  Focused checks: GitHub metadata read-back, staged authoring contract, mdBook.
  Canonical trigger: Push.
  Claim verification: none: Exact metadata and documentation checks.
  Verification: Exact GitHub read-back, staged authoring checker and rendered overview pass.
  Commit: `REPO-HYGIENE.28: update GitHub About and align the overview`

- ID: `REPO-HYGIENE.25`
  Status: `done` (2026-12-01)
  Activation commit: `b301afe5b7f3f35cc9e553f4ca549a3c7f934f5d`.
  Goal: Reclaim as much verified idle generated storage under Rust and the mixed project data directory as safely possible.
  Verification tier: `focused`
  Focused checks: Cargo clean dry runs and locked offline metadata; archive membership, Git-blob and alias-aware liveness checks; removals and reader manifests; `mdbook build`, memory, history and `git diff --check`.
  Canonical trigger: None for local disposal and documentation. No storage mechanism or product change.
  Claim verification: none: One-time local disposal records no reproducible measurement.
  Outcome: Removed idle build outputs, book renders, caches and exact duplicates. Restored files used by historical proof readers and verified their complete manifests. See `docs/ARTIFACT_CLEANUP.md`.
  Commit: `REPO-HYGIENE.25: reclaim verified generated storage`.

- ID: `REPO-HYGIENE.27`
  Status: `done`
  Activation commit: `5a658f8506fa503f5e5c63a301b436e06bf6a7fe`.
  Goal: Reclaim verified idle LinkedSpec artifacts.
  Verification tier: `focused`
  Focused checks: Scoped metadata, header/receipt and lsof checks, held-file refusals, exact residue, Rust smoke, `mdbook build`.
  Canonical trigger: Push.
  Claim verification: `docs/claims/REPO-HYGIENE.27.json`
  Outcome: Removed superseded renders, compiler intermediates and unused raw estimates. Retained Rust executables pass with identical hashes.
  Commit: `REPO-HYGIENE.27: reclaim verified idle local artifacts`

- ID: `REPO-HYGIENE.26`
  Status: `pending`
  Priority / scheduling: P2 after product work.
  Goal: Make published historical proof readers reconstruct ignored input trees on a clean checkout.
  Reproduction: The .1.1.1.2 guarded consumer opens the scratch path in its recorded observation. A missing copy fails input verification despite available Git sources and overlays.
  Acceptance: Regenerate and verify the manifest from retained sources in a managed run before reading it. Preserve historical instruments and observations.
  December 16 intake: Historical reports name all 40 inspected trees in `pipeline-source-provenance`, `quoted-boundary`, `legacy-call-source`, and `mapped-replacement`. The mapped-replacement inverse opens its recorded `input_tree`. Retain the 164 verified large copies until their readers can rebuild their inputs. See .38.

- ID: `REPO-HYGIENE.23`
  Status: `done` (2026-10-25)
  Goal: Re-measure the director-supplied disk notes and reclaim only proven disposable LinkedSpec artifacts.
  Dependencies: `TYPE-REFERENCE-BOOK.1.2.17.4`
  Verification tier: `focused`
  Focused checks: Retain the complete supplied index/LinkedSpec note before use; re-measure allocated sizes and free space; inspect exact tracked/ignored ownership, published retention obligations and permitted process/run liveness before any removal; retain actual commands/exits/channels and before/after per-item and parent/volume measurements. Inspect scratch per concluded experiment with recoverable inputs/results, never infer disposal permission from ignore status. Prefer native Cargo/Git tools; do not expire reflogs or unreachable objects merely because the old note suggests immediate pruning. Verify no current writer and any Git maintenance lease before compaction; preserve all active and retained proof consumers. Completed focused cleanup/reader/Rust/book checks, history pressure, Knowledge, memory/task-pointer and diff checks govern landing. The director explicitly defers broad suites and global registry scans until after feature coverage is complete.
  Canonical trigger: None for this commit after the director explicitly defers broader verification to feature implementation. Changed tracked paths are maintenance evidence/docs only; no shared storage policy, runtime, wrapper, hook, gate or dependency changes. Completed focused safety proof and fast manual continuity checks govern landing. The broad pre-commit registry scan is deferred explicitly under the director’s latest policy; post-commit pointer verification remains enabled. Full validation follows feature completion.
  Claim verification: `docs/claims/REPO-HYGIENE.23.json`
  Acceptance: Report actual bytes reclaimed per item, current parent total/free space and exact retained items/reasons. No blanket deletion, no dependency implementation inspection, no sibling-repository writes and no concurrent cleanup/build. If a candidate cannot be proved safe, retain it and finish the safe subset with its specific blocked disposition recorded.
  Commit: `REPO-HYGIENE.23 - reclaim verified Rust and history fixture artifacts`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.23`.

- ID: `REPO-HYGIENE.24`
  Status: `active`
  Goal: Prevent the recurring document-history regression from accumulating completed disposable fixture views.
  Dependencies: `REPO-HYGIENE.23`; the former17.7 ordering constraint was scheduling, not a technical dependency.
  Priority / scheduling: Required .24.1 and .24.2 completed; remaining P2 work stays deferred. Exact intake in `5c14e61da:docs/tasks/REPO-HYGIENE.md`, .24.
  Reproduce / root cause: The current tools/test_document_history_rollover.py source creates run_tree using tempfile.mkdtemp at the fixed history-rollover-eof root, then reaches report/return with no cleanup. Run the public successful regression under its existing managed wrapper and compare named fixture directories before/after; retain actual proof before changing it. No claim that every historical tree is disposable follows from source alone.
  Impact: Routine canonical/doctrine invocations accumulate completed fixture copies outside the normal per-run automatic cleanup. Confirm the exact created byte population with actual commands; do not infer sizes from old notes.
  Owned paths: tools/test_document_history_rollover.py and its direct lifecycle/retention consumers, required exact historical source-evolution admission if affected, new bounded proof under docs/checkpoints/REPO-HYGIENE.24/, and normal Knowledge/book/live/task continuity. Preserve all original immutable evidence and retired capture producers.
  Planned tier: `canonical`
  Planned checks: Actual public before/after creation/removal and explicit report preservation; distinguishing cleanup inverse and exact restoration; normal/injected-failure behavior and source/destination/symlink/other-repository guards; document-history/doctrine/direct dependent proof and exact staged canonical acceptance. Keep necessary failure diagnosis under an explicit bounded retention policy rather than deleting unknown data.
  Planned canonical trigger: Recurring proof producer and runtime-created fixture storage lifecycle change.
  Claim verification: none: Source-established growth intake and scheduled ownership only; declare actual measurements before activation.
  Acceptance: A normal successful invocation preserves required durable reports and leaves no disposable fixture root, historical results remain unchanged, failure/retention semantics are explicit and verified, and the independent current cleanup23 disposition stays immutable.

  Children: `.1` producer/report safety and lifetime; `.2` verified old-view disposition; `.3` bounded task-acceptance checklist selection; `.4` unmatched-copy classification. The P1 lifetime/disposal prerequisites are .1/.2; later P2 .3/.4 follow monitor retention45.2.2 and tracked-output45.3, before feature work. The director's generated-artifact policy supersedes bulk proof archival: retain authored inputs/recipes and concise outcomes, with local outputs ignored and historical replay gaps disclosed.
  Related owned defect: project_report_path currently accepts a tracked source destination such as README.md and later write_text can overwrite it. Reproduce through the pure path helper only, without writing any source; .24.1 restricts reports to declared ignored storage, refuses overwrite/managed-run destinations and protects directory/repository boundaries.

- ID: `REPO-HYGIENE.24.1`
  Status: `done`
  Goal: Put current regression views under validated managed lifetime and keep generated reports out of authored/Git storage.
  Activation: Clean288a450e13dc27457a56e2d901aca2aace7722e4; all11 normal hooks, post-pointer and brief0 PASS. Rust/monitor cleanup is committed; no prior jobs remain.
  Scope: Exact original field in `docs/knowledge/history-fixture-verified-copy-disposal.md`.
  Acceptance: Exact original field in `docs/knowledge/history-fixture-verified-copy-disposal.md`.
  Verification tier: `canonical`
  Focused checks: Actual before/after fixture lifetime and report preservation; injected command failure with default/explicit retention in isolated run namespaces; pure path/destination guards, source identity and semantic result comparison; direct document-history/claim consumers, book/Knowledge/memory/history/whitespace and normal hooks.
  Canonical trigger: Recurring proof producer, report destination and runtime-created fixture lifecycle movement; complete the feature then run exact staged local CI before landing.
  Claim verification: `docs/claims/REPO-HYGIENE.24.1.json`

  Focused intake: Exact committed producer6ba569e0 success creates a104124416-byte legacy view after the managed child drains; its6.27MB report survives. Pure report helper accepts README.md without writing it. Repaired candidate92a3718a success/default failure/explicit retention all preserve reports and create zero legacy views; retained failure purges only its fresh isolated namespace. Twelve path/overwrite/ownership controls pass. Guard review then finds project_directory lexically accepts ROOT/..; add literal-parent refusal and a pure distinguishing control, then qualify the final source candidate. No authored source or outside path is written by a control.

  Outcome: Exact original field in `docs/knowledge/history-fixture-verified-copy-disposal.md`.

- ID: `REPO-HYGIENE.24.2`
  Status: `done`
  Goal: Qualify and remove only verified inactive generated copies in the old history-rollover-eof namespace.
  Dependencies: `REPO-HYGIENE.24.1` clean acceptance.
  Acceptance: Inventory by actual producer/source identity and boundary/liveness; preserve unmatched authored inputs, unique source data and every real Git repository. Keep original recipes/canonical documentation and concise counts, never a bulk Git proof archive. Separate exact disposed/retained populations and physical-space limits; update latest-only cleanup record.
  Activation: Clean07b219cbf0eb16262d5aa688e8bbdbf7c7bd9e2c; .24.1 canonical/all11 hooks/post-pointer PASS, promoted receipt, brief0 and clean Git.
  Scope: Exact original field in `docs/knowledge/history-fixture-verified-copy-disposal.md`.
  Verification tier: `focused`
  Focused checks: Classify exact ordinary fixture archive copies by published producer source/Git content identity; inventory all other data separately, retain unmatched authored inputs and every Git/device/symlink boundary. Real corruption/replacement/repository/link/liveness controls, pre-unlink byte/inode and final residue/retained-byte checks; history/book/Knowledge/memory/diff and normal hooks. Reuse existing bounded descriptor/lsof mechanisms where suitable; no new bulk proof archive.
  Canonical trigger: None for bounded local disposal/private recipes after canonical producer .24.1 acceptance; escalate only if shared storage/build/gate policy must change.
  Claim verification: `docs/claims/REPO-HYGIENE.24.2.json`
  Safety review: First read-only census completes before a requested stop; no deletion journal exists. Private closed-alias test accidentally observes the declared legacy namespace while its real census is active, so lsof correctly refuses it; pass the private namespace explicitly rather than weaken the observer. Review also adds per-file named-root versus held-root identity checks, with actual replacement/old-condition acceptance and repaired refusal controls. Preserve the first local plan/channels and regenerate the complete final plan after the source change; no legacy files have been removed.

  Outcome: Exact original field in `docs/knowledge/history-fixture-verified-copy-disposal.md`.

- ID: `REPO-HYGIENE.24.3`
  Status: `pending`
  Priority / scheduling: P2 after .24.2 safe disposal, before resuming feature work.
  Goal: Limit task-acceptance completion checks to the intended current checklist instead of historical checklist prose elsewhere in the task file.
  Reproduce / impact: With the new .24.1 complete checklist staged, scripts/check_diagnosis_evidence.sh rejects REPO-HYGIENE.md because a completed October history checkbox mentions the word pending when describing an already repaired placeholder defect. The checker aggregates every same-label line in the whole file. Actual first canonical attempt fails at TASK-ACCEPTANCE and is stopped143; no receipt credited. A meaning-preserving historical wording clarification avoids the immediate false refusal without changing the gate or any checklist result.
  Acceptance: Isolated-index historical-word control rejects under the old checker and accepts only a complete selected checklist under the repair; genuinely incomplete selected checklists still refuse. Preserve other task and source-evidence requirements.
  Planned tier: `canonical` because the shared gate changes.
  Claim verification: none: Scheduled checker defect and actual current refusal intake; declare controls on activation.

- ID: `REPO-HYGIENE.24.4`
  Status: `pending`
  Priority / scheduling: P2 after P1 bounded retention45.2.2 and tracked-output45.3, before feature work.
  Goal: Classify the remaining102884 regular fixture files without treating unmatched authored source variants as disposable.
  Acceptance: Establish exact producer/Git source or regeneration identities for any further removal; preserve unmatched unique sources, links and every repository boundary. Retain concise inventory/recipes and disclose historical replay limits. The2.33GB residual includes directory metadata and protected files; it is not a declared disposable population.
  Planned tier: `focused`; canonical only if shared infrastructure changes.
  Claim verification: none: Scheduled classification, no further disposal/coverage claim.

- ID: `REPO-HYGIENE.1`
  Status: `done`
  Goal: `Add .gitignore entries, untrack tool artifacts, update MEMORY.md, commit`
  Acceptance: `.gitignore` updated; `git_message_brief.txt` and `.swp` untracked; MEMORY.md current; committed`
  Verification: `memory-arch self-check exit 0; perl -c perl/LinkedSpec.pm OK; git status clean`
  Commit: `REPO-HYGIENE.1 — .gitignore: untrack tool artifacts + MEMORY.md update`

- ID: `REPO-HYGIENE.2`
  Status: `done` (2026-07-06)
  Goal: `Make local .claude/projects/ and rgx submodule dirt disappear from parent git status`
  Acceptance: `.claude/projects/` is ignored; `rgx` remains a tracked submodule/gitlink; `.gitmodules` keeps the
    `rgx` submodule and records `ignore = dirty`; local `rgx/` content is not deleted; parent `git status` no
    longer reports either local agent state or dirty submodule worktree state.
  Commit: `cf0df422097d55aaf2379cac8907319107406e6b` — `REPO-HYGIENE.2 - ignore Claude project state and rgx local dirt`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.2`.

- ID: `REPO-HYGIENE.3`
  Status: `done` (2026-07-07)
  Goal: `Remove safe generated artifacts to reclaim disk space`
  Acceptance: Scan for generated logs, macBinary `.bin` archives, common temp artifacts, mdBook output, and Rust
    target directories; delete only rebuildable generated artifacts that are safe to remove; record reclaimed-size
    evidence; keep source, fixtures, checked-in docs, and user-authored content intact; repo returns to a clean
    handoff state after commit.
  Commit: `REPO-HYGIENE.3 - remove generated artifacts`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.3`.

- ID: `REPO-HYGIENE.4`
  Status: `done` (2026-07-10)
  Goal: `Repeat safe artifact cleanup with Julia-specific cache coverage`
  Acceptance: Measure current disk pressure and generated-output sizes; delete only ignored/untracked Rust build
    output, mdBook output, Julia compiled/precompile caches, and stale temp logs proven to be regenerable; do not
    delete Julia packages, registries, environments, unrelated temp trees, source, fixtures, or user-authored data;
    record before/after evidence and return the repo to a clean committed handoff state.
  Commit: `REPO-HYGIENE.4 - clean Rust and Julia generated caches`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.4`.

- ID: `REPO-HYGIENE.5`
  Status: `done` (2026-07-17)
  Goal: `Repeat urgent safe artifact cleanup under measured low-disk pressure`
  Acceptance: Retrieve the established cleanup boundary before scanning; measure filesystem pressure and exact
    candidate sizes; prove repo outputs ignored/untracked and temp logs both provenance-identified and unwritten;
    delete only rebuildable Rust, mdBook, Dart, and Julia compiled output plus exact stale generation logs; preserve
    Julia depot data, `rgx` fixtures, unrelated temp trees, and all user-authored content; measure reclaimed space,
    synchronize durable evidence, and return the repo to a clean committed handoff state.
  Commit: `REPO-HYGIENE.5 - clean recurring generated artifacts`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.5`.

- ID: `REPO-HYGIENE.6`
  Status: `done`
  Goal: Record the due artifact review and a clean exit handoff after the lossless milestone.
  Acceptance: Census repository-owned stray artifacts and Rust target log/bin locations; delete only exact provably disposable files, preserve reusable caches and proof evidence, overwrite the cleanup date, and commit a bounded resume pointer with no required job outstanding.
  Verification tier: `focused`
  Focused checks: Read-only repository artifact census with nested repositories excluded; permitted process/run liveness inspection; memory/history/Knowledge/doctrine and diff checks; mdBook render for the clarified retention boundary.
  Canonical trigger: none; maintenance record and public clarification only, with no storage mechanism, runtime, contract or gate change.
  Commit: `REPO-HYGIENE.6 - record artifact review and exit handoff`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.6`.

- ID: `REPO-HYGIENE.7`
  Status: `done`
  Goal: Complete the due daily artifact review while retaining proof inputs and correcting the current submodule cleanup boundary.
  Verification tier: `focused`
  Focused checks: Non-following parent-checkout artifact census and explicit Rust release/incremental/deps log/bin locations; exclude nested repositories, all submodules, retained caches and managed runs; record every retained candidate and derive aggregate counts from those rows; fresh census plus direct per-file OS metadata oracle, corrupt-count and balanced-size controls; no deletion; book/Knowledge/history/memory/doctrines/diff.
  Canonical trigger: none; recurring maintenance snapshot and existing read-only policy clarification only, with no storage, gate, runtime or dependency change.
  Acceptance: Advance the latest review only after a scoped census, preserve all proof/cache artifacts, archive the actual census instrument, correct the maintained permission statement, and commit a clean resume to SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.2.1.4.1. No liveness/recovery/purge inference or other-repository write.
  Commit: `REPO-HYGIENE.7 - review artifacts and correct read-only boundary`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.7`.

- ID: `REPO-HYGIENE.8`
  Status: `done`
  Goal: Complete the due daily artifact review before the selected compiler repair while preserving all proof/cache data and repository boundaries.
  Verification tier: `focused`
  Focused checks: Non-following same-volume parent artifact census plus explicit Rust release/incremental/deps log/bin locations; exclude all submodules/nested repositories, managed runs, caches and generated book/Dart outputs. Retain each candidate; derive totals from per-file rows; fresh census and independent lstat validate; reject corrupt totals/balanced sizes, prove included/excluded fixture scope. No age-based deletion, process recovery/purge or cross-repository write. Update latest-only cleanup record, book/Knowledge/history/memory/diff and all mandatory doctrines.
  Canonical trigger: none; dated maintenance snapshot under unchanged storage/CI/runtime/dependency mechanisms.
  Claim verification: `docs/claims/REPO-HYGIENE.8.json`
  Acceptance: Exact retained census and producer/result/controls are recoverable; remove only provably safe exact targets if any, overwrite latest cleanup timestamp/disposition after verification, and commit a clean handoff to SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.6.1. No runtime/performance/liveness or fullCI claim.
  Commit: `REPO-HYGIENE.8 - retain daily artifact census` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.8`.

- ID: `REPO-HYGIENE.9`
  Status: `done`
  Goal: Complete the due daily artifact census after committed private splitter frames, preserving evidence, caches and repository boundaries.
  Verification tier: `focused`
  Focused checks: Same-volume non-following parent metadata census and three explicit Rust log/bin locations; all submodules/nested repositories, symlinks, other volumes, managed runs, caches and generated book/Dart outputs excluded. Fresh census and independent per-file lstat; aggregate/balanced-size corruptions and inclusion/exclusion fixture. Retain all candidates unless exact disposability is proved. Capture actual producer/status/full channels, render public retention teaching, and run memory/history/Knowledge/claims/diff/all doctrines.
  Canonical trigger: none; recurring metadata record under unchanged storage/CI/runtime/dependency mechanisms.
  Claim verification: `docs/claims/REPO-HYGIENE.9.json`
  Acceptance: Verify dated exact candidate rows and exclusions before overwriting latest cleanup record. No age/size-based deletion, process recovery/purge or other-repository write. Resume self-containment .1.1.1.2 from a clean committed handoff.
  Commit: `REPO-HYGIENE.9 - retain daily artifact census` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.9`.

- ID: `REPO-HYGIENE.10`
  Status: `done`
  Goal: Complete the due daily metadata census after clean Legacy diagnosis; retain evidence, caches and every repository boundary.
  Verification tier: `focused`
  Focused checks: Non-following parent metadata census and explicit Rust release/deps/incremental log-bin locations; fresh scoped census and independent per-file lstat, aggregate inflation/balanced wrong-size rejection and inclusion/exclusion fixture. Retain actual commands/exits/full channels/input guards; verify all original Legacy claim hashes before freezing; render complete book inputs and verify retention teaching. Run memory/history/Knowledge/claims/diff/all doctrines.
  Canonical trigger: none; recurring metadata record under unchanged storage/runtime/dependency/verification mechanisms.
  Claim verification: `docs/claims/REPO-HYGIENE.10.json`
  Acceptance: Retain all artifacts unless exact disposal is proved. Exclude submodules/nested repositories, symlinks, other volumes, managed runs and retained caches/generated outputs; inspect three Rust metadata locations separately. No deletion based on age/size, no process recovery/purge or other-repository writes. Commit before returning to Legacy .1.4.1.
  Commit: `REPO-HYGIENE.10 - retain daily artifact census`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.10`.

- ID: `REPO-HYGIENE.11`
  Status: `done`
  Goal: Complete the due daily artifact review after clean compiler membership, preserving all proof inputs/caches and correcting stale maintenance pointers.
  Verification tier: `focused`
  Focused checks: Same-volume non-following parent metadata census and explicit Rust release/incremental/deps log-bin locations. Exclude submodules/other repositories, symlinks, other volumes, managed runs, caches and generated Dart/book/Rust outputs before traversal; retain all candidates unless exact disposal is proved. Fresh scoped census and independent per-path lstat, aggregate inflation/balanced wrong-size controls and inclusion/exclusion fixture. Retain actual producer commands/exits/full channels/byte guards and four effective evidence controls. Verify every original compiler claim input at exact Git activation before historical freeze; render all final book inputs and verify review example/five controls. Run memory/Knowledge/history/claims/diff/all doctrines.
  Canonical trigger: None; dated metadata review and documentation pointers under unchanged storage/runtime/dependency/gate mechanisms.
  Claim verification: `docs/claims/REPO-HYGIENE.11.json`
  Acceptance: Advance the latest-only cleanup date only after the exact dated rows and source/metadata/channel/publication controls pass. No age/size-based deletion, recovery/purge or other-repository write. Own and resolve both stale index pointers, commit this bounded maintenance unit, then resume canonical membership .0.2.2 from clean HEAD.
  Commit: `REPO-HYGIENE.11 - retain daily artifact census` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.11`.

- ID: `REPO-HYGIENE.12`
  Status: `done`
  Goal: Preserve the June12 Phase0 observations as dated history and route current reach/runtime to current proof.
  Acceptance: Qualify the original dated observations without refreshing them or inferring a new universal duration. Preserve source/test/CI bytes and actual prior evidence; update Knowledge, task/live/resume/history and run focused documentation checks/normal hooks. Resume replacement repair from a clean commit.
  Verification tier: `focused`
  Focused checks: Review the original June12 card against its qualified version and the book's count-free regression description; preserve all original numerical observations as dated record text, leave production/tests/CI and the book unchanged, regenerate Knowledge Map, run memory/history/diff checks and all normal doctrines.
  Canonical trigger: None; dated documentation qualification only, with no test/runtime/contract or mechanical owner change.
  Claim verification: none: This slice qualifies the lifecycle of an existing dated record; it publishes no new measurement or performance estimate.
  Commit: `REPO-HYGIENE.12 - qualify historical Phase0 measurements` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.12`.

- ID: `REPO-HYGIENE.13`
  Status: `done`
  Goal: Review the due artifact population without deleting retained proof data or reusable caches.
  Verification tier: `focused`
  Focused checks: Read-only same-volume parent metadata census and three explicit Rust release/incremental/deps log-bin locations; exclude submodules, nested repositories, symlinks, foreign volumes, managed runs and caches before traversal. Independently verify each observed path/type/size, test aggregate and balanced-size corruption plus traversal boundary fixtures, and retain actual commands/exits/full channels with source guards. Preserve original claim hashes at exact activation; review unchanged public retention guidance; run memory/Knowledge/history/claim/diff and normal doctrines.
  Canonical trigger: None; dated retention review with no storage/runtime/contract/gate mechanism change.
  Claim verification: `docs/claims/REPO-HYGIENE.13.json`
  Acceptance: Publish exact dated metadata and effective independent controls before overwriting the latest-only date. Delete only a proved exact disposable target; otherwise zero deletion. Never traverse another repository or run recovery/purge. Commit before resuming SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.3.1.1.1.1.
  Commit: `REPO-HYGIENE.13 - retain due artifact review` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.13`.

- ID: `REPO-HYGIENE.14`
  Status: `done`
  Goal: Review the due artifact population while retaining proof data and reusable caches.
  Verification tier: `focused`
  Focused checks: Non-following same-volume parent census and three explicit Rust release/incremental/deps log-bin locations; exclude submodules/nested repositories/symlinks/other volumes/managed runs/caches before traversal. Fresh census plus independent per-file OS lstat, aggregate/balanced-size controls and traversal fixtures; actual guarded producer/exits/full-channel review and evidence controls; preserve original claim bindings; review unchanged public retention guidance; memory/Knowledge/history/claims/diff and normal hooks.
  Canonical trigger: none; dated retention review changes no storage/runtime/contract/gate mechanism.
  Claim verification: `docs/claims/REPO-HYGIENE.14.json`
  Acceptance: Retain dated exact rows and independent controls before overwriting the latest date. Delete only an exactly proved disposable target; otherwise zero removal. Recovery/purge remains prohibited under SESSION-STARTUP-READING.7. Commit before activating actual producer/input authority SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.7.2.2.0.3.1.1.1.2.1.
  Commit: `REPO-HYGIENE.14 - retain due artifact review` (Git owns identity).
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.14`.

- ID: `REPO-HYGIENE.15`
  Status: `done`
  Goal: Retain a fresh exact parent/Rust artifact metadata snapshot without removing proof data or caches.
  Verification tier: `focused`
  Focused checks: Non-following same-volume parent census and separate Rust release/incremental/deps log-bin metadata; exclude submodules/nested repositories, symlinks, other volumes, managed runs, reusable caches and every prior hygiene fixture before traversal. Fresh scoped census/independent per-file OS lstat, aggregate/balanced-size and traversal fixtures, guarded actual commands/exits/full channels and four reason-sensitive evidence controls; exact old claim preservation if applicable; review unchanged public retention guidance; Knowledge/memory/history/claim/diff and normal hooks.
  Canonical trigger: none; dated retention evidence changes no storage/runtime/public/gate mechanism.
  Claim verification: `docs/claims/REPO-HYGIENE.15.json`
  Acceptance: Retain exact dated rows/channels before overwriting the latest date. Remove only an exactly proved disposable target, otherwise zero removal. SESSION-STARTUP-READING.7 continues to prohibit recovery/purge. Capture/freezer and --capture publication are one-shot writers; final reviewer/publisher defaults readonly. Bind actual measurement/producer inputs without gratuitous mutable continuity bindings. Commit before returning to assignment required PERL-PRIVATE-FACTORY-CAPTURE.3.1.5.2; generalized-return306-input proof remains live if no bound input changes.
  Commit: `REPO-HYGIENE.15 - retain due artifact review and repair commit pointers`
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.15`.

- ID: `REPO-HYGIENE.16`
  Status: `done`
  Goal: Retain a fresh exact parent/Rust artifact metadata snapshot; remove only exactly proved disposable files and preserve proof data/caches.
  Verification tier: `focused`
  Focused checks: Non-following same-volume parent census plus separate Rust release/incremental/deps log-bin metadata. Exclude every submodule/nested repository, symlink, other volume, managed run/cache, book/Dart output and prior hygiene fixture before traversal. Retain actual guarded commands/exits/full channels, fresh scoped census/independent per-file lstat, aggregate/balanced-size/traversal fixtures and four reason-sensitive channel controls; original intersecting claim preservation if any; unchanged public retention teaching review; Knowledge/history/memory/claim/diff and normal doctrines.
  Canonical trigger: none; dated retention evidence changes no storage/runtime/public/toolchain/gate mechanism.
  Claim verification: `docs/claims/REPO-HYGIENE.16.json`
  Acceptance: Keep original snapshots immutable; advance latest date only after actual census/review completes. Zero removals is valid if no exact disposable target is proved. SESSION-STARTUP-READING.7 prohibits recovery/purge. Capture/freezer/--capture publication are one-shot writers; default final reviewer/publication are readonly. Existing book retention guidance remains accurate; no new public behavior or book prose is needed for this metadata review. Commit before readonly accepted-claim census repair .3.2.1.10, then container-cache .9. The .2 publication byte bindings stay unchanged here; .10 owns the current-namespace/fixed-baseline review defect exposed by a new unrelated claim.
  Commit: `REPO-HYGIENE.16 - retain due artifact metadata review`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.16`.

- ID: `REPO-HYGIENE.17`
  Status: `done`
  Goal: Retain a fresh exact parent/Rust artifact metadata snapshot; delete only exactly proved disposable files and preserve evidence/caches.
  Verification tier: `focused`
  Focused checks: Fixed accepted Git claim namespace and original-input census before bound writes; actual current456/full108786 readonly baseline; non-following same-volume parent census and separate Rust release/incremental/deps log-bin metadata; fresh comparison and independent per-file lstat; aggregate/balanced-size/traversal fixtures; full guarded commands/exits/channels and four reason-sensitive evidence RED controls. Review unchanged book retention teaching; Knowledge/memory/history/claim/diff and all normal doctrines. Recheck current callback publication after adding this unrelated claim.
  Canonical trigger: none for dated retained metadata; no public, runtime, storage/toolchain/gate mechanism changes.
  Claim verification: `docs/claims/REPO-HYGIENE.17.json`
  Acceptance: Preserve all original dated snapshots. Update the latest-only cleanup date only after actual census and live reviewer complete. Zero removals is valid when no exact disposable target is proved. SESSION-STARTUP-READING.7 prohibits recovery/purge; no liveness or deletion work is authorized by this review. Capture/freezer and --capture publication are one-shot; final reviewers/publication default readonly. No new structural fact or public behavior is introduced; existing Knowledge/book teaching stays accurate. Commit before resuming attached parser .5.1.1. No independent helper/private/parent/canonical admission.
  Commit: `REPO-HYGIENE.17 - retain due artifact metadata review`; derive accepted hash from Git.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.17`.

- ID: `REPO-HYGIENE.18`
  Status: `done`
  Goal: Retain current parent/Rust artifact metadata and verify the existing retention boundary; delete only exactly proved disposable files.
  Verification tier: `focused`
  Focused checks: Fixed accepted claim namespace/all original bindings and actual readonly baseline before shared writes; non-following same-volume parent census plus separate Rust release/incremental/deps log-bin metadata; fresh comparison, independent lstat, size/traversal fixtures and four full-channel evidence controls. Verify historical publication/projection, exact Knowledge header-only overlays/full population, current book source/includes/rendered route, both chronology checks, memory/claim/diff and all normal doctrines.
  Canonical trigger: none; a dated retention observation and current proof routes change no public/runtime/storage/toolchain/gate mechanism.
  Claim verification: `docs/claims/REPO-HYGIENE.18.json`
  Acceptance: Keep all dated evidence/caches; update the latest date only after actual census and live review. Zero removals is valid without an exactly proved disposable target. No liveness/recovery/purge or new callback/private/parent admission. Retire one-shot capture writers and provide a readonly current review. The retained mode-reader correction adds one complete dated engineering record; no other engineering chronology changes. Commit before if/while .5.2; no dirty pivot.
  Commit: `REPO-HYGIENE.18 - retain due artifact review and input custody`; Git owns accepted identity.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.18`.

- ID: `REPO-HYGIENE.19`
  Status: `done` / focused-signoff-complete
  Goal: Retain current parent/Rust artifact metadata and complete public compiler-summary evidence from the warranted canonical run; preserve all evidence/caches and update the latest review date.
  Verification tier: `focused`
  Focused checks: Preserve whole550-input/128458-byte accepted capacity publication and actual readonly baseline against the fixed accepted claim namespace before shared writes. Actual non-following same-volume parent and separate Rust release/incremental/deps metadata, fresh census, independent lstat, size/traversal fixtures and full-channel controls. Retain the complete successful canonical log, original staged receipt and partial/final observation records; independently verify per-line compiler-summary identity/phase/count with effective omissions, swapped crate/count, forged receipt/log and exact restorations. Complete original/current Knowledge and header/body custody, book/includes/rendered current route, both histories, memory/claim/whitespace and all normal doctrines.
  Canonical trigger: none — this dated retention/public-output observation changes no public/runtime/storage/toolchain/gate mechanism. The accepted .5.8 canonical receipt is retained as observed evidence; this leaf grants no new canonical/private/parent admission.
  Claim verification: `docs/claims/REPO-HYGIENE.19.json`
  Acceptance: Keep every dated proof and reusable cache; zero removals is valid without a proven disposable target. No liveness/recovery/purge or concurrent adversarial guarantee. Preserve separate partial/final log observations and old1870/26 baseline as dated evidence. New7093 compiler-reported PGEN summaries are output observations, not distinct bugs, comparable configurations or an internal cause. Existing RUST-DEPENDENCY-WARNING-ZERO.1 owns the fuller public census and .2 owns upstream reporting/evaluation behind active residual repair; no dependency implementation inspection or source-changing cargo suggestion. Record/schedule this finding durably here without closing that program. Commit before .7; no dirty pivot.
  Commit: `REPO-HYGIENE.19 - retain artifact and compiler-summary evidence`; Git owns accepted identity.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.19`.

- ID: `REPO-HYGIENE.20`
  Status: `done` / focused proof; normal landing required
  Goal: Inspect dated parent/Rust artifact metadata and retained toolchain conventions; preserve evidence/caches unless an exact disposable target is proved safe; refresh the latest-only record.
  Verification tier: `focused`
  Focused checks: Whole accepted10 custody and actual readonly baseline before tracked writes; non-following parent and explicit Rust log/bin census, fresh comparison and independent per-file lstat; retained Dart/Julia/Lua conventions; actual metadata/channel falsifiers and restoration; current source/claim binding, complete affected book render with effective marker control, core scalar numeric consumer, Knowledge, both bounded histories, memory/whitespace and all normal doctrines.
  Canonical trigger: none — ordinary dated maintenance; the accepted10 canonical receipt is retained, with no new public/runtime/infrastructure admission.
  Claim verification: `docs/claims/REPO-HYGIENE.20.json`
  Commit subject: `REPO-HYGIENE.20 - review retained project artifacts`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.20`.

- ID: `REPO-HYGIENE.21`
  Status: `done` / focused proof; normal landing required
  Goal: Perform the dated non-following parent/Rust artifact review; retain proof and caches unless an exact target is proved disposable; refresh the latest-only record.
  Verification tier: `focused`
  Focused checks: Whole accepted12/source custody and live-claim intersection census; two non-following metadata censuses, independent per-file lstat, six Rust locations and toolchain conventions; effective metadata/custody/input controls; complete supplied book render and missing-marker control; unchanged core scalar consumer; Knowledge/history/memory/whitespace and all normal doctrines.
  Canonical trigger: none — ordinary dated maintenance, preserving the accepted12 receipt without new runtime/public contract/infrastructure admission.
  Claim verification: `docs/claims/REPO-HYGIENE.21.json`
  Commit subject: `REPO-HYGIENE.21 - review retained project artifacts`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.21`.

- ID: `REPO-HYGIENE.22`
  Status: `done`
  Goal: Perform the next due same-volume artifact review after API planning1, then resume Rust signed-selector17.3.
  Verification tier: `focused`
  Focused checks: Non-following parent/six-location Rust census, repeated actual channels and independent per-file/population metadata; traversal and corrupted-record RED controls; retained producer/input identities; book rendering and focused Perl syntax; history, memory, whitespace and all normal doctrine hooks.
  Canonical trigger: none: Dated maintenance and retention only; no runtime, public contract, dependency, storage policy or gate change.
  Claim verification: `docs/claims/REPO-HYGIENE.22.json`
  Acceptance: Read existing hygiene/knowledge authorities; guard every other Git repository/submodule, symlink, volume and active process boundary. Review parent artifacts and documented Rust/Dart/Julia/Lua locations. Delete only exact proved-disposable project-owned targets, preserving every proof, required log and useful cache otherwise. Capture actual disposition and independent controls before claims; overwrite the latest-only cleanup record after completion. Update book/live pointers and commit before Rust17.3. No recovery/purge or global-cache deletion is authorized by this queue entry.
  Commit: `REPO-HYGIENE.22 - review retained artifacts with independent population checks`.
  Narrative epoch: `TYPE-REFERENCE-BOOK.1.2.23.4.29`; exact accepted source via `bash tools/run_python_project_data.sh tools/read_task_narrative.py --tree REPO-HYGIENE --epoch TYPE-REFERENCE-BOOK.1.2.23.4.29 --id REPO-HYGIENE.22`.

## Current Frontier

| Order | Leaf | Status | Why next |
| --- | --- | --- | --- |
| 0 | `REPO-HYGIENE.24` | `pending` | Owned P2 after feature admission17.7; current PNT returns directly to Julia17.5. |
| 1 | `REPO-HYGIENE.23` | `done` | Verified allocated Rust105.2GiB/history111.0GiB removal, lossless archive52.7MiB; protected evidence retained. |
| 2 | `REPO-HYGIENE.22` | `done` | Dated retention review verified; Rust17.3 follows clean landing. |
| 3 | `REPO-HYGIENE.21` | `done` | Previous dated retained review; original proof remains unchanged. |
| 4 | `REPO-HYGIENE.20` | `done` | Due retained review at clean79c68715; resume pipeline11 after normal landing. |
| 5 | `REPO-HYGIENE.19` | `done` | Retained metadata/public-output review; fixture .7 follows clean landing. |
| 6 | `REPO-HYGIENE.3` | `done` | User-requested urgent cleanup of safe generated artifacts, including Rust target directories and mdBook output |
| 7 | `REPO-HYGIENE.4` | `done` | Reclaimed about 20G from Rust/mdBook output, Julia compiled caches, and proven stale generation logs without deleting depot or unrelated temp content |
| 8 | `REPO-HYGIENE.5` | `done` | Reclaimed 16G from measured rebuildable caches and 15 provenance-checked stale generation logs. |
| 9 | `REPO-HYGIENE.6` | `done` | Due October1 census retains proof/cache artifacts and records the requested exit handoff. |
| 10 | `REPO-HYGIENE.7` | `done` | Due October2 review after clean instrument recovery; retain proof/cache data and enforce other-repository exclusion. |
| 11 | `REPO-HYGIENE.8` | `done` | Due October3 review after clean diagnosis; preserve proof inputs/cache and return to compiler .6.1. |
| 12 | `REPO-HYGIENE.9` | `done` | Due October4 review after clean private frames; preserve evidence and resume eleven producer hooks. |
| 13 | `REPO-HYGIENE.10` | `done` | Due October6 review after clean Legacy diagnosis; preserve evidence and resume eight call/return/push producers. |
| 14 | `REPO-HYGIENE.11` | `done` | Due October7 review after clean compiler membership; retain proof/cache data and fix maintenance pointers before canonical .0.2.2. |
| 15 | `REPO-HYGIENE.12` | `done` | Historical observations qualified; check history capacity before private handoff. |
| 16 | `REPO-HYGIENE.13` | `done` | Due dated metadata review; preserve proof data and resume residual-producer diagnosis. |
| 17 | `REPO-HYGIENE.14` | `done` | Due dated retained review at the clean foundation boundary. |
| 18 | `REPO-HYGIENE.15` | `done` | Due October10 metadata review retains evidence/caches and repairs historical commit pointers; resume assignment required .5.2. |
| 19 | `REPO-HYGIENE.16` | `done` | Due October11 retained review verified; readonly claim-census .3.2.1.10 precedes cache .9 and giant kind .3. |
| 20 | `REPO-HYGIENE.17` | `done` | October16 metadata/full channels/zero removals verified; attached parser .5.1.1 follows. |
| 21 | `REPO-HYGIENE.18` | `done` | Dated metadata and full historical custody verified; readonly155/full40701 passes; resume if/while .5.2 after clean commit. |
| 22 | `REPO-HYGIENE.44` | `done` | Requested local cleanup completed after the verified main push. |
| 23 | `REPO-HYGIENE.45` | `done` | Removed the director-authorized standalone RGX replay checkout. |

## Decisions

- `2026-06-16`: `.gitignore` entries for `*.swp`, `.DS_Store`, `git_message_brief.txt`. These are tool artifacts that should never be tracked.
- `2026-07-06`: `.claude/projects/` is local agent state. `rgx/` is a real submodule; because it is tracked as a
  gitlink, it should not be `.gitignore`d or untracked. Local dirt inside it is handled by `.gitmodules`
  `ignore = dirty`.
- `2026-07-07`: Rust `target/` trees and mdBook `book/` output are generated/rebuildable artifacts and may be
  deleted for disk-space recovery when the repo is otherwise handoff-ready.
- `2026-07-10`: Julia's generated compiled/precompile output lives under depot `compiled/` directories, including
  the dedicated test depot and the user depot. Those `compiled/` directories are regenerable cleanup targets;
  packages, registries, environments, logs, scratchspaces, and artifacts are distinct and remain preserved.
- `2026-07-10`: Large `/private/tmp` logs may be deleted only after their headers identify a completed repo
  generation run and process/`lsof` checks show no writer. Do not blanket-delete `/private/tmp`; unrelated agent,
  application, and other-project temp trees remain outside this cleanup boundary.

## Open Questions

- None.

## Blockers

- None.

## Acceptance Checklist — REPO-HYGIENE.15

- [x] **REPRODUCE / ISSUE** — Latest October9 date is over24h old at the clean generalized-return boundary. Two old completed hygiene records still contain unfilled commit identifiers.
- [x] **ROOT CAUSE (WHY + WHERE)** — Daily metadata changes independently of prior retained snapshots. Git task diffs show .1/.2 original commits introduced those placeholders; targeted subject/stat/parent metadata audit identifies the admissions, distinct from later .1 hash-sync refreshes.
- [x] **FIX** — Retain the exact parent/Rust census and actual channels, refresh only latest date/current pointers, exclude every prior fixture and retain all proof/caches. Correct only two historical commit projections; no source/pin/public behavior change.
- [x] **ADDRESSED (verified)** — Dated13433 parent rows/15594802423 bytes; separate three Rust metadata populations; fresh census/independent per-file lstat/size/traversal and four reason-sensitive evidence controls PASS. Readonly19-input7303-byte claim reconstructs; no original live claim intersects the changed surfaces.
- [x] **NO REGRESSION** — Zero files removed. Submodules/other repositories, symlinks, other volumes, managed runs/caches and prior fixtures are excluded. Existing public retention teaching remains accurate; no runtime/generated/toolchain/contract change requires broader CI.
- [x] **LOCKSTEP** — Cleanup record, Knowledge1339/10272, current roadmap/index/live/history/resume and historical commit projections align. Memory/claim/history/whitespace and normal all-doctrine hooks govern landing before the clean assignment handoff. Recovery/purge remains prohibited.

## Acceptance Checklist — REPO-HYGIENE.16

- [x] **REPRODUCE / ISSUE** — October10 cleanup is over24h old at clean fc96936fb; retain a new dated parent/Rust metadata review. Current-namespace/fixed-baseline proof-routing risk has a separate next repair owner .3.2.1.10.
- [x] **ROOT CAUSE (WHY + WHERE)** — Filesystem metadata changes independently of old snapshots. Guarded census excludes all prior hygiene fixtures and non-owned/reusable boundaries before traversal; independent per-file OS lstat tests each retained size. Readonly census defect source location is .2-review.py:291-295, with actual absent-path Git confirmation.
- [x] **FIX** — Retain the exact dated snapshot/actual channels and refresh only current maintenance records/pointers. Zero removals. Retain preceding readonly publication baseline before adding the unrelated new claim; .10 owns the actual refusal and bounded new-reviewer repair.
- [x] **ADDRESSED (verified)** — Parent14888/16643190359; separate incremental483/2390809875, release absent/deps0. Fresh metadata, balanced-size/traversal/four channel controls and readonly24/9306 publication PASS. No prior live byte-binding intersection.
- [x] **NO REGRESSION** — Zero files removed; submodules/other repositories, symlinks/other volumes, managed runs/cache/book/Dart outputs and every prior hygiene fixture excluded. Existing book teaching reviewed unchanged. No runtime/toolchain/storage/public change; no full CI trigger.
- [x] **LOCKSTEP** — Latest-only cleanup record, reused Knowledge1349/10390, current roadmap/index/live/history/MEMORY and owned next repair align. Both history pressure checks, scripts/check_memory_architecture.sh, git diff --check and normal all-doctrine hooks govern landing; recovery/purge remains prohibited.

## Verification Log

| Date | Leaf | Checks | Result |
| --- | --- | --- | --- |
| `2026-12-16` | `REPO-HYGIENE.38` | Guard controls, exact aliases, abandoned markers, Rust inode and du census, offline CLI, residue and book | PASS. Exact commands and scope in `docs/checkpoints/REPO-HYGIENE.38/REVIEW.md`. |
| `2026-10-02–24` | `.7`–`.16`, `.22` | Exact dated checks at `d5ee2d614:docs/tasks/REPO-HYGIENE.md` under Verification Log. | Dated snapshots and lifecycle qualifications. |
| `2026-06-16–10-01` | `.1`–`.6` | Exact checks and results at `c5a090a43:docs/tasks/REPO-HYGIENE.md` under Verification Log. | Initial policy, build cleanup and retained artifact review. |

## Commit Log

| Leaf | Commit subject or reference | Notes |
| --- | --- | --- |
| `REPO-HYGIENE.38` | `REPO-HYGIENE.38: reclaim verified local artifacts` | December 16 cleanup; resume startup `.59.1`. |
| `REPO-HYGIENE.22` | `REPO-HYGIENE.22 - review retained artifacts with independent population checks` | Dated retention only; Rust17.3 follows clean landing. |
| `REPO-HYGIENE.16` | `REPO-HYGIENE.16 - retain due artifact metadata review` | Dated actual metadata/zero removals and preceding readonly baseline; .10 before cache .9. |
| `REPO-HYGIENE.15` | `REPO-HYGIENE.15 - retain due artifact review and repair commit pointers` | Dated metadata/full channels, zero removals, old attribution repaired; resume assignment required .5.2. |
| `REPO-HYGIENE.12` | `REPO-HYGIENE.12 - qualify historical Phase0 measurements` | Dated observations preserved; private replacement handoff resumes after capacity check. |
| `REPO-HYGIENE.11` | `REPO-HYGIENE.11 - retain daily artifact census` | Exact dated metadata/full channels; zero removals, resume canonical membership .0.2.2. |
| `REPO-HYGIENE.10` | `REPO-HYGIENE.10 - retain daily artifact census` | Exact metadata/actual-channel/book proof; zero removals, resume Legacy call/return/push. |
| `REPO-HYGIENE.9` | `REPO-HYGIENE.9 - retain daily artifact census` | Actual full channels and independent metadata; preserve evidence/cache and return to eleven statement hooks. |
| `REPO-HYGIENE.8` | `REPO-HYGIENE.8 - retain daily artifact census` | Dated snapshot/current OS metadata proof; preserve artifacts and return to .6.1. |
| `REPO-HYGIENE.7` | `REPO-HYGIENE.7 - review artifacts and correct read-only boundary` | Due review preserves all proof/cache data and excludes every other repository. |
| `REPO-HYGIENE.6` | `REPO-HYGIENE.6 - record artifact review and exit handoff` | Due review preserves evidence and caches; clean resume continues .1.1.3.4. |
| `REPO-HYGIENE.5` | `REPO-HYGIENE.5 - clean recurring generated artifacts` | Exact ignored caches and 15 stale generation logs removed; 16G reclaimed; depot and unrelated content preserved. |
| `REPO-HYGIENE.2` | `REPO-HYGIENE.2 - ignore Claude project state and rgx local dirt` | `.claude/projects/` ignore plus `rgx` submodule local-dirt ignore. |
| `REPO-HYGIENE.3` | `REPO-HYGIENE.3 - remove generated artifacts` | Removed ignored/untracked `rust/target` and mdBook build output; left `rgx` corpus artifacts intact. |
| `REPO-HYGIENE.4` | `REPO-HYGIENE.4 - clean Rust and Julia generated caches` | Depot-aware cache and provenance-checked temp-log cleanup; preserved package, registry, and unrelated temp data. |
| `REPO-HYGIENE.1` | `d07ee79ea073823c06711b0cc2cf3516d0f172b6` | Original ignore/untracking admission; later hash-sync commits are historical pointer refreshes, superseded by ADR0065. |

## Changelog

- `2026-10-24`: .22 completes the due retained metadata review with independent population checks; zero removals. The current book/Knowledge and latest-only date agree; Rust17.3 follows clean Git.

- `2026-10-23`: .21 completes the due retained review, accepted12 custody and current book example; no removals. Resume director-priority signed17.

- `2026-10-11`: .16 metadata review retained all outputs. Exact chronology in `b8c281d64:docs/tasks/REPO-HYGIENE.md`.

- 2026-10-09: `.14` completes the due retained metadata review at the clean foundation boundary; producer/input authority .2.1 follows.

- 2026-10-08: `.13` completes the due retained metadata review and resumes private residual-producer diagnosis.

- 2026-10-08: `.12` qualifies the historical Phase0 card without a new census or timing claim; resumes private replacement work after history-capacity review.

- 2026-10-07: `.11` verifies the due retained census with zero removals, corrects stale maintenance pointers and resumes canonical membership .0.2.2 after clean commit.

- 2026-10-06: `.10` verifies the due retained census with zero removals and returns to Legacy .1.4.1 after a clean commit.

- 2026-10-04: `.9` verifies due metadata/actual-channel/book proof with zero removals, preserves all inputs/caches and resumes eleven statement event hooks.

- 2026-10-03: `.8` completes the due source-bound census/live metadata controls with zero removals, retains proof/cache data and returns to residual event repair.

- `2026-10-02`: Complete REPO-HYGIENE.7 after clean e3ed7cc824; retain the dated census and archived instruments, correct the current read-only boundary, then resume claim-policy adoption.

- `2026-10-01`: Complete REPO-HYGIENE.6 after clean2aeed31ff; record a conservative zero-deletion census and the director-requested exit handoff.

- `2026-06-16`: Created task tree. Completed REPO-HYGIENE.1 — .gitignore updated, tool artifacts untracked, MEMORY.md current.
- `2026-07-06`: Completed REPO-HYGIENE.2 — `.claude/projects/` ignored and `rgx` kept as a submodule with
  `ignore = dirty` for local worktree noise.
- `2026-07-07`: Completed REPO-HYGIENE.3 — removed ignored/untracked `rust/target` and mdBook build output,
  reclaiming roughly 5.2G plus 7.0M; preserved `rgx` submodule `.log`/`.bin` corpus artifacts.
- `2026-07-10`: Completed REPO-HYGIENE.4 — reclaimed roughly 20G from regenerated Rust/mdBook output, Julia
  compiled/precompile caches, and twelve stale repo generation logs; preserved Julia depot content, unrelated temp
  trees, and all source data.
- `2026-07-17`: Completed REPO-HYGIENE.5 — reclaimed 16G from ignored Rust/Dart output, two Julia compiled
  caches, and fifteen provenance/liveness-checked stale generation logs; preserved depot content, the unrelated
  18G `claude-501` tree, unknown temp trees, `rgx` corpus artifacts, and all tracked content.

- `2026-10-10`: .15 metadata review retained all outputs and repaired commit pointers. Exact chronology in `b8c281d64:docs/tasks/REPO-HYGIENE.md`.

## Acceptance Checklist — REPO-HYGIENE.17

- [x] Original fixed Git claim namespace reviewed before bound writes; zero live intersections.
- [x] Actual predecessor readonly456/full108786 baseline retained; it still passes after adding the new claim.
- [x] Full parent/Rust census, fresh comparison and independent lstat retained with guarded command exits and both channels.
- [x] Size/traversal fixtures and four reason-sensitive actual-channel RED controls pass; zero removals and latest-only date updated.
- [x] Book/Knowledge teaching reviewed and unchanged; existing evidence/caches and every repository boundary preserved.
- [x] Readonly22/full9417 claim, chronology/memory/diff and normal doctrine hooks govern focused clean landing.

## Acceptance Checklist — REPO-HYGIENE.18

Completed the October 16 retention review with independent mode and reader
checks. The exact accepted checklist is retained at
`67e2bb0d5:docs/tasks/REPO-HYGIENE.md` under `REPO-HYGIENE.18`.

## Acceptance Checklist — REPO-HYGIENE.24.1

The managed report repair passed the native and rejection checks. The exact
accepted checklist is retained at
`a4eabffcd:docs/tasks/REPO-HYGIENE.md` under `REPO-HYGIENE.24.1`.

## Acceptance Checklist — REPO-HYGIENE.24.2

- [x] **REPRODUCE / ISSUE** — Exact942973-entry legacy census/588 runs, with88 retained canonical Git history inputs; large completed fixture copies survive their original runs.
- [x] **ROOT CAUSE (WHY + WHERE)** — The formerly fixed scratch lifetime accumulates copies; source provenance distinguishes716184 exact copies from102884 unmatched regular files. First private liveness scope and missing active-root name check are resolved before disposal.
- [x] **FIX** — Only hash-qualified current-owner/device single-link copies unlink through checked directory handles. Preserve all unmatched bytes, link targets, directories and repository boundaries; no bulk Git proof archive.
- [x] **ADDRESSED (verified)** — Native0/716184 removed, exact226789 retained entries. Twelve controls/ten refusals PASS, including actual active-root replacement and open-alias detection.
- [x] **NO REGRESSION** — Public post-disposal41 checks PASS; managed run absent and588 legacy directories unchanged. No broader language/backend admission; git diff --check and normal doctrines govern focused landing.
- [x] **LOCKSTEP** — Book/Knowledge/claim/task/frontier/live/memory and latest-only cleanup record describe exact disposed and retained sets; broader provenance4.2 remains open.
