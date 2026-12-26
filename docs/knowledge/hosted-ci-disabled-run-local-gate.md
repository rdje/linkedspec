---
id: hosted-ci-disabled-run-local-gate
title: GitHub Actions and local CI use the same canonical gate
answers:
  - "is GitHub Actions CI running for linkedspec"
  - "how do I run CI / the regression gate"
  - "why is .github/workflows/ci.yml guarded off (workflow_dispatch / if false)"
  - "what does green CI mean here"
  - "where does the memory-arch and knowledge-map check run"
  - "why did the first LinkedSpec main push run fail"
date: 2026-12-26
status: current
tags: [ci, environment]
evidence: "HOSTED-CI.1 and ADR 0148 restore push to main, pull request, and dispatch. HOSTED-CI.2.1 verified that repository Actions was disabled at the first push, enabled it through GitHub, and verified acceptance of a manual run. HOSTED-CI.2.2 owns push observation."
reverify: "gh api repos/rdje/linkedspec/actions/permissions --jq .enabled; gh run list --workflow ci.yml --branch main --event push; rg -n 'tools/run_ci_local.sh' tools/run_hosted_ci.sh"
---

The canonical command is `bash tools/run_ci_local.sh`. GitHub Actions runs it on
pushes to `main`, pull requests, and manual dispatch. The mounted APFS checkout
and macOS sandbox preserve the process-locality controls on a clean runner.
The runner prepares SDKs and dependencies used by required cross-runtime checks.
The shared gate also exposes optional complete backend and matrix runs through
its documented flags.

GitHub applies the repository-wide Actions setting before considering the
workflow triggers. An active workflow file can have zero runs when that
setting is off. Check the repository settings before investigating YAML or
runner setup.

HOSTED-CI.2.2.1 records two further hosted prerequisites. Fetch the complete
Git object history used by claims and replay. Give Knowledge Map verification
explicit managed temporary-file templates so BSD `mktemp` stays on the
checkout volume. The launch still delegates to the canonical command.

The hosted run records a GitHub conclusion and emits `workflow_run` `completed`.
See `docs/decisions/0148-hosted-ci-shared-gate.md` and the mdBook chapter
`docs/linkedspec-book/src/development/local-ci-and-regression.md` for the current
policy. ADR `0004` records the previous disabled configuration.

[Run 51898180251](https://github.com/rdje/linkedspec/actions/runs/51898180251)
matched the `main` push at `300a954d3`. Full checkout, toolchain preparation,
the doctrine pass, and the task-index fixture succeeded. The task-narrative
fixture then failed because it opened a temporary directory under the absent
legacy `normal-hook-restoration` path. `HOSTED-CI.2.2.3` moves both controls to
the managed Python run and retains the exact predecessor for historical replay.
`HOSTED-CI.2.2.4` owns the next hosted verification.
