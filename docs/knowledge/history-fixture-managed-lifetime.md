---
id: history-fixture-managed-lifetime
title: History regression fixtures use owned managed runs and ignored exclusive reports
answers:
  - "why did successful history regression checks leave104MB fixture trees"
  - "how are history regression fixtures cleaned after success and failure"
  - "where may the history regression write its optional report"
  - "how can a history regression failure retain diagnosis safely"
date: 2026-11-18
status: implemented with focused checks; exact canonical acceptance required
tags: [history, cleanup, storage, reports, lifecycle]
evidence: "REPO-HYGIENE.24.1; docs/checkpoints/REPO-HYGIENE.24/REVIEW.md; docs/claims/REPO-HYGIENE.24.1.json"
reverify: "bash tools/run_python_project_data.sh tools/test_document_history_rollover.py"
---

The old fixed scratch root bypasses managed lifetime: an actual41-PASS invocation
leaves a104124416-byte view after its owned run disappears. Current fixtures use
the live marker-v2 run, with path/device/owner/marker/token/liveness checks. Success
and default failure release them after group drain; explicit failure retention
keeps diagnosis. The shared wrapper supplies that contract and is unchanged.

Reports must use a fresh repository-relative .linkedspec-data path outside the
active run. Pure source paths, parent traversal, symlinks, nested Git markers,
existing reports and invalid run ownership refuse; actual exclusive directory-
handle creation prevents overwrites. Thirteen reason-sensitive controls preserve
source/existing bytes. A literal parent-component check prevents lexical
Path.relative_to from authorizing ROOT/.. .

Actual final success preserves the same41 ordered semantic rows with zero legacy
growth and an external report. Two controlled command failures produce exactly
two expected false rows/39 healthy rows and native exit1; default cleanup and
explicit retention both preserve reports. The retention test purges only one
known run in a newly isolated namespace. Full canonical receipt is required for
this shared producer repair; focused results do not imply wider language admission.

Use the maintained Python wrapper. Optional reports are ignored local outputs;
choose a new filename for a new run. Exact historical native replay and full
outer provenance remain4.2. REPO-HYGIENE.24.2 owns safe old-view classification
and disposal; authored inputs and every other repository remain protected.
