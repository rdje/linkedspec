---
id: repo-mixed-data-cleanup-boundaries
title: Mixed local data includes restorable copies and separate checkout and draft inputs
answers:
  - which ignored generated copies did the December 26 cleanup remove
  - can the exact RGX replay checkout in local data be removed by LinkedSpec
  - why are the old type-values candidate patches still retained
date: 2026-12-26
status: observed at the REPO-HYGIENE.44 cleanup boundary
tags: [repo-hygiene, artifacts, build, retention]
evidence: "REPO-HYGIENE.44 compares portable chunks and numeric CLI copies with committed inputs, replays with the archive manifest, and offline Cargo metadata before and after native Cargo clean."
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.44/cleanup.py"
---

The December 26 cleanup removed the idle Cargo target, exact portable chunk
and executable copies, complete historical replay fixtures and superseded CI
logs. GitHub accepted the push before local cleanup began and ran independently.
The canonical local verification receipt still matched the pushed commit after
disposal.

The vendor directory under the exact RGX replay has a separate Git root. It
stays outside LinkedSpec cleanup. The two old `type-values` candidate patches
refer to blob versions outside the set returned by `git rev-list --all --objects`.
Keep the patches while those versions depend on that local copy. Ignored status
and age alone cannot establish that an artifact is disposable. `REPO-HYGIENE.26`
continues to own the retained historical reader paths.
