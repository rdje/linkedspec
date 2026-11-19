# COMMIT WORKFLOW

This document defines the standard commit workflow for this repository so any new AI (or human contributor) can run it consistently.

## Goal
- Preserve technical continuity between sessions.
- Keep commit history clean and professional.
- Ensure accepted work is documented before commit.

## Files involved and exact purpose

### 1) `git_message_brief.txt`
- **Type:** temporary commit message file.
- **Purpose:** commit subject/body source for `git commit -F`.
- **Lifecycle:**
  - Populate before commit.
  - Use as commit message input.
  - Clear immediately after successful commit.
- **Important:** this file is workflow tooling and should remain untracked.

### 2) `CHANGES.md`
- **Type:** persistent, git-tracked bounded technical-change hot shard over immutable history.
- **Purpose:** record what changed, why, and how it was validated.
- **Lifecycle:** prepend one complete `## ` record for each accepted implementation slice, then run
  `perl tools/roll_document_history.pl --surface change_history --check` before staging. If the check requires a
  rollover, run the same command with `--apply`, inspect the atomic root/manifest/segment changes, and re-run
  `--check`.
- **Important:** the stable root is capped at 512 lines / 65,536 bytes. Exact older records are immutable under
  `docs/history/changes/` and queryable with
  `perl tools/read_document_history.pl --surface change_history --grep '<literal>'` or `--all`.

### 3) `DEVELOPMENT_NOTES.md`
- **Type:** persistent, git-tracked bounded engineering-notes hot shard over immutable history.
- **Purpose:** capture architecture insights, design rationale, migration notes, and key implementation details for future maintainers/AI sessions.
- **Lifecycle:** prepend one complete dated record whenever meaningful technical understanding or workflow-relevant
  implementation detail is added, then run
  `perl tools/roll_document_history.pl --surface engineering_notes --check` before staging. If the check requires
  a rollover, run the same command with `--apply`, inspect the atomic root/manifest/segment changes, and re-run
  `--check`.
- **Important:** the stable root is capped at 512 lines / 65,536 bytes. Exact older notes are immutable under
  `docs/history/development-notes/` and queryable with
  `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'` or `--all`.

### 4) `MEMORY.md`
- **Type:** git-tracked **resume pointer** (memory layer A of `MEMORY_ARCHITECTURE.md`).
- **Purpose:** point a resuming agent — in any model or harness — at *now*: the clean leaf-activation commit, the active task-tree frontier leaf, the single next action, and any in-flight uncommitted work. Derive current commit identity from Git (`git rev-parse HEAD`); never embed a commit's own hash in that commit.
- **Lifecycle:** **overwrite** the current-state block each accepted slice; do **not** append. Keep the file within its size cap (≤ ~60 lines), which `scripts/check_memory_architecture.sh` enforces.
- **Important:** this file is the bounded resume pointer, **not** a cumulative log. Its history lives in git (layer D); per-unit detail lives in the task-trees (layer B); durable cross-cutting facts live in `docs/decisions/` (layer C). If a `MEMORY.md` edit would exceed the cap, that content belongs in B or C instead.

### 5) `LIVE_ACHIEVEMENT_STATUS.md`
- **Type:** persistent, git-tracked live batch status.
- **Purpose:** preserve current batch progress, latest completed slice, and immediate next direction for crash recovery and handoff.
- **Lifecycle:** overwrite the fixed `Current Activity`, `Latest Completed Slice`, and `Next Action` sections for
  each accepted slice; retain at most sixteen one-line `Recent Completions` rows; keep the `History` query section.
- **Important:** this file is a bounded current view (≤256 lines / 32,768 bytes), not a cumulative chronology.
  Exact older bytes live in `docs/history/live-achievement-status/manifest.jsonl` plus immutable segments and are
  reconstructed with `perl tools/read_document_history.pl --surface live_status --all`.

### 6) Source/test/docs changed by the task
- Examples: `perl/LinkedSpec.pm`, `t/phase0_regression.t`, `USER_GUIDE.md`, etc.
- Stage only files that belong to the completed task slice.

### 7) `docs/linkedspec-book/`
- **Type:** persistent, git-tracked public documentation book.
- **Purpose:** explain LinkedSpec to the outside world: what it does, how it works, why it is designed that way, and how to use it.
- **Lifecycle:** evolve alongside the project; update when public-facing behavior, architecture understanding, rationale, or user-facing surfaces change materially.
- **Important:** this book is a public product surface, not a crash-recovery log.

## Commit cadence (when to run this workflow)
- Run after a task/activity slice is completed and accepted.
- Preferred granularity: one coherent, validated change slice per commit.
- Typical trigger: after implementation + tests are green.
- For task-tree-managed work: run after each completed leaf; one commit per leaf before selecting another leaf.

## Verification tiers (mandatory from atomic 235 onward)

Every new leaf commit records exactly one `Verification tier`, one `Focused checks` selection, and one
`Canonical trigger` in its owning task-tree node. The registered `VERIFICATION-CADENCE` doctrine rejects a staged
slice that omits or duplicates those lines.

### `focused` — ordinary commit default

Use `Verification tier: focused` for an ordinary, bounded implementation or documentation leaf. Run:

- the exact changed-behavior tests, including RED/GREEN proof when behavior is added or corrected;
- the direct-dependent compatibility matrices and the relevant backend/component local gate;
- all registered doctrines, Knowledge synchronization, both bounded-history pressure checks, and
  `git diff --check`;
- mdBook rendering when the public book changes.

The complete `tools/run_ci_local.sh` gate is not required for an ordinary focused commit. If focused evidence
exposes cross-cutting uncertainty, escalate that leaf to `canonical` before landing it.

### `canonical` — batch/push and designated boundaries

Use `Verification tier: canonical` for admission/promotion, milestone or parent closeout, public/cross-backend
contract or generated-format movement, dependency/toolchain changes, CI/hook/gate changes, and storage/path/
doctrine infrastructure. The checker also forces canonical tier when the staged paths themselves change these
mechanical owners.

After staging the exact candidate, run `bash tools/run_ci_local.sh`. The gate refuses unstaged tracked or
untracked non-ignored inputs and writes a project-local receipt bound to base `HEAD` plus a read-only SHA-256 of
Git's full-index binary staged diff.
Pre-commit rejects a canonical-tier commit without that exact receipt. Post-commit may promote the receipt to the
new committed `HEAD`, and `.githooks/pre-push` reuses it only when it matches exactly; otherwise pre-push runs the
canonical gate once. Any intervening focused commit invalidates the prior receipt by Git identity.

The batch rule therefore becomes: focused validation and one commit per ordinary slice; one canonical run at the
final clean push boundary, unless a designated canonical leaf required it earlier. Local hooks remain bypassable,
so a bypass is visible workflow non-compliance, not an enforcement impossibility.

## Publishing measured claims

Follow the local three-leg contract in `DOCTRINE_ENFORCEMENT.md` section 12 (ADR `0126`).
Every new leaf declares one ``Claim verification: `docs/claims/LEAF.json` `` record, or
`Claim verification: none: <why this slice publishes no new measurement>`.
The registered `CLAIM-VERIFICATION` check validates disclosure and tracked byte identities;
selected tests and canonical CI establish behavior. It never executes recorded commands.

Review template for each published measurement:

- **Claim / scope:** exact question, population, item/container granularity and live or historical boundary.
- **Re-derive:** actual command and retained result; disclose an unavailable leg with a repair owner.
- **Falsify:** competing hypothesis, distinguishing independent/historical oracle, and observed RED control.
- **Durability:** tracked authored producer, instrument, recipes and source inputs; regenerate outputs locally. Never track generated proof payloads, snapshots, reports or derived indexes (`GENERATED_ARTIFACT_POLICY.md`). Disclose unavailable historical replay; derive or hash-gate changing constants.
- **Limits:** missing legs, stochastic interval/method, unassessed routes and prior adjudications; named instances and contract numbers are exact.

Run `bash scripts/check_claim_verification.sh` with the selected proof. New records belong
under `docs/claims/`, one bounded unit per leaf. Keep broader audit completion with its
existing task owner rather than inferring it from a newly passing record.

## Required pre-commit validation
- Run relevant syntax/tests for the task.
- Record and run the task-tree leaf's selected `focused` or `canonical` verification tier as defined above.
- Run both bounded chronology checks on every accepted slice:
  - `perl tools/roll_document_history.pl --surface change_history --check`
  - `perl tools/roll_document_history.pl --surface engineering_notes --check`
- For LinkedSpec action-rewriter slices, standard gate is:
  - `perl -c perl/LinkedSpec.pm`
  - `perl -c -Iperl t/phase0_regression.t`
  - `prove -v -Iperl t/phase0_regression.t`

## Documentation Layers
- Keep the public book and the continuity docs separate.
- `docs/linkedspec-book/` is the public-facing explanation of LinkedSpec.
- `CHANGES.md`, `DEVELOPMENT_NOTES.md`, `MEMORY.md`, `LIVE_ACHIEVEMENT_STATUS.md`, roadmap notes, and the workflow described here exist for interruption recovery, handoff continuity, and execution hygiene. Older changes/notes chronology is read through the repository-local manifests rather than loading the immutable archive wholesale.
- Updating continuity docs does **not** replace updating the public book when a slice changes what users or outside readers need to understand.

## Exact workflow steps

1. **Inspect current state**
   - Review status/diff and confirm commit scope.
   - Ensure unrelated artifacts are excluded (for example swap files).

2. **Update persistent docs**
   - Prepend concise but precise complete records to:
     - `CHANGES.md` (one `## ` record)
     - `DEVELOPMENT_NOTES.md` (one dated record or complete `## ` section)
   - Run both `tools/roll_document_history.pl --check` commands from Required pre-commit validation. A required
     rollover is part of this same slice: run `--apply`, inspect the new immutable segment plus manifest/root
     changes, and re-run `--check`. The tool archives only complete clean-HEAD suffix records and refuses to
     archive uncommitted new records.
   - Overwrite the current sections of `LIVE_ACHIEVEMENT_STATUS.md`; do not append historical paragraphs. Keep at
     most sixteen recent one-line rows and preserve its exact history-query section.
   - **Overwrite** the current-state block in `MEMORY.md` (the bounded resume pointer, layer A — do not append; keep within the size cap). Set `activation_commit` to the current clean `HEAD` from which this leaf started; write the remaining fields as the intended clean post-landing handoff (completed leaf/subject, next action, and no in-flight uncommitted work). Git remains the current-commit authority. If the slice established a durable cross-cutting fact, add or refresh a record under `docs/decisions/` (layer C).
   - If the completed activity belongs to a task-tree leaf, update the owning `docs/tasks/*.md` file (node status, verification log, commit log, blockers, decisions, and changelog). For a partitioned tree, locate that owner with `perl tools/read_task_tree.pl --tree <tree> --id <stable-id>` and keep new evidence in the mutable semantic part, not the bounded root or immutable history part.
   - After changing a mutable partitioned task part, run `perl tools/update_task_tree_index.pl --tree <tree>` in the same slice to refresh its ignored local output. Never stage generated indexes or their temporaries. Readers and gates derive current counts/digests from authored declarations/parts; staged validation uses staged blobs.
   - Include validation commands/results.
   - If the slice changes the public understanding of LinkedSpec, update `docs/linkedspec-book/` too.
   - If a slice adds, renames, or materially clarifies DSL methods, treat user-facing documentation as required completion work: update the relevant guides with clear semantics and extensive worked examples, and backfill older methods in that same user-facing family when the documentation is still too thin for confident adoption.

3. **Prepare commit message**
   - Populate `git_message_brief.txt` with:
     - Short subject line.
     - Focused body (what changed).
   - For task-tree-managed work: identify the completed leaf ID in the commit subject or first body line.
   - Do **not** add an automatic `Co-Authored-By` line unless it is explicitly requested for the current contribution.

4. **Stage intended files only**
   - Stage source/test/docs for the slice.
   - Do not stage generated artifacts, including proof output. Review the staged diff and run `bash scripts/check_generated_artifacts.sh`; forced additions are checked too. A new generator must declare its ignored destinations in `doctrine/generated_artifacts.json` or an owned source declaration under `doctrine/generated_artifacts/`.
   - Ensure the staged `MEMORY.md` is the exact clean handoff state; staged and unstaged pointer variants are
     rejected, as are completed-leaf fields that still claim uncommitted work or schedule that leaf's landing.
   - For a canonical-tier leaf, stage the complete candidate with no unstaged tracked or untracked non-ignored
     slice inputs, then run `bash tools/run_ci_local.sh` so its receipt binds the exact staged candidate.

5. **Create commit**
   - Run commit with:
     - `git --no-pager commit -F git_message_brief.txt`
   - The pre-commit gate requires staged `activation_commit` to resolve to current `HEAD`. After the commit, the verification-only post-commit hook requires the same committed value to resolve to `HEAD^1`.

6. **Post-commit cleanup**
   - Clear `git_message_brief.txt` (truncate to empty).
   - Verify status is clean except expected untracked local artifacts.
   - Confirm the post-commit activation-boundary check reported success; a warning requires a task-tree-owned correction before another commit.
   - At the final batch boundary, push only from a clean tree. `.githooks/pre-push` requires or runs canonical
     proof for exact committed `HEAD`; it safely reuses a matching promoted receipt instead of repeating the gate.

## Guardrails
- Do not bundle unrelated changes in the same commit.
- Keep commit messages specific and technically descriptive.
- Keep the bounded `CHANGES.md` / `DEVELOPMENT_NOTES.md` hot shards and `MEMORY.md` synchronized with the actual
  committed slice; never append directly to an immutable `docs/history/**/segment-*.md` file.
- In tracked live docs and the public book, write repository file references relative to the git repo root (for example `perl/LinkedSpec.pm`), never as machine-local absolute checkout paths or developer-specific checkout directories.
- If `git_message_brief.txt` is accidentally committed, remove it from index immediately and restore the untracked-temp-file invariant. Amend when appropriate; otherwise make the corrective follow-up commit right away.
