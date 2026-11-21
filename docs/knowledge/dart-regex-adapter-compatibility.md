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
date: 2026-11-21
status: ADR0142 migration plan accepted under25.1.0; production repairs25.4/25.2 and admission remain
tags: [dart, sdk, regex, public-api, matching, compatibility]
evidence: "DART-STARTUP-READING.2.25.1.0 at2e185c7bceb2411a14bb7769a5944382f4e60bb2: public adapter and isolated type-view producers, exact source callers, Pattern-only static counterexample, strict SDK analysis and existing matching consumers. Production runtime remains activation-identical."
reverify:
  - "bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json dart/tool/probe_regex_adapter_contract.dart"
  - "bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json dart/tool/probe_regex_adapter_type_views.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/runtime_matching_test.dart test/self_hosted_unicode_rule_label_test.dart"
---

## Current API and actual callers

The package umbrella exports `RuntimeRegexAlternative`, `RuntimeRegexAlternation`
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

## Accepted migration plan, before production implementation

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

## Confirmed case-option defect — P1 repair25.4

The fixed-function producer case uses the same admitted structural family as
`runtime_matching_test.dart`. With `caseSensitive: false`, metadata reports
false and lowercase `fn value() { return(7) }` matches with named body
`{ return(7) }`, but uppercase `FN value() { return(7) }` misses. The true-mode
miss and independent SDK literal-prefix case control distinguish the flag effect.

`_matchSpecFunction` selects the static `_specFunctionPrefix` or
`_specVariadicFunctionPrefix` (activation lines1913/1916). Those RegExp constants
use default case sensitivity; the requested option is stored on the structural
object but does not reach them. Valid ignore-case callers therefore get false
misses. `DART-STARTUP-READING.2.25.4` owns a focused fix after this completed plan, before migration closeout. Preserve default mode, actual captures/spans and
bounded support. Other25.1/25.2 option obligations remain; this probe does not
classify every structural flag combination.

The producer also records unknown-name and out-of-range-start differences
between SDK and structural raw objects. These calls violate SDK preconditions;
they are characterization, not a newly adopted portable error contract or a
confirmed valid-input defect. See the
[named-group precondition](https://api.dart.dev/dart-core/RegExpMatch/namedGroup.html).

## Verification limits and next work

Strict full-Dart analysis still reports exactly the two existing
`deprecated_implement` warnings at matching.dart732/1203. No production code is
modified here. Existing matching/Unicode consumers pass11 tests; new producers
are checked separately. Full native/reconstructed/generated/emitted, all option,
staged capture and component/canonical proof stays25.2/25.3 and24.2, with the
complete3.2/51.1 scope intact. The separate entry decision is still pending.

Generated logs and the static negative snippet are ignored local data. Retain
the authored producers, this recipe and actual project sources; do not commit
payload snapshots. Exact historical reading narratives.1.8/.1.9 are routed to
their existing canonical cards under unchanged task caps, with all other fields
and original historical proof preserved.
