# HOSTED-CI — Restore hosted GitHub Actions

## Metadata

- Tree ID: `HOSTED-CI`
- Status: `active`
- Roadmap lane: `Repository integration / canonical CI`
- Owner: repo-local workflow

## Goal

Run the canonical gate on GitHub-hosted infrastructure for pushes to `main`,
pull requests, and manual runs. Use GitHub's workflow completion event for
the independent testing campaign.

## Task Tree

- ID: `HOSTED-CI`
  Status: `active`
  Children: `.1`, `.2`, `.3`

- ID: `HOSTED-CI.1`
  Status: `done`
  Activation commit: `7abcb59f9e175f9a78c6ddaf2d8dc5b427f340f4`.
  Goal: Restore the hosted workflow and prepare its clean runner to run `tools/run_ci_local.sh`.
  Acceptance: Enable the three requested triggers. Provision Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT.
    Keep the shared gate and its checks as the authority. Document runner capacity and completion semantics.
  Verification tier: `canonical`
  Focused checks: Workflow syntax and triggers, runner prerequisites, historical input preparation, `git diff --check`, and rendered book.
  Canonical trigger: Hosted CI and toolchain provisioning.
  Claim verification: none: Exact workflow and runtime prerequisite checks.
  Historical proof: The artifact, monitor, and declaration checks pin the old doctrine driver. The owned source
    stage validates the updated driver and exposes the activation bytes only to historical readers.
  Recovery: The local canonical gate collided with a generated historical recovery fixture from a prior process.
    Removed the stale copies whose bytes matched the committed manifest. The complete historical recovery and
    read-denied audit PASS after cleanup, and the focused controls exercise the hosted source stage from a fresh
    audit module. See `.3` for the durable scratch repair.

  #### Acceptance Checklist — hosted workflow

  - [x] **REPRODUCE / ISSUE** — The activation workflow has only `workflow_dispatch` and an unconditional false job guard.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The job guard in the activation `.github/workflows/ci.yml:15` follows ADR `0004`.
  - [x] **FIX** — Enable all three triggers and prepare the toolchains, Git inputs, and checkout volume before invoking the shared gate.
  - [x] **ADDRESSED (verified)** — Workflow YAML, exact triggers, shared invocation, shell syntax, and the offline Git input check PASS. The disposable runner setup and hosted outcome are verified under `.2`.
  - [x] **NO REGRESSION** — `bash tools/run_ci_local.sh` is unchanged and supplies the canonical staged receipt for this commit.
  - [x] **LOCKSTEP** — ADR `0148`, the README, doctrine, and the mdBook define the hosted policy and completion event.

- ID: `HOSTED-CI.2`
  Status: `active`
  Children: `.2.1`, `.2.2`
  Goal: Verify the authorized fast-forward push to `main` and observe the exact hosted run through completion.
  Acceptance: Match the push event, branch, and new commit. Record the run conclusion and any hosted limitations.
    Confirm GitHub emits the completion event for both successful and unsuccessful runs.

- ID: `HOSTED-CI.2.1`
  Status: `done`
  Activation commit: `9a1b13340d888ba5e6844c83afe9b5a9311bfe4d`.
  Goal: Restore the repository-level Actions setting and verify acceptance of a hosted run.
  Issue: The verified fast-forward to `9a1b13340` preceded repository activation. `ci.yml` was active, but the
    repository Actions permissions endpoint returned `enabled: false`. GitHub reported no run for the push.
  Resolution: Enabled Actions on `rdje/linkedspec` and verified `enabled: true` from the same API. The only
    tracked workflow was `ci.yml`. GitHub accepted `workflow_dispatch` run `51862070691` for `9a1b13340`
    on `main`. The manual run entered the hosted queue.
  Verification tier: `focused`
  Focused checks: Repository settings readback, exact workflow and manual-run identity, and rendered mdBook.
  Canonical trigger: The full shared gate runs at the next pre-push boundary.
  Claim verification: none: Exact GitHub settings and event observations.
  Commit: `HOSTED-CI.2.1: record repository Actions activation`.

- ID: `HOSTED-CI.2.2`
  Status: `pending`
  Goal: Fast-forward `main` with Actions enabled and verify the resulting hosted push run through completion.
  Acceptance: Observe `event: push` for the exact published SHA, branch, and workflow. Record the conclusion,
    runner evidence, and GitHub completion semantics.

- ID: `HOSTED-CI.3`
  Status: `pending`
  Priority: After hosted run observation and the requested string escape-parity repair.
  Goal: Give the historical objective recovery proof collision-safe managed scratch that drains on completion.
  Issue: The proof uses `proof-<pid>` under its shared scratch root. On 2026-12-25, canonical CI reused PID 43749
    and failed creating `symlink-target`, which still existed from 2026-10-12. Existing `healthy` output can also
    block a repeat run. The recovered logs are disposable copies of the admitted archive.
  Acceptance: Demonstrate repeated runs and PID reuse without a collision, preserve exact restoration and denied
    IO controls, and bind the authored historical source transition without changing archived inputs.

## Current Frontier

`HOSTED-CI.2.1` records repository activation and acceptance of the initial
manual run. `HOSTED-CI.2.2` owns the manual setup outcome and the next `main`
push through hosted completion. The
disposable runner must demonstrate that it can mount the checkout volume,
prepare cold dependencies, and run the canonical command. A local unprivileged
mount trial was denied. The workflow uses the GitHub-hosted runner's sudo for
the mount and Command Line Tools selection, and fails visibly if setup fails.
Check free backing storage in the hosted setup log. Lazy history avoids an
initial download of every historical blob. The current tree still includes
tracked checkpoint payloads, and the canonical relocation check reads the
current tree. `TYPE-REFERENCE-BOOK.1.2.23.4.45.3` owns the remaining review of
tracked checkpoint artifacts.
