---
id: dart-large-number-helper-corruption
title: Dart finite numeric arithmetic and scalar text boundary repair
answers:
  - "where is the exact Dart startup reading 1.20 record"
  - why does Dart adding zero change a large finite number
  - why does Dart cat clamp 1e20 to a signed integer endpoint
  - can Dart num_add wrap and num_abs return a negative result
  - which task owns Dart finite number conversion and arithmetic repair
  - why does Dart num_mod of the maximum integer return 511
  - why can Dart average or median of positive maximum integers be negative
  - why does Dart compare its maximum integer as equal to the next double
  - does Dart Hash key conversion use the cat scalar-text adapter
date: 2026-11-23
status: runtime2.12.2 implemented with focused proof; carrier admission2.12.3 deferred
tags: [dart, numeric, scalar-text, overflow, conversion, startup, defect]
evidence: "DART-STARTUP-READING.2.12.2; unchanged61/native/JSON-round-tripped SpecFile GREEN after32 RED; ordinary64 regression GREEN after30/34 intake; direct27 and fatal analysis/format. Carrier admission2.12.3 remains separate."
reverify: "bash tools/run_python_project_data.sh tools/review_dart_numeric_contract.py; cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/finite_numeric_boundary_test.dart"
---

# Implemented runtime repair — November23

`DART-STARTUP-READING.2.12.2` repairs the runtime against the unchanged61 authored
expectations. The independent reviewer now passes all61 on native and actual
JSON-round-tripped SpecFile execution, including two actual source/oracle RED
controls. Ordinary discovery adds64 tests: the61 cases, a population guard and
two groups for integer intermediates/division/rounding and extreme finite means.
The initial new test file reached30 passing/34 failing cases before production
changes; final64 pass. The final extreme group also tests the scaled fractional
mean path. Direct neutral1 plus arithmetic/reducer/text/null26 pass. Fatal analysis
and read-only formatting pass after explicit generic types correct the new test's
strict-raw-type warnings. Frozen fixture/probe/reviewer bytes remain unchanged.

`_jsonNumber` retains integer inputs and uses the exclusive positive bound before
converting whole doubles. Private BigInt intermediates preserve all-integer folds
and sums before one bounded projection; wider final results become binary64, never
public BigInt. Exact integral division, minimum-int absolute value and range use
safe integer arithmetic. Rounding leaves integer inputs intact and uses double
rounding before guarded projection. Remainder computes exact represented whole
operands, then adjusts to the divisor's sign. Whole-value means use exact sums and
quotient/remainder, avoiding both native integer wrap and an overflowing floating
sum; fractional means scale operands if the unscaled sum is nonfinite. Other
binary64 rounding/nonfinite rejection remain explicit.

Scalar text uses the same guarded numeric normalization and Dart finite spelling,
removing only a redundant terminal `.0`; independent Hash `_stringValue` and
count/index conversions are unchanged. `_numericCompare` is unchanged, preserving
the two qualified1/0 reference rows. The pending director precision question is
not answered by this repair.

Broader generated-plan/fresh emitted/primary and canonical numeric admission stays
owned by deferred2.12.3 under director22/24 while product repair2.13 proceeds. No
complete numeric carrier or cross-backend admission is inferred from focused GREEN.
The three closed1.34 narrative fields are preserved verbatim in the emitter card;
the existing preservation fence now checks14 records/42 controls and all original
Goal/Acceptance contracts under unchanged limits.

# Frozen contract intake before repair — November23

`DART-STARTUP-READING.2.12.1` freezes
`dart/test/fixtures/finite_numeric_boundary_contract.json` before the runtime repair.
Its original eleven names and expressions are checked against the authored September
recipe retained in clean `0a9cfa1e7d85b4d37ef2a950b964a834692d3e48`.
Fifty additional cases cover adjacent integer/double values, conversion,
arithmetic, rounding, modulo, reducers, invalid inputs and signed zero, including
two explicitly qualified reference-comparison observations.
The fixture contains authored expectations, not captured candidate outputs.

All61 execute through native and actual JSON-round-tripped SpecFile routes. The
corrected intake has32 failing values/kinds and29 healthy controls; both routes
agree, have no helper diagnostics, and finish at cursor1. The original eleven
retain six value corruptions and five agreements. This is contract/intake proof;
implementation2.12.2 and carrier/public admission2.12.3 remain separate.

## Resolved result boundaries

- Keep exact signed64 integer inputs and in-range integer results. Promote wider
  arithmetic results to the existing finite binary64 representation; never wrap.
  This grants no arbitrary-precision public value or wider exact-integer promise.
- A finite whole double normalizes to integer only within `[-2^63,2^63)`.
  The upper bound is exclusive; comparing against a rounded double version of
  signed64 maximum does not establish a safe conversion. Wider finite results
  preserve their represented magnitude and sign as numbers.
- Preserve integer means and even medians that fit signed64, including the mean
  of two maximum integers. Intermediate integer overflow must not change their
  value. Other binary64 rounding and nonfinite-result rejection remain explicit.
- Preserve two qualified current reference-comparison observations while the
  precision policy remains unselected: max-int versus double `2^63` yields eq1/lt0
  on both Perl and Dart. Mathematically the represented integer precedes that
  double, but the existing numeric authority does not settle this coercion edge.
  Policy2.12.4 owns the explicit director question and any subsequent repair;
  these rows do not ratify a new portable precision or equality contract.
- Keep strict decimal-string inputs, Boolean rejection, arities, invalid-null,
  halves-away-from-zero rounding and divisor-signed integer remainder from ADR0029.
  Helper negative zero normalizes to integer0; the direct `-0.0` literal retains
  its number/sign, while scalar text is `"0"`.
- The selected Dart-local text examples for positive/negative1e20 use full decimal
  digits without `.0`, preserving their magnitude. Perl currently uses scientific
  strings `"1e+20"`/`"-1e+20"`. Portable spelling remains SESSION55.2-owned; this
  intake neither changes the neutral text fixture nor grants cross-backend spelling.
  Hash keys use the independent `_stringValue` route; no uniform key spelling is inferred.

## Additional reproduced failures and ownership

The same actual native/SpecFile probe returns511 for
`num_mod(9223372036854775807,3)` and-512 for
`num_mod(-9223372036854775808,3)`, where both floor remainders are1.
Average and even median of two maximum integers return-1. These are newly measured
Dart failures, owned by2.12.2 alongside the saturation/wrap repair;2.12.3 owns their
carrier/public admission. There is no fresh emitted-execution claim here.

The mixed comparisons `num_eq(9223372036854775807,9223372036854775808.0)` and
corresponding `num_lt` return1/0 on both Dart and current Perl, with each actual
Perl lowering present and no context error. The initial draft selected0/1 before
checking the reference; that target receives no normative credit. The two rows
now explicitly retain the current reference compatibility and remain separate
from the32 corruption cases. Deferred2.12.4 owns the precision/coercion decision,
after product2.12.3; the pending director question does not block2.12.2. No new
Perl defect or five-backend comparison policy is inferred from these observations.

The mechanisms are localized in `dart/lib/src/runtime/interpreter.dart`:
`_callNumericHelper` computes modulo through an integer-returning floor and
unchecked multiplication/subtraction; average/median add native integers before
division. `_numericCompare` delegates to mixed `num` operators and retains the
reference coercion pending2.12.4. The public probe exposes actual returned values
before classification; the arithmetic expectations are independent.

## Conversion and consumer inventory at clean0a9cfa1e7

This is an affected-source inventory, not a claim that every listed route has a
fresh measured defect. The61 cases above identify the executed failure population.

| Source seam | Actual callers and required boundary |
| --- | --- |
| `_numValue`, `_numericList` | Finite numeric operands or strict untrimmed decimal text; shared scalar helpers and array reducers. Action literal parsing uses `num.parse` in `action/action_parser.dart`; source numeric grammar remains startup20-owned. |
| `_numericFold`, `_unaryNumber`, `_minMax` | Add/subtract/multiply/divide, abs/floor/ceil/round, scalar/array min/max; preserve arities and null handling. Ordinary free/receiver aliases share `_callPureHelper` and this numeric dispatcher. |
| `_callNumericHelper` reducer branches | Sum, average, odd/even median, range, clamp and signed modulo all reach `_jsonNumber`; native integer intermediate arithmetic and integer-returning rounding require repair. |
| `_jsonNumber`, `_isInteger` | Final numeric normalization across those helpers/reducers. Range checking must precede `toInt`; finite/zero and exact integer input handling remain explicit. |
| `_numericCompare` | All six numeric relations, including their governed word/symbol/receiver routes. Current mixed coercion agrees with Perl in the two qualified rows; policy2.12.4 remains separate from the arithmetic repair. |
| `_scalarString` | `cat`, scalar/String bridges, length, split/substr/replace/affix/predicates, lexical sort/compare, Array scalar-key/contains/join/transforms/grep/wrap and regex pattern/flag/replacement conversion. A numeric scalar-text correction propagates through these callers. |
| `_stringValue` | Independent null-to-empty/host interpolation used by Hash construction/read/write/key helpers and evaluated rule names. It does not call `_scalarString`. A numeric producer correction can change its input value; scalar-text spelling and Hash-key spelling are not one adapter or one admitted contract. |
| `_diagnosticOutputFragment` | `print`, `say` and `print_each` use the same scalar text adapter. Outward value/key/diagnostic checks belong to2.12.3, not an inferred fresh result here. |
| `_intValue`, `_nonNegativeInt` | Exit status, input_slice start/width, take/drop/slice counts and substr offsets. These retain separate count/Boolean/default policies; slice end overflow remains2.14-owned. Do not replace their contract with numeric-result projection. |
| `_captureAt`, `_indexValue`, `_arrayIndex`, `_literalNonNegativeInteger` | Capture/read indexes, legacy bound-list writes and indexed child-push overload use integral coercions. Preserve their respective selector policies; this source inventory is not a new executed index/diagnostic defect claim. |
| Staged direct text plan | `action/action_parser.dart` checks finite/nonnegative/whole group index before `toInt`. It is metadata/provenance validation, not a numeric helper result. |
| Other integer domains | `parser/spec_parser.dart` parses bounded counts/selectors with `int.tryParse`; staged registry parses function path indexes; semantic static projection parses selector correlation; trace/CLI parse integer options. Primary CLI trace uses BigInt and caps at500 before `toInt`. Recognition transaction's `validateProgress` converts neutral fixture offsets. MCP converts two-digit SHA256 hex bytes with `int.parse`; semantic query's `double.tryParse` is a lexical predicate. These are distinct input/metadata domains and are unchanged. |
| Result/carrier boundary | `_copyValue` leaves primitive numbers unchanged and `RuntimeParseResult.toJson` exposes the value. Generated-plan/source execution delegates to `executeGeneratedWithPlan` and the runtime; fresh plan/emitted/primary admission remains2.12.3-owned. |

Paths in the table are under `dart/lib/src/` unless given in full. Rebuild the
conversion inventory with `rg -n` for `toInt`, `truncateToDouble`, rounding and
numeric parsers under `dart/lib`, then follow the named actual callers. This is
scoped to numeric-value and conversion consumers, not every cursor counter or
internal integer addition in the parser.

## Current authored probes and distinguishing controls

```bash
bash tools/run_dart_project_data.sh run tools/probe_dart_numeric_boundaries.dart --check dart/test/fixtures/finite_numeric_boundary_contract.json
bash tools/project_data_run.sh perl -Iperl tools/probe_perl_numeric_boundaries.pl --check --include-qualified dart/test/fixtures/finite_numeric_boundary_contract.json
bash tools/run_python_project_data.sh tools/review_dart_numeric_contract.py --pre-repair --perl
```

At this intake the first command exits1 on the32 actual differences; the peer and
reviewer exit0. After implementation, omit `--pre-repair` and require the unchanged
61 expectations to pass. The reviewer independently checks kinds, values, signs,
acceptance, cursor, diagnostics, route/population identity and original source
expressions rather than trusting `matches_contract`. A healthy one-case42 probe
passes; changing the actual source to43 or its independent oracle to43 makes the
real Dart producer fail and changes the distinguished observation. No file is
written by these probes/reviewer; optional captured logs stay ignored/local.

Current Perl11 plus the two qualified comparisons use public `LinkedSpec::Get`,
`call_spec_handler_subst` and actual dumped source. Finite values agree within
their stated scope and each exact lowering occurs in the generated source, with
no context error. The two text results retain String kind.
This is source inspection plus facade execution, not fresh standalone Perl module
execution or a complete historical toolchain replay.

The observer/contract corrections are explicit. The first Dart epoch reported40 RED because
it reused September's `matched=false` assumption for null. The accepted-null
repair [[dart-accepted-null-return-provenance]] now correctly preserves this
carrier's matched child, even for null; all61 raw observations stay unchanged when
the probe uses authored `matched=true`/cursor1, restoring six healthy null controls.
That34-RED draft still included the two unvalidated mixed-comparison targets;
actual Perl reconciliation qualifies them as reference observations, leaving32
corruptions and29 controls without changing runtime code or observed values.
The first Perl checker numerically compared the stored scalar itself, changing
the two text values' JSON kind. It now coerces a copy; corrected fresh11 preserve
the actual scientific Strings. Earlier local epochs remain separate and receive
no corrected-observer/text-kind credit. No runtime source changes in this slice.

## September9 intake — historical

Dart preserves direct positive and negative 1e20 literal returns. Applying num_add(value, 0)
or scalar-text cat changes their magnitude to a signed-64 endpoint. Integer addition can
also wrap across that boundary, and num_abs of the minimum signed integer remains negative.

Eleven exact cases use a zero-regex Top action edge to Done: /x/ on input x.
Native and SpecFile-JSON Dart agree, with empty helper diagnostics:

| Expression | Dart value | Perl Get value |
| --- | --- | --- |
| 42 | 42 | 42 |
| 100000000000000000000 | 1e20 | 1e20 |
| -100000000000000000000 | -1e20 | -1e20 |
| num_add(40, 2) | 42 | 42 |
| num_add(100000000000000000000, 0) | 9223372036854775807 | 1e20 |
| num_add(-100000000000000000000, 0) | -9223372036854775808 | -1e20 |
| cat(100000000000000000000, "") | "9223372036854775807" | "1e+20" |
| cat(-100000000000000000000, "") | "-9223372036854775808" | "-1e+20" |
| num_add(9223372036854775807, 1) | -9223372036854775808 | 9223372036854775808 |
| num_abs(-9223372036854775808) | -9223372036854775808 | 9223372036854775808 |
| num_div(1, 0) | null | null |

The six differences include numeric sign/magnitude corruption, not merely alternate JSON
or scientific spelling. The two direct large literals are floating JSON numbers; saturated
helper outputs are integers, and cat results are strings. Every Dart case reaches cursor 1;
all non-null results have matched=true, while invalid division has matched=false.
Perl has no context last_error and its inspected generated handler contains the exact
call_spec_handler_subst lowering retained by the probe.

## Mechanism and ownership

In dart/lib/src/runtime/interpreter.dart, _jsonNumber at 7735 converts any finite integral
number with toInt at 7740, without an integer-range guard. _scalarString repeats that
conversion at 7879 before printing. The helper dispatcher performs addition with native
num arithmetic at 7493 and absolute value at 7532; integer overflow can already have
changed the result before _numericFold or _unaryNumber normalizes it.

DART-STARTUP-READING.2.12.1 owns the complete conversion/arithmetic consumer inventory
and independent boundary expectations; .2.12.2 owns implementation and .2.12.3 owns
carrier/public closeout after startup .3/.4/.5. Audit reducers, modulo/rounding and
index/diagnostic consumers as source inventory; they are not additional measured failures.

[[rust-large-number-conversion-defect]] retains Rust repair SESSION-STARTUP-READING.55.1
and the separate portable text-spelling decision .55.2. Dart's text magnitude corruption
must be fixed regardless of that spelling choice. Numeric input grammar remains under
startup .20. This does not promise arbitrary-precision integer arithmetic.

ADR0029 admits finite numeric inputs and rejects invalid/nonfinite results; it does not
authorize silent host overflow. The neutral 55-case/18-helper checker and 111 selected
Dart tests pass, including the existing exact numeric fixture, scalar-text fixture and
emitted/CLI consumers. [[cross-backend-scalar-numeric-drift]] qualifies earlier admission:
finite fixture success does not cover these larger magnitudes.

New defect proof covers native/reconstructed Dart and Perl Get plus inspected generated
source. No fresh Dart generated/emitted defect result or complete numeric range census
is claimed.

## Exact replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_NUMBER_BOUNDARY'
from pathlib import Path
Path(".linkedspec-data/scratch/dart120-number-cases.json").write_text("[[\"small_literal\",\"42\"],[\"large_positive_literal\",\"100000000000000000000\"],[\"large_negative_literal\",\"-100000000000000000000\"],[\"small_add\",\"num_add(40, 2)\"],[\"large_positive_add\",\"num_add(100000000000000000000, 0)\"],[\"large_negative_add\",\"num_add(-100000000000000000000, 0)\"],[\"large_positive_text\",\"cat(100000000000000000000, \\\"\\\")\"],[\"large_negative_text\",\"cat(-100000000000000000000, \\\"\\\")\"],[\"int_add_boundary\",\"num_add(9223372036854775807, 1)\"],[\"int_abs_boundary\",\"num_abs(-9223372036854775808)\"],[\"invalid_division\",\"num_div(1, 0)\"]]\n")
Path(".linkedspec-data/scratch/dart120-number-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases = jsonDecode(File('.linkedspec-data/scratch/dart120-number-cases.json').readAsStringSync()) as List;\n  for (final entry in cases) {\n    final expr = entry[1] as String;\n    final source = 'Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n';\n    final row = <String,Object?>{'case':entry[0],'expression':expr};\n    try {\n      final spec = parseSpec(source);\n      final ast = parseActionExpression(expr);\n      row['diagnostics'] = resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList();\n      for(final carrier in ['native','spec_json']) {\n        final result=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse('x');\n        row[carrier]={'value':result.value,'matched':result.matched,'cursor':result.cursorCodeUnit};\n      }\n    } catch (error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart120-number-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1);\nopen my $fh, '<', '.linkedspec-data/scratch/dart120-number-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nmy $cases=$J->decode($raw);\nfor my $item (@$cases) {\n  my ($name,$expr)=@$item;\n  my $source=\"Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n\";\n  my $row={case=>$name,expression=>$expr};\n  my %ctx;\n  eval {\n    $row->{lowering}=LinkedSpec::call_spec_handler_subst('Top',\"return($expr)\");\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out, '>', \".linkedspec-data/scratch/dart120-number-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $input='x';$row->{value}=$parser->(\\$input);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_NUMBER_BOUNDARY
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart120-number-probe.dart > .linkedspec-data/scratch/dart120-number-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart120-number-probe.pl > .linkedspec-data/scratch/dart120-number-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_NUMBER_BOUNDARY_VERIFY'
from pathlib import Path
import json
cases=json.loads(Path('.linkedspec-data/scratch/dart120-number-cases.json').read_text())
dart=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-number-dart.log').read_text().splitlines()]
perl=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-number-perl.log').read_text().splitlines()]
minimum=-(2**63);maximum=2**63-1
dvalues=[42,1e20,-1e20,42,maximum,minimum,str(maximum),str(minimum),minimum,minimum,None]
pvalues=[42,1e20,-1e20,42,1e20,-1e20,'1e+20','-1e+20',2**63,2**63,None]
assert len(cases)==len(dart)==len(perl)==len(dvalues)==len(pvalues)==11
for (name,expr),d,p,dv,pv in zip(cases,dart,perl,dvalues,pvalues):
    assert set(d)=={'case','expression','diagnostics','native','spec_json'},d
    assert d['case']==p['case']==name and d['expression']==p['expression']==expr
    assert d['diagnostics']==[]
    assert d['native']==d['spec_json']=={'value':dv,'matched':dv is not None,'cursor':1},d
    assert type(d['native']['value']) is type(dv),d
    assert set(p)=={'case','expression','lowering','value','context_error'},p
    assert p['value']==pv and type(p['value']) is type(pv) and p['context_error'] is None,p
    emitted=Path(f'.linkedspec-data/scratch/dart120-number-{name}.pl').read_text()
    assert p['lowering'] in emitted,name
print('PASS eleven exact Dart native/reconstructed and Perl facade/source number controls: six differences, five agreements')
DART_NUMBER_BOUNDARY_VERIFY
```


## Closed startup reading .1.20 — preserved November23

These original reading fields are retained verbatim from clean fda2020a3.
Scope, baseline digest, tier, selected checks and commit stay in the task tree.
This is historical source preservation for observer2.8.1 commit headroom,
not fresh runtime verification or completion of the associated repair.

```text
  Comprehension: Complete action-child dispatch and splice classifiers, pure/array/hash helper families, copied selection and key transforms, scalar conversion/predicates and rune-based substring/split behavior. Numeric helpers enforce strict finite decimal inputs, arities and invalid-null policy, then delegate arithmetic and integral normalization to host num operations. Runtime context initializes source, progressive, staged and recognition authorities; invocation frames snapshot/restore marks, retain original errors during cleanup and record accepted/failed/aborted/rejected observations. The range ends after noteRecognitionMatch; .1.21 continues context/frame and binding machinery.
  Findings: Eleven paired number cases show six sign/magnitude corruptions with five controls (.2.12); eight Unicode cases show five lexical-order differences with three controls (.2.13); six slice cases show two wrapped end-overflow RangeErrors with four controls (.2.14). Every case has native/SpecFile-JSON plus Perl Get/generated-source evidence. Existing startup .55/.60, MCP .2.5 and FUTURE-PARITY-BACKLOG.5 retain disjoint numeric/text, slice, canonical-order and helper-caveat ownership. No runtime repair or fresh Dart emitted defect result is claimed.
  Verification: Read interpreter 6675-8174 in six complete 250-line outputs: 1,500 fragments / 41,244 baseline-identical bytes with unchanged digest. The corrected complete selection passes 111 tests, including exact scalar-numeric/text fixtures and existing emitted/CLI consumers; the initial command misspelled the gap test filename, then the actual gap test passed separately before final selection. Neutral numeric proof passes 55 cases / 18 helpers. Exact pre-repair 11/8/6 case assertions, source-backed Perl comparisons, range/retention audits, doctrines, histories, Knowledge and rendered-book evidence belong to this commit.
```
