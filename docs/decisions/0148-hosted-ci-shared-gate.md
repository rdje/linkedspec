# 0148 — Run the canonical CI gate on GitHub Actions

- Date: 2026-12-25
- Status: accepted
- Owner: `HOSTED-CI.1`
- Supersedes: `0004`

## Context

The director asked to restore GitHub-hosted CI so an independent test campaign
can start after each push to `main`. The local pre-push proof remains governed by
ADR `0073`.

## Decision

`.github/workflows/ci.yml` runs for pushes to `main`, pull requests, and manual
dispatch. `tools/run_hosted_ci.sh` prepares the runner and invokes
`tools/run_ci_local.sh` with the shared gate's normal defaults. The hosted job
reports setup and gate failures as Actions failures.

GitHub must also enable Actions for `rdje/linkedspec` in the repository
settings. `HOSTED-CI.2.1` owns the server-side activation and its API readback.
The next push after activation supplies the event for hosted push verification.

Use the GitHub-hosted arm64 `macos-26` image, whose Command Line Tools and
`sandbox-exec` support the process-locality test. The disposable checkout volume
lets that test exercise its real off-volume controls. CI fetches complete Git
history so the shared gate can read the original blobs for claims and replay.
The runner uses system Perl and the public RGX
bootstrap. Project packages and outputs stay in the checkout volume. The
disposable runner installs Dart and Julia SDKs under its system toolchain prefix
so their executables remain accessible to the contained process probe.
`HOSTED-CI.2.2.1` records the failure from an incomplete history checkout and
the explicit repository-volume templates for Knowledge Map verification.

## Consequences

External consumers can subscribe to GitHub's `workflow_run` `completed` event
and filter by workflow, event, branch, and commit. The event fires for any
conclusion. Subscriber configuration and delivery belong to the consumer.
Hosted runner disk, memory, and job time limits apply to the entire run.

- [GitHub-hosted runner specifications](https://docs.github.com/en/actions/reference/runners/github-hosted-runners)
- [GitHub Actions limits](https://docs.github.com/en/actions/reference/limits)
- [GitHub workflow completion event](https://docs.github.com/en/webhooks/webhook-events-and-payloads#workflow_run)
