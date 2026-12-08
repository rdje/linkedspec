---
id: dart-semantic-indexed-edge-correlation-gaps
title: Dart semantic edge correlation uses typed selector ownership
answers:
  - "why does Dart semantic index reject a grouped shared selector"
  - "can arrow text inside a regex break Dart semantic index construction"
  - "why does Dart semantic static correlation reject valid indexed edges"
  - "which task owns Dart regex-arrow selector correlation"
  - "does Dart reproduce the grouped semantic source correlation gap"
  - "how does Dart publish a named selector's resolved regex slot"
  - "how does Dart correlate filtered compiled matchers to public regex slots"
  - "how does Dart preserve each matcher on a shared line in semantic queries"
  - "why does a Dart named matcher after an action block look like an invalid slot name"
date: 2026-11-25
status: numeric and named selectors pass focused checks; wider grouped and carrier verification remains owned
tags: [dart, semantic-introspection, source-correlation, grouped-edges, regex, selectors, startup-reading]
evidence: "DART-STARTUP-READING.1.33 reads semantic_static_projection.dart 382-1664, sha256.dart 1-162 and source_emitter.dart 1-55 from clean 802582d27453e1e27c729c50c18bd5d19b3127cf. Eight public native index/compiled/runtime controls establish four construction failures and four successful controls. Existing startup .70 owns grouped selectors; Dart .2.22 and two children own regex-arrow correlation."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/semantic_edge_selector_source_test.dart test/semantic_index_static_graph_test.dart test/semantic_index_source_foundation_test.dart test/semantic_index_compilation_foundation_test.dart test/semantic_index_call_projection_test.dart test/semantic_index_query_kernel_test.dart test/semantic_call_source_boundary_test.dart; historical recipes below describe the original failing baseline"
---

## December 8 named matchers following blocks

The loose named declaration pattern could capture an action or lifecycle
block before its real name. Native parser ownership now gives recognized
body members the complete block before attempting the invalid-name fallback.
Valid names such as `I` still resolve and malformed names report their
declaration diagnostic. See [[julia-semantic-authored-selector-gap]] for
the paired Julia/Dart controls and the independent Julia semantic limitation.

## December 8 grouped matcher source ranges

At `7d0aacd70`, `Child:OR /a/ /b/` emits `Child[1]` on `b`.
The semantic scanner retains only the first matcher on each physical line.
When a different matcher on the line anchors a cross-rule action, its
whole-line filter can also remove the standalone matchers.

The staged grammar parser provides optional scalar columns from its real
token consumption. The semantic graph joins each grouped declaration to its
typed compiled occurrence and maps those columns to original UTF-8 bytes.
Scalar columns survive masking of supplementary Unicode inside function
definitions. Occurrence identity distinguishes duplicate literals and ignores
regex-shaped action operands. Indexed relations and observations cite the
same published token. A singleton retains its full member excerpt.
`Dart projects exact grouped matcher sources` checks text and UTF-8
constructors, raw compiler positions, native selection and exact sources.

## December 8 filtered compiled positions

At `a91227a54`, a cross-rule parent matcher `/x/ -> Other[0]` occupies
compiled position zero. The static projector filters it out before comparing
the retained `/y/` to compiled position zero, which prevents construction.
The compiled metadata records original matcher lines and positions. The
projector now joins by line, checks the pattern, and maps each retained
compiled position to its dense public slot ID. Static and observed relations
use the same private mapping. A selection of `/x/` still reports rule dispatch
and its slot event is rejected. A caller-supplied dense ordinal cannot select
the wrong slot. The `Dart correlates filtered matcher positions` tests replay
numeric, named, and omitted-target cases through native runs and queries.
Same-line matcher spans remain owned by `.2.16.8.5.7`.

## December 8 Dart named selector projection

At `5375c7848`, `Child[second]` can run and emit `Child[1]` while the
public constructor rejects the action-edge identity. Named position zero
instead appears direct. The scanner records only numeric selector indexes.
`.2.16.8.5.3` compares typed authored kinds and selector values, verifies
named identity against the compiled slot name, and publishes the resolved
index. A named self-selector retains its matcher.

The focused selector suite checks reordered, grouped, lexical-decoy and
self-target examples through execution and static/observed queries. The
wider grouped-parser and carrier checks remain with startup `.70` and
the existing Dart `.2.22.2` owner.

## November25 focused numeric-selector repair

DART-STARTUP-READING.2.22.1 replaces the whole-member substring search with
`EdgeTarget.selectorKind` and `index`, already retained by the grammar parser.
Each expanded target owns its numeric selector, including a shared final group
selector. Unindexed targets retain null source index even when matcher text
contains a bracketed decoy. Explicit numeric zero remains indexed. No additional
lexical scanner or compiled-index fallback is needed. The strict
`_requireSemanticActionEdgeIdentity` function is byte-identical to activation
78091187; compiled target label, cardinality and resolved index must still agree.
Member source mapping and the separate repaired call-source scanner are unchanged.

The authored `dart/test/semantic_edge_selector_source_test.dart` retains all eight
intake forms and adds escaped delimiters/classes, quoted and repeated decoys,
prefix labels, Unicode labels and multibyte input, repeated group targets,
direct/index-zero distinctions, separate mixed selectors and multiline CRLF.
The final unchanged21-test suite is RED14/healthy7 against activation source;
13 failures are constructor rejection and one is false `direct` provenance for
explicit index0. The repaired source passes all21. Every ordinary case independently
asserts parsed metadata, compiled target/index/block, normal runtime value and
public typed-query edge IDs, source form/target shape and exact original UTF-8
byte/line/scalar-column slices. The CRLF case checks its complete multiline source.
The test contains authored expectations, not captured output. Generated logs remain
ignored in repository-local storage.

Selected static/source/compilation/call/query and prior call-source suites add49
passing tests, for70 total. Fatal selected analysis, nonmutating format and the
neutral six-group/twenty-query/128-mutation oracle pass at unchanged rollout9/0
and admission6/0. Existing query-kernel privacy and exact response digests pass.
The normal Dart gate discovers this `_test.dart` file without registration changes.

This also repairs the Dart numeric grouped subset coordinated with startup70.1;
Perl/Rust/Lua implementations, full group admission70.3 and Dart supported-route,
UTF-8-constructor/raw-query/MCP closeout2.22.2 remain separate. Named-selector
resolution, malformed provenance and observation/emission are not newly verified.
No cross-backend parity or broad verification completion is inferred.

## Historical pre-repair intake


Eight public native controls separate compiled/runtime behavior from semantic
index construction. Every source compiles; every runtime value equals the
chosen input. Four semantic constructors nevertheless throw
`semantic_static_correlation_failed` at `project_static_semantics` with message
`Authored and compiled action-edge identities differ`. They produce no query
response. Four comparison constructors and their public typed queries succeed.

All sources declare Top plus ChildLong slots c/d, Other slots e/f and Child
slots a/b. Each action block is `{ return(match_text()) }`.

| Top action member(s) | Input and runtime value | Semantic index |
| --- | --- | --- |
| `-> ChildLong \| Child[1]` | `b` | Construction fails |
| `-> Other \| Child[1]` | `b` | Construction fails |
| Separate `-> ChildLong[1]` and `-> Child[1]` members | `b` | Two exact indexed edges |
| `/x/ -> Child[1]` | `x` | One exact indexed edge |
| `/-> Child/ -> Child[1]` | `-> Child` | Construction fails |
| `/-> Child[0]/ -> Child[1]` | `-> Child0` | Construction fails |
| `/-> Child[1]/ -> Child[1]` | `-> Child1` | One exact indexed edge |
| `/-> Child/ -> Child` | `-> Child` | One exact direct edge |

The two grouped forms compile to two block-bearing edges, both with selector 1.
The separate control preserves both indexed source members. The regex controls
compile one block-bearing Child edge with selector 1, except the direct control
with selector 0. Expected runtime inputs differ deliberately to exercise each
authored matcher. No inferred equivalence between those regexes is claimed.

`_scanSemanticMember` in `dart/lib/src/semantic/semantic_static_projection.dart`
1034 onward passes a whole member's text, target label and parsed index to
`_semanticExplicitTargetIndex` at 1219–1238. That helper takes the first arrow
substring, then the first target-name substring, and requires a bracket directly
after that occurrence. For shared-selector groups, the first target has no
adjacent bracket even though the parsed/compiled selector applies to both
targets. Both prefix and non-prefix controls therefore fail; prefix overlap
is not required to trigger this Dart failure.

For regex decoys, the same helper can select arrow/name text inside the
matcher instead of the actual target. An absent or mismatched decoy bracket
returns null. `_requireSemanticActionEdgeIdentity` at 888 onward then compares
compiled selector 1 with null's fallback 0 and rejects construction. This guard
detects disagreement; weakening it would hide the earlier correlation failure.
The same-index decoy happens to agree and is only a counter-control, not proof
of lexical correctness.

Existing `SESSION-STARTUP-READING.70.1/.70.3` now includes the Dart grouped
recurrence, alongside the different Perl/Rust evidence in
[[semantic-grouped-edge-source-correlation-gaps]]. Dart `.2.22.1/.2.22.2` owns
lexical target selection, recurrence and public closeout for regex-arrow cases,
coordinated with `.70` and [[dart-semantic-call-projection-counterexamples]]
without merging their distinct failures.

All 28 selected static/source/compilation/call/query tests and neutral
6-group/20-query/128-mutation checks pass, with rollout 9/0 and admission 6/0
unchanged. These eight controls exercise public native source construction,
typed query, separate compilation and runtime. They establish no fresh
raw-query, UTF-8-constructor, observation, emitted/reconstructed, other-backend
or MCP result. The complete source, input, compiled facts and response/error
are preserved by the recipe; independent assertions check source forms,
exact member text and actual UTF-8 span slices for successful queries.

No source repair or syntax change lands in the reading slice. Startup
prerequisites still gate implementation.

```bash
bash tools/project_data_run.sh python3 - <<'DART133_PROGRAM'
from pathlib import Path
Path('.linkedspec-data/scratch/dart133-correlation.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n final cases=<String,String>{\n  'group_prefix':'-> ChildLong | Child[1] { return(match_text()) }',\n  'group_other':'-> Other | Child[1] { return(match_text()) }',\n  'separate':'-> ChildLong[1] { return(match_text()) }\\n -> Child[1] { return(match_text()) }',\n  'regex_clean':'/x/ -> Child[1] { return(match_text()) }',\n  'regex_arrow':'/-> Child/ -> Child[1] { return(match_text()) }',\n  'regex_wrong_index':'/-> Child[0]/ -> Child[1] { return(match_text()) }',\n  'regex_same_index':'/-> Child[1]/ -> Child[1] { return(match_text()) }',\n  'regex_direct':'/-> Child/ -> Child { return(match_text()) }',\n };\n final results=<Map<String,Object?>>[];\n for(final entry in cases.entries){\n  final source='Top::\\n ${entry.value}\\n\\nChildLong::\\n /c/\\n /d/\\n\\nOther::\\n /e/\\n /f/\\n\\nChild::\\n /a/\\n /b/\\n';\n  final input=switch(entry.key){'regex_clean'=>'x','regex_arrow'||'regex_direct'=>'-> Child','regex_wrong_index'=>'-> Child0','regex_same_index'=>'-> Child1',_=>'b'};\n  final row=<String,Object?>{'case':entry.key,'source':source,'input':input};\n  try{\n   final compiled=compileSpec(parseSpec(source));\n   row['compiled_edges']=compiled.rulesByLabel['Top']!.actionEdges.map((e)=>{'targets':e.targets.map((t)=>t.label).toList(),'child_regex_index':e.childRegexIndex,'has_block':e.code!=null}).toList();\n   try{row['runtime']=LinkedSpecRuntimeEngine(compiled).parse(input).value;}\n   catch(e){row['runtime_error']='${e.runtimeType}: $e';}\n  }catch(e){row['compile_error']='${e.runtimeType}: $e';}\n  try{\n   final index=SemanticIndex.fromSource(source,options:const SemanticIndexOptions(logicalName:'dart133.spec',sourceDetailCeiling:SemanticSourceDetail.text));\n   final response=index.query(SemanticQuery(operation:SemanticQueryOperation.list,recordKinds:const ['edge'],source:const SemanticQuerySource(detail:SemanticSourceDetail.text)));\n   row['query']=response.toJson();\n  }catch(e){row['index_error']='${e.runtimeType}: $e';}\n  results.add(row);\n }\n print(jsonEncode(results));\n}\n")
DART133_PROGRAM
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart133-correlation.dart > .linkedspec-data/scratch/dart133-correlation.json 2> .linkedspec-data/scratch/dart133-correlation.stderr
```

```bash
bash tools/project_data_run.sh python3 - <<'DART133_VERIFY'
from pathlib import Path
import json
rows=json.loads(Path('.linkedspec-data/scratch/dart133-correlation.json').read_text())
assert len(rows)==8 and len({r['case'] for r in rows})==8
assert Path('.linkedspec-data/scratch/dart133-correlation.stderr').read_bytes()==b''
failed={'group_prefix','group_other','regex_arrow','regex_wrong_index'}
expected_inputs={'group_prefix':'b','group_other':'b','separate':'b','regex_clean':'x','regex_arrow':'-> Child','regex_wrong_index':'-> Child0','regex_same_index':'-> Child1','regex_direct':'-> Child'}
error='SemanticIndexError: semantic_static_correlation_failed at project_static_semantics: Authored and compiled action-edge identities differ'
for row in rows:
 name=row['case'];assert 'compile_error' not in row and 'runtime_error' not in row,name
 assert row['input']==row['runtime']==expected_inputs[name],name
 expected_targets={'group_prefix':['ChildLong','Child'],'group_other':['Other','Child'],'separate':['ChildLong','Child']}.get(name,['Child'])
 assert [e['targets'] for e in row['compiled_edges']]==[[t] for t in expected_targets],name
 assert all(e['has_block'] is True and e['child_regex_index']==(0 if name=='regex_direct' else 1) for e in row['compiled_edges']),name
 if name in failed:
  assert row['index_error']==error and 'query' not in row,name
  continue
 assert 'index_error' not in row,name
 q=row['query'];assert q['ok'] and q['diagnostics']==[] and q['relations']==[],name
 assert q['snapshot']['state']=='compiled' and q['snapshot']['has_execution'] is False,name
 assert q['page']=={'after_id':None,'next_after_id':None,'complete':True},name
 assert len(q['records'])==len(expected_targets),name
 assert [r['id'] for r in q['records']]==['edge:rule:Top:'+str(i) for i in range(len(expected_targets))],name
 members=row['source'].split('\n\n',1)[0].splitlines()[1:]
 assert [r['source']['excerpt'] for r in q['records']]==[m.strip() for m in members],name
 raw=row['source'].encode()
 for record in q['records']:
  assert record['facts']['source_form']==('direct' if name=='regex_direct' else 'indexed'),name
  assert record['facts']['has_block'] is True,name
  source=record['source'];span=source['span']
  assert raw[span['start_byte']:span['end_byte']].decode()==source['excerpt'],name
  assert source['logical_name']=='dart133.spec',name
print('PASS eight public native compiled/index/runtime controls: four construction failures, four successful controls')
print('Two grouped failures extend startup .70; two regex-arrow failures belong to Dart .2.22')
print('All eight runtime values equal their exact input; successful source forms, members and byte spans verified')
DART133_VERIFY
```


## Closed startup reading .1.33 — preserved November23

These three original fields are retained verbatim from clean 0a9cfa1e7d85b4d37ef2a950b964a834692d3e48.
Other metadata, baseline, scope, tier, selected checks and commit remain in the task tree.
This is source preservation for numeric2.12.1 task headroom, with no new runtime verification.

```text
  Comprehension: Static completion normalizes missing-target failures, joins authored rule/member/edge/lifecycle identity to compiled owners, emits canonical graph/source/decision evidence and extends call/staged/generated projection. Action-edge guards require compiled selector agreement; grouped or regex-decoy target substring scanning can lose the authored selector before that guard. Regex slots retain authored self/standalone ownership; lifecycle payload count/marker checks reject mismatched joins. Member ranges track delimiters/quotes/leading regex, while explicit target scanning searches whole-member arrow/name substrings. Typed return shapes retain literals, containers and codeblock signatures; rule shape prefers whole-rule E then known edge shape, wrapping repetition. IDs escape exact UTF-8 bytes before canonical rank/order sorting. Dependency-free SHA-256 pads exact bytes, expands 64 words and masks 32-bit rounds; existing vectors and graph source identity remain selected proof. Emitter prefix defines generated v2/format2, diagnostic callback identity wrapper and begins the semantic counterpart; completion belongs to .1.34.
  Findings: Eight public native compiled/index/runtime controls establish four semantic constructor failures while every source compiles and executes its expected input. Shared-selector groups with both prefix/non-prefix targets extend existing startup .70.1/.70.3; regex-arrow absent/mismatched selector decoys are owned by new .2.22 and two children. Four separate/clean/same-index/direct controls preserve correct query source forms and byte spans. The strict identity guard exposes the earlier source-correlation error; do not weaken it. All earlier .2.1-.2.21/startup findings remain intact. No raw-query, UTF-8-constructor, observed/emitted/reconstructed, other-backend or MCP reproduction is claimed.
  Verification: Physically read semantic_static_projection.dart 382-1664 through EOF in six complete untruncated outputs, sha256.dart 1-162 through EOF, and source_emitter.dart 1-55 in complete outputs: 1,500 fragments / 42,984 baseline-identical bytes with unchanged ordered digest. All 28 selected tests and neutral semantic six-group/twenty-query/128-mutation checks pass at unchanged rollout9/0/admission6/0. Both complete eight-case recipe blocks replay; independent assertions verify compiled target/index/block facts, exact constructor failures, all eight runtime values and successful query source forms/member text/UTF-8 spans. Full 115-path/169-range/55-child reconstruction, prior evidence retention, doctrines, both histories, Knowledge and rendered-book proof belong to this commit.
```

## Active task-pointer containment

The initial normal commit attempt rejected task-collection growth at the existing
12,582,912-byte cap. It was superseded with actual143 after that explicit failure;
its owned process residue census is empty. Only this active leaf's new narrative
was condensed, and this parent intake field was routed here verbatim from
78091187. All task Goal/Acceptance fields remain exact; no cap or history changed.
This correction unblocks the product slice; broader maintenance stays deferred.

```text
  Verification: .1.33 eight public native index/compiled/runtime controls establish two regex-arrow construction failures and two grouped-selector failures owned by startup .70, with four valid controls. All eight sources compile and execute to the exact selected input. The index rejects /-> Child/ and /-> Child[0]/ followed by real -> Child[1], because the static helper selects the first arrow/name substring and returns no explicit selector; its strict compiled identity guard then throws semantic_static_correlation_failed. No other-backend/MCP proof is claimed.
```
