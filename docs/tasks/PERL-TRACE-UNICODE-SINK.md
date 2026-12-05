# PERL-TRACE-UNICODE-SINK: preserve Unicode trace payloads without host warnings

## Metadata

- Tree ID: `PERL-TRACE-UNICODE-SINK`
- Status: `done`
- Created: `2026-10-04`
- Last updated: `2026-12-05`
- Owner: repo-local workflow
- Priority: P2 — developer diagnostics warn on accepted Unicode source.

## Goal and schedule

Quoted-source diagnosis exposed a Unicode trace sink issue. Leaf .1 corrects
the native trace encoding boundary. Leaf .2 clears the independent compiler
warning found during that verification.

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
  Status: `done`
  Activation: Clean `f5dde95e1f0d9ae713a2faf0d7a2de110c56456b`.
  Goal: Load `SpecEntry` quietly under `perl -w`.
  Evidence: `docs/knowledge/perl-native-trace-unicode-sink.md`.
  Verification tier: `focused`
  Focused checks: Warning-load RED/GREEN, exact emitted source and fresh execution, book render.
  Canonical trigger: Final clean push; the emitted format and handler bytes stay unchanged.
  Claim verification: none: Authored deterministic cases.
  Verification: `LinkedSpec::Get`, fresh emitted child and `perl -w` module load PASS. Direct `-w -c` reports the existing `REs` warning owned by SESSION-STARTUP-READING.10.
  Commit: `PERL-TRACE-UNICODE-SINK.2: escape literal braces in handler rewrite`

  TOOLBOX Acceptance Checklist:
  - [x] **REPRODUCE / ISSUE** — `perl -w` warns during `SpecEntry` load.
  - [x] **ROOT CAUSE (WHY + WHERE)** — Unescaped pattern braces at `perl/LinkedSpec/SpecEntry.pm:579`.
  - [x] **FIX** — Escape the literal braces in the match.
  - [x] **ADDRESSED (verified)** — Cold process succeeds with quiet channels.
  - [x] **NO REGRESSION** — Child handler source bytes and execution agree.
  - [x] **LOCKSTEP** — Book command and render PASS.
