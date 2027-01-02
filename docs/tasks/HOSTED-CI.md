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
  Children: `.1`, `.2`, `.3`, `.4`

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
  Children: `.2.2.1`, `.2.2.2`, `.2.2.3`, `.2.2.4`, `.2.2.5`, `.2.2.6`, `.2.2.7`, `.2.2.8`, `.2.2.9`, `.2.2.10`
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
  Status: `done`
  Activation commit: `046d2b604cd2f286be9b73bae1cb8ee2935f6c19`.
  Goal: Restore byte-exact selector archive replay on the hosted workflow.
  Dependencies: `.2.2.4` identifies the hosted gate failure on `8c405575f`.
  Issue: Selector reconstruction uses gzip settings that can differ by Python version or platform. On Python 3.12 the default writer may vary the OS byte. Python 3.15 changes the default compression level. The original verified stream requires level 9 and OS byte 255.
  Local CI prerequisite: `tools/test_reference_scope.py` rejects the committed Perl compiler source before the gate reaches selector replay. Extend its existing historical source chain with the exact compiler changes from startup `.14.2.2` and `.14.2.3.1`.
  Historical objective replay: After passing selector replay, local CI rejects the exact Rust expression source from Supporting `.2.21`. Bind the predecessor and the reviewed successor before exposing the older admitted image.
  Repeated-action check: The structural CI verifier still searches for a removed return-rewrite comment and old collection expression. Check the current return-capture and private-storage wiring in the repeated-choice emitter.
  Acceptance: Reproduce both encoding differences, match the archived length and SHA-256 with explicit gzip settings, and reject a changed binary input. Preserve exact historical Perl and Rust replay and reject unreviewed sources. Verify the current repeated-action collection paths.
  Verification tier: `canonical`
  Focused checks: Reconstruct the stored selector population on Python 3.12 and under a simulated level-6 default, and reject a changed binary. Run the selector reader, reference-scope controls, isolated historical objective audit and repeated-action contract through the managed Python wrapper. Run the repeated-action and AND lifecycle Perl fixtures.
  Canonical trigger: Repair of an exact archive reader in the shared CI gate, followed by corrective publication and hosted observation in `.2.2.6`.
  Claim verification: none: Exact archived identity, interpreter behavior and rejection controls.
  Commit: `HOSTED-CI.2.2.5: pin selector archive gzip encoding`.

  Acceptance Checklist (.2.2.5):

  - [x] **REPRODUCE / ISSUE** — The old writer rejects the pinned archive on Python 3.12 and when Python 3.14 simulates the level-6 default. The first local canonical run rejects `perl/LinkedSpec/Compiler.pm` in the historical source controls before reaching selector replay.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `reconstruct` calls `gzip.compress` with zero time and relies on its compression level and OS-byte behavior. The Perl and Rust replay chains end before the corresponding product repairs. The repeated-action checker anchors an obsolete implementation comment and collection expression.
  - [x] **FIX** — Write with `gzip.GzipFile`, an empty filename, zero time and level 9. Admit the exact Perl and Rust transitions before restoring historical sources. Check the current repeated-choice capture, storage, collection and return sites.
  - [x] **ADDRESSED (verified)** — The pinned archive's original length and SHA-256 match on both tested paths.
  - [x] **NO REGRESSION** — The selector reader rejects a changed binary. The historical audits reject stale and modified Perl and Rust images. The repeated-choice source guard rejects missing isolated capture, return capture and collection. The corresponding Perl behavioral fixtures cover native and generated repetition.
  - [x] **LOCKSTEP** — The hosted CI knowledge card explains both defaults and points to the shared replay command.

- ID: `HOSTED-CI.2.2.6`
  Status: `done`
  Activation commit: `3f567b6825fb61e2051595f41ee853852e3c412a`.
  Goal: Publish the selector gzip repair and observe the exact hosted run through completion.
  Dependencies: `.2.2.5` supplies the exact canonical receipt for the resulting revision.
  Acceptance: Push with an exact committed-HEAD receipt, check that the push SHA matches the hosted workflow, and record its terminal result and selector replay outcome.
  Verification tier: `focused`
  Focused checks: Match the published Git SHA and canonical receipt to the GitHub push event, attempts and terminal job. Inspect the executed log through the first failing command and reproduce the Rust carrier under lockfile-only Cargo cache conditions.
  Canonical trigger: Repair the carrier failure in `.2.2.7` and run the canonical gate before the next push.
  Claim verification: none: Exact workflow and job identity, conclusion, command order and reproduced exit status.
  Verification: Local canonical CI passed at `5c9dc0f0a954887e2bbc29deb22aa0ba414fe678`. Hosted run `52133155860` matches the push to `main`. GitHub assigned no macOS arm64 runner on attempt 1. Attempt 2 passed selector archive replay and the staged diagnostic byte controls, then failed with exit 101 in `tools/probe_staged_diagnostic_carriers.sh`. The failing child stderr was captured only on the runner. [Attempt 2 job](https://github.com/rdje/linkedspec/actions/runs/52133155860/job/161212357390)
  Reproduction: Run the shipped Rust carrier with a Cargo cache restricted to registry archives from `rust/Cargo.lock`. The fresh emitted workspace fails offline because its unlocked resolver excludes the yanked locked version of `pin-project-lite`. Seed that workspace from `rust/Cargo.lock` and compare every JSON observation with a warm-cache run. The same example then succeeds and both runs agree.
  Commit: `HOSTED-CI.2.2.6: record hosted diagnostic carrier failure`.

- ID: `HOSTED-CI.2.2.7`
  Status: `done`
  Activation commit: `011da93875acced4d7dd6c2b3d4d48a0edf58d11`.
  Goal: Run all required offline Rust generated-carrier workspaces with the repository's fetched dependencies and surface carrier failures in the hosted log.
  Issue: `.2.2.6` reproduces the first carrier's exit 101 with only locked registry archives cached. The child has a new manifest and no lockfile. Several later required probes use the same offline child route. The carrier driver saves stderr locally without reporting it on failure.
  Scope: The hosted failure activates the required CI portion of `SUPPORTING-SOURCE-READING.2.17`. The independent source-image test remains deferred under `SUPPORTING-SOURCE-READING.2.18`.
  Acceptance: Seed each affected required child workspace from the repository lockfile. Keep child builds offline, reproduce the warm-cache observations and preserve original failure codes with bounded stderr in the parent log. Run exact canonical CI for the corrective push.
  Verification tier: `canonical`
  Focused checks: Lockfile-only Cargo cache through the ordinary Rust carrier, equality with warm-cache observations, failure logging and original exit status, exact historical source replay, shell syntax and rendered book.
  Canonical trigger: Repair of required probes in the shared CI gate, followed by corrective publication and hosted observation in `.2.2.8`.
  Claim verification: none: Exact dependency resolution, observed exit codes, source identity and comparison of existing probe observations.
  Commit: `HOSTED-CI.2.2.7: seed offline Rust carrier workspaces`.

  Acceptance Checklist (.2.2.7):

  - [x] **REPRODUCE / ISSUE** — `tools/run_cargo_local.sh` running the ordinary carrier example with only locked registry archives reproduces exit 101. The parent job fails without showing the redirected Rust stderr.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The emitted Cargo workspace lacks the parent lock. Offline resolution rejects the yanked locked `pin-project-lite` version. The carrier driver redirects child diagnostics to its local output directory.
  - [x] **FIX** — Seed each affected required child workspace through a shared test helper. Keep Cargo offline and report a bounded stderr tail with the original exit status on carrier failure.
  - [x] **ADDRESSED (verified)** — The lockfile-only Rust carrier observations match the warm-cache oracle. A failing command keeps its exit status and makes its backend and diagnostic tail visible.
  - [x] **NO REGRESSION** — The diagnostic adoption and historical objective checks validate the exact tooling changes and recover prior source images. The historical verifier admits the exact committed Perl child-rule repair and rejects stale or altered inputs. The staged canonical receipt governs landing.
  - [x] **LOCKSTEP** — The book and Knowledge Map explain offline carrier resolution and the hosted diagnostic output. `.2.2.8` owns the next hosted result.

- ID: `HOSTED-CI.2.2.8`
  Status: `done`
  Activation commit: `334bd0c858b1f91aeea6abb5f5662e89a4f59454`.
  Goal: Publish the offline carrier repair and observe the exact hosted run through completion.
  Dependencies: `.2.2.7` supplies the exact canonical receipt.
  Acceptance: Match the hosted push to the published SHA and record the first Rust carrier checkpoint and the final conclusion. Use the job log to capture the backend diagnostic if a carrier fails.
  Verification tier: `focused`
  Focused checks: Match the authenticated GitHub Actions run and job logs to the exact push. Reproduce the first later failure with the staged-AST suite on Perl 5.44.0, then distinguish a direct and dynamic `refaddr` call under the same local replacement.
  Canonical trigger: Repair the Perl test compatibility failure in `.2.2.9` before the next corrective push.
  Claim verification: none: Exact workflow identity, terminal assertion, interpreter version and replay outcomes.
  Verification: Hosted run `52189561330` attempt 1 matched the push of `e9151ecae08afa3e303ccbf24f07b83904822a36` to `main`. The normal diagnostic carrier checkpoint passed all reported observations. The job next failed the Perl staged-AST suite at test 136 because the modeled address recycle counter stayed zero. The job exits 1. [Attempt 1 job](https://github.com/rdje/linkedspec/actions/runs/52189561330/job/161385809682)
  Reproduction: Perl 5.44.0 and Scalar::Util 1.70 reproduce the exact failing assertion through `prove -v -Iperl t/staged_ast_enrichment_perl_contract.t`. The imported builtin ignores the local replacement for a direct call. Both call forms honor it on Perl 5.34.1. On 5.44.0, an isolated copy using dynamic marker address calls passes. Restoring a permanent processed-address flag in that copy causes early termination and failure to stitch the final result.
  Commit: `HOSTED-CI.2.2.8: record hosted carrier success and Perl failure`.

- ID: `HOSTED-CI.2.2.9`
  Status: `done`
  Activation commit: `a01638d1198c50f586edf4bd8158d9a3468fbd6a`.
  Goal: Keep the recursive staged-marker identity model effective on the hosted Perl version.
  Children: `.2.2.9.1`, `.2.2.9.2`
  Dependencies: `.2.2.8` pins the failing run and reproduction. `SESSION-STARTUP-READING.44.1` supplies the weak-reference scheduler and original controls.
  Issue: With Perl 5.44.0 and Scalar::Util 1.70, a direct `refaddr` call becomes a builtin operation and bypasses the local test replacement.
  Scope: The first canonical candidate passed the Rust carrier and repaired marker checkpoints. The required callable-codeblock consumer exposed a host predicate representation mismatch in `.2.2.9.1`. The Perl 5.44 Phase 0 preflight found the same mismatch in `.2.2.9.2`.
  Acceptance: Preserve dynamic dispatch in the marker identity paths used by the model. The same test must pass on Perl 5.34.1 and 5.44.0, reject the permanent-address control, and keep the exact historical diagnostic-source checks. Run canonical CI before corrective publication.
  Verification tier: `canonical`
  Focused checks: Run `prove -q -Iperl t/staged_ast_enrichment_perl_contract.t t/staged_diagnostic_byte_limits_perl.t` and `prove -q -Iperl t/deferred_with_contract.t t/callable_codeblock_literal_contract.t` on Perl 5.34.1 and 5.44.0. Check the affected Phase 0 groups on both interpreters. Exercise the permanent-address control, the historical verifiers and their corruption controls, and the rendered book.
  Canonical trigger: Required hosted consumer compatibility repair. Use system Perl for the full local gate because its process-locality proof requires the Perl executable in an external tool root. Bind the exact staged receipt before landing. Observe the corrective push in `.2.2.10`.
  Claim verification: none: Exact test outcomes, interpreter versions and historical source hashes.
  Commit: `HOSTED-CI.2.2.9: preserve the Perl staged marker address model`.

  Acceptance Checklist (.2.2.9):

  - [x] **REPRODUCE / ISSUE** — `prove -v -Iperl t/staged_ast_enrichment_perl_contract.t` reproduces hosted assertion 136 on Perl 5.44.0.
  - [x] **ROOT CAUSE (WHY + WHERE)** — The imported builtin bypasses the localized `refaddr` in the direct call control on Perl 5.44.0. The dynamic call reaches the same substitute.
  - [x] **FIX** — Call the imported function dynamically at recursive discovery, processed-marker recording, lineage preparation and returned-marker lineage.
  - [x] **ADDRESSED (verified)** — The staged enrichment and diagnostic Perl suites pass on both tested Perl versions.
  - [x] **NO REGRESSION** — The permanent-address mutation loses lineage and fails to stitch the final result. Exact historical replay checks the current runtime and adoption verifier before using the Git preimages. The canonical receipt binds this candidate.
  - [x] **LOCKSTEP** — Update the mdBook and Knowledge Map. `.2.2.10` owns the hosted result.

- ID: `HOSTED-CI.2.2.9.1`
  Status: `done`
  Goal: Make the required contextual `with` fixture compare the correct native definedness result on both Perl versions.
  Issue: The Perl 5.44.0 canonical gate passes the Rust carriers and staged-AST marker suite, then fails `t/callable_codeblock_literal_contract.t` subtest 31. In `t/deferred_with_contract.t`, ordinary `with` returns JSON `true` for `is_undefined(value)`. The assertion expects the Perl 5.34.1 JSON result `1`. The deferred route passes.
  Attribution: A native `LinkedSpec::Get` parser returns the same definedness result directly and from ordinary `with()`. Both encode as JSON `1` with Perl 5.34.1 and JSON::PP 4.06. Both encode as JSON `true` with Perl 5.44.0 and JSON::PP 4.16. The matching host `!defined(undef)` gives the same result in each run.
  Acceptance: Preserve the exact ordinary result by deriving only its predicate slot from the host operation. Retain the expected full deferred and emitted values. Pass the callable-codeblock consumer on Perl 5.34.1 and 5.44.0. Use the same canonical candidate and receipt owner as `.2.2.9`.
  Verification: `prove -q -Iperl t/deferred_with_contract.t t/callable_codeblock_literal_contract.t` yields `Result: PASS` on both tested Perl versions.

- ID: `HOSTED-CI.2.2.9.2`
  Status: `done`
  Goal: Check Phase 0 raw numeric comparison results against the Perl host representation.
  Issue: `prove -q -Iperl t/phase0_regression.t` completes its whole plan on Perl 5.44.0 and exposes 21 assertions in 12 groups. JSON::PP renders native predicate values as `true` and `false`. The historical comparisons hard-code `1` and the empty string. The other failures are native definedness results in the ordinary `with` and tree-receiver fixtures.
  Acceptance: Preserve the exact comparison outcomes and warning expectations through host-operation oracles. Keep the historical fixture replay bound to the committed preimage. Use the same canonical candidate and receipt owner as `.2.2.9`.
  Verification: All 12 affected subtests pass in isolation on Perl 5.34.1 and 5.44.0. The historical verifier restores the committed assertion fixture and rejects its old source as current input, appended bytes and missing source.

- ID: `HOSTED-CI.2.2.10`
  Status: `done`
  Activation commit: `64eeb7da0456367d8dda13e8b6625ac92ef264e0`.
  Goal: Publish the verified Perl staged-marker repair and confirm its hosted result.
  Dependencies: `.2.2.9` supplies the exact canonical receipt.
  Acceptance: Observe the push run at the exact published SHA, confirm the prior Rust carrier and Perl staged-AST checkpoints, and record the terminal conclusion and any subsequent failure.
  Verification tier: `focused`
  Focused checks: Match authenticated run, job and annotation metadata and the completed job log. Replay the first Rust MCP command from the published sources with Rust 1.95.0, the pinned lockfile, a fresh target and the hosted job, test-thread, incremental and debug settings.
  Canonical trigger: Next clean corrective publication if `.2.2.11` identifies a source or CI change.
  Claim verification: none: Exact run identities, checkpoint results, exit status and local replay outcome.
  Verification: The corrective push reused its local canonical receipt and triggered run `52314496351` at `2e3272e327e5762c19cf5ea55be94dc3a7fe1b2f`. Attempt 1 ended before runner acquisition. Attempt 2 completed the diagnostic-carrier checkpoint and the Perl staged-AST and diagnostic byte-limit suites on Perl 5.44.0. It later exited 101 during `cargo test --manifest-path rust/Cargo.toml -p linkedspec-runtime --lib mcp_`. The exported shared step ends after dependency compiler warnings and exit status, before Phase 0. [Attempt 2 job](https://github.com/rdje/linkedspec/actions/runs/52314496351/job/161805272552)
  Replay: The first Rust MCP library command passes locally on the published source and exact RGX pin with Rust 1.95.0. The clean target uses `CARGO_BUILD_JOBS=1`, `RUST_TEST_THREADS=2`, `CARGO_INCREMENTAL=0`, `CARGO_PROFILE_DEV_DEBUG=0` and `CARGO_PROFILE_TEST_DEBUG=0`. Replay uses the existing locked dependency cache with `--locked --offline`. The hosted failure remains unexplained.
  Commit: `HOSTED-CI.2.2.10: record the corrective run and later Rust build failure`.

- ID: `HOSTED-CI.2.2.11`
  Status: `blocked`
  Goal: Obtain a debug-enabled hosted completion or the missing diagnostic for the Rust MCP build stage.
  Issue: Debug-enabled attempts 3 and 4 targeted the same published SHA. Both had an empty runner assignment and no job steps. GitHub annotated both with hosted runner acquisition failure and an arm64 capacity notice. [Attempt 3 job](https://github.com/rdje/linkedspec/actions/runs/52314496351/job/161926061228) [Attempt 4 job](https://github.com/rdje/linkedspec/actions/runs/52314496351/job/161936447684)
  Resume trigger: A macOS arm64 hosted runner can acquire a retry. Prepare a bounded build diagnostic if the failure recurs. Keep current product fixes moving while capacity is unavailable.
  Acceptance: Observe the exact hosted Rust MCP step and the terminal shared gate. If it fails, retain the first actionable Cargo diagnostic in ignored storage, reproduce the responsible path and verify any corrective change through the canonical gate.

- ID: `HOSTED-CI.3`
  Status: `pending`
  Priority: After hosted run observation and the requested string escape-parity repair.
  Goal: Give the historical objective recovery proof collision-safe managed scratch that drains on completion.
  Issue: The proof uses `proof-<pid>` under its shared scratch root. On 2026-12-25, canonical CI reused PID 43749
    and failed creating `symlink-target`, which still existed from 2026-10-12. Existing `healthy` output can also
    block a repeat run. The recovered logs are disposable copies of the admitted archive.
  Acceptance: Demonstrate repeated runs and PID reuse without a collision, preserve exact restoration and denied
    IO controls, and bind the authored historical source transition without changing archived inputs.

- ID: `HOSTED-CI.4`
  Status: `active`
  Goal: Publish the LinkedSpec Book at `https://rdje.github.io/linkedspec/`.
  Children: `.4.1`, `.4.2`

- ID: `HOSTED-CI.4.1`
  Status: `done`
  Activation commit: `3a4360bf59e46f6c094ed050b88015c7555cb294`.
  Goal: Enable GitHub Pages with a workflow that builds and uploads the mdBook from public main.
  Acceptance: Confirm the Pages source, verify the build for `/linkedspec/`, keep generated HTML in the deployment artifact, and verify the exact publication candidate.
  Verification tier: `canonical`
  Focused checks: Authenticated GitHub Pages and Actions state, workflow YAML and shell syntax, checked mdBook distribution, `bash tools/run_mdbook_local.sh` with the Pages base path, generated output exclusion, and `git diff --check`.
  Canonical trigger: New hosted deployment workflow and publication to `main`.
  Claim verification: none: Exact repository settings, artifact boundaries, generated links and HTTP outcomes.
  Verification: GitHub now reports Pages with build type `workflow`, public visibility, and `https://rdje.github.io/linkedspec/`. The isolated book build uses `/linkedspec/` and the canonical repository link. The first hosted deploy and public HTTP proof are owned by `.4.2`.
  Commit: `HOSTED-CI.4.1: deploy the LinkedSpec Book to GitHub Pages`.

  Acceptance Checklist (.4.1):

  - [x] **REPRODUCE / ISSUE** — An unauthenticated request for the book returned HTTP 404. The authenticated API showed `has_pages: false`.
  - [x] **ROOT CAUSE (WHY + WHERE)** — GitHub had no Pages source. `.github/workflows/ci.yml` was the only registered workflow.
  - [x] **FIX** — Select the workflow source and add the mdBook build, artifact upload, and deploy jobs in `.github/workflows/pages.yml`.
  - [x] **ADDRESSED (verified)** — The Pages API returns the expected URL and source. YAML and shell syntax checks and the managed mdBook build pass.
  - [x] **NO REGRESSION** — The published source renders with the Pages base path and repository link. The output remains ignored. `git diff --check` passes, and `bash tools/run_ci_local.sh` gates the exact candidate.
  - [x] **LOCKSTEP** — The documentation workflow chapter and Knowledge card record the deployment and artifact paths.

- ID: `HOSTED-CI.4.2`
  Status: `pending`
  Goal: Verify the first hosted deployment and the public site.
  Dependencies: `.4.1`
  Acceptance: Match the Pages workflow and deployment to the pushed commit. Verify anonymous requests for the book home, a chapter and a static asset. Observe the triggered canonical hosted CI run to completion.

## Current Frontier

`HOSTED-CI.4.2` owns GitHub Pages deployment observation and the live book check.

`HOSTED-CI.2.1` records repository activation and acceptance of the initial
manual run. `HOSTED-CI.2.2.1` repairs the clean-checkout and hosted-input
failures. `HOSTED-CI.2.2.2` verifies the `main` push through its completed failure.
`HOSTED-CI.2.2.3` repairs the task-narrative scratch dependency. `.2.2.4`
confirms those controls pass on the hosted push and records the later selector
failure. `.2.2.5` repairs exact gzip replay. `.2.2.6` records that the next
hosted run passed selector replay and failed in staged diagnostic carriers.
`.2.2.7` repairs offline carrier resolution and failure reporting.
`.2.2.8` confirms hosted carrier success and records the later Perl failure.
`.2.2.9` repairs the Perl staged-marker test on the hosted interpreter.
`.2.2.10` confirms both repairs on the corrective push and records the later
Rust MCP build failure. `.2.2.11` owns the next debug-enabled hosted result.
The push run verified the checkout mount, full Git history, and dependency setup.
Full Git history is required by claims and historical replay. Check backing
storage in the hosted setup log. `TYPE-REFERENCE-BOOK.1.2.23.4.45.3` owns the
remaining review of tracked checkpoint artifacts.
