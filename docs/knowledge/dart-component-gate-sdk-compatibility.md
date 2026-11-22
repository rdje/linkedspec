---
id: dart-component-gate-sdk-compatibility
title: Dart component verification exposes formatting drift and deprecated regex adapters
answers:
  - why does the complete Dart gate currently fail
  - which Dart files fail formatting with SDK 3.13.3
  - why does strict Dart analysis report deprecated_implement
  - are the Dart component gate failures fixed or task owned
  - did the complete Dart gate pass at reading closeout
  - does the Dart format gate rewrite files when checking drift
  - how is Dart complete gate source byte identity checked
  - why does Unicode CI require the removed Dart startsWithEdgeToken helper
  - why does cursor or root CI claim the registered Dart backend driver is missing
  - how does complete formatter verification register the Dart local gate
date: 2026-11-22
status: complete Dart component passes;24.2 exact canonical proof and25.3 public admission govern completion
tags: [dart, ci, sdk, formatter, regex, startup, defect]
evidence: "At physical reading checkpoint 1f8f226f, Dart 3.13.3/dart_style 3.1.13 reports six changed test files and exits 1. Strict analysis separately exits 2 at matching.dart:725:42 and 1173:47 because SDK RegExp/RegExpMatch implementation is deprecated. Remaining stages independently pass 461 tests,25-owner / 47-package storage,CLI 66 twice and corpus 105. Source bytes are restored exactly; full gate remains failed."
reverify:
  - "bash tools/run_dart_project_data.sh --version && bash tools/run_dart_project_data.sh format --version"
  - "bash tools/run_dart_project_data.sh format --output=none --set-exit-if-changed --language-version=3.9 dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings"
---

# Current implementation — 2026-11-22

Canonical8 passes recovery and staged consumers on six routes, then exposes
progressive effect classification1/129. The shared predicate passes focused294;
current cause: [[perl-progressive-span-dispatch-carriers]]. Fresh exact
CI admission is still required.
Complete3 passes3340 tests, format/analysis, storage27-47, CLI66x2, corpus105 and byte identity.
Four repaired failures, exact contracts and limits: [[dart-complete-gate-current-failures]].

Formatter24.1 corrects the six fixtures below. SDK migration25.2 now replaces
the deprecated implementation clauses with Pattern/Match and exported owned
views under ADR0142. Strict package analysis is clean, five-file repeat format
changes0 and seven focused consumers pass93 tests, including staged provenance
and fresh emitted routes. The retained public producer's five output records
are unchanged after updating its native result annotations. At25.2 that proof was
focused;24.2 supplies the complete component result above, with canonical receipt required.
Non-writing gate24.2 precedes full25.3/3.2/51.1 proof. Current signatures, source
migration, recipes and limits: [[dart-regex-adapter-compatibility]].
The failure results below retain their historical checkpoint scope.

## Non-writing gate implementation24.2

From clean e00770976328a86ec59590bdacd3c1a7aae80c5f, the actual gate's formatter
argv rewrites a deliberately unformatted isolated fixture and the new consumer
fails with that exact reason. Adding `--output=none` preserves drift bytes while
retaining exit1; an independently formatted fixture reaches the analyzer
sentinel with bytes unchanged. The same transported production argv checks the
real package with zero changes and exact tracked-source identity. The sentinel
only bounds the fixture proof; it is not a replacement analyzer or test result.

`tools/test_dart_format_verification.py` retains that authored producer. Its
`--complete` mode executes the unchanged remaining gate stages and checks the
tracked Dart source hashes afterward, propagating a real stage failure. The
canonical Dart branch invokes that complete mode when LINKEDSPEC_RUN_DART=1;
this infrastructure commit requires exact staged canonical proof. Full SDK
admission remains25.3/3.2/51.1 rather than being inferred from focused checks.

The test stage adds only `--concurrency=1`, preserving discovery and coverage.
This applies director23's conservative shared-host worker policy; the option is
documented by the [test runner](https://pub.dev/documentation/test/latest/#test-concurrency).
All generated proxies/fixtures remain ignored same-volume data. .1.12's exact
historical narrative is routed to the existing parser card under unchanged caps.
The final SDK case paragraph's stale pending-migration wording is corrected;
the unrelated TOOLBOX temp-owner count discrepancy is logged under deferred26.

Reverify with `bash tools/run_python_project_data.sh tools/test_dart_format_verification.py`.
Use `LINKEDSPEC_RUN_DART=1 bash tools/run_ci_local.sh` only on the fully staged
canonical candidate with current host headroom and approved macOS execution.

### Reached canonical storage blocker

Canonical run1 for24.2 passed all eleven doctrines, then failed in the document
restoration review's actual-source storage census before reaching Dart. The public
checker reproduces exit255 for five unregistered Perl temporary owners:
`t/and_per_regex_lifecycle.t`, `t/attached_switch_validation.t`,
`t/conditional_recognition_attempt.t`, `t/literal_predicate_admission.t` and
`t/recognition_effect_carriers.t`. Their actual `tempdir` calls select
repository-derived `.linkedspec-data/scratch` with cleanup enabled. The separate
Python census rejects the new `tools/test_dart_format_verification.py`; its
TemporaryDirectory explicitly selects that same ignored scratch root and checks
containment and device identity. Python entrypoint and shell owner censuses pass.

24.2 owns this concrete blocker and registers those six reviewed files in the
existing manifests, retaining schema, canonical owner, all previous declarations,
exact population comparison and negative controls. No generated data is tracked.
Reproduce each census with `perl tools/check_project_storage_inventory.pl --kind
perl_temporary_owners` (and `python_temporary_owners`, `python_entrypoints`,
`shell_temporary_owners`). All four actual censuses and all nine population cases
per kind pass, together with the frozen same-count replacement and Git-failure
controls. Existing manifest fields/entries are unchanged. The authored producer
is `docs/checkpoints/document-pressure-restoration/storage_inventory.py`;
running it through the project Python wrapper replays those controls as part of
its review. Full exact-candidate CI must be rerun; the failed run
provides neither a canonical receipt nor complete Dart proof. Other deferred
storage/history work remains deferred.

### Reached historical fixture and runtime-image blockers

Run2 passed all eleven doctrines and the complete storage review, then the
isolated recovery command rejected `t/phase0_regression.t` as an unreviewed
current value fixture. Targeted history identifies the only later fixture edit:
product commit49ae6e904610d763b595af4b5f59b92813a10c6d changes the failed-handler
and outer-parser-fault subtests under DART-STARTUP-READING.2.4.4.4. The old
twenty-assertion value inverse expects the preceding whole-file image.

24.2 adds an exact committed two-group inverse before that existing twenty-
assertion and six-assertion chain. The focused public-reader producer
`tools/test_phase0_handler_fixture.py` reproduces the original rejection, then
passes exact current/predecessor identity, independent whole-subtest comparison,
and8/12/11 handler/value/earlier denials without changing the Phase0 fixture.
An initial missing-import setup error was corrected; it supplies no product RED.
No generated capsule/table is refreshed or added.

The replay then exposes unadmitted committed product images, changed numeric
support and the two owned CI source changes.24.2 reviews their exact Git
transitions and adds source-bound predecessor views. Existing evolution owners
remain authoritative: Cargo.toml is excluded from first-image admission so its
three numeric denials remain active. Current manifests and the Dart CI producer
have separate byte/semantic guards; their old historical readers retain the
original inputs. No product source is restored or replaced on disk.

`tools/test_current_objective_images.py` passes26 image denials,9 declaration,
7 storage-support,3 numeric-support and10 owned-CI denials plus the evolution
overlap guard. The exact failed recovery command now exits0 with714 original
governance denials, all three runtime-source populations and zero healthy
original-log reads or tracked-file writes. Current and predecessor source bytes
are independently checked against Git; no generated capsule/table is refreshed.
Canonical homes and complete recipes: [[three-objective-language-readiness]] and
[[phase0-behavior-calibration-source-stages]].

Both earlier canonical runs failed before Dart and supply no receipt. Fresh
exact-candidate canonical CI/Dart proof is still required before landing; no
current runtime/objective admission follows from historical integrity. Broad
artifact classification and unrelated historical repair remain deferred.

### Reached Unicode scanner-marker blocker

Run3 passes all eleven doctrines, document/storage integration and the isolated
historical recovery, then exits1 in `tools/check_unicode_rule_label_contract.py`:
`Dart native label scanner marker missing: _startsWithEdgeToken`. Dart is not
reached and no canonical receipt is supplied.24.2 owns this integration defect.
The same managed checker command reproduces exit1 independently.

Git commit `fd3ab7b55dae58f74f88f39ac65efaaf79928a6d` (source-suffix repair2.6)
replaces the arrow-only fallback with Raw retention for every unsupported body
remainder except the established lifecycle-I diagnostic header. It removes the
unused `_startsWithEdgeToken`; Unicode prefix scanning remains unchanged. The
checker still requires that dead helper. The repair must bind its source check
to the current edge-remainder and Raw-retention guards, preserve all other
Unicode generation/fixture/source checks, and rerun actual native Unicode routes.
See [[unicode-rule-label-contract]] for the unchanged language contract.

The managed checker now passes with806 ranges/9 positive/8 negative/2 distinct
pairs. All its other checks are unchanged. This in-memory recipe exercises the
actual public checker and rejects omission of either current guard or the
existing Unicode prefix scanner without modifying Dart files:

```python
import importlib.util
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    'unicode_check', Path('tools/check_unicode_rule_label_contract.py'))
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)
read_original = Path.read_text
source = check.DART_PARSER_PATH.read_text(encoding='utf-8')
for marker in ('_hasValidEdgeRemainder',
               'if (!_isLifecycleDiagnosticHeader(elements, trimmed)) {',
               'takeRuleLabelPrefix'):
    assert marker in source
    def read(path, *args, **kwargs):
        if path == check.DART_PARSER_PATH:
            return source.replace(marker, 'MISSING_UNICODE_GUARD')
        return read_original(path, *args, **kwargs)
    with patch.object(Path, 'read_text', new=read):
        try:
            check.main()
        except SystemExit as error:
            assert str(error) == ('unicode-rule-label-contract: ERROR: '
                                 'Dart native label scanner marker missing: ' + marker)
        else:
            raise AssertionError('missing guard admitted: ' + marker)
print('PASS three in-memory source-guard denials; no Dart source changed')
```

Save that authored recipe under ignored repository-local storage and invoke it
through `tools/run_python_project_data.sh`. These denials check source wiring;
the existing Dart Unicode tests provide the separate parser/validator proof.

The native classifier, routes and negative-isolation suites freshly pass13
tests with concurrency1, including whole-token rejection and primary commands.
Use the three-file command in the Dart integration book. Current Dart source
bytes remain unchanged. Full exact canonical CI/Dart must still pass before
landing; this repair changes only the checker and its documentation.

### Reached cursor-contract driver-registration blocker

Run4 passes isolated historical recovery and the repaired Unicode check, then
exits1 in `tools/check_rule_local_cursor_contract.py` with `canonical driver
omits the registered Dart backend driver`.24.2 owns this integration defect:
the checker requires a direct shell call in canonical CI, while CI now invokes
the complete formatter producer. That producer's `--complete` branch executes
the unchanged registered Dart gate and checks package bytes after it. Dart is
not reached, no receipt is supplied, and current runtime admission is unchanged.
The repair must verify this composed invocation, retain direct-driver support
and reject omitted full execution instead of accepting a focused-only wrapper.

Targeted consumer discovery also reproduces the same defect in
`tools/check_root_rule_selection_contract.py`; both repairs belong to24.2.
They retain their consumer/role/suite/public/contract checks and accept either
the original direct driver line or the exact complete-wrapper line plus its
tracked producer registration. The composed path checks the producer's declared
gate, complete branch and backend call. These are source-wiring checks; actual
complete Dart execution remains a separate mandatory canonical stage.

`tools/test_dart_gate_registration.py` exercises both public validators without
writing source: current complete and legacy direct controls, plus focused-only,
lookalike flag, commented invocation, missing tracked declaration/file, wrong
backend, omitted complete branch and omitted execution. Run it through the
project Python wrapper alongside both normal contract checkers. Registration
repair changes no runtime, language fixture or historical result; the separate
source-inventory repair below changes only metadata.

After registration repair, the actual cursor census identifies one unowned
source: `dart/test/structural_regex_case_options_test.dart`, introduced by25.4.
Its explicit `parseMode: LinkedSpecParseMode.consume` selects the matcher-local
alternative API; its default is seek, so removing the argument changes coverage.
This is not a retired runtime-global override. Existing September24 inventory
guidance classifies the same kind of matching probe under the Dart backend.
24.2 therefore registers exactly this path and current count80, with all79
prior paths retained. Current mirrors follow the census; dated admission records
remain unchanged. This metadata repair changes no semantic fixture or rollout.

Both normal public checkers now pass with their original60 cursor/54 root JSON
drift mutations unchanged. The authored registration producer separately passes
the two positive modes and8 source denials for each checker, then proves the
exact one-path79-to80 change against clean Git. Missing/new/unowned/same-count
source coverage remains fail-closed; no Dart source is changed. The first local
editor attempt stopped on a duplicated public marker before writing contract
metadata; its retry plans/asserts all changes before writing. That editor error
supplies no product RED credit. Complete canonical CI/Dart is still required.

The pressure preflight independently locks the task index's closed-capability
anchor at its original79-file admission. That stable marker remains unchanged
in the index and both declared consumers; the current80-file token census is a
separate value. The metadata producer preserves this distinction. No limits or
stable-marker authorities are changed to admit the inventory repair.

### Reached progressive carrier-owner blocker

Run5 passes all11 doctrines, restoration, isolated historical recovery and the
Unicode/cursor/source-location contracts, then exits1 in the progressive
span-dispatch checker before Dart. It still requires the effect classification
literal in compiled_spec.dart. Commit7f9354e638397e83ba9a8992312e9f8a342e34b1
correctly moved effect analysis into recognition_effect_policy.dart and
recognition_effects.dart. The current compiler invokes the policy, whose graph
uses the shared classifier; ActionProgressiveDispatchSpanExpr remains rejected
as parser_registry_or_staged_dispatch.24.2 owns this integration defect.

Reproduce with `bash tools/run_python_project_data.sh
tools/check_progressive_span_dispatch_contract.py`. Repair must bind all three
owners, preserve existing carrier paths and all116 drift controls, and prove
actual progressive rejection through the existing Dart admission consumer.
No Dart runtime change or completed full-CI claim follows from this failure.

The first direct Dart carrier run has three failures: its old8-path count,
an unrelated span binding_write masking the intended static dispatch rejection,
and a runtime-backstop fixture now rejected during compilation.24.2 owns the
fixture integration. Preserve the exact static reason and an independently
reached runtime defense; accepting a compile failure as runtime proof is invalid.

The repaired guard retains eight paths and adds two extracted owners; all116/60
controls pass. The authored owner producer rejects12 source/file faults and
guards four count-only backend mirrors. Dart7/fatal analysis/format pass with
valid static/ordinary controls and separate live/authority defenses. Recipes,
fixture iterations and limits: [[dart-progressive-span-dispatch-carriers]].

Canonical6 clears all11/restoration, then historical recovery rejects the new
progressive contract bytes. Its frozen inputs also include the checker and five
consumers.24.2 owns exact current/predecessor views for these seven inputs;
[[three-objective-language-readiness]] owns the historical integrity boundary.
Seven guarded views and29 source/support denials now pass exact isolated
recovery, retaining714 governance/runtime9 and zero healthy forbidden reads/writes.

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
