---
id: perl-recursive-observation-admission
title: Perl privately admits recursive source observation across live and generated execution
answers:
  - "does Perl support observe_recognition"
  - "where is Perl recursive observation implemented"
  - "what ActionIR node owns observe_recognition"
  - "how does Perl validate recursive observation targets and operands"
  - "how does Perl preserve false zero empty and undef observation payloads"
  - "how does Perl record recursive entry selected match and accepted exit"
  - "how does Perl reject direct and mutual recursive observation"
  - "does Perl recursive observation add another invocation stack"
  - "does Perl retain recursive observation history"
  - "does generated Perl source execute recursive observation"
  - "is recursive observation a public helper"
  - "is Perl recursive observation admitted in canonical CI"
  - "why did malformed observation requests report rule_handler_compile"
  - "where are recursive observation diagnostics validated before handler compilation"
date: 2026-11-21
status: current private Perl admission; six-runtime recurrence and public closeout complete
tags: [perl, source-location, recursion, observation, ActionIR, generated-source, admission, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.14.4.2 adds dedicated OBSERVE_RECOGNITION scanning/lowering, RecursiveObservationPolicy static validation, direct-parent and rejected-attempt identity in the existing RecognitionTransaction authority, detached SourceLocation record builders, live/generated runtime observation, and unchanged typed recursion errors. t/recursive_observation_perl_contract.t passes seven top-level groups covering exact event/lowering, static failures, falsey/failure outcomes, entry/match/exit/cursor/detach behavior, abort/reject identity, direct/mutual guards, and independently loaded emitted source. The typed-source checker records Perl on the still-pending recursive_observation row at 8 complete / 6 pending / 71 mutations. The recognition checker remains complete at 129 current + four dedicated transaction nodes, 246 calls, and 58 mutations because OBSERVE_RECOGNITION is a rejected binding_write effect. Language coverage classifies observe_recognition as grammar-owned/non-public outside the 246 helper inventory."
canonical_update_2026_08_12: "Canonical proof exposed admitted recognition consumers that snapshot the live and aggregate ActionIR counts. Neutral metadata assertions now expect 129 live in Rust, Dart, Julia, and Lua and 133 aggregate in Dart, Julia, and Lua; backend transaction behavior and the 9/9 rollout are unchanged."
rust_successor_update_2026_08_12: "Rust successor .14.4.3 is now admitted across native, reconstructed, generated-plan, and independently compiled emitted carriers. The pending recursive_observation row contains Perl and Rust at unchanged 8/6 rollout and 72 mutations; Dart, Julia, and shared Lua remain pending."
signoff_update_2026_08_12: "Definitive signoff passes the rendered book at 79 files / 14508 KiB, Knowledge Map at 822 facts / 6843 question keys, all eight doctrines, exact six-runtime typed-source composition, repository containment and relocation, primary CLI 66/66 in both option environments, RAM 50%, and Phase 0 1031/1031 in 723 seconds through exact local-CI success with exit 0."
reverify: "perl -c -Iperl perl/LinkedSpec/RecursiveObservationPolicy.pm && perl -c -Iperl perl/LinkedSpec/RecognitionTransactionRuntime.pm && prove -Iperl t/recursive_observation_perl_contract.t t/recognition_transaction_perl_authority.t t/recognition_transaction_perl_contract.t t/generated_source_contract.t && bash tools/run_python_project_data.sh tools/check_typed_source_location_contract.py && bash tools/run_python_project_data.sh tools/check_recognition_transaction_contract.py && perl tools/check_language_capability_coverage.pl"
---

Perl recognizes exactly `value = observe_recognition(observation, call(Child))` as a dedicated
`OBSERVE_RECOGNITION` ActionIR event. Generic assignment and nested-call scanners skip the special form. The
compiler policy requires one bare observation target, exact arity, and one static existing `call(Rule)` operand;
invalid forms produce the neutral target or operand diagnostic before execution.

The private runtime invokes the ordinary generated child handler once. A direct observation creates source state
without an invented match; an action edge forwards the selected parent match. The child retains its generated
handler family and seek/consume policy. Entry is captured before child lifecycle/matching, every local selection
replaces the selected-match candidate, and accepted exit is emitted only on accepted completion. The ordinary
payload channel preserves false, zero, empty text, undef, and failures independently of observation outcome.

`RecognitionTransaction` remains the sole parse-local invocation authority. Frame entry captures a nullable
direct-parent id; pre-entry direct or mutual rejection reserves the next attempted-child id under the active frame
without pushing a frame. Observation completion is ephemeral and immediately converted to a recursively detached
nine-field harray. No source text, path, parser, live frame, match object, authority, host reference, second stack,
or parse-wide history escapes.

Canonical CI requires, syntax-checks, and executes the exact final-path consumer with the existing Perl typed-
source consumers. The form is grammar-owned and private: it is not a public helper, a new authored value kind, a
descriptor/generated schema revision, a semantic/MCP field, or a CLI/README surface. Rust is now independently
admitted by `.14.4.3`; that dated milestone is followed by all runtime successors, recurrence, and completed
public projection in [[recursive-observation-public-no-drift]]. Final combined authoring closeout is complete
under [[typed-authoring-model-public-no-drift]]; neither milestone exports an additional observation API.

## Links

- Neutral/audit authority: [[recursive-source-observation-audit]].
- Typed-source rollout: [[typed-source-location-runtime-rollout-plan]].
- Recognition authority: [[perl-recognition-transaction-private-authority]].
- Decision: ADR `0056`, section 22.
- Task owner: [[FUTURE-PARITY-BACKLOG.14]] `.14.4.2`.

The September 6 `.3.2.41` checkpoint completes Runtime and RecursiveObservationPolicy source reading.
Policy validates the bare target and static existing callee over canonical events. Runtime records completion
and rejected-child identity through the existing authority, rebases a detached nine-field record, and distinguishes
accepted/failed/aborted/rejected outcomes from payload. The four focused Perl runtime suites pass 137 tests
collectively; typed governance passes 14/0/231, including recursive public 6/6/10 and combined 8/8/6/10.
Other runtime routes are not rerun in this reading checkpoint.

## Diagnostic precedence repair — 2026-11-21

Owner: `DART-STARTUP-READING.2.4.3.2.6`, activated at
`dcadef2fe1a82e463a05225f40068fb145e8e690`. This is an existing-contract
correctness repair, independent of the unresolved recognition entry model.

The normal Get/substitution probe shows malformed target, dynamic operand and
missing-argument forms retaining raw `value=observe_recognition(...)` text.
`ActionIR::Contracts::_build_recursive_observation_contracts` intentionally
declines to lower those invalid shapes. SpecEntry's immediate handler eval,
introduced to reject invalid and unused handlers, therefore failed before the
coordinator's final-table observation policy. Get refused the source but lost
the portable policy code and context. The unchanged original consumer failed
its third group with nine assertions; expanded normal/fresh/emission checks
also distinguished the wrong cause. Neither rejection nor test expectations
were weakened.

`RecursiveObservationPolicy::validate_rule_metadata` now owns the same target,
operand and arity checks for both an individual rule and the final table.
SpecEntry calls it after canonical event collection and before handler eval,
using the declared-label map when available. Direct entry compilation without
a complete label map still validates shape; final table validation owns rule
existence. The two compiled-table diagnostic reporting layers preserve
`rule_role`, `binding_name`, `operand_kind` and `originating_edge_or_job`.
Existing policy code, source identity and malformed-program refusal remain.

The consumer additionally covers parser/descriptor/default Get, an unused
observer, excess arity, an unknown static callee, and a clean interpreter
performing Get and emission. Emission publishes no module and retains the
existing failure wrapper with the policy code as detail. Existing falsey,
detachment, recursion and generated-execution controls remain in the same
consumer. `t/literal_predicate_admission.t` separately protects genuine invalid
entry/unused-handler rejection, nonfatal warnings and healthy fresh modules.

Focused recipe:

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl \
  t/recursive_observation_perl_contract.t t/literal_predicate_admission.t \
  t/recognition_transaction_perl_contract.t t/generated_source_contract.t
```

This focused repair does not renew the dated cross-runtime or canonical
admissions above. Full3.2/51.1, entry3.2.3.1 and Dart24/25 retain their scope.
Generated logs/modules remain ignored local data; the authored consumer and
source retain live reproduction, without a historical-environment replay claim.

The final four-file focused run passes93 top-level tests. The expanded consumer
passes8 groups after its original two failing groups; syntax and mdBook rendering
also pass. Normal commit doctrines govern landing; no full-CI or push claim.
