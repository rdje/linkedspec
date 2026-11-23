---
id: perl-generated-source-contract-v2
title: Perl generated-source v2 derives cursor policy from its ten-family plan and rejects v1 reconstruction
answers:
  - "how do I emit standalone Perl source from LinkedSpec now"
  - "what generated source version does Perl emit"
  - "how does Perl generated source derive cursor policy"
  - "which generated families seek and which consume"
  - "why must a Perl generated-source v1 artifact be regenerated"
  - "what is generated_source_contract_version_mismatch"
  - "does parse_mode change Perl generated source bytes"
  - "what happens if emit_generated_source receives parse_mode"
  - "what functions does generated Perl source expose"
  - "how does emitted Perl Execute report a while guard failure"
  - "does fresh Perl Execute use the native Get inner eval error boundary"
date: 2026-11-23
status: current
supersedes: perl-generated-source-contract-v1
tags: [perl, generated-source, cursor, public-api, trace, diagnostics, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.9.1.3.4 advances Compiler/GeneratedSource emission to linkedspec-generated-source-v2 format 2, removes SpecEntry's second legacy caller-mode handler, keeps exact label/family plan rows, derives five seek plus five consume policies, and rejects explicit or legacy-caller v1 reconstruction with validate_generated_plan/generated_source_contract_version_mismatch plus expected_contract/actual_contract and .spec regeneration. FUTURE-PARITY-BACKLOG.9.1.3.5 removes the transitional emitter option: parse_mode/parseMode reject at prepare_options with parse_mode_override_removed and normalized option_name while preserving source_identity."
reverify: "PERL5LIB= prove -Iperl t/generated_source_contract.t t/rule_local_cursor_perl_execution.t t/rule_local_cursor_perl_descriptor.t; bash tools/run_python_project_data.sh tools/check_rule_local_cursor_contract.py; perl -Iperl -c perl/LinkedSpec/GeneratedSource.pm; perl -Iperl -c perl/LinkedSpec/Compiler.pm; perl -Iperl -c perl/LinkedSpec/SpecEntry.pm"
---

# Perl Generated-Source v2

`LinkedSpec::emit_generated_source(...)` emits deterministic, independently
loadable Perl source with contract `linkedspec-generated-source-v2` and format
version 2. The older generate/dump/capture seam remains byte-identical for the
same specification, identity, and options.

The ordered plan remains deliberately minimal: each row contains only `label`
and `family`. Cursor policy is derived, never serialized independently:

- seek: `default`, `or_acode`, `or_bcode`, `rep_acode`, `rep_bcode`;
- consume: `and_single_acode`, `and_acode_seq`, `and_bcode`,
  `rep_and_acode`, `rep_and_bcode`.

The Perl `parse_mode` / `parseMode` option is removed. Supplying it to the
emitter fails before source parsing at `prepare_options` with
`parse_mode_override_removed`, normalized `option_name=parse_mode`, and the
caller's source identity.
Loaded v2 packages expose `Execute`, `ExecuteWithTrace`, metadata/plan readers,
and `ValidateGeneratedPlan`. Plan row/label/family checks remain unchanged.
Fresh-process bootstrap also requires the emitted Trace import; see
[[perl-generated-source-cold-trace-dependency]] for the four exact book-example
regressions and the distinction from earlier same-process package loading.

A v1 contract presented to the v2 validator fails before row validation with
`generated_source_contract_version_mismatch` at `validate_generated_plan`.
The error includes `expected_contract=linkedspec-generated-source-v2` and
`actual_contract=linkedspec-generated-source-v1`; the supported policy is to
regenerate from the original `.spec` source. Caller-package inference makes
that rejection work for old self-contained v1 wrappers that cannot pass the
new explicit contract argument.

Historical July 17 migration boundary (later backend migrations are recorded in
[[generated-source-contract-v1]]; the shared semantic ledger is distinct from artifact versions):

The shared five-backend [[generated-source-contract-v1]] remains the
convergence baseline for Rust, Dart, Julia, and Lua until their dependency-
ordered rule-local cursor migrations.

Related facts: [[perl-rule-local-cursor-rollout-boundaries]],
[[rule-local-cursor-neutral-contract]], and
[[perl-generated-source-contract-v1]].

## Ordinary handler failure and reuse

For the existing while iteration guard, native `Get` returns no successful value
and retains the handler error through its inner-eval/context boundary. Fresh
emitted `Execute` instead throws the existing plain structured envelope:
`type=generated_source_error`, `code=generated_execution_failed`,
`stage=execute_generated`. Its detail retains the guard message; source identity,
rule label and handler family retain their attribution. The emitted wrapper and
its owner in `perl/LinkedSpec/Compiler.pm` construct this envelope after the
handler eval. This is an existing public boundary, not a new throwing policy.

`DART-STARTUP-READING.2.9.3.3` checks both ordinary-action and mixed-value guard
sources, followed by two healthy calls on each same parser. The authored producer
is `t/mixed_marker_control_perl.t`; run `prove -Iperl t/mixed_marker_control_perl.t`.
An initial test wrongly expected native inner-eval behavior from emitted Execute;
the public emission/fresh-load probe and actual wrapper identify that instrument
error. It is not product RED. Keep typed diagnostic objects intact when inspecting
other failures; see [[perl-typed-error-json-observation-boundary]].
