---
id: dart-generic-final-codeblock-gap
title: Dart generic final-codeblock normalization is metadata-owned
answers:
  - "where is the exact Dart startup reading 1.36 record"
  - "why does Dart not support generic contextual final codeblock arguments"
  - "does Dart preserve callback codeblock parameter kinds"
  - "where does Dart hard code receiver trailing block names"
  - "does Dart distinguish attached and parenthesized contextual blocks"
  - "how did Dart implement FUTURE-PARITY-BACKLOG 11.5.3"
date: 2026-07-30
status: current
tags: [dart, actionir, codeblock, callable-contract, trailing-block, user-functions, generated-source, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.11.5.3 preserves fixed_params/codeblock_param/parameter_kinds through Dart definition, staged, registry, semantic, and descriptor-v3 state; one post-registry callable contract converts admitted attached/parenthesized candidates to zero-positional codeblock_argument values and reuses the dynamic executor. Neutral 7/11/9/7/4/8, focused callable 21, and package 375 pass including independent emitted Dart."
reverify: "bash tools/run_python_project_data.sh tools/check_callable_codeblock_contract.py && (cd dart && bash ../tools/run_dart_project_data.sh test test/user_function_definition_parser_test.dart test/user_function_definition_shell_test.dart test/action_ast_parser_test.dart test/function_registry_test.dart test/staged_parser_registry_test.dart test/runtime_interpreter_test.dart test/callable_codeblock_literal_contract_test.dart)"
---

# Dart Generic Final-Codeblock Normalization

The shared `specs/user_function_definition.spec` already recognizes a final `callback: codeblock` declaration and
returns the neutral `fixed_params`, `codeblock_param`, and sole-entry `parameter_kinds` records in the definition,
body payload, and body parse job. Dart now projects those records to ordered fixed parameters plus the final
codeblock parameter, validates both staged sidecars exactly, and retains `parameterKinds` in `FunctionDefinition`,
`StagedParseJob`, `UserFunctionEntry`, semantic signatures, compiled state, and the exact outward descriptor-v3
union. Mutated sidecar metadata fails before body stitching.

Action parsing still precedes the complete callable registry, so it records plain attached and parenthesized block
arguments as `ActionContextualCodeblockCandidateExpr` with authored syntax provenance but grants no semantics.
Receiver attachment is parsed generically rather than through a method-name allowlist. After the builtin and typed
user-function registry is complete, `action/callable_contract.dart` is the single authority: it validates the
number of value arguments before the declared final slot, converts an admitted candidate to one zero-positional
`ActionCodeblockArgumentExpr`, restores a noncontract parenthesized block to eager `ActionBlockValueExpr`, and
rejects an unknown attached callee.

The normalized value executes through the existing dynamic callable-codeblock evaluator. Helper and receiver
`with` install their scoped `value` only after resolving the callback expression; tree traversal keeps dynamic
`value`, `key`/`index`, `path`, `depth`, and `acc` bindings. An explicit `{|params| ...}` keeps and enforces its own
positional signature, while contextual `{ ... }` is zero-positional and reads those dynamic bindings. Attached
controls, eager blocks, harrays, static callable precedence, and portable malformed/non-codeblock/unknown/arity
diagnostics remain distinct across native, normalized reconstruction, generated plans, and independently compiled
emitted Dart.

Related facts: [[rust-generic-final-codeblock-normalization]], [[dart-runtime-value-control-tree-helpers]],
[[dart-function-registry]], [[dart-callable-codeblock-dynamic-invocation]],
[[final-codeblock-parameter-declaration]], [[callable-codeblock-literal-contract]].

## Closed startup reading .1.36 — preserved November24

Arity2.15.1 routes only these three closed narrative fields to free the
metadata space needed for its repair. Fields are verbatim from2119a1c9b;
all contracts, baseline, selected checks and limits stay unchanged.
This is historical reading evidence, not a new execution claim.

```text
  Comprehension: Contract helper tail completes function fixtures. Callable tests cover exact neutral eight-field records, fixed/rest signatures, containing Unicode spans, malformed literal diagnostics, inert construction/copies/transport, deferred dependencies and semantic signature shapes. Dynamic invocation tests cover ordered argument effects, copied parameters/results, caller-time reads, local returns, static precedence, typed failures and direct/mutual cycles across native/reconstructed/generated routes. Metadata-owned contextual final blocks preserve eager/harray/control distinctions, descriptor-v3/staged sidecars, arity diagnostics and callback lookup before value binding. One standalone caller uses a fresh local offline package cache to execute the neutral fixture, contextual forms and all seven invalid calls, then cleans its scratch. Compiler tests cover ordered rule/dependency/descriptor state, stitched function jobs and runtime, edge-only regex indexes, explicit validation bypass for last-definition replacement, and ordinary undefined-target rejection. Descriptor fixture helpers continue through 418; remaining tail belongs to .1.37.
  Findings: No new confirmed code defect. Required history rollover rejects exactly collection32/31, manifest31/30 and17615/17039. Intake .6 owns a new director decision; the verified draft is restored and a complete concise .1.36 record fits 460 lines without changing prior history or limits. Existing .2.10 qualifies helper-mediated callback identity; .2.1/.2.2/.2.4/.2.6-.2.9 and semantic .2.20-.2.23/startup .67/.70 retain their evidence. Current generic final-block implementation is recorded in dart-generic-final-codeblock-gap; the older construction/invocation cards' historical .11.5.3-pending statements are explicitly qualified, with no capability change. The .1.35 malformed named-selector controls remain retained at unchanged source identity.
  Verification: Physically read action-contract tests 204-205 through EOF, all callable-codeblock tests 1-1080 in five complete 216-line outputs, and compiled-spec tests 1-418 in two complete 209-line outputs: 1,500 fragments / 48,187 baseline-identical bytes with unchanged ordered digest. All 38 selected tests pass, including the fresh offline standalone caller's fixture/contextual/seven-error execution. Neutral callable contract passes 7 literals/11 calls/9 invalid literals/7 invalid calls/4 invalid declarations/8 contextual forms and 23 governance mutations. Existing counterexamples remain retained rather than freshly replayed; no other-backend or MCP result is claimed. Governed draft archives exact clean 6cb42d87 CHANGES247-457 (211 lines/31668 bytes; SHA-25655830675f67c5814a5457a3c2adabc054d918b62582312c52d791fe268b78ef4); source/hash/prior-manifest/full-draft reconstruction passes. Routing rejects precisely three capacity axes; only the verified uncommitted draft is restored. New .6 and its Knowledge card retain the proposal. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
```
