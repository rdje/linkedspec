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
evidence: "REPO-HYGIENE.44 compares restored copies with committed inputs. REPO-HYGIENE.45 verifies the isolated RGX clone's Git root and idle state before the separately authorized removal and checks the registered pin afterward."
reverify: "bash tools/run_python_project_data.sh docs/checkpoints/REPO-HYGIENE.44/cleanup.py"
---

The December 26 cleanup removed the idle Cargo target, exact portable chunk
and executable copies, complete historical replay fixtures and superseded CI
logs. GitHub accepted the push before local cleanup began and ran independently.
The canonical local verification receipt still matched the pushed commit after
disposal.

The first cleanup left the isolated RGX replay checkout in place because it
had a separate Git root. The director then authorized its removal after the
standalone verification had finished. The replay clone was clean and idle at
the same commit as the registered submodule. The selected path is now absent,
and the registered checkout and Gitlink still resolve to `bd49eab4`.

The two old `type-values` candidate patches
refer to blob versions outside the set returned by `git rev-list --all --objects`.
Keep the patches while those versions depend on that local copy. Ignored status
and age alone cannot establish that an artifact is disposable. `REPO-HYGIENE.26`
continues to own the retained historical reader paths.
