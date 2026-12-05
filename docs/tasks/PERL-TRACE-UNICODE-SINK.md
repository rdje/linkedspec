# PERL-TRACE-UNICODE-SINK: preserve Unicode trace payloads without host warnings

## Metadata

- Tree ID: `PERL-TRACE-UNICODE-SINK`
- Status: `active`
- Created: `2026-10-04`
- Last updated: `2026-12-05`
- Owner: repo-local workflow
- Priority: P2 — developer diagnostics warn on accepted Unicode source.

## Goal and schedule

Repair the Perl trace sink's character/byte boundary through its published trace controls.
This defect is owned here during quoted-source diagnosis; the active compiler leaf continues
without a dirty-tree pivot. Activate this repair after the current compiler readiness prerequisites
and their clean committed handoff. Existing TRACE-OBSERVABILITY completion remains historical;
this newly reproduced Unicode sink scope is separate.

- ID: `PERL-TRACE-UNICODE-SINK.1`
  Status: `done`
  Activation: Clean `5f8d7551692b42e7c3391d6600a95474c5a82293`.
  Goal: Make routed/mirrored Unicode trace output warning-free without altering payloads or stdout routing.
  Verification tier: `focused`
  Focused checks: Native route/mirror RED/GREEN, trace CLI and bridge, exact book example and render.
  Canonical trigger: Final clean push. Native encoding repair with the same CLI protocol.
  Claim verification: none: Exact byte and warning oracles for authored cases.
  Evidence: `docs/knowledge/perl-native-trace-unicode-sink.md`; original intake at `5f8d75516:docs/tasks/PERL-TRACE-UNICODE-SINK.md`.
  Verification: `prove -Iperl t/trace_cli.t t/trace_emit_context_bridge.t` PASS; `LinkedSpec::Get` Unicode CRLF and exact book trace PASS.
  Commit: `PERL-TRACE-UNICODE-SINK.1: encode native Perl trace text at byte sinks`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — Native route and mirror warn and mix encodings.
  - [x] **ROOT CAUSE (WHY + WHERE)** — `perl/LinkedSpec/Trace.pm:199` prints character text on a plain handle.
  - [x] **FIX** — Encode text at byte sinks and honor the selected handle's text layer.
  - [x] **ADDRESSED (verified)** — Exact wide, Latin and emoji bytes with quiet stderr.
  - [x] **NO REGRESSION** — ASCII, byte append, reset, routing and encoded console checks.
  - [x] **LOCKSTEP** — Toolbox, public example and render.

- ID: `PERL-TRACE-UNICODE-SINK.2`
  Status: `pending`
  Goal: Remove Perl compiler module-load warnings about unescaped regex braces.
  Reproduce: `bash tools/project_data_run.sh perl -w -Iperl -MLinkedSpec::SpecEntry -e 1` warns at `perl/LinkedSpec/SpecEntry.pm:579` before trace setup.
  Impact: Warning-enabled processes get diagnostics before compiling a spec.
  Dependencies: Land .1 first; keep generated handler matching and source bytes intact.
  Acceptance: Preserve the handler-reference rewrite, and prove warning-free load and the emitted handler behavior.
  Commit: `pending`
