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
  - "why did hosted CI report selector population reconstruction differs"
  - "how does selector archive replay preserve the original gzip bytes"
  - "why did local CI reject the Perl entry compiler successor in the selector repair batch"
  - "how does historical objective replay admit the Rust quoted-string repair"
  - "why did the Perl REP_ACODE collection seam check reject the result storage repair"
  - "why did hosted staged diagnostic carriers fail with exit 101 after selector replay"
  - "why can a new offline Rust carrier workspace fail with a locked Cargo cache"
  - "where does hosted CI print Rust diagnostic carrier stderr on failure"
  - "why did hosted Perl staged marker address reuse fail after Rust carriers passed"
  - "what happened after the corrective staged marker push passed its earlier checkpoints"
  - "did the Rust MCP build failure reproduce locally or on a debug-enabled retry"
date: 2026-12-28
status: current
tags: [ci, environment]
evidence: "ADR 0148 restores hosted Actions. HOSTED-CI.2.2.7 fixes offline carrier resolution and exposes failed stderr. HOSTED-CI.2.2.10 verifies the corrective push checkpoints and records the later Rust MCP build failure."
reverify:
  - "gh api repos/rdje/linkedspec/actions/permissions --jq .enabled"
  - "gh run list --workflow ci.yml --branch main --event push"
  - "bash tools/run_python_project_data.sh tools/test_reference_scope.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/document-pressure-restoration/review.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py"
  - "bash tools/run_python_project_data.sh tools/check_repeated_action_result_contract.py"
  - "gh api repos/rdje/linkedspec/actions/runs/52133155860/attempts/2"
  - "bash tools/probe_staged_diagnostic_carriers.sh"
  - "gh api repos/rdje/linkedspec/actions/runs/52189561330/attempts/1"
  - "gh api repos/rdje/linkedspec/actions/runs/52314496351/attempts/2"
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

Hosted run `52012666243` passed both task-narrative controls at `8c405575f`,
then failed to reconstruct the exact selector population archive. [Hosted run](https://github.com/rdje/linkedspec/actions/runs/52012666243)

Python 3.12 can put the platform's OS byte in the gzip header. Python 3.15
defaults to compression level 6.
`compact_selector_population.reconstruct` uses `gzip.GzipFile` with level 9,
zero time and an empty filename. The writer emits OS byte 255, and replay checks
each binary reference and the original archive length and SHA-256.
`HOSTED-CI.2.2.6` records the hosted recheck at `5c9dc0f0a`. Attempt 1 had no
macOS arm64 runner. Attempt 2 passed selector replay and the staged diagnostic
byte checks before the carrier command exited 101. The job log includes the
exit code, while the child's stderr stayed in runner-local storage.
[Hosted job](https://github.com/rdje/linkedspec/actions/runs/52133155860/job/161212357390)

A local Cargo cache restricted to the same locked registry archives reproduced
exit 101 through the ordinary Rust carrier example. The example creates an
offline workspace for emitted code. Its resolver excludes the cached yanked
`pin-project-lite` version in the absence of a lockfile. Seeding its lockfile
from `rust/Cargo.lock` restores the exact warm-cache observations.
The required Rust carrier probes now seed their emitted workspaces from
`rust/Cargo.lock` before invoking Cargo offline. Cargo resolves the synthetic
package in the child workspace and updates that workspace's lockfile.
`tools/probe_staged_diagnostic_carriers.sh` keeps each backend's stderr log
under `.linkedspec-data/staged-diagnostic-carriers/` and prints the backend,
exit code and a bounded tail on failure.

`HOSTED-CI.2.2.8` records the hosted pass of the required carrier checkpoint
at `e9151ecae`. Perl staged-AST test 136 subsequently failed because its
modeled retired-address reuse count was zero. Perl 5.44.0 reproduces the
failure locally. Scalar::Util 1.70 uses the builtin for `refaddr` on this
version. The direct calls bypass the test's local replacement. The dynamic
call control reaches that same replacement. `HOSTED-CI.2.2.9` owns the repair.
[Corrective hosted job](https://github.com/rdje/linkedspec/actions/runs/52189561330/job/161385809682)

Run `52314496351` attempt 2 passes the diagnostic-carrier and Perl staged-AST
checkpoints on `2e3272e327`. The shared gate exits 101 during the later Rust
MCP library build. The exported job log gives compiler warnings and the exit
code. The exact published Rust library suite passes locally with the hosted
Cargo settings and a fresh target. Attempts 3 and 4 with debug logging end
before runner assignment. `HOSTED-CI.2.2.11` owns the next debug-enabled run.
[Attempt 2 job](https://github.com/rdje/linkedspec/actions/runs/52314496351/job/161805272552)

The local reference-scope test runs before that selector checkpoint.
`perl_entry_compiler_predecessor` verifies the parent relationships and exact
compiler blobs of `e8a9bb240` and `d66307d87` before returning the original
compiler for historical replay. The existing controls reject an old compiler
image as current input and reject a change to the admitted current image.

The isolated historical objective audit runs after the selector checkpoint.
`owned_product_successor_reader` verifies the parent of Rust quote repair
`76ce790ee`, checks its preimage against the earlier reviewed expression
source, and admits the committed repair bytes. Its existing controls reject
both the old image and a change to the admitted current image.

The repeated-action contract checks within `_emit_rep_acode_handler` for
the selected storage name, the isolated return capture, action return
rewriting, collection and the final returned collection. The native and
generated Perl repeated-action fixtures verify the resulting values.
