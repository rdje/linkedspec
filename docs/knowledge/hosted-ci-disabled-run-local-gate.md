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
date: 2026-12-27
status: current
tags: [ci, environment]
evidence: "HOSTED-CI.1 and ADR 0148 restore push to main, pull request, and dispatch. HOSTED-CI.2.1 verified the Actions setting and manual run acceptance. HOSTED-CI.2.2.4 records the hosted selector failure. HOSTED-CI.2.2.5 verifies exact gzip replay."
reverify:
  - "gh api repos/rdje/linkedspec/actions/permissions --jq .enabled"
  - "gh run list --workflow ci.yml --branch main --event push"
  - "bash tools/run_python_project_data.sh tools/test_reference_scope.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/document-pressure-restoration/review.py"
  - "bash tools/run_python_project_data.sh docs/checkpoints/SPEC-LANGUAGE-SELF-CONTAINMENT.1.3.3.0.4.2.1-proof.py"
  - "bash tools/run_python_project_data.sh tools/check_repeated_action_result_contract.py"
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
`HOSTED-CI.2.2.6` owns the hosted recheck after publication.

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
