---
id: dart-runtime-matching-state
title: Dart runtime matching state supports seek/consume regex matching, char offsets, and entry/local match registers
answers:
  - "where is the exact Dart startup reading 1.22 record"
  - where is the Dart runtime matching code
  - does Dart support seek and consume regex matching
  - how does Dart track entry and local match state
  - does Dart expose char offsets for match positions
  - how does Dart detect zero-progress matches
date: 2026-07-09
status: current
tags: [dart, runtime, regex, match-state, DART-BACKEND-PARITY]
evidence: "DART-BACKEND-PARITY.4.1 adds dart/lib/src/runtime/matching.dart and exports RuntimeRegexAlternation, RuntimeRegexMatch, RuntimeMatchRegisters, LinkedSpecParseMode, and offset helpers. test/runtime_matching_test.dart verifies seek/consume behavior, compiled-rule regex-list input, stable alternative identity, captures, named captures, char-offset projection over code-unit spans, entry/local separation, cursor state, and zero-progress detection."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/runtime_matching_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

Dart runtime matching lives in `dart/lib/src/runtime/matching.dart`.

`RuntimeRegexAlternation` compiles ordered regex pattern lists, including
`CompiledRule.regexPatterns`, and supports `seek` and `consume` matching through
`LinkedSpecParseMode`. It preserves stable alternative indexes without relying on
a combined-regex branch side channel.

`RuntimeRegexMatch` records the matched alternative, raw Dart code-unit spans,
full/capture-only groups, named captures, char-offset projection, line/column
projection, and zero-width/progress helpers.

`RuntimeMatchRegisters` is the handoff state used by the Dart rule interpreter.
It keeps entry and local matches separate, seeds child entry state from the
caller's local match, tracks cursor position, and exposes zero-progress
detection.

Related facts: [[dart-compiled-spec-state]], [[rust-entry-match-separation]],
[[rust-char-based-offsets]], [[dart-runtime-rule-interpreter]],
[[dart-backend-interpreter-first-plan]].

## 2026-09-09 — alternatives, capture provenance and structural dispatch

`DART-STARTUP-READING.1.22` reads matching.dart 1-900. Alternative-specific matching
preserves the authored index, seek selects its best candidate and consume takes
the first matching alternative. Whole groups keep absent positions as empty text;
compact captures retain only participating groups plus their original indexes.
Reindexing preserves those groups, names and regex options.

[[dart-staged-ast-enrichment-marker-provenance]] remains the capture-span authority:
lazy per-match instrumentation inserts uniquely named suffix probes, reruns with
the same option bits and checks whole boundaries/text plus each selected capture.
Unprovable patterns, including numeric backreferences, yield absent provenance;
ordinary matches do not run the probes. No indexOf-based span guess is introduced.

The structural bridge recognizes the shipped family signatures, derives canonical
Unicode rule-label atoms and routes bounded block/fluent/function/EBNF matchers.
[[dart-structural-pcre-parser-smoke-parity]] retains that limited scope; this does
not admit general PCRE. The range ends inside _matchEbnfReturnScalar, continued
by .1.23. All 132 selected tests and structural corpus 31/31 pass; no new defect
is established and previous regex limitations retain their owners.

## 2026-09-09 — matching reading complete

`DART-STARTUP-READING.1.23` reads 901-1917 through EOF. Structural matcher captures
retain bounded block/fluent/function shapes and physical-line suffix checks.
Immutable registers separate entry/local matches and cursor/capture boundaries;
seek ties resolve by authored alternative order. Scalar offsets and line/column
are projected from code-unit state. Dialect passes and lexical helpers finish
the module; their documented scope remains [[dart-regex-dialect-bridge]].

All 99 selected tests pass with existing emitted/CLI consumers. Six exact
public-alternation/native/reconstructed and Perl comparisons nevertheless prove
literal corruption in [[dart-regex-quantifier-literal-corruption]]: the global
lower-bound rewrite ignores escapes/classes. New .2.16 owns repair; existing
regex-brace and other interpreter owners remain unchanged.

## September 10 matching-consumer prefix reading

`DART-STARTUP-READING.1.46` reads test lines 1-86. The full interpreter/matching
selection passes 68 tests. The prefix checks seek versus consume, first-authored
tie breaking, exact duplicate-alternative selection and compiled-rule regex lists,
then begins the astral capture fixture. Its remaining offset assertions are beyond
this physical range and remain in .1.47. No emitted or other-runtime route is run.

## September 11 matching-consumer completion

Dart .1.47 reads runtime_matching_test.dart 87-256 through EOF. The remaining
astral fixture asserts code-unit start 4 versus scalar start 3 and line/column;
dialect/structural cases stay bounded to shipped forms, with line-suffix
rejection, captures, separate entry/local registers and zero-progress checks.
All eight matching tests pass within the 30-test selection. Scalar and current
self-hosted Unicode consumers also pass; these checks do not close the existing
regex-literal corruption owner .2.16 or admit arbitrary PCRE support.

## Closed startup reading .1.22 — preserved November23

DART-STARTUP-READING.2.9.1 routes only this closed narrative to make room for
its implementation ownership. The fields below are verbatim from2119a1c9b;
scope, baseline, selected checks, tier and commit remain in the task tree.
This is historical reading evidence, not fresh runtime or parity proof.

```text
  Comprehension: Finish legacy hash-index mutation, identity guard diagnostics, typed nested-write evaluation/classification/copy/atomic publish, callable record decoding and detached aggregate helpers. Nested writes evaluate all selectors and RHS before reading the root and create only missing dense containers, retaining structural diagnostics and completed expression effects. Matching compiles authored alternatives separately, retains whole and compact participating captures plus original group indexes/options, and projects code-unit boundaries to scalar/line locations. Staged capture recovery lazily instruments named suffix probes and caches only whole-match/text-proven ranges; numeric backreferences and unprovable instrumentation return absence. Structural pattern dispatch recognizes bounded shipped families, derives Unicode rule-label atoms and retains regex options. The range ends inside _matchEbnfReturnScalar; .1.23 completes matching then begins recognition_transaction.dart.
  Findings: No new defect is established. Existing write-vivification, callable-literal, staged-provenance and bounded structural-PCRE cards match the read mechanisms. Numeric index conversion inventory remains .2.12; input slicing .2.14/.2.15 and all earlier owners stay pending. Bounded structural matchers do not imply general PCRE support; no fresh cross-backend comparison or repaired behavior is claimed.
  Verification: Read interpreter 9675-10274 through EOF and matching 1-900 in five complete 300-line windows: 1,500 fragments / 42,836 baseline-identical bytes with unchanged digest. All 132 selected tests pass, including generated/emitted/CLI consumers and staged four-route admission; the shipped structural corpus window passes 31/31. Exact range/retention audits, doctrines, histories, Knowledge and rendered-book proof belong to this commit.
```

## Exact closed startup reading .1.47

  Comprehension: Matching asserts astral/code-unit offsets, bounded structural regex forms, entry/local separation and zero progress. Scalar text executes the neutral fixture; self-hosted tests consume all twelve canonical label atoms and execute all Unicode edge forms. Call projection distinguishes private oracle access and typed staged/generated records. Compilation preserves phase-specific outcomes without executing target actions. Public query locks nineteen static digests, twenty-six malformed JSON boundaries and source ceilings; those controls do not close non-JSON rejection .2.21. Observation prefix runs generated direct/traced identity and exit omission, then begins the standalone emitted child source through its trace config; remaining child/harness bytes belong to .1.48.
  Verification: Physically read matching87-256 EOF, scalar1-26 EOF, Unicode1-60 EOF, call projection1-229 EOF, compilation1-160/161-305 EOF, query1-220/221-470 EOF and observation routes1-240. Exact1500 fragments/50626 bytes and digest pass; all115 baseline paths remain identical. All30 selected tests pass, including the full existing standalone emitted observer test; running that complete test grants no unread suffix credit. Neutral semantic is6 groups/20 exact queries/128 mutations, rollout9/0 and admission6/0; Unicode17 is806 ranges/9 positive/8 negative/2 distinct pairs. Prior .2.8/.2.20/.2.21 and startup .67/.70 remain open. Coverage/preservation, Knowledge/book/memory/histories, diff hygiene and all doctrines govern the focused commit.
