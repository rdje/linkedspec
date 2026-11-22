---
id: dart-progressive-span-dispatch-carriers
title: Dart privately carries progressive span dispatch through four admitted execution routes
answers:
  - "does Dart progressive span dispatch use a dedicated node"
  - "how does Dart compile dispatch_span"
  - "which Dart routes execute progressive span dispatch"
  - "how does Dart seed progressive dispatch authority"
  - "does generated Dart source serialize progressive callbacks"
  - "does Dart reject progressive dispatch in recognition transactions"
  - "why can recognition cleanup mask a Dart runtime error"
  - "is the Dart progressive dispatch consumer admitted in CI"
  - "what remains before Dart progressive rollout"
  - "why does the progressive checker no longer find its effect in compiled_spec"
  - "how does the progressive consumer reach runtime rejection after static effect validation"
date: 2026-11-21
status: private Dart carriers current and admitted through ordinary discovery plus one exact canonical route
tags: [dart, progressive-parsing, actionir, generated-source, recognition-transaction, task-tree]
evidence: "FUTURE-PARITY-BACKLOG.14.6.4.2 replaces the generic helper fallback with one exclusive ActionProgressiveDispatchSpanExpr carrying only target, literal parser id, literal top rule, and bare span binding. The five reserved malformed-operand diagnostics and any residual generic dispatch_span call fail during compilation; runtime also rejects a generic node defensively. Recognition effect closure rejects a recognize_once-reachable rule/function graph containing parser_registry_or_staged_dispatch, while the execution context independently reports live tokens. ProgressiveExecutionSeed is an opaque host-only recipe whose start method creates fresh invocation budget/call state for every top-level parse. Native, SpecFile-JSON reconstructed, generated-plan, and independently analyzed/executed emitted-source routes return the same detached payload. Generated data carries the logical node but no fingerprint, callback, registry, cancellation token, source snapshot, or mutable invocation. Focused testing also found that recognition cleanup replaced an existing runtime error with recognition_terminal_required; leaveRecognitionInvocation now preserves the primary error after the authority has restored and invalidated the unfinished token, while still reporting terminal-required when no prior error exists. The historical final-path consumer is GREEN at 7 groups but remains under test_dormant and absent from canonical CI. Neutral governance records 9 Rust + 8 Dart carrier paths, 2 Julia/Lua pending guards over 8 paths, 10 outward guards, 26 diagnostics, 3/9 rollout, and 100 mutations. Fatal analysis, the 4-group authority consumer, and all 408 ordinary Dart tests pass."
evidence_update_2026_08_17_admission: "FUTURE-PARITY-BACKLOG.14.6.4.3 moves the unchanged seven-group consumer to dart/test/progressive_span_dispatch_contract_test.dart, making it ordinary, then requires, marks, and invokes that exact path once in canonical CI. No dormant duplicate remains. Only Dart admission and rollout change: progressive governance is 4/9 with 103 mutations, 9 Rust + 8 Dart carrier paths, 2 Julia/Lua guards/8 paths, 10 outward guards, and 26 diagnostics. The authority consumer stays dormant and the generated format, typed row, public inventory, and outward surfaces do not move."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test/progressive_span_dispatch_contract_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only test_dormant/progressive_span_dispatch_authority_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --reporter failures-only"
  - "bash tools/run_python_project_data.sh tools/check_progressive_span_dispatch_contract.py"
  - "bash tools/run_python_project_data.sh tools/test_dart_progressive_carrier_owners.py"
  - "test ! -e dart/test_dormant/progressive_span_dispatch_contract_test.dart && test \"$(rg -c 'dart/test/progressive_span_dispatch_contract_test[.]dart' tools/run_ci_local.sh)\" -eq 2"
---

# Private Dart progressive carriers

## November 21 effect-owner and admission-fixture integration

Gate24.2's canonical5 exits1 before Dart because the source checker still
requires the effect literal in `dart/lib/src/compiler/compiled_spec.dart`.
Commit7f9354e638397e83ba9a8992312e9f8a342e34b1 moved actual effect analysis to
`dart/lib/src/compiler/recognition_effect_policy.dart` and classification to
`dart/lib/src/action/recognition_effects.dart`. The repaired declaration binds
the compiler import/call, policy import/traversal/graph validation and exact
progressive-node classification at their current owners. All original eight
carrier paths remain in their original positions; the two extracted owners
make the current Dart count10. Dated counts below retain their historical scope.

`tools/test_dart_progressive_carrier_owners.py` independently compares the
contract against clean e00770976: only these source declarations/count change.
The checker AST outside CURRENT_BOUNDARY is identical, retaining all116
contract controls. Nine actual-source omissions, a literal placed only in the
old owner and two missing-owner files reject through the public validator.
The normal checker also passes its60 public controls. Four other backend
consumers change only their frozen Dart-path count; exact Git comparison guards
every other byte. No runtime implementation or serialized format changes.

The first direct Dart carrier run exposes three stale fixtures: count8,
a child span assignment masking the desired dispatch effect with binding_write,
and a runtime probe now rejected at compilation. Prepare the span in the parent
before its checkpoint; the child only reads it. A pure replacement compiles,
the same dispatch succeeds outside recognition, and the attempted dispatch
rejects with the exact parser_registry_or_staged_dispatch effect.

The live probe starts from a successfully compiled/executed pure graph and uses
the existing semantic-observation callback to insert a dispatch statement after
admission, while the child is recognized. The actual runtime rejects the exact
effect before its host callback runs. Separately the private authority accepts
the valid inactive control and rejects active dispatch with its original
progressive_transaction_forbidden code, without another child call. These are
distinct defenses, rather than a compile failure credited as runtime proof.

All seven carrier groups pass, including reconstructed/generated/fresh emitted
routes. Changed-file fatal analysis and repeat non-writing formatting pass.
Initial proof drafts used the wrong expected_counts key, then incorrectly
treated retv assignment and register readback as a harray binding. Positive
controls caught those fixture errors; their correction supplies no product RED
credit. Full exact CI/Dart remains24.2, with full SDK25.3 and3.2/51.1 still open.
Logs and generated modules stay ignored on the repository volume.

The authored assignment is one whole-statement node, not a normal helper call:

```text
value = dispatch_span("expr-v1", "Expr", span)
```

Only `value`, `expr-v1`, `Expr`, and `span` enter compiled and generated data. A host supplies an unexported
`ProgressiveExecutionSeed` containing the immutable callback registry, source snapshot, cancellation identity,
budget, capabilities, and ceilings. Each top-level native or generated execution starts fresh invocation state;
all nested dispatch within that execution shares the same narrowing authority and accounting.

The compiler accepts exactly two string literals plus one bare span binding. Malformed direct assignments and
generic calls that escape that exclusive parser fail before execution. Static effect closure rejects any
recognition attempt whose target can reach the node through rule or user-function calls, and the runtime still
checks live tokens defensively for precompiled or reconstructed state.

Native, reconstructed, generated-plan, and independently analyzed emitted source all delegate through the same
logical carrier and return detached child data without advancing the parent cursor. The emitted adapter accepts
the opaque seed as a host argument; it does not serialize callbacks, registry entries, fingerprints, source text,
cancellation handles, budgets, or mutable authority.

The exact seven-group consumer is now ordinarily discovered and canonically invoked once. Its move changes no
fixture or behavior; it promotes only Dart's private admission and rollout row.

## Links

- Authority: [[dart-progressive-span-dispatch-authority]].
- Historical RED: [[dart-progressive-span-dispatch-dormant-red]].
- Neutral model: [[progressive-span-dispatch-audit-plan]].
- Owner: [[FUTURE-PARITY-BACKLOG.14]] `.14.6.4.2`.

## September 10 complete admitted carrier-consumer reading

`DART-STARTUP-READING.1.42` reads all 614 consumer lines; all seven groups pass within
the selected 39-test suite. Current neutral proof is nine completed legs/zero pending,
116 mutations and public 6/12/10/60; earlier pending rollout counts above are historical.

The source pins the staged-registry exclusion, exclusive logical node, malformed forms,
static recognition restriction, live-token defense, missing authority and fresh host seeds.
Native, reconstructed and generated-plan routes share the expected detached value without
advancing the parent cursor. A separately emitted module is strictly analyzed and directly
executed in the current package under an owned .dart_tool directory, then removed. This is
not fresh external package resolution or paired traced execution. Callback authority is
provided by its host; it is absent from emitted metadata. The existing nested delegation
qualification remains [[dart-progressive-nested-authority-gap]] under startup .37.
