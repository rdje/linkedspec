---
id: dart-helper-unicode-order-gap
title: Dart scalar lexical ordering implemented across helpers and callbacks
answers:
  - why does Dart sorted put U+10000 before U+E000
  - do Dart sorted_keys and sorted_values agree with Perl for supplementary characters
  - do Dart str_lt and str_gt use Unicode scalar ordering
  - which task owns Dart lexical helper Unicode ordering repair
  - why does Perl lexical probe emit strict Unicode diagnostics for noncharacters
date: 2026-11-23
status: runtime2.13.2 implemented with focused proof; carriers2.13.3 and source2.13.4 deferred
tags: [dart, unicode, ordering, helpers, hash, string, startup, defect]
evidence: "DART-STARTUP-READING.2.13.2; frozen53/native/actual SpecFile GREEN after31 RED; ordinary54 GREEN after23/31 intake, direct54/analyze/format. Helper/key views and four Hash traversal seams reuse existing scalar comparator. Wider carriers and qualified source diagnostic repair remain deferred."
reverify: "bash tools/run_python_project_data.sh tools/review_dart_lexical_contract.py; cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 test/lexical_order_test.dart"
---

# Implemented lexical runtime repair — November23

`DART-STARTUP-READING.2.13.2` imports the existing internal
`compareUnicodeScalarStrings` at the eight frozen seams: Array sorted scalar
text, Hash sorted keys/values, string relations and four Hash callback loops.
The comparator itself and serializer callers are unchanged. Numeric median
sorting, scalar conversion, predicate Bool/null policy, source guards, copied
values, callback scopes, once-only effects and final bang rebinding retain their
existing contracts. Valid Unicode scalars now follow lexicographic scalar/prefix
order without normalization; duplicate and equality behavior is retained.

The new ordinary regression starts at23 passing/31 failing tests and finishes54
GREEN. It executes every unchanged53 case through native and actual JSON-restored
SpecFile routes, checks recursively typed values, acceptance, cursor and helper
diagnostics, and guards the source qualification/population. The unchanged
independent reviewer passes all53 with actual changed-source/oracle RED controls.
Direct lexical/hash/callback43 plus comparator9 and tree2 pass54 tests. Fatal
analysis/read-only format pass; all four frozen input hashes remain exact.

Inventory correction: the sorted branch belongs to `_callArrayHelper`; the
contract leaf incorrectly named `_callPureHelper` instead of the actual branch
owner. The source seam and checked behavior are unchanged.

The old eight-source inventory and31 intake failures below are historical at
f4ef92322; they do not describe the repaired runtime. This is focused product
implementation proof. Generated-plan/fresh emitted/primary and canonical
admission2.13.3 remain deferred under22/24 while product2.14.1 proceeds. Perl's
noncharacter diagnostics remain qualified and2.13.4-owned; no source-domain or
transport repair is inferred. Three closed1.35 fields remain verbatim in the
existing selector card;45 preservation/corruption controls retain all original
Goal/Acceptance contracts and unchanged limits.

# November23 contract intake and inventory at f4ef92322

`dart/test/fixtures/lexical_order_contract.json` authors53 expectations, retaining
the exact original eight names/expressions from clean f4ef92322. The resolved
order is lexicographic Unicode scalar order on valid scalar strings: compare the
first unequal scalar, with the shorter exact prefix first. No normalization is
performed. This follows the original public Perl lexical contract and actual
helper results; it is not inferred from the separate MCP canonical-byte contract.
Existing scalar-text conversion, predicate Bool results, null propagation and
receiver/source guards retain their owners. Lexical numeric-looking strings stay
lexical: `sorted([2,10])` yields `[10,2]` with integer elements retained.

Actual native and JSON-round-tripped SpecFile execution agrees on31 value/order
failures and22 controls, with empty helper diagnostics, matched=true and cursor1.
The original8 retain five ordering differences and three agreements. Twelve free
and six receiver comparisons retain all six relations and reverse-order controls;
additional inputs cover prefixes, supplementary/BMP/maximal scalar boundaries,
distinct composed/decomposed text, duplicates, empty containers, numeric text,
raw Boolean results and null. An independent reviewer checks exact typed values,
source/population identity, actual UTF-16 intake values and distinguishing scalar
ordering. Actual changed source and changed oracle inputs reject a healthy ASCII
case; no candidate `matches_contract` flag is trusted as the oracle.

The callback inventory is now exercised: walk/map/reduce and mutating map traverse
U+10000 before U+E000 on both routes. Their expected scalar-key depth-first order
is the reverse. Map/walk source snapshots, bang commit/copy behavior and scoped
key/path restoration remain healthy; array-index depth-first order remains a
control. A sorted source executes once and leaves its original array unchanged.
These four callback ordering failures are owned by2.13.2 alongside the helpers.

| Actual seam in dart/lib/src/runtime/interpreter.dart | Consumer / retained boundary |
| --- | --- |
| `_callArrayHelper` sorted branch (9459) | Free and ordinary Array receiver sort copied values by `_scalarString(..., nullAsEmpty:true)`. Preserve scalar conversion and source order outside the returned sorted copy. |
| `_callSortedKeys` (9777), `_callSortedValues` (9786) | Free/Hash receiver key views share key order; values stay paired with their key and copied. |
| `_callStringCompareHelper` (9986) | Six free/receiver lexical relations; Bool result and nullable scalar conversion remain unchanged. Numeric relations remain separate. |
| `_walkHashTree`, `_mapHashTree`, `_reduceHashTree` (3501/3535/3568) | Sorted-key depth-first Hash traversal; nested Hash interiors and non-Hash leaves, scoped callback bindings and copied values retain existing contracts. Array traversal remains index-ordered. |
| `_mapReceiverMutationHash` (4496) | Hash `map_leaves!` snapshots original shape, executes leaves in key order, then commits once; existing reentrancy/failure/binding guards stay unchanged. |
| Numeric median sort (10141) | Numeric ordering; excluded from lexical replacement. |

The existing internal `compareUnicodeScalarStrings` in
`dart/lib/src/unicode_scalar_order.dart` already implements scalar/prefix order
without normalization for validated string callers. MCP/CLI/corpus serializers
use it under2.5; their validation and byte contracts remain independent.2.13.2
can reuse that comparator at the eight owned seams after this frozen contract
commit. No runtime, neutral schema, generated format or CI change occurs here.
Wider carrier/public admission remains2.13.3-owned after product implementation.

The43 selected Perl facade/source values agree with the scalar-order targets;
42 have no producer output. One maximum-scalar case is diagnostic-qualified below,
without portable transport credit. No new Perl standalone, generated Dart or
five-backend lexical admission is claimed. Both probes write only stdout; captured
observations stay ignored on the repository volume.

# November23 source-domain diagnostic finding — owned2.13.4

The new maximum-scalar source includes U+FFFF and U+10FFFF. Public
`LinkedSpec::Get`/`call_spec_handler_subst` returns its expected lexical value and
actual source lowering, with final context error null, but emits six stdout trace
lines: failed `user_function_definitions` and `spec_file` handlers each report
`decoded source 'input' is not strict Unicode text`. The first intake observer
incorrectly treated stdout as pure JSON; its independent reviewer stops at that
non-JSON prefix. That initial peer result gets no clean-output credit.

The actual public `LinkedSpec::SourceLocation->new(sources => {...})` constructor
rejects U+FFFF/U+10FFFF and a surrogate control U+D800, while U+E000, U+10000 and
U+10FFFD succeed. Direct `Encode::encode('UTF-8', ..., FB_CROAK | LEAVE_SRC)` has
the identical six outcomes. The source seam is perl/LinkedSpec/SourceLocation.pm:43-45; SpecEntry
handler failure handling calls `_trace_decision(..., DUMP_NONE)` after recording
the caught error. This establishes the validation/diagnostic mechanism, not a
fresh primary-file or standalone-parser admission. ADR0025's scalar-text boundary
requires reconciliation; no new exclusion of noncharacters is adopted here.

Deferred `DART-STARTUP-READING.2.13.4` owns that reconciliation and verified repair
with P2 priority under24. Current lexical implementation remains2.13.2-owned.
The peer probe now captures actual producer stdout per case as `producer_output`,
without suppressing it. Its independent reviewer requires42 clean cases and the
one exact qualified diagnostic shape; all43 lexical values/source lowerings are
checked, and the noncharacter row receives no clean portable transport credit.
Raw initial/corrected outputs remain ignored/local; only source recipes are tracked.

Reproduce the source-domain distinction without writing outputs:

```bash
bash tools/project_data_run.sh perl -Iperl -MJSON::PP -MEncode=encode,FB_CROAK,LEAVE_SRC -MLinkedSpec::SourceLocation -e '
my @rows;
for my $cp (0xE000,0x10000,0x10FFFD,0xFFFF,0x10FFFF,0xD800) {
 my $text=chr($cp);
 my $bytes=eval { encode("UTF-8",$text,FB_CROAK|LEAVE_SRC) }; my $encoding_error="$@";
 my $authority=eval { LinkedSpec::SourceLocation->new(sources=>{probe=>$text}) }; my $authority_error="$@";
 push @rows,{codepoint=>sprintf("U+%04X",$cp),encoding_ok=>defined($bytes)?JSON::PP::true:JSON::PP::false,encoding_error=>$encoding_error,authority_ok=>defined($authority)?JSON::PP::true:JSON::PP::false,authority_error=>$authority_error};
}
print JSON::PP->new->canonical->encode(\@rows),"\n";
'
```

# September9 intake — supplementary-character lexical ordering

Let low be U+E000 and high be U+10000. Unicode scalar order puts low first.
UTF-16 instead begins high with a surrogate below U+E000, so Dart's default
string comparison puts high first. That host comparison reaches public helpers:

| Case | Dart native and reconstructed | Perl Get |
| --- | --- | --- |
| sorted(["b", "a"]) | ["a", "b"] | ["a", "b"] |
| sorted([U+E000, U+D7FF]) | [U+D7FF, U+E000] | [U+D7FF, U+E000] |
| sorted([low, high]) | [high, low] | [low, high] |
| sorted_keys({low:1, high:2}) | [high, low] | [low, high] |
| sorted_values({low:1, high:2}) | [2, 1] | [1, 2] |
| if(str_lt(low, high), 1, 0) | 0 | 1 |
| if(str_gt(low, high), 1, 0) | 1 | 0 |
| if(str_eq(high, high), 1, 0) | 1 | 1 |

The actual source contains quoted characters, not the symbolic table names.
Each expression runs in a zero-regex Top action edge to Done: /x/, on input x.
All Dart helper diagnostics are empty, all outputs have matched=true/cursor=1,
and all Perl context errors are null. Conditional numeric results compare
ordering decisions without conflating host predicate value representations.
ASCII, BMP-only and equality controls distinguish the five ordering differences.

## Mechanism and ownership

dart/lib/src/runtime/interpreter.dart uses compareTo for sorted array items at 6973,
the default key sort at 7286, key compareTo for sorted_values at 7296 and compareTo
for str_* at 7473. The paired Perl generated handlers use cmp, sort keys, and lt/gt.
The replay checks exact lowering inside the generated source and compares decoded
characters; JSON escape spelling is not the claimed difference.

DART-STARTUP-READING.2.13.1 reconciles the preserved lexical reference contract with
portable character ordering and inventories affected consumers. .2.13.2 owns repair;
.2.13.3 owns carrier/public closeout after startup .3/.4/.5. Preserve equality,
normalization-distinct strings, copied values, key/value correspondence and authored
array order outside an explicit sort.

Sorted callback-key loops at interpreter 3126, 3161, 3195 and 3893 belong in the
consumer inventory; no fresh callback-order failure is claimed by these eight cases.
[[dart-mcp-unicode-key-order-gap]] owns the separate canonical serializer repair .2.5.
A serializer's byte contract alone does not define every language helper's semantics.

The 111 selected Dart tests pass, including existing emitted/CLI consumers, but do
not cover these supplementary/BMP ordering pairs. New defect proof is limited to
native/SpecFile-JSON Dart and Perl Get with inspected generated source; no fresh Dart
generated/emitted, callback traversal, Rust, Julia or Lua result is inferred.

Related facts: [[terse-string-comparison-bridge-contract]], [[dart-runtime-hash-helpers]],
[[dart-runtime-array-helpers]], [[dart-runtime-string-numeric-helpers]].

## Exact replay

```bash
bash tools/project_data_run.sh python3 - <<'DART_UNICODE_ORDER'
from pathlib import Path
Path(".linkedspec-data/scratch/dart120-order-cases.json").write_text("[[\"ascii_sorted\",\"sorted([\\\"b\\\", \\\"a\\\"])\"],[\"bmp_sorted\",\"sorted([\\\"\\\", \\\"퟿\\\"])\"],[\"cross_sorted\",\"sorted([\\\"\\\", \\\"𐀀\\\"])\"],[\"cross_sorted_keys\",\"sorted_keys({\\\"\\\": 1, \\\"𐀀\\\": 2})\"],[\"cross_sorted_values\",\"sorted_values({\\\"\\\": 1, \\\"𐀀\\\": 2})\"],[\"cross_less\",\"if(str_lt(\\\"\\\", \\\"𐀀\\\"), 1, 0)\"],[\"cross_greater\",\"if(str_gt(\\\"\\\", \\\"𐀀\\\"), 1, 0)\"],[\"same_scalar_equal\",\"if(str_eq(\\\"𐀀\\\", \\\"𐀀\\\"), 1, 0)\"]]\n")
Path(".linkedspec-data/scratch/dart120-order-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases = jsonDecode(File('.linkedspec-data/scratch/dart120-order-cases.json').readAsStringSync()) as List;\n  for (final entry in cases) {\n    final expr = entry[1] as String;\n    final source = 'Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n';\n    final row = <String,Object?>{'case':entry[0],'expression':expr};\n    try {\n      final spec = parseSpec(source);\n      final ast = parseActionExpression(expr);\n      row['diagnostics'] = resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList();\n      for(final carrier in ['native','spec_json']) {\n        final result=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse('x');\n        row[carrier]={'value':result.value,'matched':result.matched,'cursor':result.cursorCodeUnit};\n      }\n    } catch (error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart120-order-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1)->utf8(1);\nopen my $fh, '<', '.linkedspec-data/scratch/dart120-order-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nmy $cases=$J->decode($raw);\nfor my $item (@$cases) {\n  my ($name,$expr)=@$item;\n  my $source=\"Top::\\n -> Done { return($expr) }\\n\\nDone:\\n /x/\\n\";\n  my $row={case=>$name,expression=>$expr};\n  my %ctx;\n  eval {\n    $row->{lowering}=LinkedSpec::call_spec_handler_subst('Top',\"return($expr)\");\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out, '>:encoding(UTF-8)', \".linkedspec-data/scratch/dart120-order-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $input='x';$row->{value}=$parser->(\\$input);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_UNICODE_ORDER
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart120-order-probe.dart > .linkedspec-data/scratch/dart120-order-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart120-order-probe.pl > .linkedspec-data/scratch/dart120-order-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_UNICODE_ORDER_VERIFY'
from pathlib import Path
import json
cases=json.loads(Path('.linkedspec-data/scratch/dart120-order-cases.json').read_text())
dart=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-order-dart.log').read_text().splitlines()]
perl=[json.loads(x) for x in Path('.linkedspec-data/scratch/dart120-order-perl.log').read_text().splitlines()]
low='\ue000';high='\U00010000'
dvalues=[['a','b'],['\ud7ff',low],[high,low],[high,low],[2,1],0,1,1]
pvalues=[['a','b'],['\ud7ff',low],[low,high],[low,high],[1,2],1,0,1]
assert len(cases)==len(dart)==len(perl)==len(dvalues)==len(pvalues)==8
for (name,expr),d,p,dv,pv in zip(cases,dart,perl,dvalues,pvalues):
    assert set(d)=={'case','expression','diagnostics','native','spec_json'},d
    assert d['case']==p['case']==name and d['expression']==p['expression']==expr
    assert d['diagnostics']==[]
    assert d['native']==d['spec_json']=={'value':dv,'matched':True,'cursor':1},d
    assert set(p)=={'case','expression','lowering','value','context_error'},p
    assert p['value']==pv and p['context_error'] is None,p
    emitted=Path(f'.linkedspec-data/scratch/dart120-order-{name}.pl').read_text()
    assert p['lowering'] in emitted,name
assert ord(low)<ord(high)
assert low.encode('utf-16-be')>high.encode('utf-16-be')
print('PASS eight exact Dart native/reconstructed and Perl facade/source Unicode controls: five differences, three agreements')
DART_UNICODE_ORDER_VERIFY
```
