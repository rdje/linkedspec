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
  Status: `active`
  Children: `.2.2.1`, `.2.2.2`, `.2.2.3`, `.2.2.4`, `.2.2.5`
  Goal: Fast-forward `main` with Actions enabled and verify the resulting hosted push run through completion.
  Acceptance: Observe `event: push` for the exact published SHA, branch, and workflow. Record the conclusion,
    runner evidence, and GitHub completion semantics.

- ID: `HOSTED-CI.2.2.1`
  Status: `done`
  Activation commit: `cd28087bd78d0eb7442547f9a575d249e2deb649`.
  Goal: Run the canonical gate from a clean hosted checkout.
  Issue: With a clean outer index, the private fixture starts clean. The nested-repository control then
    rejects the nested source directory before exercising the output boundary it intends to test.
    The hosted retry installed the runtime dependencies and reached the gate. Claim verification could
    not read a historical blob from the partial checkout. The hosted Knowledge Map verifier failed when
    the system `mktemp` allocated outside the repository volume despite its managed temporary root.
  Acceptance: Observe the old failure on clean HEAD. Stage an explicit private input for the existing
    output and staged-input controls. Preserve the authored inputs, the real index, and historical replay.
    Fetch the historical objects used by the shared gate and give Knowledge Map verification explicit
    managed scratch templates. Run canonical CI and recheck the fixture on the committed clean checkout.
  Verification tier: `canonical`
  Focused checks: Native task-index fixture, exact historical source controls, hosted workflow syntax, native BSD
    `mktemp` containment, tool storage checks, `git diff --check`, and rendered book.
  Canonical trigger: Repair of a canonical CI fixture for the clean pre-push and hosted boundaries.
  Claim verification: none: Exact staged, working, and Git index boundary observations.
  Commit: `HOSTED-CI.2.2.1: fix canonical CI on clean checkouts`.

  Acceptance Checklist (.2.2.1):

  - [x] **REPRODUCE / ISSUE** — `bash tools/run_python_project_data.sh tools/test_task_tree_index.py` fails in canonical CI on the clean activation commit.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The copied index could match `HEAD`, the runner had only a subset of historical blobs, and BSD `mktemp` used the system temporary root for an implicit template.
  - [x] **FIX** — Stage a fixture-only Git input, check out full Git history, and provide explicit scratch templates to the Knowledge Map verifier. Use Checkout v6 and keep RGX bootstrap output in managed scratch, surfacing its tail on failure.
  - [x] **ADDRESSED (verified)** — The clean-index control and source-scope checks PASS. The workflow retains its exact triggers and asks Git for full history. Native BSD `mktemp` passes inside a repository-only sandbox after the scratch template repair.
  - [x] **NO REGRESSION** — Native output refusal, staged lookup, generated-output rejection, and the original index preservation PASS. Historical inputs and the shared canonical entry point retain their checks. The canonical receipt governs landing.
  - [x] **LOCKSTEP** — The task, Knowledge Map fact, and rendered mdBook describe the same fixture boundary.

- ID: `HOSTED-CI.2.2.2`
  Status: `done`
  Activation commit: `a3ce9174252c918a8f35f39c692fc8e8e67d11f2`.
  Goal: Publish the fixture repair and watch the resulting `main` push workflow through completion.
  Runner evidence: Manual run `51862070691` first completed with failure after GitHub declined to assign
    a macOS arm64 runner and reported capacity constraints. The retry mounted its checkout volume,
    completed checkout, and provisioned Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT. It reported failure
    at the Knowledge Map, routing, and claim checks. Those failures inform `.2.2.1`.
  Push evidence: [Run 51898180251](https://github.com/rdje/linkedspec/actions/runs/51898180251) reports `push`, `main`, and `300a954d31b894cce774d931f16273c5d10246a6`. The macOS arm64 job mounted the checkout volume, fetched full history, installed the six runtimes, completed RGX bootstrap, and passed the doctrine and task-index checks. The workflow completed with `failure` at the canonical task-narrative fixture. GitHub documents `workflow_run.completed` for every conclusion. An external subscriber's delivery remains unverified.
  Verification tier: `focused`
  Focused checks: Remote SHA, push-run and job metadata, exact step log, and rendered mdBook.
  Canonical trigger: Next clean push.
  Claim verification: none: Exact GitHub metadata and failure evidence.
  Commit: `HOSTED-CI.2.2.2: record the first completed main push run`.

- ID: `HOSTED-CI.2.2.3`
  Status: `done`
  Activation commit: `5f37d0821cfdc359eb2696c4cf93e08220faa9cb`.
  Goal: Make both task-narrative controls allocate their fixture workspace in the managed run on a fresh checkout.
  Issue: Run `51898180251` reaches `controls()` in `tools/test_task_narrative.py`. `tempfile.TemporaryDirectory` fails because `.linkedspec-data/normal-hook-restoration` is absent. `epoch_controls()` uses the same legacy parent. Local CI had preexisting output at that path.
  Acceptance: Exercise the original failure through the Python wrapper with the legacy parent absent. Run both controls in managed same-volume scratch and preserve the historical source identity used by replay.
  Verification tier: `focused`
  Focused checks: Fresh-parent failure reproduction, native task-narrative controls, maintained historical replay and book.
  Canonical trigger: Next clean push, followed by observation of GitHub Actions through completion.
  Claim verification: none: Exact paths, failure diagnostic and predecessor source identity.
  Commit: `HOSTED-CI.2.2.3: use managed scratch for task-narrative controls`.

  Acceptance Checklist (.2.2.3):

  - [x] **REPRODUCE / ISSUE** — `bash tools/project_data_run.sh` running the original `controls()` against a view without the legacy parent reproduces the hosted `FileNotFoundError`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Both task-narrative controls set `TemporaryDirectory` to an ignored parent created by earlier hook-restoration work.
  - [x] **FIX** — Give both controls `LINKEDSPEC_RUN_DIR` from the managed Python wrapper. Retain the exact old test source for historical CI support.
  - [x] **ADDRESSED (verified)** — `bash tools/run_python_project_data.sh tools/test_task_narrative.py` passes. Both allocations were independently observed inside the managed run.
  - [x] **NO REGRESSION** — `bash tools/run_python_project_data.sh tools/test_reference_scope.py` passes, and the historical CI support accepts the exact Git predecessor through `ram_ci_inverse()`.
  - [x] **LOCKSTEP** — The mdBook includes the normal task-narrative command. `.2.2.4` tracks full pre-push CI and the next hosted run.

- ID: `HOSTED-CI.2.2.4`
  Status: `done`
  Activation commit: `76ce790ee6218b544747fa013a5f5b2fe7d7467b`.
  Goal: At the next verified push, observe a fresh hosted run through the canonical task-narrative controls and report its final conclusion.
  Acceptance: Observe the exact push revision, completion status, successful task-narrative controls and earliest failing step.
  Verification tier: `focused`
  Focused checks: Compare the GitHub push event and job result to the exact local verification receipt, independently inspect the diagnostic and reproduce selector archive encoding variance with the pinned inputs.
  Canonical trigger: Repair the fresh hosted failure in `.2.2.5` and run the canonical gate before the next push.
  Claim verification: none: Exact workflow identity, conclusion, command order and reproduced failure.
  Verification: Local canonical CI passed at `8c405575f14c393d5ba4deb6275c5c75b3572a66`. Hosted run `52012666243` on `main` completed with failure. Checkout, dependency preparation and both task-narrative controls passed. The selector reader then failed with `selector population reconstruction differs`. Independently reconstructed pinned binary inputs and the uncompressed payload match their original fingerprints. Gzip header and compression defaults explain distinct local reproductions of the failed identity check. [Hosted job](https://github.com/rdje/linkedspec/actions/runs/52012666243/job/160818444741)
  Commit: `HOSTED-CI.2.2.4: record hosted selector checkpoint failure`.

- ID: `HOSTED-CI.2.2.5`
  Status: `pending`
  Goal: Restore byte-exact selector archive replay on the hosted workflow.
  Dependencies: `.2.2.4` identifies the hosted gate failure on `8c405575f`.
  Issue: Selector reconstruction uses gzip settings that can differ by Python version or platform. On Python 3.12 the default writer may vary the OS byte. Python 3.15 changes the default compression level. The original verified stream requires level 9 and OS byte 255.
  Acceptance: Reproduce the encoding differences with the pinned inputs, supply explicit gzip settings, check the exact original length and SHA-256, and confirm a modified input still rejects. Verify the selector reader through the shared gate and observe the next hosted run through completion.
  Commit: `pending`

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
manual run. `HOSTED-CI.2.2.1` repairs the clean-checkout and hosted-input
failures. `HOSTED-CI.2.2.2` verifies the `main` push through its completed failure.
`HOSTED-CI.2.2.3` repairs the task-narrative scratch dependency. `.2.2.4`
confirms those controls pass on the hosted push and records the later selector
failure. `.2.2.5` owns the exact gzip replay repair and the next hosted check.
The push run verified the checkout mount, full Git history, and dependency setup.
Full Git history is required by claims and historical replay. Check backing
storage in the hosted setup log. `TYPE-REFERENCE-BOOK.1.2.23.4.45.3` owns the
remaining review of tracked checkpoint artifacts.
