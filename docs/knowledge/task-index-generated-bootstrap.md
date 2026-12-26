---
id: task-index-generated-bootstrap
title: Task indexes derive from authored and staged sources without local caches
answers:
  - Is the TYPE task index generated from authored inputs?
  - Can the task-index updater bootstrap when its output is absent?
  - Why does GENERATED-TASK-INDEX own the next cleanup prerequisite?
  - How is the GENERATED-TASK-INDEX.0 Julia narrative recovered without snapshots?
  - Which authored inputs regenerate FUTURE and SESSION task indexes?
  - Does task lookup use staged sources or unstaged local files?
  - Why did the task-index fixture fail from a clean checkout?
  - Why did the old partition gate miss a staged task-ID deletion?
  - Can generated task indexes be force-added to Git?
date: 2026-11-19
status: source-driven v1 implementation; canonical admission governed by the owning leaf
tags: [tasks, indexes, generated-artifacts, bootstrap, narrative]
evidence: docs/checkpoints/task-index-integration45-2026-11-19/REVIEW.md; ADR0141
reverify:
  - bash tools/run_python_project_data.sh tools/test_task_tree_index.py
  - bash scripts/check_task_tree_metadata.sh
---

Current authority is doctrine/task_partitions/: reviewed partition choices,
mutability, semantic ownership, bounds and expected original Git identity/ranges.
Current hashes/counts and index JSONL are derived by tools/task_tree_index.py.
Readers/gates use staged blobs whenever a candidate is staged; otherwise a checked
working view. They never read optional local index files. Explicit Perl updaters
regenerate ignored output atomically; unsafe files/parents and forced additions
are refused. Immutable-history exclusions come from authored declarations.

The native test covers15 public lookups without output, three absent/stale output
regenerations, six real force-add0/1/0 controls, local-versus-staged source masking,
and nested output repository refusal. Its real index and146 authored witnesses
remain unchanged. Original old gate0 accepts indexed loss of FUTURE.0 behind
healthy local text; new staged gate1 rejects and restored input0. This defect is
owned/fixed by GENERATED-TASK-INDEX.1.1; full canonical admission is required before
landing. Broad native/OS/toolchain/per-read/source-origin closure stays TYPE4.2 and
SESSION5-owned, including the original source-preparation lookups that were not
independently faulted at their historical boundary.

## Clean checkout fixture (2026-12-26)

`HOSTED-CI.2.2.1` reproduced the failure on a clean `HEAD`. The copied private
index had no staged differences, so the generator rejected a nested source
directory before it could exercise the nested output guard. The fixture now
stages its own comment in a private `.gitignore`, restores the working bytes,
and checks that the staged control exists. The native output guard and the
real-index preservation are verified through the normal fixture command.
Historical replay supplies the exact earlier fixture to the source checks
that pin it.

Dated intake at161e580792: all1294 TYPE index bytes derive from authored constants
and four parts (SHA25696860cf0a743580f786f678795d918500845ce5a2562cec33acd23114efd7197).
The complete private old-updater fixture passes0 but fails2 when only that output
is absent. See docs/checkpoints/task-index-capacity45-2026-11-19/REVIEW.md.

Capacity.0 preserves142 Julia IDs/83 complete unselected bodies/70479 tail bytes,
59 closed Verification fields and every other byte, renewing34168 bytes. Original
narratives come directly from pinned authored Git, without new snapshots. Source
preparation.1.0 reconstructs20 dated records/10094 bytes from authored declarations
and parts, with13 changed-input refusals. Its23 root/part/index witnesses and15
existing lookups are dated pre-untracking observations, not a current replay
contract after legitimate task edits. Recipes/limits remain in the two case
REVIEW.md records. No Julia reading, SDK or runtime completion is renewed.
