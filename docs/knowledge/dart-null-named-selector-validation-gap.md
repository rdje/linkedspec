---
id: dart-null-named-selector-validation-gap
title: Dart named selector resolution rejects missing identities
answers:
  - "where is the exact Dart startup reading 1.35 record"
  - "why does Dart accept null as a named regex selector"
  - "can a reconstructed Dart named selector select an anonymous slot"
  - "does Dart selector validation check authored_selector type"
  - "which task owns null named selector validation"
  - "does Dart reject malformed selector provenance in SpecFile JSON"
  - "can Dart unchecked compilation invent a missing named regex slot"
  - "how does Dart preserve historical numeric and unindexed selector defaults"
date: 2026-11-25
status: focused native/JSON repair passing; broader carrier and cross-backend admission pending
tags: [dart, validation, regex-slots, reconstruction, provenance, defect]
evidence: DART-STARTUP-READING.1.35; spec_validator.dart 771-785/818-830; spec_ast.dart 770-797; compiled_spec.dart 1547-1566/1711-1729; ten public reconstructed controls; DART-STARTUP-READING.2.23
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/named_selector_identity_validation_test.dart test/spec_validator_test.dart test/inter_match_gap_capture_contract_test.dart test/duplicate_regex_slot_identity_contract_test.dart test/semantic_edge_selector_source_test.dart; original recipes below describe the historical pre-repair baseline"
---

## November25 focused name-identity repair

DART-STARTUP-READING.2.23.1 shares `resolveNamedRegexSlot` between source validation
and compilation. Before any lookup, it requires a string satisfying the existing
pinned Unicode identifier rule, excluding all-ASCII-digit names. Only a named
regex declaration with that exact identity can resolve it. Missing/malformed or
unknown names raise the existing `regex_slot_unknown_name / resolve_selector`
portable diagnostic with original source ID, owner, line, target and authored
value. No anonymous null ID can satisfy a missing name. The helper is internal
to the implementation modules; the public umbrella export remains unchanged.

Compilation with `validateSource: false` previously also fell back to slot0 for
any unresolved name. It now uses the same resolver and diagnostic: skipping
general source validation cannot manufacture a resolved name. Undefined target
rules retain their existing compiled structural-identity diagnostic. The public
`validateCompiledRegexSlotIdentities` function is byte-identical to activation
0e87d8c0e47bb93c3765323dd5033da23aaa8ce5.

The authored `dart/test/named_selector_identity_validation_test.dart` locks the
original ten configurations through native typed AST and actual JSON serialization/
reconstruction, and adds list/map/boolean values, whitespace, reserved digits,
case mismatch, exact composed/decomposed Unicode names, non-ASCII digit names,
stale named indices and historical omitted fields. The unchanged50 tests are
RED24/healthy26 before repair, GREEN50 afterward. Each rejection checks validation,
ordinary compilation and compilation without general source validation, with exact
portable diagnostics. Accepted controls check descriptor provenance, independent
expected target/slot indices, matching/nonmatching runtime values and unchanged
input JSON. The native and JSON routes are distinct; no physical `.spec` input
or generated proof payload is tracked.

Compatibility census preserves existing behavior rather than choosing new carrier
normalization: numeric and unindexed targets use their supplied index, including
legacy nonzero indices and omitted selector metadata. Their authored provenance is
retained, including the original numeric-null/unindexed-text cases. Named targets
follow exact identity even with a stale numeric index. These are bounded Dart
carrier compatibility controls, not permission for new malformed DSL syntax or a
portable promise about all historical schemas.

Selected validator, gap, duplicate-slot and previous numeric-source regressions
add38 passing tests, for88 total. Fatal selected analysis, nonmutating format,
neutral gap9/0/63 with public8/15/10/34 and duplicate identity7/0/59 pass. Existing
valid gap/identity consumer routes remain regression evidence; new malformed
emitted/generated/MCP, semantic-index and other-backend admission remains2.23.2-owned.
The separate Julia2.23.1 repair is still pending. No broad verification completion
or fresh cross-backend parity follows from this focused repair.

## Historical pre-repair intake


Reading `DART-STARTUP-READING.1.35` confirms that a reconstructed
`EdgeTarget` with `selector_kind: named` and `authored_selector: null` passes
validation and selects an anonymous regex declaration. A named selector must
identify a named declaration under [[inter-match-gap-executable-contract-plan]].
Anonymous declarations have a null slot ID; that absence is not a valid name.

The ten controls start with valid parsed source, JSON-round-trip the AST,
replace exactly one target's selector fields, then call public
`SpecFile.fromJson`, `validateSpec`, `compileSpec`, descriptor projection and
`LinkedSpecRuntimeEngine`. No physical .spec input is required.

| Case | Validation / compiled identity | Runtime on a / b |
| --- | --- | --- |
| named head | accepted, index 1 / head | null / b |
| numeric 1 | accepted, index 1 / head | null / b |
| unindexed | accepted, index 0 / anonymous | a / null |
| named null, anonymous first | **incorrectly accepted, index 0 / anonymous** | a / null |
| named null, anonymous second | **incorrectly accepted, index 1 / anonymous** | a / null |
| named null, all declarations named | rejected, regex_slot_unknown_name | not executed |
| named numeric 0 | rejected, regex_slot_unknown_name | not executed |
| named empty string | rejected, regex_slot_unknown_name | not executed |
| numeric null provenance, index 1 | accepted, index 1 / head | null / b |
| unindexed text provenance, index 0 | accepted, index 0 / anonymous | a / null |

This establishes **two malformed named acceptances**, three valid selectors
and three rejecting-name controls. The final two accepted provenance shapes
are separately inventoried for compatibility review: no additional wrong-slot
claim or newly chosen normalization policy follows from them. Descriptor
`meta.resolved_slot_edges` preserves their supplied kind/authored value; the
two null-name failures expose named/null provenance with a null target slot ID.

The causal chain is specific. `EdgeTarget.fromJson` retains the untyped
authored-selector value. The named branch in
`dart/lib/src/validation/spec_validator.dart:771` calls
`_regexSlotIndex` without requiring a name. Its equality at line 825 accepts
`null == null` for an anonymous declaration. Compilation's
`_resolveAuthoredTarget` at `dart/lib/src/compiler/compiled_spec.dart:1711`
repeats the same nullable equality and propagates the resolved index into the
action edge at lines 1547-1566. Moving the anonymous declaration from index 0
to 1 moves the erroneous selection with it; it is not a default-index fallback.
With no anonymous declaration, both public validation and compilation reject
the same null name as `regex_slot_unknown_name / resolve_selector`.

`DART-STARTUP-READING.2.23.1` owns the named identity guard and a census of
selector-kind/authored-selector/index consistency, including deliberate
historical carrier defaults. `.2.23.2` owns supported carrier recurrence and
public closeout. Valid named/numeric/unindexed behavior, exact Unicode names,
authored order and existing slot-identity guards must remain intact.

This probe establishes a public SpecFile reconstruction path, not an authored
.spec syntax failure. No fresh generated/emitted, semantic-index, MCP or
other-backend exposure is claimed. All 35 selected validator/action/root/gap/
duplicate-slot tests pass, including their existing emitted and primary roles;
the neutral gap contract remains 9/0/63 plus public8/15/10/34 and duplicate
identity remains 7/0/59. Passing these existing suites does not cover the new
malformed cases. Repairs remain gated by startup .3/.4/.5.

Run from the repository root using the existing repository-local scratch directory:

```bash
cat > .linkedspec-data/scratch/dart135-selector.dart <<'DART135_SELECTOR'
import 'dart:convert';
import '../../dart/lib/linkedspec_dart.dart';
void main() {
 const first='Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n /a/\n head=/b/\n';
 const second='Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n head=/b/\n /a/\n';
 const allNamed='Top::\n -> Child[head] { return(match_text()) }\n\nChild::\n tail=/a/\n head=/b/\n';
 final cases=<String,Map<String,Object?>>{
  'named_head':{'source':first,'kind':'named','authored':'head','index':0},
  'numeric_one':{'source':first,'kind':'numeric','authored':1,'index':1},
  'unindexed':{'source':first,'kind':'unindexed','authored':null,'index':0},
  'named_null_first':{'source':first,'kind':'named','authored':null,'index':0},
  'named_null_second':{'source':second,'kind':'named','authored':null,'index':0},
  'named_null_all_named':{'source':allNamed,'kind':'named','authored':null,'index':0},
  'named_number':{'source':first,'kind':'named','authored':0,'index':0},
  'named_empty':{'source':first,'kind':'named','authored':'','index':0},
  'numeric_null':{'source':first,'kind':'numeric','authored':null,'index':1},
  'unindexed_text':{'source':first,'kind':'unindexed','authored':'head','index':0},
 };
 Map<String,Object?> error(Object e)=>{'type':e.runtimeType.toString(),'message':e.toString(),
  if(e is SpecValidationException)'diagnostic':e.diagnostic?.toJson()};
 final rows=<Map<String,Object?>>[];
 for(final entry in cases.entries){
  final config=entry.value;
  final json=jsonDecode(jsonEncode(parseSpec(config['source'] as String).toJson())) as Map<String,dynamic>;
  int changed=0;
  void visit(Object? value){
   if(value is Map){
    if(value.containsKey('selector_kind') && value['label']=='Child'){
     value['selector_kind']=config['kind'];value['authored_selector']=config['authored'];
     value['index']=config['index'];changed++;
    }else{for(final v in value.values){visit(v);}}
   }else if(value is List){for(final v in value){visit(v);}}
  }
  visit(json);
  if(changed!=1){throw StateError('Expected one selector, got $changed');}
  final row=<String,Object?>{'case':entry.key,'config':config,'reconstructed_json':json};
  try{
   final spec=SpecFile.fromJson(json);row['reconstructed']=true;
   try{validateSpec(spec);row['validated']=true;}
   catch(e){row['validation_error']=error(e);}
   try{
    final compiled=compileSpec(spec);
    row['compiled_index']=compiled.rulesByLabel['Top']!.actionEdges.single.childRegexIndex;
    row['resolved_slots']=(compiled.rulesByLabel['Top']!.toDescriptorRuleJson()['meta'] as Map)['resolved_slot_edges'];
    row['a']=LinkedSpecRuntimeEngine(compiled).parse('a').value;
    row['b']=LinkedSpecRuntimeEngine(compiled).parse('b').value;
   }catch(e){row['compile_or_runtime_error']=error(e);}
  }catch(e){row['reconstruction_error']=error(e);}
  rows.add(row);
 }
 print(jsonEncode(rows));
}
DART135_SELECTOR
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart135-selector.dart \
  > .linkedspec-data/scratch/dart135-selector.json \
  2> .linkedspec-data/scratch/dart135-selector.stderr
```

Then independently verify every result:

```bash
bash tools/project_data_run.sh python3 - <<'DART135_VERIFY'
from pathlib import Path
import json
rows=json.loads(Path('.linkedspec-data/scratch/dart135-selector.json').read_text())
assert Path('.linkedspec-data/scratch/dart135-selector.stderr').stat().st_size==0
expected={
 'named_head':(1,'head',None,'b'),
 'numeric_one':(1,'head',None,'b'),
 'unindexed':(0,None,'a',None),
 'named_null_first':(0,None,'a',None),
 'named_null_second':(1,None,'a',None),
 'numeric_null':(1,'head',None,'b'),
 'unindexed_text':(0,None,'a',None),
}
rejected={'named_null_all_named':None,'named_number':0,'named_empty':''}
assert len(rows)==10 and {r['case'] for r in rows}==set(expected)|set(rejected)
for row in rows:
 name=row['case'];config=row['config']
 assert row['reconstructed'] is True
 targets=[]
 def visit(value):
  if isinstance(value,dict):
   if 'selector_kind' in value and value.get('label')=='Child':targets.append(value)
   for v in value.values():visit(v)
  elif isinstance(value,list):
   for v in value:visit(v)
 visit(row['reconstructed_json'])
 assert targets==[{'label':'Child','index':config['index'],'selector_kind':config['kind'],'authored_selector':config['authored']}],name
 if name in rejected:
  assert 'validated' not in row and 'compiled_index' not in row
  for key in ['validation_error','compile_or_runtime_error']:
   err=row[key];diag=err['diagnostic']
   assert err['type']=='SpecValidationException'
   assert diag['code']=='regex_slot_unknown_name' and diag['stage']=='resolve_selector'
   assert diag['fields']=={'authored_selector':rejected[name],'line':2,'rule_label':'Top','source_id':'inline','target_rule':'Child'}
 else:
  index,slot,a,b=expected[name]
  assert row['validated'] is True and not any(k.endswith('_error') for k in row),name
  assert (row['compiled_index'],row['a'],row['b'])==(index,a,b),name
  assert row['resolved_slots']==[{'selector_kind':config['kind'],'authored_selector':config['authored'],'target_rule':'Child','regex_index':index,'target_slot_id':slot}],name
by={r['case']:r for r in rows}
assert by['named_null_first']['config']['source']==by['named_head']['config']['source']
assert '\n /a/\n head=/b/\n' in by['named_null_first']['config']['source']
assert '\n head=/b/\n /a/\n' in by['named_null_second']['config']['source']
assert '\n tail=/a/\n head=/b/\n' in by['named_null_all_named']['config']['source']
print('PASS ten reconstructed selector controls: two null-name wrong-slot acceptances, three valid selectors, three rejecting names, two accepted provenance census inputs')
DART135_VERIFY
```

Related: [[dart-frontend-validation]], [[dart-duplicate-regex-slot-identity-admission]],
[[inter-match-gap-executable-contract-plan]], [[dart-semantic-indexed-edge-correlation-gaps]].

## September 11 — independent Julia counterpart evidence

Julia .1.33 reproduces the same ten selector configurations through Julia public
JSON reconstruction/validation/compilation/descriptor/runtime APIs. Its two
named/null inputs also resolve anonymous indices0/1; eight comparisons retain
their separate validity/provenance census roles. Julia .2.23.1/.2 owns repair and
recurrence, coordinated with this existing Dart owner. This is fresh Julia96
assertion evidence, not a fresh Dart run: see
[[julia-null-selector-and-identifier-validation-gaps]].


## Closed startup reading .1.35 — preserved November23

Three original fields from clean 8bf09cc990dff37c40fff28a0be7db3f95b862d3 are retained verbatim. Scope,
contracts, baseline and commit remain in the task tree. This releases only the
headroom needed by lexical runtime2.13.2; no fresh selector proof is claimed.

```text
  Comprehension: Validation tail keeps quoted brace-depth scanning, bare/action/blind ownership diagnostics, grouped shared-block requirements, directive uniqueness and legacy-marker conflicts, loop/seek/action eligibility, same-line adjacency exclusion, named/numeric/unindexed target resolution, lightweight escaped/class/parenthesis regex checks and authored-edge-only strict-unused analysis. Entry selection and markers grant no strict exemption. Package inputs retain SDK >=3.9.0 <4.0.0, no production dependencies, one direct test development dependency and 47 hosted locked packages. Action parser tests cover value-drop statements, literals and nested access, typed assignments, fluent/trailing contextual blocks, quoted delimiters, structured controls and explicit Raw fallback. Contract tests cover canonical numeric/helper mappings, structural writes, unknown/Raw diagnostics, reserved built-in collisions, gap-family membership and exact-arity user calls before fallback; the helper tail continues in .1.36.
  Findings: Ten public SpecFile-JSON reconstruction/validation/compiled/descriptor/runtime controls confirm two malformed named/null acceptances selecting anonymous /a/ at index 0 or 1. Three valid selectors and three rejecting-name controls bound the defect. Numeric-null and unindexed-text provenance are separately accepted census inputs, not additional wrong-slot claims. Nullable equality in validation and compilation confuses missing names with anonymous slot IDs. New .2.23 plus two repair children own the required name guard, compatible carrier census and recurrence; all earlier Dart/startup owners remain intact.
  Verification: Physically read validator 356-1072 through EOF in three complete 239-line outputs, lock 1-381 through EOF in two outputs, manifest 1-10 and action-parser tests 1-189 through EOF, then action-contract tests 1-203: 1,500 fragments / 44,700 baseline-identical bytes with unchanged ordered digest. All 35 selected tests pass, including existing independently emitted/primary gap and duplicate-slot roles. Neutral gap passes 9/0/63 plus public8/15/10/34; duplicate identity passes 7/0/59. Both complete tracked reproduction blocks replay; independent assertions check every reconstructed selector, diagnostic, resolved descriptor and runtime value. This defect proof does not newly cover authored syntax, emitted/generated, semantic-index/MCP or other backends. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
```

## Active parent intake — preserved November25

These two fields are retained verbatim from clean 0e87d8c0e47bb93c3765323dd5033da23aaa8ce5.
Only active-parent pointer capacity is released for2.23.1; no contract or cap changes.

```text
  Evidence: docs/knowledge/dart-null-named-selector-validation-gap.md retains ten public SpecFile-JSON reconstruction/validation/compiled/runtime controls. Two null named selectors bind the first anonymous declaration at index 0 or 1 and execute /a/; valid head selects /b/. Three valid selectors and three rejecting malformed-name controls bound the failure. Numeric-null and unindexed-text provenance are separately accepted census inputs, not additional wrong-slot claims.
  Additional evidence: Julia .1.33 independently reproduces the same ten configurations with96 assertions. JULIA-STARTUP-READING.2.23.1/.2 owns its null-name repair and supported-carrier recurrence; existing Dart evidence remains unchanged and no fresh Dart run is claimed. See docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.
```
