---
id: dart-regex-adapter-compatibility
title: Dart SDK regex migration needs owned pattern and match views with preserved metadata
answers:
  - which public Dart regex signatures depend on RegExp and RegExpMatch
  - can the Dart structural matcher become Pattern without changing callers
  - which callers use compileRuntimeRegex
  - how can Dart regex views preserve SDK input construction and object identity
  - why does the structural function matcher ignore caseSensitive false
  - who owns the Dart structural function case option defect
  - does SDK regex migration change LinkedSpec DSL values or generated formats
  - what Dart regex types replace RegExp and RegExpMatch results
  - what does RuntimeRegexAlternative fromPattern accept
  - does the Dart structural bare fluent matcher name its chain capture
  - how are the public Dart regex views verified in an independent application
  - does a legacy RegExp result assignment still compile after migration
date: 2026-11-22
status: SDK views25.2 and case25.4 implemented; canonical24.2 complete; public closeout25.3 receipt-bound
tags: [dart, sdk, regex, public-api, matching, compatibility]
evidence: "Historical25.1.0 intake at2e185c7bceb2411a14bb7769a5944382f4e60bb2 characterizes SDK callers/type views without runtime changes. Current25.4 from429a34d289df9839a78151b8bc02f354beb9226e repairs actual case flow; authored structural_regex_case_options_test.dart and three direct consumers pass28, with source/restored/generated/fresh-emitted helper proof. SDK views25.2 now pass strict analysis and focused93; full admission remains."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/regex_pattern_views_test.dart"
  - "bash tools/run_python_project_data.sh tools/test_dart_format_verification.py --complete"
  - "bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json dart/tool/probe_regex_adapter_contract.dart"
  - "bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json dart/tool/probe_regex_adapter_type_views.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/runtime_matching_test.dart test/self_hosted_unicode_rule_label_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/structural_regex_case_options_test.dart test/runtime_matching_test.dart test/self_hosted_unicode_rule_label_test.dart test/same_line_regex_slot_grammar_test.dart"
---

## November22 public caller closeout

Canonical24.2 is committed at `a81be13032715fb67530939940058426e89982f5`:
actual full CI/Dart exit0, all eleven normal-hook doctrines, clean Git and the
promoted exact-HEAD receipt pass. The complete Dart producer verifies non-writing
format, fatal analysis, all discovered tests, storage, both CLI environments,
the full corpus and tracked package byte identity. This closes24.2, not the
broader3.2/51.1 parser admission or the independent entry/body decision.

The25.3 addition to `regex_pattern_views_test.dart` creates an offline caller
application in ignored repository-local scratch. Its dependency path is relative
to that temporary package. It uses the public umbrella import and real fatal
analysis, then runs ordinary SDK input/copies, all seventeen authored bounded
structural profiles, named/nullable captures, metadata and Pattern/Match identity,
Unicode code-unit/scalar positions, zero-width iteration and unsupported-recursion
rejection. A freshly emitted substitution/filter/split parser executes twice.
The parent compares the complete JSON result against the authored expectations;
no assert-enabled mode or private runtime import supplies the caller proof.

A separate legacy SDK result annotation fails actual analysis with
invalid_assignment naming RuntimeRegexPattern and RegExp. This distinguishes
the intentional source migration from preserved SDK input construction. All23
current view tests pass. Package metadata, caller profiles, emitted module and
cache are deleted in finally. No generated payload is tracked. The new test
does not change production matching or SDK constraints. Exact staged canonical
CI with complete Dart gates25.3 landing; selected proof is not a replacement.
No historical minimum-SDK execution or performance claim is made.

## Current25.2 implementation and focused proof

From clean `be608d5605658c238b75c5a62d1ade696b976f79`, the package exports
`RuntimeRegexPattern` over Pattern and `RuntimeRegexPatternMatch` over Match.
The original const-declared alternative constructor retains its named SDK
RegExp input; the const-declared `fromPattern` route accepts an owned view.
Underlying SDK/structural object identity survives construction, copying and
raw-match pattern readback. Arbitrary Pattern inputs have no public constructor;
metadata/named reads dispatch only to known SDK or structural representations.

`matching.dart` now uses the owned raw types for alternation/projection and
option extraction. Structural classes implement Pattern/Match; real bounded
scanners, captures and option storage remain. Capture instrumentation checks
the typed nullable result and reads named suffix probes through the new view,
preserving participating-capture proof instead of discarding non-SDK matches.
Interpreter regex compilation returns the owned view; replacement accepts
Pattern, while filter/split use their existing Pattern-compatible operations.
The separate private `_RuntimeRegexPattern` action literal remains unchanged.

Strict package analysis passes with fatal warnings/infos and no suppression or
SDK change. Five-file language3.9 repeat formatting changes0. The public producer
uses owned result annotations and its five output records are byte-identical to
the pre-migration run. Explicit SDK result assignments require the intentional
native source migration documented in the book; SDK input construction remains.

The new `regex_pattern_views_test.dart` covers seventeen authored profiles across
every bounded structural kind, including fixed/variadic function modes, ordinary
normalization, all option getters, Pattern/Match/String seams, identity/copies,
nullable groups, equal capture text with distinct live spans, option-sensitive
span instrumentation, zero progress, unsupported recursion and normal helper
source/restored/generated routes. Bare-fluent chains are positional group3;
only the block has the named blkBEF capture in the current and baseline contract.
An initial new-test assertion guessed a nonexistent chBE name; baseline/current
source inspection corrected that instrument error, with no runtime change or
product RED credit. The formatter then caught its long assertion before final
analysis/testing; the corrected source repeats cleanly.

Seven selected files pass93 tests: new views, case-mode regression, runtime
matching, Unicode labels, same-line grammar, regex-helper boundaries and the
complete staged-AST consumer. Their fresh emitted/analysis routes pass. This is
focused implementation proof; complete component/CLI/canonical and full3.2/51.1
scope remains25.3/24.2 after implementation. No generated payload is tracked.
Exact historical .1.11 narrative is retained in the existing stdio card under
unchanged task caps; all other old task fields/claims remain unchanged.

Reverify the current implementation from `dart/`:

```bash
bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings
bash ../tools/run_dart_project_data.sh test --concurrency=1 test/regex_pattern_views_test.dart test/structural_regex_case_options_test.dart test/runtime_matching_test.dart test/self_hosted_unicode_rule_label_test.dart test/same_line_regex_slot_grammar_test.dart test/action_regex_mode_boundaries_test.dart test/staged_ast_enrichment_contract_test.dart
```

## Pre-migration API and caller inventory —25.1

This25.1 snapshot precedes the implementation above. Its package umbrella exports
`RuntimeRegexAlternative`, `RuntimeRegexAlternation`
and `RuntimeRegexMatch`. It does not export `compileRuntimeRegex` or the private
staged-capture recovery function. Source locations below refer to the activation
commit; use the function names after movement.

Runtime ownership is `dart/lib/src/runtime/matching.dart`; helper callers are in
`dart/lib/src/runtime/interpreter.dart`, and exports in `dart/lib/linkedspec_dart.dart`.

| Owner | Current dependency | Migration obligation |
| --- | --- | --- |
| `matching.dart`, public alternative | Const constructor accepts `RegExp`; final `regex` field is `RegExp`. | Retain ordinary SDK input construction; make the new static type explicit. |
| Public raw callers | `allMatches`/`firstMatch` give `RegExpMatch`; metadata and named-group methods are available. | Preserve those operations, including the tested `.regex.isUnicode` and `.namedGroup` calls. |
| Alternation seek/consume/required slot | Typed `RegExpMatch`, prefix casts and `_fromRegExpMatch`. | Preserve earliest/index tie order, exact slot identity, cursor policy, zero-width and capture projection. |
| Capture provenance | `_runtimeRegexOptions` reads four flags; `_instrumentedCaptureSpan` compiles a probe, checks `RegExpMatch` and reads named suffixes. | Preserve the option bits, nullable participating groups and proven code-unit ranges; a new match type must not silently make spans unavailable. |
| Structural compiler | `_compileStructuralRegex` returns an SDK-interface implementation before ordinary normalization. | Keep every admitted bounded family; no placeholder SDK regex or capability reduction. |
| Ordinary compiler | `compileRuntimeRegex` returns normalized `RegExp`, including effective flags. | Preserve authored alternative pattern separately from effective pattern and options. |
| Interpreter | `_compileRegex`, `_regexFromValue`, `_replaceRegex`; substitution, filter matching and split. | Keep helper behavior and the standard Pattern/Match String seams. |
| Other alternation callers | `_RegexPlan`, boundary selection and `_callMatches` in interpreter. | Preserve rule caching, capture boundaries and boolean matching results. |
| Staged parse jobs | `dart/lib/src/runtime/staged_parse_job.dart` consumes RuntimeRegexMatch/registers and participating-capture spans. | Keep valid provenance available without exposing the raw SDK match type. |
| Serialized/emitted routes | Compile source patterns through the same matching owner; match JSON contains detached values. | Preserve reconstruction, generated execution, emitted callers and the existing format/schema. |

Exact compileRuntimeRegex/RuntimeRegexAlternative symbol search in `dart/`
finds production references in matching, interpreter and the facade. Direct field consumers include
`same_line_regex_slot_grammar_test.dart` (raw named groups) and
`self_hosted_unicode_rule_label_test.dart` (Unicode metadata). The `.regex` fields
in semantic static projection are source strings of a different record type;
they are not raw runtime regex consumers. Existing engine users consume
`RuntimeRegexMatch` and alternation results rather than SDK match objects.

The public producer demonstrates that both ordinary and structural raw objects
are currently assignable to `RegExp`/`RegExpMatch`, and a supplied ordinary SDK
regex keeps its identity. Ordinary Python-style named syntax normalizes to Dart
syntax; the alternative still retains the authored pattern. For the recursive
square family, the current raw object matches nested brackets while direct SDK
recompilation of its effective pattern throws FormatException. Replacing that
raw field with an unrelated SDK placeholder would change observable behavior.

## A Pattern-only substitution is a public change

[Pattern](https://api.dart.dev/dart-core/Pattern-class.html) provides basic match
iteration/prefix operations. [Match](https://api.dart.dev/dart-core/Match-class.html)
provides positional groups, without the regex-specific metadata/named-group API.
The following isolated SDK consumer fails analysis with invalid_assignment,
undefined_getter and undefined_method on the installed Dart 3.13.3 SDK:

```dart
void consume(Pattern pattern) {
  final RegExp regex = pattern;
  final unicode = pattern.isUnicode;
  final match = pattern.allMatches('x').first;
  final RegExpMatch typed = match;
  print([regex, unicode, typed, match.namedGroup('word')]);
}
```

This is a distinguishing static counterexample to claiming source compatibility
from a simple type rename. It is not a defect in the current implementation or
an executable migration candidate. Reproduce by writing it beneath ignored
`.linkedspec-data/` and running the managed Dart analyzer on that exact file.
The authored public producer supplies the corresponding currently valid cases.

## Accepted migration plan —25.1 historical decision

ADR `0142` (`docs/decisions/0142-dart-regex-type-views.md`) accepts the target
under the standing engineering delegation:

- Export `RuntimeRegexPattern` over `Pattern` and `RuntimeRegexPatternMatch` over
  `Match` as Dart extension types. Keep regex-specific convenience operations,
  effective pattern/options, named groups and pattern self-identity available.
- Retain the existing unnamed alternative constructor's SDK RegExp input and
  const declaration by storing a private Pattern representation. Return the
  owned view through `regex`; add an explicit owned-pattern construction route.
- Structural implementation classes implement Pattern/Match, retaining their
  actual bounded matchers and members. Ordinary SDK objects remain the
  representation for ordinary patterns/matches. No SDK-interface implementation,
  warning suppression, SDK downgrade or arbitrary Pattern metadata guess.
- Explicit `RegExp`/`RegExpMatch` result annotations migrate to the owned types,
  `Pattern`/`Match` where sufficient, or inference. This is an intentional native
  API signature change; it is not an authored DSL kind or wire-format change.

[Dart extension types](https://dart.dev/language/extension-types) provide a
static interface over a representation. The isolated authored type-view producer
uses language version 3.9 on installed Dart 3.13.3. It verifies SDK input/copy construction,
metadata and named reads, Pattern/Match assignability and retained native and
match-pattern identity; a boxed-record countercontrol has different identity.
This supports the proposed mechanism, not complete structural migration or a
historical SDK replay. It adds no performance measurement claim.

The first isolated draft used class-style override annotations on redeclared
extension-type members; strict analysis rejected those annotations. The retained
producer uses the proper unannotated declarations and must itself analyze cleanly.

`dart/lib/src/source_emitter.dart` validates the plan and creates the ordinary
engine for generated execution. Its emitted loader reconstructs
`compileSpec(SpecFile.fromJson(decoded))`; regex host objects are not serialized.
This intake verifies that source path, not fresh migrated-carrier behavior.

The original25.1 acceptance requires an explicit contract decision, not a new
user-approval gate. The director's standing delegation authorizes the engineering
choice. ADR0142 records it in this same slice before implementation. The draft
25.1.1 is superseded by25.1.0; no additional planning-only commit is needed.
Production signatures remain unchanged until25.2. The earlier inferred director-choice requirement
is corrected rather than silently treated as binding authority.

## Case-option defect — focused repair25.4

At the25.1 intake, the fixed-function producer uses the same admitted structural family as
`runtime_matching_test.dart`. With `caseSensitive: false`, metadata reports
false and lowercase `fn value() { return(7) }` matches with named body
`{ return(7) }`, but uppercase `FN value() { return(7) }` misses. The true-mode
miss and independent SDK literal-prefix case control distinguish the flag effect.

`_matchSpecFunction` selects the static `_specFunctionPrefix` or
`_specVariadicFunctionPrefix` (activation lines1913/1916). Those RegExp constants
use default case sensitivity; the requested option is stored on the structural
object but does not reach them. Valid ignore-case callers therefore get false
misses. This describes the pre-repair source at the intake activation, not the
current result. Other25.1/25.2 option obligations remain; this probe does not
classify every structural flag combination.

`DART-STARTUP-READING.2.25.4` starts from clean429a34d289df9839a78151b8bc02f354beb9226e.
The authored regression adds fixed/variadic functions and the shared lifecycle
line, block and fluent prefixes. Before repair, five default-case controls pass
and nine tests fail, including actual source and fresh emitted substitution
helpers. Lifecycle prefixes have the same missing option flow in
`_compileSpecStructuralPrefix`; this is a valid-input defect, not new syntax.

The prefix compiler now receives the requested case sensitivity for every
prefix it compiles. Function prefixes use unchanged pattern strings compiled
per matcher; `_matchSpecFunction` uses that instance prefix. Other option
handling, intrinsic line anchors, bounded scanners and pattern recognition
remain unchanged. Default mode still distinguishes `fn` from `FN` and lifecycle
`LS` from `ls`; ignore-case matches preserve the subject's actual spelling.

Focused proof passes28 tests across the four files in the recipe above. It
checks raw named reads/pattern identity, repeated matches, duplicate required
alternatives, empty fixed/rest parameter slots, UTF-16/scalar positions after an
emoji, unbalanced rejection and complete-line suffix exclusion. Normal
`regex_subst(..., "i")` calls use the exact admitted function patterns through
source, JSON-reconstructed and generated-plan execution. Two fresh emitted
modules run independently in a Dart child and each executes twice; default-mode
subjects remain unchanged and ignore-case subjects become `replaced`.
The retained public producer now reports uppercase matches in false mode and
misses in true mode. Its other characterization is not portable admission.

Repeat language3.9 formatting changes0; the new consumer analyzes cleanly.
Focused strict analysis of matching.dart still reports only the two owned SDK
implementation warnings at753/1223 on installed3.13.3. This slice does not rerun
the whole package analyzer or grant complete Dart/canonical admission.

The producer also records unknown-name and out-of-range-start differences
between SDK and structural raw objects. These calls violate SDK preconditions;
they are characterization, not a newly adopted portable error contract or a
confirmed valid-input defect. See the
[named-group precondition](https://api.dart.dev/dart-core/RegExpMatch/namedGroup.html).

## Historical intake limits and remaining full proof

At the25.1 intake, strict full-Dart analysis reports exactly the two existing
`deprecated_implement` warnings at matching.dart732/1203. No production code is
modified by that intake. Existing matching/Unicode consumers pass11 tests there;
25.4's current focused proof is described above. Full native/reconstructed/generated/emitted, all option,
staged capture and component/canonical proof stays25.2/25.3 and24.2, with the
complete3.2/51.1 scope intact. The separate entry decision is still pending.

Generated logs and the static negative snippet are ignored local data. Retain
the authored producers, this recipe and actual project sources; do not commit
payload snapshots. Exact historical reading narratives.1.8/.1.9 are routed to
their existing canonical cards under unchanged task caps;25.4 also routes exact
.1.10 narrative to the existing MCP card. All other fields and original
historical proof remain preserved.
