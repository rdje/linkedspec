---
id: dart-slice-end-overflow
title: Dart slice widths clip before adding their bounded starts
answers:
  - can a large Dart slice length throw a RangeError
  - why does Dart substr compute a negative end for a positive length
  - does Dart clip slice length before adding the start
  - which task owns Dart array and string slice overflow repair
date: 2026-11-24
status: runtime2.14.1 implemented with focused proof; carrier2.14.2 deferred
tags: [dart, array, string, slice, bounds, overflow, startup, defect]
evidence: "DART-STARTUP-READING.2.14.1; original6+typed8 identities retained; new49/native/actual SpecFile GREEN after33/16 intake, direct8/analyze/format and current Perl14 values/kinds/context/source PASS. Wider carriers remain deferred."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/slice_end_clipping_test.dart test/substring_optional_arguments_test.dart test/typed_source_location_contract_test.dart"
  - "Run Current public reference replay below for fourteen current public Perl value/kind/context/source checks."
---

# Implemented clipping repair — November24

`DART-STARTUP-READING.2.14.1` adds one private `_sliceEnd` helper and uses it in
`_callSlice`, `_charSubstring` and `typedSourceSlice`. Callers already bound the
start. The helper clips width against `size - start` before adding it, so an
accepted maximum width cannot wrap the end. Existing count conversion, optional
substring/null/Boolean compatibility and input_slice arity remain unchanged.
The character helper has only the pure `_callSubstr` caller; statement regex
substitution has its own dispatch and is verified separately.

The ordinary49-test regression retains all original six array/string and eight
two-argument typed input expressions exactly. It first reaches33 passing/16
failing tests, then49 GREEN through native and actual JSON-restored SpecFile
routes. Literal suffixes cover direct/receiver forms, adjacent/maximal counts,
end/beyond/empty/zero/omitted widths, scalar Unicode, independent copied values,
once-only operands and cursor preservation. Negative-count examples retain
current Dart compatibility without selecting a new portable count policy.
The empty-input test uses the same parsed spec for its actual JSON reconstruction.

Direct optional-substring/typed-source6 and string/regex-statement2 tests pass8;
fatal analysis and read-only format pass. The public Perl original14 values,
JSON kinds, final context and actual source lowerings pass, without standalone
module credit. The two September typed null observations had matched=false;
current child-owned accepted-null provenance preserves matched=true even before
the value repair. The new test asserts that current carrier boundary rather
than reusing the historical observer assumption.

This is focused implementation proof. Carrier/primary/canonical2.14.2 remains
deferred under22/24 while arity2.15.1 proceeds. No arity repair or whole-input
input_slice overload is admitted; the documented two-argument form is at
`docs/linkedspec-book/src/dsl/source-boundary-helper-reference.md`. Whole input
uses `input_text()`. Rust60 and generic count-policy owners remain separate.

## Current public reference replay

The source inputs and expected values are authored in the ordinary test. This
recipe reads only literal records, checks the retained fourteen original names
and expressions, then executes the current public Perl facade and inspects its
actual generated source. Outputs remain ignored/local; no historical runtime or
standalone module execution is inferred.

```bash
# DART_SLICE_REFERENCE_REPLAY
bash tools/project_data_run.sh python3 - <<'DART_SLICE_REFERENCE_INPUT'
from pathlib import Path
import ast,json,re
new=Path('dart/test/slice_end_clipping_test.dart').read_text()
rows=[]
for card,marker,begin,end,input_text,count in [
 ('dart-slice-end-overflow.md','DART_SLICE_END','ORIGINAL_6_BEGIN','ORIGINAL_6_END','x',6),
 ('dart-input-slice-boundary-gaps.md','DART_TYPED_SLICE','ORIGINAL_TYPED_8_BEGIN','ORIGINAL_TYPED_8_END','xabc',8)]:
 section=new.split('// '+begin,1)[1].split('// '+end,1)[0]
 cases=ast.literal_eval(re.search(r'<_Case>(\[.*\]);',section,re.S)[1])
 assert len(cases)==count
 old=Path('docs/knowledge/'+card).read_text()
 code=old.split("<<'"+marker+"'\n",1)[1].split('\n'+marker,1)[0]
 literals=[n.args[0].value for n in ast.walk(ast.parse(code)) if isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute) and n.func.attr=='write_text' and n.args and isinstance(n.args[0],ast.Constant) and isinstance(n.args[0].value,str) and n.args[0].value.startswith('[[')]
 assert len(literals)==1
 assert [[name,expression] for name,expression,value in cases]==json.loads(literals[0])[:count]
 for name,expression,value in cases: rows.append({'id':name,'expression':expression,'input':input_text,'expected':value})
root=Path('.linkedspec-data/dart-slice-repair');root.mkdir(parents=True,exist_ok=True)
(root/'peer-input.json').write_text(json.dumps(rows)+'\n')
print('PASS14 exact original source identities')
DART_SLICE_REFERENCE_INPUT
bash tools/project_data_run.sh perl -Iperl -MJSON::PP -MLinkedSpec -e '
my $json=JSON::PP->new->canonical(1)->utf8(1);
my $raw; { local $/; $raw=<STDIN>; }
my $cases=$json->decode($raw); my @rows; my $failed=0;
for my $entry (@$cases) {
 my $expression=$entry->{expression};
 my $source="Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n";
 my (%context,$emitted);
 my $lowering=LinkedSpec::call_spec_handler_subst("Top","return($expression)");
 my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%context,dump_parser_source=>1,parser_source_ref=>\$emitted);
 my $input=$entry->{input}; my $value=$parser->(\$input);
 my $present=index($emitted,$lowering)>=0;
 my $same=$json->encode($value) eq $json->encode($entry->{expected});
 push @rows,{id=>$entry->{id},expression=>$expression,value=>$value,context_error=>$context{last_error},lowering_present=>$present?JSON::PP::true:JSON::PP::false};
 $failed ||= !$same || !$present || defined($context{last_error});
}
print $json->encode(\@rows),"\n"; exit($failed?1:0);
' < .linkedspec-data/dart-slice-repair/peer-input.json > .linkedspec-data/dart-slice-repair/peer-output.json 2> .linkedspec-data/dart-slice-repair/peer.stderr
bash tools/project_data_run.sh python3 - <<'DART_SLICE_REFERENCE_CHECK'
from pathlib import Path
import json
p=Path('.linkedspec-data/dart-slice-repair');a=json.loads((p/'peer-input.json').read_text());b=json.loads((p/'peer-output.json').read_text())
assert len(a)==len(b)==14 and (p/'peer.stderr').read_text()==''
for expected,observed in zip(a,b):
 assert observed['id']==expected['id'] and observed['expression']==expected['expression']
 assert type(observed['value']) is type(expected['expected']) and observed['value']==expected['expected'],observed
 assert observed['context_error'] is None and observed['lowering_present'] is True,observed
print('PASS14 current public Perl values/kinds/context and actual source lowerings; no standalone module claim')
DART_SLICE_REFERENCE_CHECK
```

# September9 intake — end addition before clipping

Both array slice and string substr accept a large positive length at offset zero.
Moving the start to one makes start+length overflow the host integer before the end
is clipped to the actual three-element length.

| Expression | Dart native and reconstructed | Perl Get |
| --- | --- | --- |
| slice([1,2,3],1,2) | [2,3] | [2,3] |
| slice([1,2,3],0,9223372036854775807) | [1,2,3] | [1,2,3] |
| slice([1,2,3],1,9223372036854775807) | wrapped RangeError | [2,3] |
| substr("abc",1,2) | "bc" | "bc" |
| substr("abc",0,9223372036854775807) | "abc" | "abc" |
| substr("abc",1,9223372036854775807) | wrapped RangeError | "bc" |

All six sources use a zero-regex Top action edge to Done: /x/ on input x and compile
with empty helper diagnostics. The four successful controls have matched=true/cursor=1.
The two failing controls throw RuntimeInterpreterException with this exact text:

```text
RuntimeInterpreterException: action block failed in rule Top: RangeError (end): Invalid value: Not in inclusive range 1..3: -9223372036854775808
```

Perl returns normally with no context last_error. Its exact lowering is also checked
inside Get's generated source. That inspected source is not a separate emitted execution.

## Mechanism and repair ownership

In dart/lib/src/runtime/interpreter.dart, _callSlice at 7054 guards start against the
array length, then computes math.min(items.length, start + length) at 7067.
_charSubstring at 7890 similarly converts to runes, guards start, then adds before
math.min at 7897. A nonnegative width therefore produces a negative end passed to sublist.
The action wrapper translates the host RangeError into the runtime exception above.

DART-STARTUP-READING.2.14.1 owns safe clipping and direct/receiver/actual mutation-consumer
proof; .2.14.2 owns carrier/public closeout after startup .3/.4/.5. Preserve the remaining
suffix without overflowing intermediate arithmetic. Empty/exact/beyond-end, omitted/zero
widths, scalar Unicode and adjacent integer bounds belong in permanent tests.

[[rust-array-slice-boundary-panics]] retains Rust startup .60, whose public small-range
panics are separate. [[dart-large-number-helper-corruption]] owns numeric conversion and
arithmetic under .2.12; this leaf owns slice-end calculation. Invalid/negative helper-count
policy remains under FUTURE-PARITY-BACKLOG.5 rather than being silently changed here.

The 111 selected Dart tests pass, including existing emitted/CLI consumers. These six
new controls prove native and SpecFile-JSON Dart plus Perl Get/source behavior only.
They do not establish fresh Dart emitted execution, process exit behavior, typed-source
slice failure or other backend output.

## Exact replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_SLICE_END'
from pathlib import Path
Path(".linkedspec-data/scratch/dart120-slice-cases.json").write_text("[[\"array_small\",\"slice([1, 2, 3], 1, 2)\"],[\"array_large_safe\",\"slice([1, 2, 3], 0, 9223372036854775807)\"],[\"array_large_overflow\",\"slice([1, 2, 3], 1, 9223372036854775807)\"],[\"string_small\",\"substr(\\\"abc\\\", 1, 2)\"],[\"string_large_safe\",\"substr(\\\"abc\\\", 0, 9223372036854775807)\"],[\"string_large_overflow\",\"substr(\\\"abc\\\", 1, 9223372036854775807)\"]]\n")
Path(".linkedspec-data/scratch/dart120-slice-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases = jsonDecode(File('.linkedspec-data/scratch/dart120-slice-cases.json').readAsStringSync()) as List;\n  for (final entry in cases) {\n    final expr = entry[1] as String;\n    final source = 'Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n';\n    final row = <String,Object?>{'case':entry[0],'expression':expr};\n    try {\n      final spec = parseSpec(source);\n      final ast = parseActionExpression(expr);\n      row['diagnostics'] = resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList();\n      for(final carrier in ['native','spec_json']) {\n        try {\n          final result=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse('x');\n          row[carrier]={'value':result.value,'matched':result.matched,'cursor':result.cursorCodeUnit};\n        } catch(error) {\n          row[carrier]={'error':error.toString(),'type':error.runtimeType.toString()};\n        }\n      }\n    } catch (error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart120-slice-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1);\nopen my $fh, '<', '.linkedspec-data/scratch/dart120-slice-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nmy $cases=$J->decode($raw);\nfor my $item (@$cases) {\n  my ($name,$expr)=@$item;\n  my $source=\"Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n\";\n  my $row={case=>$name,expression=>$expr};\n  my %ctx;\n  eval {\n    $row->{lowering}=LinkedSpec::call_spec_handler_subst('Top',\"return($expr)\");\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out, '>', \".linkedspec-data/scratch/dart120-slice-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $input='x';$row->{value}=$parser->(\\$input);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_SLICE_END
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart120-slice-probe.dart > .linkedspec-data/scratch/dart120-slice-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart120-slice-probe.pl > .linkedspec-data/scratch/dart120-slice-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_SLICE_END_VERIFY'
from pathlib import Path
import json
cases=json.loads(Path('.linkedspec-data/scratch/dart120-slice-cases.json').read_text())
dart=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-slice-dart.log').read_text().splitlines()]
perl=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-slice-perl.log').read_text().splitlines()]
values=[[2,3],[1,2,3],[2,3],'bc','abc','bc']
message='RuntimeInterpreterException: action block failed in rule Top: RangeError (end): Invalid value: Not in inclusive range 1..3: -9223372036854775808'
assert len(cases)==len(dart)==len(perl)==len(values)==6
for (name,expr),d,p,value in zip(cases,dart,perl,values):
    assert set(d)=={'case','expression','diagnostics','native','spec_json'},d
    assert d['case']==p['case']==name and d['expression']==p['expression']==expr
    assert d['diagnostics']==[]
    expected={'error':message,'type':'RuntimeInterpreterException'} if name.endswith('_overflow') else {'value':value,'matched':True,'cursor':1}
    assert d['native']==d['spec_json']==expected,d
    assert set(p)=={'case','expression','lowering','value','context_error'},p
    assert p['value']==value and p['context_error'] is None,p
    emitted=Path(f'.linkedspec-data/scratch/dart120-slice-{name}.pl').read_text()
    assert p['lowering'] in emitted,name
print('PASS six exact Dart native/reconstructed and Perl facade/source slice controls: two failures, four agreements')
DART_SLICE_END_VERIFY
```

## 2026-09-09 — later typed-source evidence from reading .1.21

The earlier six-case scope above did not measure typed-source behavior.
[[dart-input-slice-boundary-gaps]] now adds eight valid two-argument input_slice cases:
two overflow nulls at offset one/end-of-input and six agreements with Perl. At
interpreter.dart 8629, typedSourceSlice repeats addition before clipping; invalid
negative endpoint projection becomes null rather than a host RangeError. Existing
.2.14.1/.2.14.2 now explicitly own this route. That card's separate ninth, zero-argument
case belongs to .2.15; it does not change the documented two-argument signature.
