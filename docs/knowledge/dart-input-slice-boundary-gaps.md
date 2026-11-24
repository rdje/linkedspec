---
id: dart-input-slice-boundary-gaps
title: Dart and Perl input_slice enforce the function-only boundary before effects
answers:
  - "does Perl classify input_slice receiver syntax as portable ActionIR"
  - "does input_slice reject missing surplus or keyword arguments before effects"
  - "why does standalone rule-call lowering differ from the compiled Get table"
  - "where is the exact Dart startup reading 1.21 record"
  - why does Dart input_slice return null for a large positive width
  - does Dart typedSourceSlice clip width before adding its start
  - is zero argument input_slice portable
  - which task owns input_slice arity and typed slice overflow
date: 2026-11-24
status: clipping, arity and eager-output focused-repaired; receiver child2.15.3.1 focused-repaired; all-backend admission open
tags: [dart, perl, source, slice, overflow, arity, startup, defect]
evidence: "DART-STARTUP-READING.1.21; nine native/SpecFile-JSON and Perl Get/generated-source comparisons: two overflow failures, six agreements, one zero-argument discrepancy; .2.14 owns safe clipping and .2.15 owns documented arity. November24 .2.15.1 enforces exact2 before effects: Dart18/Perl17 and focused Perl41/Dart80+cursor1 pass; source/sink observer corrections and composition owners are disclosed below."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/input_slice_arity_test.dart test/slice_end_clipping_test.dart"
  - "bash tools/project_data_run.sh prove -Iperl t/input_slice_arity.t t/logical_receiver_method_contract.t t/typed_source_location_perl_contract.t"

---

# November24 — typed receiver rejection and raw compatibility

Focused child DART-STARTUP-READING.2.15.3.1 repairs the reproduced Dart/Perl
boundary; original parent2.15.3 and all-backend/carrier2.15.2 remain open.
MethodLowering's typed fluent preflight returns the existing unsupported-helper
marker before lowering receiver/operand/preceding-chain effects. A raw_perl
receiver stays on the existing compatibility path: the public AST represents
`$prefix . input_slice(1,2)` as a fluent chain whose receiver is raw_perl, whereas
`"x".input_slice(1,2)` has a typed String receiver. Rejecting both would break
intentional raw compatibility. Bare host return remains raw as before.
Dart preflights all calls in the reached chain before its existing arity/source
paths and raises the same unsupported fluent method RuntimeInterpreterException.
No receiver overload, new error schema or cross-backend rejection API is adopted.

Perl's marker yields undef and descriptor unresolved_helpers=[input_slice],
unready. Nested cat also yields undef because its established loop rejects any
undefined operand; it does not treat undef as empty text. Source presence is
still disclosed: keyword arguments are two raw_perl argument nodes and retain
raw_perl_dependency_count2 despite preflight suppressing their evaluation. Unselected
if branches stay unexecuted, while Perl's descriptor discloses their invalid
source. Logical and/or are deliberately eager per [[logical-helper-neutral-contract]].
Quoted method text preserves its String value but still gets the existing false
unresolved metadata; [[perl-quoted-action-source-ownership]] retains its pending
repair owner. This slice neither hides nor repairs that deferred diagnostic issue.

Authored tests/fixtures/input_slice_receiver_cases.json drives
`t/input_slice_receiver.t` and `dart/test/input_slice_receiver_test.dart`.
Final unchanged inputs have observed Perl19:11 RED/8 controls and Dart17:6 RED/11
controls on exact clean2296a4eb7 production bytes. Initial test assumptions about
eager logical helpers, cat(undefined) and keyword source metadata were corrected
using their canonical contracts/public AST/lowerings before this final replay.
An overly broad first guard was caught by the raw compatibility control and
narrowed to typed receivers. Those preliminary epochs are not the final proof.
Final unchanged inputs pass Perl19 and Dart17; direct selections pass Perl57
and Dart84. Fatal selected Dart analysis and nonmutating formatting pass.
The six RED Dart tests stop at their first failing native carrier; final GREEN
executes both native and actual JSON-restored routes for every test. No JSON
RED execution is inferred for the later five effect cases from that test loop.

```bash
bash tools/project_data_run.sh prove -Iperl t/input_slice_receiver.t t/input_slice_arity.t t/eager_diagnostic_operands_perl.t
cd dart
bash ../tools/run_dart_project_data.sh test --concurrency=1 test/input_slice_receiver_test.dart test/input_slice_arity_test.dart test/slice_end_clipping_test.dart
bash ../tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings lib/src/runtime/interpreter.dart test/input_slice_receiver_test.dart
```

Perl checks public Get execution, actual captured handler source, standalone
lowering, descriptor metadata, output sinks and handler errors. Dart checks native
and actual JSON-restored SpecFile values/match/cursor and exact existing exception
fields. There is no new fresh emitted execution, generated-plan/primary or other
backend admission here. Final tests, fixture and source are retained; generated
logs/probes remain ignored. Historical transient test variants are not retained
replay capsules; the final corrected producer and observed RED/GREEN scope are
explicitly distinguished.

# November24 — free arity repaired with focused proof

DART-STARTUP-READING.2.15.1 restores input_slice(start,width): exactly two
positional operands. Zero/one/surplus and colon-keyword calls raise typed
helper_arity_mismatch before their operand expressions run when reached.
Use input_text() for whole input. Valid count conversion/clipping is unchanged;
no receiver overload or generic named-argument rule is added.

Dart _validatePositionalHelperArity runs after user-function resolution and
retains existing logical diagnostic fields/summaries. _callInputSlice no longer
has empty/one-argument fallbacks. Perl's value-call table admits the exact2 shape;
_input_slice_arity_error_expr preflights typed nodes and the legacy backstop.
The old optional-scope normalizer is no longer used for this helper: the actual
public input_slice(unknown_scope,1,2) source returned ab before repair, although
that overload was never in the documented signature. The generic error emitter
retains logical output while giving malformed slicing a marked typed error
instead of raw handler eval/compile failure.

Authored tests/fixtures/input_slice_arity_cases.json drives Dart18 and Perl17.
The corrected baseline has8/10 and7/10 controls/failures, then both are GREEN.
Dart checks native and actual JSON-restored SpecFile. Perl uses public Get and
actual handler source, typed code/helper/actual/expected/rule fields, and
arguments_evaluated0. Child rule outputs arrive through diagnosticOutputSink /
invocation diagnostic_sink, in SW order exactly once; invalid calls emit none.
No host output is expected. The quiet default sink was an initial observer error.
Standalone call_spec_handler_subst uses descriptor {handler} slots while Get's
compiled rule table stores coderefs directly. The source observer projects only
four named fixture labels and checks every other lowering byte in actual source;
a separate actual-source probe proves that projection for the continuation too.
An earlier sole source assertion was therefore not a product failure.

Final focused86659 passes Perl41 and Dart80 plus cursor1, Perl/module/Phase0
syntax, fatal selected Dart analysis and formatting. Complete Phase0, fresh
emitted/primary and all-backend/canonical admission2.15.2 are not claimed.
Eager-output2.15.4 now repairs the printed input_slice/substr operands and typed
say/print_each composition: expanded21/direct82 pass, including fresh emitted
reuse and typed-source authority. Current source/limits are in
[[perl-actionir-ast-block-value-lowering]]. Receiver child2.15.3.1 is now
focused-repaired above; all-backend parent/carrier acceptance remains open.
Intake epochs below remain historical, including the uncredited unknown-helper
and premature/sink/source observer attempts; no bulk proof outputs enter Git.

# November24 — fresh arity intake, repair in progress

Arity2.15.1 freshly reproduces native/actual JSON-restored zero, one and three
argument acceptance: xabc/abc/ab. Colon-keyword start/width also returns ab.
Public Perl Get/source leaves zero/one/three calls raw, returning null with
runtime_handler/rule_handler_eval undefined-subroutine details (current generated
line61). Colon-keywords instead leak into source_slice_text operand declarations
and fail handler compilation. Valid input_slice(1,2) and input_text() agree ab/xabc.
No runtime repair or fresh carrier admission is claimed by this intake.

A separate receiver defect is owned/scheduled by2.15.3 after eager-output2.15.4:
`"x".input_slice(1,2)` returns xab on public Perl Get. Actual lowering and captured
handler contain `return "x".do { my $__ls_input_slice_start = 1;` followed by the
ordinary source_slice_text call. MethodLowering's typed fluent dispatcher has no
input_slice receiver case; `_lower_return_payload_expr` then rewrites only the
inner call in its legacy raw fallback (current MethodLowering.pm9396), and the
Perl dot concatenates x with ab. Contracts.pm2065-2070 also owns an unanchored
input_slice lowering pass. Dart reports unsupported runtime fluent method, after
receiver evaluation. This does not establish an admitted receiver overload.
2.15.3 must reconcile the typed boundary and intentional raw compatibility before
repair, then prove literal/effect/continuation controls. The free two-argument
arity repair does not depend on this separate receiver work.

The initial probes using fail("operand") encounter an unknown helper: Perl
replaces the enclosing expression with its unsupported marker, while Dart throws
unknown_helper when it evaluates it. Those cases do not prove effects or arity
preflight. Permanent regressions use the admitted print output sink instead.
A separate valid eager-output operand fails Perl compilation, also on substr;
2.15.4 owns its source-backed cause/repair in [[perl-actionir-ast-block-value-lowering]].
Current arity regressions use child-rule calls for output effects.
An early read while the producer was live is uncredited; terminal65808 completed
both12-row producers with identical Dart native/restored observations and no
producer stderr. Local output remains ignored; source-backed commands/results
will be retained with the accepted regression producer, not as proof payloads.

# November24 — typed end clipping repaired

`DART-STARTUP-READING.2.14.1` now clips width before adding clampedStart in the
shared typed-source slice path. The original eight two-argument sources are
retained exactly in dart/test/slice_end_clipping_test.dart and return their
literal suffix/empty targets. Native/actual JSON-restored routes cover Unicode
scalar widths, maximal counts, end/beyond/empty input and once-only operands
without moving the cursor. New49/direct8 and analysis/format pass; current
original14 Perl values/kinds/context/source pass. Full recipe and limits:
[[dart-slice-end-overflow]]. Wider2.14.2 admission remains deferred.

The September matched=false null observations below predate the accepted-null
provenance repair; current matched-child carriers retain matched=true for null.
Arity2.15 stays open and the zero-argument branch is unchanged. This correction
adds no whole-input overload; use `input_text()` for whole input.

# September9 public input slicing boundary evidence

Every source uses zero-regex Top:: -> Done with return(expression), Done: /x/,
and input xabc. All nine Dart helper resolutions have empty diagnostics.
Native and SpecFile-JSON results agree exactly; cursor remains 1.

| Expression | Dart value / matched | Perl Get value |
| --- | --- | --- |
| input_slice(1,2) | "ab" / true | "ab" |
| input_slice(0,9223372036854775807) | "xabc" / true | "xabc" |
| input_slice(1,9223372036854775807) | null / false | "abc" |
| input_slice(4,9223372036854775807) | null / false | "" |
| input_slice(4,0) | "" / true | "" |
| input_slice(1,3) | "abc" / true | "abc" |
| input_slice(1,0) | "" / true | "" |
| input_slice(0,4) | "xabc" / true | "xabc" |
| input_slice() | "xabc" / true | null with handler error |

The first eight Perl cases have no context last_error. The last retains the exact
runtime_handler/rule_handler_eval context: undefined subroutine
LinkedSpec::SpecEntry::input_slice at generated_handler:Top:_default line 57.
The verifier pins every context field and the three emitted trace lines by their
stable content. Get's exact lowering is checked inside generated source for every
case; inspected source is not a separate emitted execution.

## Two mechanisms, separate owners

In dart/lib/src/runtime/interpreter.dart, _callInputSlice at 5409 delegates valid
start/width values to typedSourceSlice at 8618. At 8629, clampedStart+width
overflows before math.min clips to source length. The negative scalar endpoint
fails typed position projection; typedPositionFromScalar catches the source
exception and returns null. The span consequently cannot materialize. Unlike the
array/string host RangeErrors in [[dart-slice-end-overflow]], these public calls
return null and make the explicit-return parser result unmatched. Existing
DART-STARTUP-READING.2.14.1/.2.14.2 now also own this measured typed-source route.

Separately, _callInputSlice's args.isEmpty branch returns typedSourceText.
The helper resolver records known calls and counts at action_contracts.dart
1113-1126 without enforcing this signature. The public helper catalog at
docs/linkedspec-book/src/appendix/helper-contract-catalog.md specifies two arguments.
Perl MethodLowering.pm 5158-5170 requires two normalized operands; zero arguments
leave return input_slice() raw and Get's handler subsequently reports the error.
New .2.15 owns consistent early arity handling, coordinated with the existing
FUTURE-PARITY-BACKLOG.5 helper-arity work. This is not admission of a whole-input
overload: portable authoring uses input_text().

The 124 context/binding/source/recognition/observation/gap/write/mutation tests
and six ActionIR contract tests pass, including existing emitted/CLI consumers.
These nine new controls prove only Dart native/reconstructed and Perl facade/source
behavior. One/three-argument forms, fresh Dart emitted defect behavior and other
backends have not been newly measured. No executable repair is made.

## Exact replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_TYPED_SLICE'
from pathlib import Path
Path(".linkedspec-data/scratch/dart121-typed-slice-cases.json").write_text("[[\"small\",\"input_slice(1, 2)\"],[\"large_at_zero\",\"input_slice(0, 9223372036854775807)\"],[\"large_at_one\",\"input_slice(1, 9223372036854775807)\"],[\"large_at_end\",\"input_slice(4, 9223372036854775807)\"],[\"zero_at_end\",\"input_slice(4, 0)\"],[\"exact_suffix\",\"input_slice(1, 3)\"],[\"zero_width\",\"input_slice(1, 0)\"],[\"whole_input\",\"input_slice(0, 4)\"],[\"zero_arguments\",\"input_slice()\"]]\n")
Path(".linkedspec-data/scratch/dart121-typed-slice-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases = jsonDecode(File('.linkedspec-data/scratch/dart121-typed-slice-cases.json').readAsStringSync()) as List;\n  for (final entry in cases) {\n    final expr = entry[1] as String;\n    final source = 'Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n';\n    final row = <String,Object?>{'case':entry[0],'expression':expr};\n    try {\n      final spec = parseSpec(source);\n      final ast = parseActionExpression(expr);\n      row['diagnostics'] = resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList();\n      for(final carrier in ['native','spec_json']) {\n        try {\n          final result=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse('xabc');\n          row[carrier]={'value':result.value,'matched':result.matched,'cursor':result.cursorCodeUnit};\n        } catch(error) {\n          row[carrier]={'error':error.toString(),'type':error.runtimeType.toString()};\n        }\n      }\n    } catch (error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart121-typed-slice-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1);\nopen my $fh, '<', '.linkedspec-data/scratch/dart121-typed-slice-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nmy $cases=$J->decode($raw);\nfor my $item (@$cases) {\n  my ($name,$expr)=@$item;\n  my $source=\"Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n\";\n  my $row={case=>$name,expression=>$expr};\n  my %ctx;\n  eval {\n    $row->{lowering}=LinkedSpec::call_spec_handler_subst('Top',\"return($expr)\");\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out, '>', \".linkedspec-data/scratch/dart121-typed-slice-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $input='xabc';$row->{value}=$parser->(\\$input);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_TYPED_SLICE
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart121-typed-slice-probe.dart > .linkedspec-data/scratch/dart121-typed-slice-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart121-typed-slice-probe.pl > .linkedspec-data/scratch/dart121-typed-slice-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_TYPED_SLICE_VERIFY'
from pathlib import Path
import json,re
cases=json.loads(Path('.linkedspec-data/scratch/dart121-typed-slice-cases.json').read_text())
dart=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart121-typed-slice-dart.log').read_text().splitlines()]
lines=Path('.linkedspec-data/scratch/dart121-typed-slice-perl.log').read_text().splitlines()
perl=[json.loads(x) for x in lines if x.startswith('{')]
trace=[x for x in lines if not x.startswith('{')]
assert len(trace)==3 and all('[NONE][SpecEntry.pm][trace_decision:63]' in x for x in trace)
assert 'DECISION rule_handler_eval:Top => SKIPPED' in trace[0]
assert 'Undefined subroutine &LinkedSpec::SpecEntry::input_slice' in trace[1]
values=['ab','xabc','abc','','','abc','','xabc','xabc']
assert len(cases)==len(dart)==len(perl)==len(values)==9
for (name,expr),d,p,value in zip(cases,dart,perl,values):
    assert set(d)=={'case','expression','diagnostics','native','spec_json'},d
    assert d['case']==p['case']==name and d['expression']==p['expression']==expr
    assert d['diagnostics']==[]
    dv=None if name in {'large_at_one','large_at_end'} else value
    assert d['native']==d['spec_json']=={'value':dv,'matched':dv is not None,'cursor':1},d
    assert set(p)=={'case','expression','lowering','value','context_error'},p
    emitted=Path(f'.linkedspec-data/scratch/dart121-typed-slice-{name}.pl').read_text()
    assert p['lowering'] in emitted,name
    if name=='zero_arguments':
        assert p['value'] is None and p['lowering']=='return input_slice()'
        expected={'type':'runtime_handler','stage':'rule_handler_eval','owner_stage':'runtime_handler:rule_handler_eval',
            'rule_label':'Top','top_rule':'Top','spec_name':'','spec_path':'',
            'summary':'Rule handler execution failed','handler_variant':'_default',
            'handler_source_label':'LinkedSpec::generated_handler:Top:_default',
            'detail':'Undefined subroutine &LinkedSpec::SpecEntry::input_slice called at LinkedSpec::generated_handler:Top:_default line 57.\n'}
        assert p['context_error']==expected,p
    else:
        assert p['value']==value and p['context_error'] is None,p
print('PASS nine exact Dart native/reconstructed and Perl facade/source controls: two typed-slice overflows, six agreements, one unsupported zero-argument difference')
DART_TYPED_SLICE_VERIFY
```

## Closed startup reading .1.21 — preserved November23

DART-STARTUP-READING.2.9.1 routes only this closed narrative to make room for
its implementation ownership. The fields below are verbatim from2119a1c9b;
scope, baseline, selected checks, tier and commit remain in the task tree.
This is historical reading evidence, not fresh runtime or parity proof.

```text
  Comprehension: Gap candidates/entry slots and recursive observations use recognition/source authorities; observation writes are guarded by their expression caller before child execution. Recognition checkpoints copy state, commit accepted state and rollback cursor/boundary/marks. Typed position/span/materialization projections convert SourceLocationException to absence. Binding identities distinguish visible stores from active mutation guards; rule-local first-write snapshots, callback scopes and whole-store snapshots restore copied values and identities. Cursor anchors validate source boundaries; binding views preserve absence/kind, copy aggregates and keep legacy stores distinct. The range ends inside legacy _assignHashIndex; .1.22 finishes interpreter helpers then starts matching.dart.
  Findings: Nine exact paired controls show two typed input-slice overflow nulls, six successful controls and one zero-argument discrepancy. Existing .2.14 now owns typed-source clipping alongside array/substr overflow; new .2.15 owns documented two-argument arity and early rejection, coordinated with FUTURE-PARITY-BACKLOG.5. The suspected observation binding guard bypass is ruled out by the caller's _assertReceiverMutationWritable at 3664. No source repair or fresh Dart emitted defect proof is claimed.
  Verification: Read interpreter 8175-9674 in six complete 250-line outputs: 1,500 fragments / 39,933 baseline-identical bytes with unchanged digest. All 124 selected tests and six contract tests pass, including existing emitted/CLI consumers. Nine exact native/reconstructed and Perl facade/source assertions retain values, matched/cursor, helper diagnostics and the zero-argument Perl handler context. Range/retention audits, doctrines, histories, Knowledge and rendered-book proof belong to this commit.
```

# Receiver classification and effects — November24 before repair

DART-STARTUP-READING.2.15.3 activates from clean2296a4eb7, after eager-output normal/all11/post-pointer/brief0 and exact23 identities. Current public Get/descriptor/call_spec_handler_subst probe99537 exits0 over11 authored inputs. Valid free slicing, result uppercase and child-rule operand calls return ab/AB/ab, with SW once for the effectful free call.

Literal and spaced receiver spellings return xab; nesting under cat returns okxab. Their ASTs are fluent_chain (or the enclosing call), and the Top descriptor reports ready1/raw0/unresolved0. Effectful receiver operands instead run SW, or RSW with a child-rule receiver, then fail at rule_handler_eval with unresolved input_slice. A receiver continuation runs C before failure despite ready1/raw0. These are actual admitted print sink events, not unknown fail probes.

The intentional raw controls retain a distinct classification: bare host return and dollar-scalar concatenation return pre-ab, with ready0/raw1 and ready0/raw2 respectively. The repair must use typed ownership/rejection before effects while preserving these raw compatibility sources, valid free calls and result-method chains. No receiver overload or runtime repair is claimed by this intake. Current source-unit/readiness meanings remain in [[perl-raw-readiness-source-unit-provenance]].
