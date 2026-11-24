---
id: dart-semantic-call-projection-counterexamples
title: Dart semantic array omission and repaired matcher call-source correlation
answers:
  - "does Dart semantic query omit calls inside array expressions"
  - "why does Dart semantic query give an array binding no source"
  - "can Dart semantic call source point into a regex matcher"
  - "does Dart reproduce the Perl Rust semantic false arity acceptance"
  - "does Dart reuse semantic binding ids after repeated assignments"
  - "which task fixes Dart semantic regex call source correlation"
date: 2026-09-10
status: matcher source repair focused passing November24; array omission and broader admission remain owned
tags: [dart, semantic-introspection, calls, source-correlation, arrays, regex, startup-reading]
evidence: "DART-STARTUP-READING.1.30 reads semantic_call_projection.dart 348-1448 through EOF and semantic_index.dart 1-399 at clean b80acc01545fa62662e3494f040b7b29f8ca4c00; nine public-query/typed-action/runtime controls confirm two defective cases and seven valid/arity-rejection controls. Array repair belongs to SESSION-STARTUP-READING.67.2-.67.4; regex correlation belongs to DART-STARTUP-READING.2.20 and two children."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/semantic_call_source_boundary_test.dart test/semantic_index_call_projection_test.dart test/semantic_index_query_kernel_test.dart; historical baseline program and pre-repair assertions below retain the original9 evidence"
---

## November24 focused matcher-source repair

DART-STARTUP-READING.2.20.1 uses the parsed same-line regex element's exact
slash literal to bound each compiled typed action owner's call lookup. It validates
that literal at the first delimiter in the original member source before excluding
its prefix. Rule labels/modes and named-slot declarations cannot contain a slash. This covers
named slots and identical matcher/action call text without searching for a helper
spelling or assuming that normalized ActionIR offsets equal physical source offsets.
Function traversal, call preorder, source map conversion and query redaction remain
with their existing owners. A matcher on a separate line is outside the action
owner range and needs no exclusion.

`dart/test/semantic_call_source_boundary_test.dart` retains21 authored tests:
plain/same-name/identical-text matchers, escaped slashes and parentheses, classes,
Unicode, named and separate-line slots, nested/repeated calls, quoted decoys,
multiline CRLF and four source ceilings. Independent expected positions derive from
the authored action body, then check UTF-8 byte slices and scalar line/columns.
Original17 move12 RED/5 healthy controls to GREEN. A pre-landing inline-header
probe caught an overstrict initial prefix guard. The invalid normal22023 was
stopped with actual143 and no owned process residue before HEAD changed. Four
additional inline controls (ordinary, compact, named-slot spacing, Unicode/mode)
fail against that guard while the original17 stay GREEN. The corrected parsed
literal boundary passes unchanged expanded21. Existing call projection4 and
query kernel6 yield31 selected; the latter retains19 static digests and26 malformed
boundaries. Selected fatal analysis and nonmutating format pass.

The original9 public-query/typed-action/runtime program below was extracted unchanged
from clean e5cf92acaa9b62ecf0ac27fbb5711091f893e031 into ignored repository-local
storage and rerun. Its complete rows match the pre-repair baseline except exactly
the regex case's call and binding source references: bytes44–51/`trim(x)` become
bytes70–81/`trim(" x ")`. Every visible excerpt equals its original UTF-8 source
slice. Runtime results, both arity rejections, nested/repeated/string controls and
the separate array omission are unchanged. These are deterministic focused checks,
not fresh MCP/other-backend or canonical admission;2.20.2 owns that recurrence.
No generated probe output is version controlled.

## Historical pre-repair intake and reproducer

The following observations and verifier describe the original defective baseline.
Use the current regression test above for the repaired matcher behavior; the array
omission remains owned by SESSION-STARTUP-READING.67.2–.4.

The public `SemanticIndex.fromSource` / `queryNeutral` route returns compiled, successful,
diagnostic-free responses for seven cases. Separate typed compilation and runtime execution
establish which calls actually exist and execute; semantic queries themselves do not execute
targets. Two wrong-arity cases reject during semantic construction and separately at runtime.
The caller chooses logical name `dart130.spec` and text detail; no physical input spec is required.

| Case | Public semantic result | Independent typed/runtime result |
| --- | --- | --- |
| `normalize()` | Constructor correlation error for unresolved typed contracts | Invalid contracts; runtime rejects zero arguments |
| `normalize(" x ")` | Exact one-argument acceptance | Valid; returns `"x"` |
| `normalize(" x ", " y ")` | Constructor correlation error for unresolved typed contracts | Invalid contracts; runtime rejects two arguments |
| `trim(" x ")` | trim and return, exact call/RHS source | Valid; returns `"x"` |
| `[trim(" x ")]` | Only return; binding source null | Array ActionIR contains trim; returns `["x"]` |
| `trim(trim(" x "))` | Both trim calls plus return, exact distinct ranges | Valid; returns `"x"` |
| Four same-name assignments | Binding suffixes 0,1,2,3 and distinct source excerpts | Valid; returns `"3"` |
| Matcher `/trim(x)/` before action `trim(" x ")` | Call and binding cite `trim(x)` at bytes 44–51 | Typed RHS is `trim(" x ")` at bytes 70–81; returns `"x"` |
| `trim("trim(x)")` | String content creates no extra call; exact outer source | Valid; returns `"trim(x)"` |

The exact sources and request are embedded below. An unused function deliberately bypasses
the separate [[semantic-rule-calls-empty-function-gate]]. None of the successful cases has
semantic execution records. The direct runtime is a separate verification operation.

The array cause is `emitExpressionCalls` in
`dart/lib/src/semantic/semantic_call_projection.dart` 405–425: it unwraps scalar assignment,
then returns for every non-call node, including the typed array. Binding source at 349–359
depends on an emitted RHS call, so the omitted child also leaves the binding source null.
This extends [[semantic-call-signature-and-container-projection-gaps]] under startup .67.2.

The regex cause is distinct. Rule cursors receive the entire authored edge at 249–253.
The scanner at 1282–1339 skips quoted strings but has no regex boundary handling, and the
name cursor at 52–59 selects the first matching name. A call-shaped substring inside the
matcher therefore supplies the range for the real ActionIR call. That wrong range is then
registered for both call and binding. Repair .2.20.1 owns typed/lexical source correlation;
.2.20.2 owns independent recurrence, supported-carrier/MCP census and public closeout.

The neighboring counterexamples are controls, not assumed parity failures. The Dart registry
`resolveCall` in `dart/lib/src/action/function_registry.dart` 130–161 tests accepted arity;
the action-owner projection at 973–978 rejects invalid contracts before building call
acceptance records. The zero/two controls therefore do not reproduce the earlier Perl/Rust
false acceptance. Dart's separate `_bindingCounts` map at call projector 334–340 advances
each occurrence, and the four-assignment control does not reproduce
[[rust-semantic-repeated-binding-identity-gap]]. The shape/traversal and generated/staged
surface remains bounded; these controls do not prove all composite nodes or callable kinds.

All 28 selected Dart tests pass. Fresh neutral semantic checks still pass six fixture groups,
twenty queries and 128 rejected mutations, at rollout 9/0 and admission 6/0. Those finite
fixtures do not cover the two counterexamples. No source repair, fresh other-backend result,
emitted/reconstructed carrier result or MCP reproduction is claimed.

The reproduction uses project-local storage and the actual public staged parser for the
separate typed/runtime control. It creates no input `.spec` on disk.

```bash
bash tools/project_data_run.sh python3 - <<'DART130_PROGRAM'
from pathlib import Path
Path('.linkedspec-data/scratch/dart130-calls.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/linkedspec_dart.dart';\n\nvoid main() {\n  const unused = 'fn unused(value) { return(value) }\\n\\n';\n  const normal = 'fn normalize(value) { return(trim(value)) }\\n\\n';\n  String edge(String rhs, {String matcher = 'x'}) =>\n      'Top::\\n /$matcher/ -> Top { value = $rhs; return(value) }\\n';\n  final cases = <String, String>{\n    'arity_zero': normal + edge('normalize()'),\n    'arity_one': normal + edge('normalize(\" x \")'),\n    'arity_two': normal + edge('normalize(\" x \", \" y \")'),\n    'direct': unused + edge('trim(\" x \")'),\n    'array': unused + edge('[trim(\" x \")]'),\n    'nested': unused + edge('trim(trim(\" x \"))'),\n    'repeated_four': unused + 'Top::\\n /x/ -> Top { value = trim(\" 0 \"); value = trim(\" 1 \"); value = trim(\" 2 \"); value = trim(\" 3 \"); return(value) }\\n',\n    'regex_decoy': unused + edge('trim(\" x \")', matcher: 'trim(x)'),\n    'string_decoy': unused + edge('trim(\"trim(x)\")'),\n  };\n  final request = <String,Object?>{\n    'contract': 'linkedspec-semantic-query-v1',\n    'operation': 'list',\n    'subjects': <Object?>[],\n    'record_kinds': <Object?>[],\n    'relation_kinds': <Object?>[],\n    'direction': 'outgoing',\n    'page': {'after_id': null, 'limit': 100},\n    'budget': {'max_records': 1000, 'max_relations': 2000, 'max_depth': 4},\n    'source': {'detail':'text','include_content_digest':false},\n  };\n  final rows = <Map<String,Object?>>[];\n  for(final entry in cases.entries) {\n    try {\n      final index = SemanticIndex.fromSource(entry.value, options: const SemanticIndexOptions(logicalName:'dart130.spec',sourceDetailCeiling:SemanticSourceDetail.text));\n      rows.add({'case':entry.key,'source':entry.value,'response':index.queryNeutral(request).toJson()});\n    } catch(error) {\n      rows.add({'case':entry.key,'source':entry.value,'error_type':error.runtimeType.toString(),'error':error.toString()});\n    }\n  }\n  for (final row in rows) {\n    try {\n      final compiled = compileSpec(parseSpecWithStagedUserFunctionDefinitions(row['source']! as String));\n      final payload = compiled.rulesByLabel['Top']!.actionEdges.single.actionPayload!;\n      row['typed_action'] = payload.actionAst.toJson();\n      row['contracts_ok'] = payload.contracts.ok;\n      final input = row['case'] == 'regex_decoy' ? 'trimx' : 'x';\n      row['runtime_value'] = LinkedSpecRuntimeEngine(compiled).parse(input).value;\n    } catch(error) {\n      row['runtime_error_type'] = error.runtimeType.toString();\n      row['runtime_error'] = error.toString();\n    }\n  }\n  print(jsonEncode(rows));\n}\n")
DART130_PROGRAM
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart130-calls.dart > .linkedspec-data/scratch/dart130-calls.json 2> .linkedspec-data/scratch/dart130-calls.stderr
```

```bash
bash tools/project_data_run.sh python3 - <<'DART130_VERIFY'
from pathlib import Path
import json
rows=json.loads(Path('.linkedspec-data/scratch/dart130-calls.json').read_text())
assert len(rows)==9 and len({r['case'] for r in rows})==9
assert Path('.linkedspec-data/scratch/dart130-calls.stderr').read_bytes()==b''
cases={r['case']:r for r in rows}
expected={
 'arity_one':(['normalize','return'],'x'),
 'direct':(['trim','return'],'x'),
 'array':(['return'],['x']),
 'nested':(['trim','trim','return'],'x'),
 'repeated_four':(['trim','trim','trim','trim','return'],'3'),
 'regex_decoy':(['trim','return'],'x'),
 'string_decoy':(['trim','return'],'trim(x)'),
}
def records(case,kind):
 return [r for r in cases[case]['response']['records'] if r['kind']==kind]
def edge_calls(case):
 return [r for r in records(case,'call') if r['owner_id']=='edge:rule:Top:0']
for name,(calls,value) in expected.items():
 row=cases[name];res=row['response']
 assert res['ok'] and res['snapshot']['state']=='compiled' and not res['snapshot']['has_execution']
 assert res['diagnostics']==[] and row['contracts_ok'] is True and row['runtime_value']==value,name
 assert 'error' not in row and 'runtime_error' not in row,name
 assert [r['name'] for r in edge_calls(name)]==calls,name
 ids=[r['id'] for r in res['records']];assert len(ids)==len(set(ids)),name
 source=row['source'].encode()
 for r in res['records']:
  ref=r['source']
  if ref is not None:
   span=ref['span'];assert source[span['start_byte']:span['end_byte']].decode()==ref['excerpt'],(name,r['id'])
for name,count in [('arity_zero',0),('arity_two',2)]:
 row=cases[name];assert 'response' not in row
 assert row['error_type']=='SemanticIndexError'
 assert row['error']=='semantic_call_correlation_failed at project_call_semantics: Compiled action owner has unresolved typed contracts'
 assert row['contracts_ok'] is False and row['runtime_error_type']=='RuntimeInterpreterException'
 assert row['runtime_error']==f"RuntimeInterpreterException: user function 'normalize' expects 1 argument(s), got {count} in rule Top"
signature=records('arity_one','function')[0]['facts']['signature']
assert signature['arity_min']==signature['arity_max']==1
accepted=[r for r in records('arity_one','explanation_step') if r['facts']['rule_code']=='call_signature_accepts']
assert len(accepted)==1 and 'one supplied string argument' in accepted[0]['facts']['summary']
rhs=cases['array']['typed_action']['statements'][0]['expr']['value']
assert rhs['kind']=='array_literal' and rhs['items'][0]['kind']=='call' and rhs['items'][0]['name']=='trim'
assert rhs['source']=='[trim(" x ")]'
assert records('array','binding')[0]['source'] is None
assert edge_calls('direct')[0]['source']['excerpt']=='trim(" x ")'
assert [r['source']['excerpt'] for r in edge_calls('nested')]==['trim(trim(" x "))','trim(" x ")','return(value)']
assert edge_calls('string_decoy')[0]['source']['excerpt']=='trim("trim(x)")'
bindings=records('repeated_four','binding')
assert [r['id'].rsplit(':',1)[1] for r in bindings]==['0','1','2','3']
assert [r['source']['excerpt'] for r in bindings]==[f'trim(" {n} ")' for n in range(4)]
decoy=cases['regex_decoy'];typed=decoy['typed_action']['statements'][0]['expr']['value']
assert typed['kind']=='call' and typed['name']=='trim' and typed['source']=='trim(" x ")'
actual=edge_calls('regex_decoy')[0]['source'];binding=records('regex_decoy','binding')[0]['source']
assert actual['excerpt']==binding['excerpt']=='trim(x)'
assert (actual['span']['start_byte'],actual['span']['end_byte'])==(44,51)
expected_start=decoy['source'].encode().index(typed['source'].encode())
assert expected_start==70 and expected_start!=actual['span']['start_byte']
assert decoy['source'].encode()[expected_start:expected_start+len(typed['source'].encode())].decode()==typed['source']
print('PASS nine public-query/typed-runtime controls: two defective cases, seven valid/arity-rejection controls')
print('Array: active typed trim -> runtime ["x"], query omits trim and binding source')
print('Regex: typed RHS bytes 70-81, query call/binding incorrectly cite matcher bytes 44-51')
print('No false arity acceptance or repeated-binding identity failure reproduced on these Dart routes')
DART130_VERIFY
```


## Exact historical startup1.29 narrative

Source: DART-STARTUP-READING.1.29 in clean 2119a1c9b; retained verbatim for product3.3 task capacity. No fresh historical replay is claimed.

  Comprehension: Complete upper mappings through U+1E943, merged Cased/Case_Ignorable ranges, binary-search membership and original-rune Final Sigma context. Lowercase sigma requires a preceding cased scalar and no following cased scalar after skipping case-ignorable characters; other mappings expand fixed sequences and preserve unmapped runes. Scaffold only names the package and existing 105-fixture/CLI status. Semantic projection merges typed function and rule definitions by authored UTF-8 start, correlates call occurrences monotonically inside bounded sources, seeds function parameter shapes, traverses function and edge ActionIR, and begins owner/name/occurrence binding construction. Its three explicit helper contracts and empty-function guard remain existing bounded behavior; traversal/binding completion belongs to .1.30.
  Findings: No new confirmed defect. The unchanged empty-function early return is already owned by SESSION-STARTUP-READING.22 and its three gated children; retain the dated zero-versus-five runtime evidence without claiming a fresh reproduction or broad call coverage from the finite fixtures. All Dart .2.1-.2.19 and earlier startup findings remain intact. No source or generated data changed.
  Verification: Physically read Unicode mapping 2690-3835 through EOF in four complete untruncated outputs, scaffold 1-7 through EOF, and semantic call projection 1-347 in two complete outputs: 1,500 fragments / 37,172 baseline-identical bytes with unchanged ordered digest. All eleven selected Dart tests pass: four exact call/staged/generated/Unicode/detachment tests, six static graph/privacy/failure/occurrence tests, and one casing test executing all twelve fixtures on direct/helper/receiver/array routes. Fresh neutral semantic checking passes six fixture groups, twenty exact queries and 128 rejected mutations; rollout 9/0 and admission 6/0 remain unchanged governance counts. Unicode regeneration/12 neutral fixtures remain .1.28/17341bbe proof by exact source identity; no other-backend fresh execution is claimed. Full coverage reconstruction, prior-record retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.


## Exact historical startup1.30 narrative

Source: DART-STARTUP-READING.1.30 in clean2119a1c9b; retained verbatim for constructor-contract2.11.1 task capacity. No fresh historical replay is claimed.

  Comprehension: Complete typed call/binding emission, accepted registry resolution, return-variable read relations, edge/rule shape propagation, function signature/source correlation, staged payload/job/result projection and selected generated-plan provenance. Staged body AST equality and contract checks are internal authority guards. Call traversal currently unwraps scalar assignment and calls but stops at array/composite nodes; source cursors scan the whole edge with string-only lexical skipping. Separate binding occurrence counters preserve repeated identity. The index prefix defines caller-selected source ceilings, immutable identity/span/snapshot/compilation/entry/generated-plan values, detached diagnostic fields, equality and hashing; constructor/source-map implementations remain for .1.31.
  Findings: Nine public Dart query/typed-action/runtime controls confirm array-call omission with null binding source under existing startup .67.2, and regex text supplying a real call/binding source under new .2.20/.2.20.1-.2.20.2. Seven valid/arity-rejection controls distinguish exact direct/nested/string/repeated sources and reject zero/two arguments; the earlier Perl/Rust false-acceptance and Rust repeated-ID failures are not reproduced on these Dart routes. All prior .2.1-.2.19/startup evidence and repair gates remain intact. No runtime repair or other-backend/MCP reproduction is claimed.
  Verification: Physically read semantic_call_projection.dart 348-1448 through EOF in five complete untruncated outputs and semantic_index.dart 1-399 in two complete outputs: 1,500 fragments / 43,400 baseline-identical bytes with unchanged ordered digest. All 28 selected Dart tests pass; neutral semantics passes six groups, twenty queries and 128 rejected mutations at unchanged rollout 9/0 / admission 6/0. The complete nine-case recipe cross-checks actual public responses against typed ActionIR, accepted contracts, exact source bytes and separate runtime results; array returns ["x"] with its active trim omitted, regex-decoy query cites bytes 44-51 instead of typed RHS 70-81. Seven controls pass. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.

## Verbatim closed2.20.1 narrative routing

  Verification: Original17 GREEN after12 RED/5 controls; inline extension4 RED/17 controls then unchanged21 GREEN; call4/query6 produce31 selected, fatal analysis/format PASS. Original9 complete public/typed/runtime rows match except two corrected regex call/binding source refs44–51→70–81; all excerpt byte slices exact. Named/separate-line slots, identical text, escapes/classes, Unicode/CRLF/order/privacy pass. Closed1.52 narratives retained verbatim with90 preservation controls; broader2.20.2 and array67.2 remain deferred.
  Regression: Inline header probe caught first prefix guard rejecting valid members. Own normal22023 stopped143/no residue/HEAD unchanged; exact candidate retained. Four controls failed before literal-boundary repair; original17 byte-preserved. Director hard-cap choice recorded for next2.17.1.2; no adoption here.
