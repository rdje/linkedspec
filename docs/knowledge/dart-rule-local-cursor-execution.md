---
id: dart-rule-local-cursor-execution
title: Dart normal execution derives cursor and composition policy at every entered rule
answers:
  - how does Dart derive rule-local cursor policy
  - does a Dart parent rule propagate cursor policy to a child
  - does Dart AND consume and OR seek now
  - does Dart loaded execution use rule-local cursor policy
  - does Dart normalized SpecFile JSON execution use rule-local cursor policy
  - where does Dart trace entered rule cursor policy
  - how does Dart generated source v2 derive cursor behavior
  - does Dart normal execution still read the engine global parse mode
  - what tests prove Dart rule-local cursor execution
date: 2026-07-18
status: verified and admitted
tags: [dart, runtime, cursor, rule-family, trace, generated-source, FUTURE-PARITY-BACKLOG]
evidence: "FUTURE-PARITY-BACKLOG.9.1.5.2 removes CompiledRuleModeMetadata.usesLegacyAndInterpretation and makes LinkedSpecRuntimeEngine derive consume for exact AND and seek for OR/default once at every normal _executeRule entry. FUTURE-PARITY-BACKLOG.9.1.5.4 removes the generated-v1 exception: generated-source v2 validates exact label/family rows and derives seek/consume plus structural dispatch from each entered rule's family. FUTURE-PARITY-BACKLOG.9.1.5.5 removes constructor/loader/corpus/parser/CLI global overrides. Live, loaded, normalized JSON, generated-v2, and public execution consume all 36 family rows, eight parent/child mechanisms, and both structural replacements. Current proof is 260 package, primary 63x2, corpus 105/105, and neutral 66 files/34 mutations."
evidence_update_2026_07_18_admission: "FUTURE-PARITY-BACKLOG.9.1.5.6 composes the committed mechanisms through one 15-role consumer. The registered driver passes 271 package tests, primary 65x2, corpus 105/105, and neutral governance at 67 files / 4 complete / 4 pending / 39 mutations."
reverify: "(cd dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings && bash ../tools/run_dart_project_data.sh test test/rule_local_cursor_execution_test[.]dart test/rule_local_cursor_normalization_test[.]dart test/runtime_matching_test[.]dart test/runtime_interpreter_test[.]dart test/spec_loader_test[.]dart test/source_emitter_test[.]dart test/trace_test[.]dart test/spec_parser_test[.]dart test/spec_validator_test[.]dart test/compiled_spec_test[.]dart test/corpus_manifest_test.dart); bash tools/run_python_project_data.sh tools/check_rule_local_cursor_contract.py"
---

Normal Dart runtime execution now derives both cursor discipline and structural
composition exactly once at the start of every `_executeRule` entry in
`dart/lib/src/runtime/interpreter.dart`:

- exact AND-family metadata maps to `consume` and ordered sequence execution;
- default/OR-family metadata maps to `seek` and choice execution;
- every child call and recursion re-enters `_executeRule`, so it recalculates
  from the child and cannot inherit the parent's policy.

The derived cursor value is passed explicitly into alternation and specific-slot
matching. The engine-global field is no longer read by normal live, loaded, or
normalized-state execution. Low-level `seek` and `consume` algorithms remain in
`runtime/matching.dart`; the migration changes policy ownership, not those
algorithms or the separate entry/local match registers.

Rule trace scopes now include `cursor_policy=seek|consume`, and regex decisions
record the same policy used for matching. Loaded specs use `LoadedCompiledSpec`
and the same engine. Generated Dart artifacts reconstruct normalized `SpecFile`
JSON before compilation, so the ordinary reconstructed path derives from the
same family state without a second serialized cursor field.

Generated-source contract v2 removes the former generated-v1 exception. Its
validated ordered plan remains exactly `label`/`family`; seek/consume and
regex-versus-blind composition are reconstructed from the family at every
entered rule. Compact `Pipe` is OR. Public constructor, loader, corpus,
staged-parser, CLI help/execution, and request-trace option surfaces are now
removed. The CLI retains only a targeted retired-flag failure; the low-level
matcher retains seek/consume primitives.

`dart/test/rule_local_cursor_execution_test.dart` consumes the neutral contract's
36 family spellings, all eight mixed parent/child mechanisms, and both structural
replacements across live, normalized JSON, and generated-v2 routes. It separately
proves loaded execution, parent/child trace attribution, and exact v2 family
policy. Existing runtime/source-emitter fixtures pin contiguous AND landmark
matching and exact interpreter/generated agreement.

Related: [[dart-rule-local-cursor-normalization]],
[[dart-runtime-matching-state]], [[dart-runtime-rule-interpreter]],
[[dart-generated-source-v2-rule-local-cursor]],
[[rule-local-cursor-ownership-decision]], and [[rust-rule-local-cursor-execution]].

## September 10 cursor-admission prefix reading

`DART-STARTUP-READING.1.44` reads consumer lines 1-298. The full cursor admission test
passes within the selected 13-test suite, while remaining role bodies stay in .1.45.
The prefix binds fifteen unique roles, seek/consume examples, normalized/loaded policy,
descriptor identity, minimal generated family rows, obsolete-contract rejection,
generated trace, mixed/recursive/ordered/anchored execution and the retired-option scan.
Its emitted role inspects source only. Current neutral proof is 36 families, 18 edges,
eight parent/child cases, 74 migration files, eight completed legs/zero pending and
60 mutations; earlier rollout counts above are historical.

## September 10 complete cursor-consumer reading

`DART-STARTUP-READING.1.45` finishes admission 299-456 and reads execution 1-411
through EOF. All five selected files pass 75 tests; current neutral cursor proof is
36 families, 18 edges, eight parent/child cases, 74 migration files, eight completed
legs/zero pending and 60 mutations. The execution consumer runs all families and
eight parent/child plus two structural cases live, from normalized AST and through
in-process generated-v2. Loaded native traces attribute policy per rule entry.
Minimal generated plans carry only label/family; no inherited policy overrides exist.
Admission completes retired-option/primary denial and reconstructed diagnostic checks.
Emitted admission roles inspect source only; this selection does not independently
compile and run emitted modules. Prior historical rollout evidence remains above.

## Exact closed startup reading .1.45

  Comprehension: Cursor admission finishes retired-option/CLI denial and exact diagnostic coverage after normalized reconstruction. Descriptor tests compare exact outer/meta/rule fields, authored identity and ordered resolved edges across direct/normalized-AST/loaded routes; action omitted slot becomes zero, blind slot is null, optional source_form is absent. This is an outward projection, not a descriptor decoder. Execution covers all 36 families, eight parent-child and two structural cases through live/reconstructed/generated-v2 routes; each entered rule rederives policy, generated rows contain only label/family, loaded native trace attributes consume/seek per entry, and obsolete global options are source-scanned. Normalization checks exact family metadata, typed complete-line/header-rest bare candidates, lifecycle priority, all contract edges/ownership sets, precise diagnostic fields and JSON roundtrips. These consumers do not independently compile and run emitted modules. Interpreter prefix covers lifecycle collection, child pushes and numeric payload selection, leading-trivia behavior, indexed reads, self-close slots, recursive aggregates, caller-visible undeclared mutations, sequential blind results, rule-local marks, BMP multibyte capture, OR miss/bounds/zero-progress behavior and begins the exact repetition lifecycle assertion.
  Findings: No new confirmed defect. Cursor generated-v2 execution is in-process; emitted entry-point source inspection does not establish standalone emitted execution. Full interpreter test success grants no unread-source credit and does not close earlier defects.
  Verification: Physically read cursor admission 299-456 EOF, descriptor 1-257 EOF, execution 1-206 and 207-411 EOF, normalization 1-267 EOF, and interpreter 1-207/208-407. Execution/normalization outputs lost at a context boundary were reread in full before granting credit. Exact 1,500 fragments / 41,762 bytes and ordered scope digest match the baseline. All 75 tests from the five selected files pass; the full interpreter test file runs, but physical reading stops at 407. Neutral cursor passes 36 family spellings/18 edges/eight parent-child/74 migration files/eight complete/zero pending/60 mutations. Existing emitted admission roles remain source-inspection proof only. Full coverage/preservation, Knowledge/book/memory/histories, whitespace/staged scope and commit-hook doctrines govern the focused commit.
