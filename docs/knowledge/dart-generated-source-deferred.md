---
id: dart-generated-source-deferred
title: Dart generated source is admitted with exact ten-family and manifest proof
answers:
  - "where is the exact Dart startup reading 1.34 record"
  - "does Dart generated source exist now"
  - "what did DART-BACKEND-PARITY.7.2 decide"
  - "why was generated Dart source deferred"
  - "what must the Dart source emitter still prove"
  - "is generated Dart source required for Dart parity"
  - "how does Dart embed Unicode generated spec state"
  - "where is the Dart generated-source compile run harness"
  - "does Dart generated source preserve punctuation light aliases"
  - "what generated source contract version does Dart currently emit"
date: 2026-07-13
status: current
tags: [dart, codegen, source-emitter, corpus, DART-BACKEND-PARITY]
evidence: "DART-BACKEND-PARITY.7.2 deferred codegen; FUTURE-PARITY-BACKLOG.3.3 later closes deterministic source, family routing, isolation, and admission. FUTURE-PARITY-BACKLOG.9.1.5.4 advances current emission to v2/format 2 with family-derived rule-local cursor semantics and exact v1 rejection before payload decoding. FUTURE-PARITY-BACKLOG.4.3.1 carries typed variadic signatures through normalized emitted Base64 state, generated-plan execution, and reconstruction. FUTURE-PARITY-BACKLOG.16.4 proves punctuation-light typed AST equivalence plus exact native, generated-plan, emitted-state reconstruction, and CLI results."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/source_emitter_test[.]dart test/punctuation_light_zero_arg_contract_test.dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings && rg -n 'FUTURE-PARITY-BACKLOG\\.9\\.1\\.5\\.4|emitDartSourceV2|_compiledSpecJsonBase64|PUB_CACHE' ../docs/tasks/FUTURE-PARITY-BACKLOG.md lib/src/source_emitter[.]dart test/source_emitter_test.dart"
---

Generated Dart source now exists as a public scaffold. It was not required for
the scoped interpreter-corpus claim, green at 105/105, but ADR `0023` requires
it for complete public capability parity because Rust exports source emission.

`DART-BACKEND-PARITY.7.2` deliberately deferred generated Dart source. The later
implementation split under `FUTURE-PARITY-BACKLOG.3.3` now has:

- `.3.3.1` done: compatibility/v1 emitters, metadata/errors, deterministic
  effective-state emission, and isolated caller-package compile/run;
- `.3.3.2` done: exact generated family-plan metadata, four-way validation,
  portable trace roles, and direct execution for every structural family;
- `.3.3.3` done: contract-sourced manifest admission after interpreter-first
  exact comparison, independent host analyze/run, and complete recurring gates.

The scaffold reconstructs a normalized `SpecFile` from effective ordered
`CompiledSpec` functions/rules. The generated Dart library is Unicode source;
its embedded normalized JSON is encoded as strict UTF-8 then Base64. Unicode is
the character model, while UTF-8 is the selected byte encoding at this
boundary; UTF-16 and UTF-32 are other Unicode encodings, not invalid Unicode.

`DART-BACKEND-PARITY.7.5` closed the scoped interpreter-first Dart milestone
without claiming generated-source parity. Global `.3.3` has since closed that
gap. Dart and Julia now pass the complete generated-source capability census.

Variadic functions reuse this normalized-state path: the v2 signature is embedded in the Base64 JSON, reconstructed
into `FunctionDefinition`, and executed without host Dart rest or named-argument semantics.

Punctuation-light zero-argument aliases reuse the same typed state rather than creating generated-only syntax.
The `.16.4` contract reconstructs emitted Base64 normalized state and returns the same exact fixture value as the
native and generated-plan paths.

Current Dart emission is `linkedspec-generated-source-v2` / format 2 under
`.9.1.5.4`. Its plan remains exactly ordered `label`/`family` rows; execution
derives rule-local cursor and composition policy from each validated family.
Persisted v1 Dart artifacts must be regenerated from their `.spec` source.

Related facts: [[user-observable-backend-cli-parity-contract]],
[[dart-backend-interpreter-first-plan]], [[rust-source-emitter-lane-split]],
[[rust-generated-source-corpus-subset]],
[[dart-generated-source-v2-rule-local-cursor]], [[dart-mdbook-usage-status]].

## 2026-09-10 — complete emitter reading and focused caller proof

`DART-STARTUP-READING.1.34` completes source_emitter.dart through 796. The
emitter normalizes effective compiled rules/functions into strict UTF-8/Base64
state, emits escaped identity/label literals and lazy reconstruction, and
validates contract before payload access. Exact plan count/order/family checks
precede execution. Diagnostic and semantic sink wrappers restore original
callback objects/stacks when those failures reach the generated boundary;
the earlier action-mediated semantic wrapper gap remains Dart .2.8.

Ordinary generated execute accepts the opaque progressive/staged seeds described
in [[dart-progressive-span-dispatch-carriers]] and
[[dart-staged-ast-enrichment-carriers-admission]]. Its traced convenience form
has the separate declared config/top-rule/sink signature; this reading does not
claim seeded execution through that convenience form.

All 27 selected emitter/trace/validation tests pass, including isolated offline
caller analysis/execution, ten families and the accepted eight-case subset.
The neutral checker retains its v1 semantic ledger and current census100/0/0;
as documented in [[dart-generated-source-v2-rule-local-cursor]], current Dart
artifacts remain v2/format2. No fresh other-backend runtime run or new defect
is claimed.


## Closed startup reading .1.34 — preserved November23

Three original fields are retained verbatim from clean 1b47851e4abfcdf9865b23ebc513a619879c6046.
Other metadata/scope/baseline/checks/commit remain in the task tree. This frees only
the headroom required by numeric2.12.2; no new runtime verification is claimed.

```text
  Comprehension: Emitter completes stable generated errors/metadata, exact ten-family classification and label/family plans, contract-first rejection, compiled invariant checks, direct/traced execution and original diagnostic/semantic callback failure passthrough. Normalized effective SpecFile state is strict UTF-8/Base64 inside deterministic Dart source with escaped identity/label literals; lazy reconstruction follows contract validation. Ordinary generated execute accepts opaque progressive/staged seeds; the traced convenience signature retains only its declared top-rule/config/sinks, and the admitted private seeded carrier remains execute. Plan validation checks row count, order, known family and exact classification before engine execution. Trace defines numeric/alias levels, explicit environment-derived config, immutable copies of observed event/line lists, synchronous stdout/file/mirror routing and balanced scope indentation; file setup/reset is constructor behavior independent of event filtering. Validation prefix defines portable fields and check order, Unicode declarations/targets, duplicates, named regex slots, registry/signature/parameter restrictions, malformed Raw rejection and balanced lifecycle checks. Remaining edge/gap/regex/strict validation belongs to .1.35.
  Findings: No new confirmed defect. Existing Dart .2.3 owns primary-CLI overflow/reset ordering, .2.8 owns action-mediated observer identity, .2.2 owns lifecycle/regex-brace scanning, .2.4 owns recognition effects, and .2.20-.2.22/startup .67/.70 retain semantic findings. The neutral generated-source v1 ledger is the documented shared semantic baseline, while current Dart artifacts remain v2/format2; no version movement or new traced seed capability is inferred.
  Verification: Physically read source_emitter.dart 56-796 through EOF in three complete untruncated 247-line outputs, trace.dart 1-404 through EOF in two complete 202-line outputs, and spec_validator.dart 1-355 in two complete outputs: 1,500 fragments / 45,347 baseline-identical bytes with unchanged ordered digest. All 27 selected tests pass, including isolated offline generated caller analysis/execution, ten structural families and interpreter-first accepted eight-case manifest proof. The neutral generated-source checker passes ten families/one behavior case, Dart/Julia/Lua8/105 plus strict Rust105/105 registered breadth and census100/0/0; this static contract check is not a fresh other-backend runtime run. Prior semantic and private counterexamples are retained at unchanged source identity. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
```

## Verbatim closed1.50 narrative routing

  Comprehension: Emitter completion executes the accepted eight-case subset with native/oracle comparison, generated metadata/plans, trace evidence, successful fresh-cache offline resolution/analysis/run and cleanup; the ten family fixtures and process helper finish the file. AST checks JSON round trips and mode helpers. Loader consumes exact neutral names/resolution/text plus staged-function execution and structured failure identity, using directories as non-regular surrogates. Parser/validator prove shipped sources and greater-than80 corpus rule files while skipping first-significant-line fn sources; those checks are parsing/validation, not complete runtime corpus proof. Staged prefix freezes current neutral/public status and unchanged legacy function-body v1 execution/failure/v2 rejection, then starts exclusive typed-assignment inspection through291. The old comment describes the original private admission; current public state comes from the contract, not that historical comment.
  Verification: Physically read emitter530-705/706-866 EOF, AST1-104 EOF, loader1-144/145-268 EOF, parser1-133/134-256 EOF, validator1-244 EOF and staged1-155/156-291. Exact1500 fragments/45895 bytes and digest pass; all115 baseline paths remain identical. All56 tests in six selected files pass, including complete existing emitted and four-route staged consumers; running whole staged consumer grants no unread suffix credit. Native resolution14/9/4, generated-source ten-family/eight-subset governance and staged123/public129 mutation checks pass. No fresh other-backend runtime claim, prior-defect closure or source change. Coverage/preservation, Knowledge/book/memory/histories, diff hygiene and all doctrines govern the focused commit.
