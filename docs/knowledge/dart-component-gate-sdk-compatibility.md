---
id: dart-component-gate-sdk-compatibility
title: Dart component verification exposes formatting drift and deprecated regex adapters
answers:
  - why does the complete Dart gate currently fail
  - which Dart files fail formatting with SDK 3.13.3
  - why does strict Dart analysis report deprecated_implement
  - are the Dart component gate failures fixed or task owned
  - did the complete Dart gate pass at reading closeout
date: 2026-11-21
status: formatter24.1 and SDK views25.2 focused-checked; non-writing gate24.2 and full25.3 admission remain
tags: [dart, ci, sdk, formatter, regex, startup, defect]
evidence: "At physical reading checkpoint 1f8f226f, Dart 3.13.3/dart_style 3.1.13 reports six changed test files and exits 1. Strict analysis separately exits 2 at matching.dart:725:42 and 1173:47 because SDK RegExp/RegExpMatch implementation is deprecated. Remaining stages independently pass 461 tests,25-owner / 47-package storage,CLI 66 twice and corpus 105. Source bytes are restored exactly; full gate remains failed."
reverify:
  - "bash tools/run_dart_project_data.sh --version && bash tools/run_dart_project_data.sh format --version"
  - "bash tools/run_dart_project_data.sh format --output=none --set-exit-if-changed --language-version=3.9 dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

# Current implementation — 2026-11-21

Formatter24.1 corrects the six fixtures below. SDK migration25.2 now replaces
the deprecated implementation clauses with Pattern/Match and exported owned
views under ADR0142. Strict package analysis is clean, five-file repeat format
changes0 and seven focused consumers pass93 tests, including staged provenance
and fresh emitted routes. The retained public producer's five output records
are unchanged after updating its native result annotations. Full component and
canonical verification have not been rerun by this implementation slice.
Non-writing gate24.2 precedes full25.3/3.2/51.1 proof. Current signatures, source
migration, recipes and limits: [[dart-regex-adapter-compatibility]].
The failure results below retain their historical checkpoint scope.

# Historical failure and repair ownership

`DART-STARTUP-READING.3.1` ran the unchanged `tools/run_dart_local.sh`.
Its first format stage returned 1 after writing six committed tests. The gate uses
`format --set-exit-if-changed .` with the formatter's default write output. The
diff contains 249 insertions / 277 deletions; it does not represent an authored change.
Original and formatted bytes were retained in repository-local diagnostics before
restoring exactly those six files from HEAD. An attempted remaining-stage diagnostic
initially re-entered the canonical script through the managed-run launcher and
repeated the same six edits; all six output hashes matched and all original hashes
were restored again. The corrected diagnostic names itself as the managed entrypoint.
There is no current tracked Dart source delta.

A non-writing replay with explicit language 3.9 returns 1 for the same six files.
The installed SDK is 3.13.3, formatter 3.1.13, and project package metadata already
records generator 3.13.3 / language 3.9. This is not the stale-metadata wait described in
[[dart-sdk-local-metadata-refresh]]. We have not established which historical SDK
first introduced the layout difference. The current formatter defaults to automated
trailing commas and changes wrapping/indentation around calls and callback bodies.
An analyzer 12.1.0 token/comment comparison retains every record after excluding
trailing commas immediately before closing delimiters:5287,5859,1702,2865,3238,2194
records respectively. String token contents remain exact. This characterizes the
saved formatter diff; the committed source remains unchanged.

`.2.24.1` owns the six formatting corrections after startup gates. `.2.24.2`
separately owns a non-writing format gate, with failing/passing fixture byte-preservation
proof and canonical infrastructure admission. Neither change was implemented at that checkpoint; current24.1 follows below.

| Test basename under dart/test | Original bytes / SHA-256 | Formatted bytes / SHA-256 |
| --- | --- | --- |
| `callable_codeblock_literal_contract_test.dart` | 35158 / `c843e5456580b75c5bbe6283a22b45835c8fd578de4b7a817a9936751658fa6c` | 34891 / `beb31162a4d204b0a74c6d1f7c3c694ad37b8bd75bad6c9f7f64f9d2e65e8c44` |
| `inter_match_gap_capture_contract_test.dart` | 45826 / `b2b49d1abad130045ec8449bc8cd1c2a8d6012fddc1b7d45c4f29d7757636a94` | 45832 / `6b0254543ed7dbae6583ec961d5cdaee24b2036c9664fa198035f01d50f42d73` |
| `recursive_observation_contract_test.dart` | 13325 / `cc4cac71e3924e77afd5f4c538a3efefc0323089aad13816dd762e87dca26249` | 13280 / `1248159031e099a742918cb06cff73f7f910195d44488fc8fc814c475824da06` |
| `repeated_action_result_contract_test.dart` | 15600 / `4d98fb7a5c2a30f1a4e1473e880e6e9fbcb1a615220a70daea22f4c9964cd11e` | 15592 / `5c3fa2a0acbf34073dc5080f4c8a87e3a755ce81144788e8ca8403ee85e361bd` |
| `source_emitter_test.dart` | 27123 / `ebfa150e20c7767b056a5bfa12a8e76bbef7ba97958f709e8b2657ddbd22bdad` | 26923 / `e61c919c9056d929147fae2b846f5945f6677d829658ad395671deefd5850227` |
| `unicode_rule_label_identity_routes_test.dart` | 13017 / `7cb4c7bf8d359ff5bcc6b5c4bc47ac857a90e3699f73d4e572c023652342b074` | 12837 / `831ba09bef1a7e5054f9bcd1f9f382bf1de478b8cc13ee0cf14243c83ba87fe6` |


# Strict analyzer failure

Running the unchanged analyzer command separately returns 2 with exactly:

- `lib/src/runtime/matching.dart:725:42`: `_StructuralRegExp implements RegExp`,
  diagnostic `deprecated_implement`.
- `lib/src/runtime/matching.dart:1173:47`: `_StructuralRegExpMatch implements RegExpMatch`,
  the same diagnostic.

The required installed Dart SDK was inspected read-only: derive the executable from
`shutil.which('dart')`, resolve its symlink, then locate `lib/core/regexp.dart`
relative to the SDK root. It marks both interfaces with `@Deprecated.implement` at
lines 216/475; the messages describe future final classes and suggest `Pattern`/`Match`.
No SDK data was copied, changed or cached outside the repository. The precise
warning mechanism is these implementation clauses against the installed SDK
annotations; no current parser execution failure or future migration date is inferred.

`.2.25.1-.3` own public/internal caller and signature inventory, a compatible adapter
migration, and full carrier/gate admission. Preserve options, pattern identity,
capture names/spans, ordered alternatives, zero progress, generated callers and staged
provenance. Do not suppress diagnostics or downgrade the SDK. A necessary public
signature change requires a separately explicit contract decision.

# Passing diagnostics are distinct from complete-gate success

After consuming each early failure, a repository-local diagnostic replay ran the
remaining stages with their original commands and order, retaining the gate's managed
storage environment. It explicitly reported the failed format/analyzer stages and
never printed the complete-gate success message. The final result is:

| Check | Result |
| --- | --- |
| Unchanged complete Dart gate | FAIL at formatter, exit 1 |
| Strict analyzer run independently | FAIL, two warnings, exit 2 |
| Ordinary package discovery | PASS 461 tests |
| Storage oracle after the complete package tests | PASS 25 temporary owners / 47 locked offline packages |
| Primary/corpus help and one-fixture smoke | PASS |
| Default primary CLI | PASS 66/66 |
| POSIX primary CLI | PASS 66/66 |
| Full corpus | PASS 105/105 |
| Dormant private authority consumer | Four groups passed separately in committed .1.55; not ordinary discovery |

Do not report the complete component gate green. No PGEN/RGX build or canonical CI
ran. All jobs finished and source hashes match the physical reading checkpoint.
[[dart-reading-commit-closeout-audit]] records the passing source/commit audit and
the unresolved, separately owned reading-closeout decision. Existing runtime defects
remain pending even where these regression suites pass.

## Same-line grammar bridge recheck, September 24

Startup `.86.5.3` attempted the complete component gate after synchronizing one
exact shipped structural pattern. It reproduced the same six formatting changes
and two `deprecated_implement` warnings (now at matching.dart:732/1203). All six
formatter edits have identical canonical AST/literal source and were restored to
HEAD; the two intended bridge/test files remain formatted. Independent remaining
stages pass502 package tests, storage25 owners/47 packages, primary CLI66 twice
and corpus105. Focused structural/current-grammar tests pass20. These results
verify the bounded repair; they do not close `.2.24/.2.25` or make the complete
component gate green. See [[dart-structural-pcre-parser-smoke-parity]].

## Current formatter repair — 2026-11-21

`DART-STARTUP-READING.2.24.1` activates at
`dc322b495a5270d0c7a068352c029459d14ddab5`. Dart3.13.3 / formatter3.1.13
with explicit language3.9 reproduces non-writing exit1 for exactly the six
listed files. Five inputs still match the historical hashes above.
`source_emitter_test.dart` instead includes the authored Count guards from
`553f9d188`; the current activation commit is the comparison authority for all
six files. No historical source snapshot is manufactured or committed.

Formatting only those six files changes wrapping, indentation and optional
trailing commas. Every diff hunk was reviewed. Repeat non-writing formatting
returns0 with zero changes. The public analyzer parser/scanner comparison below
preserves literal/comment lexemes, executable token order apart from optional
trailing commas, and AST node shape against the activation sources. Its
literal/comment changes and semantic one-field-record comma controls reject;
a whitespace/optional-comma control passes. The first verifier draft inferred
CommentToken where its next link has type Token; it failed to compile and is
excluded from product RED credit. The corrected recipe follows.

The six affected consumers pass47 tests with concurrency1, including native,
restored/generated-plan and their independently analyzed/executed emitted
controls. This is their existing coverage, not a new complete backend/carrier
admission. Runtime sources, parser contracts, SDK constraints, analyzer severity
and the gate script are unchanged by24.1. At that formatter checkpoint,
non-writing gate24.2 and strict-analysis adapter25 defects remain open.
The current25.2 status is recorded above; no complete Dart/CI PASS is claimed.

### Reproduce the source-equivalence check

From the repository root, write this authored verifier to ignored local storage:

```bash
cat > .linkedspec-data/check-dart24-format-equivalence.dart <<'DART'
import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

String signature(String source) {
  final parsed = parseString(content: source, throwIfDiagnostics: false);
  if (parsed.errors.isNotEmpty) {
    throw StateError('Invalid verification input: ${parsed.errors}');
  }
  final records = <List<String>>[];
  for (var token = parsed.unit.beginToken;; token = token.next!) {
    for (Token? comment = token.precedingComments;
        comment != null;
        comment = comment.next) {
      records.add(['comment', comment.lexeme]);
    }
    if (token.isEof) break;
    final optionalComma = token.lexeme == ',' &&
        const [')', ']', '}'].contains(token.next?.lexeme);
    if (!optionalComma) records.add([token.type.toString(), token.lexeme]);
  }
  final shape = <String>[];
  void visit(AstNode node) {
    shape.add(node.runtimeType.toString());
    for (final child in node.childEntities.whereType<AstNode>()) {
      visit(child);
    }
    shape.add('/');
  }
  visit(parsed.unit);
  return jsonEncode([records, shape]);
}

void main(List<String> args) {
  if (args.length < 2) throw ArgumentError('base-commit relative-file...');
  void control(String label, String a, String b, bool expectedEqual) {
    if ((signature(a) == signature(b)) != expectedEqual) {
      throw StateError('Equivalence control failed: $label');
    }
  }
  control('layout/trailing comma', 'void f(){g(1,2);}',
      'void f() { g(\n1,\n2,\n); }', true);
  control('literal change', 'var x="a";', 'var x="b";', false);
  control('comment change', '// a\nvar x=1;', '// b\nvar x=1;', false);
  control('record comma is semantic', 'var x=(1,);', 'var x=(1);', false);
  for (final path in args.skip(1)) {
    if (path.startsWith('/') || path.split('/').contains('..')) {
      throw ArgumentError('Expected repository-relative source path');
    }
    final old = Process.runSync('git', ['show', '${args.first}:$path'],
        stdoutEncoding: utf8, stderrEncoding: utf8);
    if (old.exitCode != 0) throw StateError('Cannot read baseline: ${old.stderr}');
    if (signature(old.stdout as String) != signature(File(path).readAsStringSync())) {
      throw StateError('Changed token, comment or AST shape: $path');
    }
    stdout.writeln('PASS $path');
  }
  stdout.writeln('PASS layout control and literal/comment/record falsifiers');
}
DART
bash tools/run_dart_project_data.sh --packages=dart/.dart_tool/package_config.json \
  .linkedspec-data/check-dart24-format-equivalence.dart \
  dc322b495a5270d0c7a068352c029459d14ddab5 \
  dart/test/callable_codeblock_literal_contract_test.dart \
  dart/test/inter_match_gap_capture_contract_test.dart \
  dart/test/recursive_observation_contract_test.dart \
  dart/test/repeated_action_result_contract_test.dart \
  dart/test/source_emitter_test.dart \
  dart/test/unicode_rule_label_identity_routes_test.dart
```

It reads the original authored inputs from Git and the working files from disk.
It requires that activation commit and the currently locked analyzer supplied by
the existing test toolchain. It checks source equivalence in one environment;
it does not replay a historical SDK or assert cross-version AST class identity.
No token dump, module, log or generated snapshot is tracked.

Focused test command, from `dart/`:

```bash
bash ../tools/run_dart_project_data.sh test --concurrency=1 \
  test/callable_codeblock_literal_contract_test.dart \
  test/inter_match_gap_capture_contract_test.dart \
  test/recursive_observation_contract_test.dart \
  test/repeated_action_result_contract_test.dart \
  test/source_emitter_test.dart test/unicode_rule_label_identity_routes_test.dart
```
