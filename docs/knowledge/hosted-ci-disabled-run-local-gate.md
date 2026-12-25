---
id: hosted-ci-disabled-run-local-gate
title: GitHub Actions and local CI use the same canonical gate
answers:
  - "is GitHub Actions CI running for linkedspec"
  - "how do I run CI / the regression gate"
  - "why is .github/workflows/ci.yml guarded off (workflow_dispatch / if false)"
  - "what does green CI mean here"
  - "where does the memory-arch and knowledge-map check run"
date: 2026-12-25
status: current
tags: [ci, environment]
evidence: "HOSTED-CI.1 and ADR 0148 restore push to main, pull request, and dispatch in .github/workflows/ci.yml. tools/run_hosted_ci.sh provisions the disposable macOS runner and execs tools/run_ci_local.sh. HOSTED-CI.2 owns observation of the published run."
reverify: "git config --get remote.origin.url; gh run list --workflow ci.yml --branch main --event push; rg -n 'tools/run_ci_local.sh' tools/run_hosted_ci.sh"
---

The canonical command is `bash tools/run_ci_local.sh`. GitHub Actions runs it on
pushes to `main`, pull requests, and manual dispatch. The mounted APFS checkout
and macOS sandbox preserve the process-locality controls on a clean runner.
The runner prepares SDKs and dependencies used by required cross-runtime checks.
The shared gate also exposes optional complete backend and matrix runs through
its documented flags.

The hosted run records a GitHub conclusion and emits `workflow_run` `completed`.
See `docs/decisions/0148-hosted-ci-shared-gate.md` and the mdBook chapter
`docs/linkedspec-book/src/development/local-ci-and-regression.md` for the current
policy. ADR `0004` records the previous disabled configuration.
