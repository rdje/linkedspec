---
id: dart-mixed-control-value-block-gap
title: Dart mixed value controls preserve local returns and complete branch selection
answers:
  - "why do Dart eager control operands keep value block ownership"
  - "which task owns the Perl mixed control value lowering gaps"
  - "where is the exact Dart startup reading 1.17 record"
  - does Dart keep mixed marker and attached control returns block local
  - why does a Dart attached else inside a marker value branch get skipped
  - which task owns Dart mixed control value block execution
  - do reconstructed Dart specs preserve the mixed control return defect
  - "does Dart marker switch execute attached case bodies"
date: 2026-11-23
status: Dart2.9.1 implemented with focused checks; parent admission and Perl2.9.3 open
tags: [dart, runtime, controls, value-block, return, startup, defect]
evidence: "DART-STARTUP-READING.1.17; ten typed-AST/contract/native/SpecFile-JSON controls; interpreter.dart _executeValueStatementRange at 2337, generic expression fallback at 2397, action-control adapter at 2732 and structured-control dispatch at 3572; gated repair .2.9."
reverify: "cd dart && bash ../tools/run_dart_project_data.sh test test/mixed_value_control_test.dart test/attached_switch_body_test.dart; historical DART_MIXED_CONTROLS assertions below describe pre-repair output."
---

# Mixed control value-block execution

Current implementation and focused verification are recorded in the November23 sections below. The following September intake and its assertions are historical.

## September9 pre-repair intake

An expression-valued block must keep its return local and allow the surrounding rule to continue. In Dart, a marker-selected value range handles nested marker if/switch and immediate return calls explicitly, but sends an attached control
through the general expression evaluator. That evaluator enters the action
statement path, which raises the surrounding action's return signal.

The typed AST retains the attached control and its return body. For an attached if/else, the adapter constructs a one-statement list, so the sibling else is
unavailable to branch selection; the later else expression simply yields null.
This is execution drift, separate from the attached-switch body extraction defect
owned by .2.1. The same defect reproduces after SpecFile JSON reconstruction.

All controls compile and have empty action-contract diagnostic lists. They use:

~~~text
Top::
 /x/
 E {
   result = { BODY };
   return(array("continued", result))
 }
~~~

Input is x. Native and reconstructed outcomes agree in all ten cases, with matched=true and cursorCodeUnit=1:

| BODY structure | Current value |
| --- | --- |
| Direct return("local") | ["continued","local"] |
| Marker if with direct return | ["continued","local"] |
| Marker if with attached true if returning local | "local" — surrounding rule exits |
| Marker if with attached false if / else returning local | ["continued","tail"] — else skipped |
| Marker if with attached while returning local | "local" — surrounding rule exits |
| Marker if with attached switch case returning local | "local" — surrounding rule exits |
| Marker switch case with direct return | ["continued","local"] |
| Marker switch case with attached true if returning local | "local" — surrounding rule exits |
| Attached if with attached false if / else returning local | ["continued","local"] |
| Marker if with nested marker false if / else returning local | ["continued","local"] |

Every BODY ends with "tail" after its control, so premature exits and lost
selection are distinguishable from correct local return. Typed serialized AST
kind counts in the replay preserve evidence that the bodies and else exist;
counts traverse all serialized representations, not unique source nodes.

## Root cause and ownership

- In dart/lib/src/runtime/interpreter.dart, _executeValueStatementRange at 2337
  has marker handling and immediate local-return interception, then calls
  _evaluateExpression at 2397 with statementContext=true for other expressions.
- Structured controls reach _evaluateStructuredControlExpression at 2732
  through the expression cases at 3572. The if adapter passes only its current
  statement to _executeAttachedIfChainStatement; while/switch use the attached
  action executors directly.
- The action if executor at 1852 calls _executeActionBlock and turns a returned
  result into _ActionReturn at 1906. Attached while/switch likewise use the
  action return path. This is appropriate in an action, but not in the selected
  range of an expression-valued block.
- The value-aware alternatives _executeValueIfChainStatement (2210),
  _executeValueWhileStatement (2613) and _executeValueSwitchStatement (2648)
  preserve _ValueBlockFlow when reached from the full value-block dispatcher.

Pending DART-STARTUP-READING.2.9 owns one value-aware dispatch authority, mixed
nesting/branch coverage, local-versus-rule return separation and supported
carrier proof after startup .3/.4/.5. The 124 selected interpreter/ActionIR/
callable/binding/write/mutation tests pass, including their existing emitted
and CLI consumers, but do not establish the new mixed-control boundary.
No fresh generated, emitted or other-backend outcome is claimed for this probe.

## Reproduce

All inputs, logs and managed runtime data stay on the repository volume.

```sh
bash tools/project_data_run.sh python3 - <<'DART_MIXED_CONTROLS'
from pathlib import Path
Path('.linkedspec-data/scratch/dart117-control-probe.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/linkedspec_dart.dart';\n\nvoid main() {\n  final bodies = <String, String>{\n    'direct_return': 'return(\"local\"); \"tail\"',\n    'marker_if_return': 'if(true); return(\"local\"); endif(); \"tail\"',\n    'marker_if_attached_if': 'if(true); if(true) { return(\"local\") }; endif(); \"tail\"',\n    'marker_if_attached_else': 'if(true); if(false) { return(\"bad\") } else { return(\"local\") }; endif(); \"tail\"',\n    'marker_if_attached_while': 'if(true); while(true) { return(\"local\") }; endif(); \"tail\"',\n    'marker_if_attached_switch': 'if(true); switch(1) { case(1) { return(\"local\") } }; endif(); \"tail\"',\n    'marker_switch_return': 'switch(1); case(1); return(\"local\"); endcase(); endswitch(); \"tail\"',\n    'marker_switch_attached_if': 'switch(1); case(1); if(true) { return(\"local\") }; endcase(); endswitch(); \"tail\"',\n    'attached_if_attached_else': 'if(true) { if(false) { return(\"bad\") } else { return(\"local\") } }; \"tail\"',\n    'marker_if_nested_marker': 'if(true); if(false); return(\"bad\"); else(); return(\"local\"); endif(); endif(); \"tail\"',\n  };\n  for (final entry in bodies.entries) {\n    final action = 'result = { ${entry.value} }';\n    final ast = parseActionExpression(action);\n    final kinds = <String, int>{};\n    void visit(Object? value) {\n      if (value is Map) {\n        final kind = value['kind'];\n        if (kind is String) kinds.update(kind, (n) => n + 1, ifAbsent: () => 1);\n        for (final child in value.values) { visit(child); }\n      } else if (value is List) {\n        for (final child in value) { visit(child); }\n      }\n    }\n    visit(ast.toJson());\n    final row = <String, Object?>{\n      'case': entry.key,\n      'action': action,\n      'ast_kinds': kinds,\n      'diagnostics': resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList(),\n    };\n    final source = 'Top::\\n /x/\\n E { $action; return(array(\"continued\", result)) }\\n';\n    try {\n      final spec = parseSpec(source);\n      for (final carrier in ['native', 'spec_json']) {\n        final compiled = compileSpec(carrier == 'native' ? spec : SpecFile.fromJson(spec.toJson()));\n        final result = LinkedSpecRuntimeEngine(compiled).parse('x');\n        row[carrier] = {'value': result.value, 'matched': result.matched, 'cursor': result.cursorCodeUnit};\n      }\n    } catch (e) { row['error'] = e.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
DART_MIXED_CONTROLS
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart117-control-probe.dart > .linkedspec-data/scratch/dart117-control-probe.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_MIXED_CONTROLS_VERIFY'
from pathlib import Path
import json
rows=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart117-control-probe.log').read_text().splitlines()]
cases=['direct_return','marker_if_return','marker_if_attached_if','marker_if_attached_else','marker_if_attached_while','marker_if_attached_switch','marker_switch_return','marker_switch_attached_if','attached_if_attached_else','marker_if_nested_marker']
bodies=[
'return("local"); "tail"',
'if(true); return("local"); endif(); "tail"',
'if(true); if(true) { return("local") }; endif(); "tail"',
'if(true); if(false) { return("bad") } else { return("local") }; endif(); "tail"',
'if(true); while(true) { return("local") }; endif(); "tail"',
'if(true); switch(1) { case(1) { return("local") } }; endif(); "tail"',
'switch(1); case(1); return("local"); endcase(); endswitch(); "tail"',
'switch(1); case(1); if(true) { return("local") }; endcase(); endswitch(); "tail"',
'if(true) { if(false) { return("bad") } else { return("local") } }; "tail"',
'if(true); if(false); return("bad"); else(); return("local"); endif(); endif(); "tail"',
]
normal=['continued','local']
values=[normal,normal,'local',['continued','tail'],'local','local',normal,'local',normal,normal]
kinds=[
{'assign_scalar':1,'block_value':1,'action_block':1,'action_stmt':2,'call':1,'string':2},
{'assign_scalar':1,'block_value':1,'action_block':1,'action_stmt':4,'control_if':1,'boolean':2,'call':1,'string':2,'control_endif':1},
{'assign_scalar':1,'block_value':1,'action_block':2,'action_stmt':5,'control_if':2,'boolean':4,'call':1,'string':2,'control_endif':1},
{'assign_scalar':1,'block_value':1,'action_block':3,'action_stmt':7,'control_if':2,'boolean':4,'call':2,'string':3,'control_else':1,'control_endif':1},
{'assign_scalar':1,'block_value':1,'action_block':2,'action_stmt':5,'control_if':1,'boolean':4,'control_while':1,'call':1,'string':2,'control_endif':1},
{'assign_scalar':1,'block_value':1,'action_block':4,'action_stmt':7,'control_if':1,'boolean':2,'control_switch':1,'number':6,'control_case':2,'call':2,'string':3,'control_endif':1},
{'assign_scalar':1,'block_value':1,'action_block':1,'action_stmt':6,'control_switch':1,'number':4,'control_case':1,'call':1,'string':2,'control_endcase':1,'control_endswitch':1},
{'assign_scalar':1,'block_value':1,'action_block':2,'action_stmt':7,'control_switch':1,'number':4,'control_case':1,'control_if':1,'boolean':2,'call':1,'string':2,'control_endcase':1,'control_endswitch':1},
{'assign_scalar':1,'block_value':1,'action_block':4,'action_stmt':6,'control_if':2,'boolean':4,'call':2,'string':3,'control_else':1},
{'assign_scalar':1,'block_value':1,'action_block':1,'action_stmt':8,'control_if':2,'boolean':4,'call':2,'string':3,'control_else':1,'control_endif':2},
]
assert len(rows)==len(cases)==len(bodies)==len(values)==len(kinds)==10
for row,name,body,value,counts in zip(rows,cases,bodies,values,kinds):
    result={'value':value,'matched':True,'cursor':1}
    expected={'case':name,'action':'result = { '+body+' }','ast_kinds':counts,'diagnostics':[],'native':result,'spec_json':result}
    assert row==expected,(name,row,expected)
print('PASS ten exact typed-AST/contract/native/SpecFile-JSON controls; four escaping returns and one skipped else remain open')
DART_MIXED_CONTROLS_VERIFY
```

Related: [[dart-runtime-value-control-tree-helpers]],
[[dart-marker-switch-chain-selection]], [[terse-expression-valued-block-early-return]],
[[dart-attached-switch-body-omission]].

## November20 marker-outer attached-case follow-up

DART-STARTUP-READING.2.1.2 confirms a separate existing marker-family selection
defect while reviewing nested-carrier boundaries. This source should return7;
normal parse/compile/runtime instead returns9:

```dart
const source = 'Top:: /x/ E { result = 0; switch(1); '
    'case(1) { result = 7 }; default; result = 9; endswitch(); return(result) }';
final compiled = compileSpec(parseSpec(source));
print(LinkedSpecRuntimeEngine(compiled).execute('x').value);
```

Replay from a Dart script in ignored repository-local scratch, importing
`../../dart/lib/linkedspec_dart.dart`, with `bash tools/run_dart_project_data.sh run`.
`_selectMarkerSwitchChain` in `runtime/interpreter.dart` only recognizes case/default
nodes whose body is null. Attached branches are skipped, so the later marker default
wins. Both marker execution adapters use that selector. This observation establishes
the normal route only; no new restored/generated/emitted outcome is claimed.

DART2.9 owns this repair alongside its existing marker-range composition defects,
after the currently selected2.1.3. Preserve attached and plain branch bodies and
first-match/default selection, with exact positive/negative carrier tests. This is
not an attached-outer2.1.2 regression or a reason to reopen deferred maintenance.

## Closed startup reading .1.17 — preserved November22

These original fields are retained verbatim from the closed reading record.
Scope, baseline digest, tier, selected checks and commit remain in the task tree.
This is historical reading evidence, not a new value-control verification.

```text
  Comprehension: Value execution intercepts direct local returns, selects marker ranges with nesting-aware boundaries and handles attached value if/while/switch separately. Inline controls evaluate selected branches lazily. Helper/receiver with and tree callbacks use copied values and finally-restored bindings; hash traversal sorts keys and recurses into maps, array traversal recurses into lists, with the other aggregate treated as a leaf. Expression dispatch preserves literal/aggregate values, cached typed codeblocks, named writes and read paths, and delegates recognition/staged/progressive authority. The range ends inside observe-recognition child execution; .1.18 continues it.
  Findings: Ten typed-AST/contract/native/SpecFile-JSON controls confirm that _executeValueStatementRange sends attached controls into the action executor: four nested cases escape the value block and return from the surrounding rule. A single-statement attached-if adapter also loses sibling else, yielding the tail instead. Five direct/marker-only/attached-only controls retain local return; all diagnostics are empty. New .2.9 owns value-aware dispatch, mixed nesting and carrier proof; exact replay is in docs/knowledge/dart-mixed-control-value-block-gap.md. Earlier repairs remain intact.
  Verification: Read interpreter 2175-3674 in six complete 250-line outputs. All 1,500 fragments / 40,984 bytes remain baseline-identical with pinned digest unchanged. All 124 selected tests pass, including their emitted and CLI consumers. Ten exact pre-repair probes pass for native and SpecFile reconstruction; no generated/emitted or other-backend defect outcome is inferred. Exact ranges, retained evidence, doctrines, histories, Knowledge and rendered-book proof belongs to this commit.
```

## November23 — implementation intake and dependencies

Activation2119a1c9b has clean Git, empty brief, passing post-pointer and all11
ordinary hooks from observer2.8.1. Parent2.9 retains its original contract;
implementation2.9.1 owns the complete supported repair, with canonical/public
closeout separately deferred2.9.2 under director22/24. No repair is claimed by
this activation. Resolve branch ordering through the documented grammar and
public Perl facades before selecting an implementation; retain the separate
marker nonbranch-statement policy with FUTURE-PARITY-BACKLOG.5.

The first runtime repair yields32/34 cases. The two remaining eager-operand
effects controls throw `unsupported action expression contextual_codeblock_candidate`.
Typed if/while/switch/case nodes keep an immutable condition/source/match
reference from `action_parser.dart`'s shared `firstArg`. The callable normalizer
visits control argument contents but does not restore a parenthesized candidate
in those typed operands. Restore the existing eager block kind when constructing
these reserved control nodes, retaining their argument/source/span identity;
generic callable contracts keep their post-registry authority. This is a
necessary2.9.1 dependency, not permission to drop the two cases or grant new
callback semantics. Public AST RED/GREEN and direct parser/callable dependents
must verify it before landing.

Initial public intake needs investigation before it can be an oracle. The Dart
harness first fails to load because it passes plan rows to an engine API requiring
the validated family map; this is an instrument error, not product RED. After
correcting that adapter,34 authored cases yield27 first-native failures and7
healthy controls. The separate Perl Get run uniformly returns0 for33 sources,
including the direct-return control, with no exception or last_error. That result
is suspicious and is not accepted as control semantics or a new peer defect.
Implementation pauses while2.9.1 owns public descriptor/source/lifecycle probes
to establish its cause. Preserve the existing entry/body decision boundary;
do not resolve3.2.3.1 by assumption.

The public descriptor and generated-source probe explain those zeros: the
no-edge default source has `action_mode=none`, `selected_handler_variant=<none>`
and no emitted E body, although its RETURN metadata is retained and the public
action lowerer produces `return 7`. An I constant returns7; the explicit
`/x/ -> Top { return(7) }` twin returns7, and its direct value-block twin returns
`["continued","local"]`. This is the existing
[[perl-lifecycle-final-value-e-drift]] defect, owned by
SESSION-STARTUP-READING.27. Reuse its documented explicit action carrier for
control semantics; do not treat no-edge E zeros as expectations, fix that peer
here, or infer entry/body policy. The33-source action-carrier comparison excludes
the separately owned marker nonbranch-statement policy.

The corrected explicit-action run actually executes33 authored sources:7 match
their literal expectations and26 expose Perl peer gaps (generated-handler syntax
errors or missing function value). Direct block return, bound callable locality,
attached marker case/default/first-match/rule-return and nested marker selection
are the seven healthy controls. Public lowering of a selected mixed value block
retains raw `if(true)` control text in its expression body; default-before-case
also yields invalid host control source. These observations establish current
Perl gaps, not a change to the documented local-return or first-match/fallback
contract. DART-STARTUP-READING.2.9.3 owns their P1 repair after2.9.1 and before
independent2.11, with full reference carrier and teaching proof. Continue the
bounded Dart repair now; no other runtime defect is inferred.

The initial source-capture harness also dereferenced
`parser_source_chunks_ref` as a scalar and exited25 after the successful dump;
that is an instrument failure, not a normal runtime rejection. Inspecting the
printed generated source and the separate public descriptor avoids relying on
that capture assumption. The first action-carrier adapter has an unmatched
replacement delimiter and never executes; its corrected retry is separate.

The task-source cap blocks adding the required ownership. Only the closed1.21
and1.22 narrative fields move verbatim to their existing input-slice and matching
cards; metadata, baseline, selected checks, tier, commit and every original task
Goal/Acceptance remain. No cap or infrastructure change is made. The following
authored check retains exact-source preservation and a distinguishing corruption
for each moved field. Run its fence through `tools/project_data_run.sh python3`;
generated outputs remain ignored.

Numeric2.12.1 extends this same preservation check with the three closed1.33 fields in its existing indexed-edge card. The original twelve records/36 controls remain; no task contract or cap changes.

Numeric2.12.2 also retains the three exact closed1.34 fields in the existing emitter card; the original13 records/39 controls stay covered.

Lexical2.13.2 retains the three exact closed1.35 fields in the existing selector-validation card; prior14 records/42 controls remain.

```python
# DART_MIXED_TASK_HEADROOM
import re
import subprocess
from pathlib import Path

base = subprocess.check_output(['git', 'show',
    '2119a1c9bfb41fc7b1765150dd9cd439a1b3db79:docs/tasks/DART-STARTUP-READING.md']).decode()
current = Path('docs/tasks/DART-STARTUP-READING.md').read_text()
homes = {
    '1.21': 'docs/knowledge/dart-input-slice-boundary-gaps.md',
    '1.22': 'docs/knowledge/dart-runtime-matching-state.md',
    '1.23': 'docs/knowledge/dart-regex-quantifier-literal-corruption.md',
    '1.24': 'docs/knowledge/dart-recognition-effect-integration-gap.md',
    '1.25': 'docs/knowledge/dart-staged-ast-enrichment-recursive-authority.md',
    '1.26': 'docs/knowledge/dart-staged-ast-enrichment-recursive-authority.md',
    '1.27': 'docs/knowledge/dart-staged-provenance-type-validation-gap.md',
    '1.28': 'docs/knowledge/dart-julia-unicode-17-case-mapping.md',
    '1.29': 'docs/knowledge/dart-semantic-call-projection-counterexamples.md',
    '1.30': 'docs/knowledge/dart-semantic-call-projection-counterexamples.md',
    '1.31': 'docs/knowledge/dart-semantic-native-rejection-immutability-gap.md',
    '1.32': 'docs/knowledge/dart-semantic-query-traversal-kernel.md',
    '1.33': 'docs/knowledge/dart-semantic-indexed-edge-correlation-gaps.md',
    '1.34': 'docs/knowledge/dart-generated-source-deferred.md',
    '1.35': 'docs/knowledge/dart-null-named-selector-validation-gap.md',
    '1.36': 'docs/knowledge/dart-generic-final-codeblock-gap.md',
    '1.37': 'docs/knowledge/dart-diagnostic-output-events.md',
    '1.38': 'docs/knowledge/inter-match-gap-dart-implementation-plan.md',
    '1.39': 'docs/knowledge/inter-match-gap-dart-implementation-plan.md',
    '1.40': 'docs/knowledge/dart-native-mcp-server-plan.md',
    '1.41': 'docs/knowledge/dart-native-mcp-server-plan.md',
    '1.42': 'docs/knowledge/dart-native-full-pipeline-trace.md',
    '1.43': 'docs/knowledge/dart-recognition-effect-integration-gap.md',
    '1.44': 'docs/knowledge/dart-root-rule-selection-routes.md',
    '1.45': 'docs/knowledge/dart-rule-local-cursor-execution.md',
    '1.46': 'docs/knowledge/dart-runtime-rule-interpreter.md',
    '1.47': 'docs/knowledge/dart-runtime-matching-state.md',
    '1.48': 'docs/knowledge/dart-semantic-runtime-observation-authority-map.md',
    '1.49': 'docs/knowledge/dart-semantic-introspection-admission.md',
    '1.50': 'docs/knowledge/dart-generated-source-deferred.md',
    '1.51': 'docs/knowledge/dart-staged-ast-enrichment-carriers-admission.md',
    '1.52': 'docs/knowledge/dart-staged-ast-enrichment-carriers-admission.md',
    '1.53': 'docs/knowledge/unicode-rule-label-contract.md',
}
red = 0
for leaf, home in homes.items():
    pattern = r'^- ID: `DART-STARTUP-READING\.'+re.escape(leaf)+r'`\n(.*?)(?=^- ID: |^## |\Z)'
    old = re.search(pattern, base, re.M|re.S)[0]
    fields = list(re.finditer(r'^  (Comprehension|Findings|Verification):[^\n]*(?:\n    [^\n]*)*\n', old, re.M))
    assert len(fields) == (2 if leaf in ['1.47', '1.48', '1.49', '1.50', '1.51', '1.52', '1.53'] else 3)
    payload = Path(home).read_bytes()
    expected = old
    for field in fields:
        original = field[0].encode()
        assert payload.count(original) == 1
        corrupted = payload.replace(original, b'CORRUPTED CLOSED FIELD\n', 1)
        assert corrupted.count(original) == 0
        red += 1
        noun = 'findings' if leaf == '1.23' and field[1] == 'Findings' else 'narrative'
        expected = expected.replace(field[0], f'  {field[1]}: Exact historical .{leaf} {noun}: {home}.\n', 1)
    assert re.search(pattern, current, re.M|re.S)[0] == expected
assert red == 92
for match in re.finditer(r'^- ID: `([^`]+)`\n(.*?)(?=^- ID: |^## |\Z)', base, re.M|re.S):
    new = re.search(r'^- ID: `'+re.escape(match[1])+r'`\n(.*?)(?=^- ID: |^## |\Z)', current, re.M|re.S)[1]
    for field in ['Goal', 'Acceptance']:
        assert re.findall(r'^  '+field+r':.*$', match[2], re.M) == re.findall(r'^  '+field+r':.*$', new, re.M)
assert subprocess.check_output(['git', 'diff', 'HEAD', '--',
    'doctrine/readme_stability/routes.jsonl', 'scripts/check_task_tree_partitions.pl',
    'tools/check_task_narrative.py']) == b''
print('PASS 33 exact records/92 verbatim fields and corruption controls; original contracts/limits unchanged')
```

## Implemented Dart repair and focused proof — November23

The selected range now delegates to `_executeValueStatements` with its own bounded statement list and `finalExpressionYields=false`. The same authority handles
attached and marker controls, complete sibling branch lists, local return and return_undef. Retained statement nodes keep their source/spans. Marker switch
selection retains either an attached body or a plain range, tracks nested marker boundaries, evaluates its selector once and cases lazily until the first match,
and retains default separately as fallback. Action and value adapters use their
existing return channels. Statements outside marker branches remain skipped under the separately owned FUTURE5 policy.

The shared control-head first argument now restores a parenthesized eager block
before constructing reserved if/elseif/while/switch/case nodes. Both the typed
operand and argument retain that existing block value, source and UTF-16 span.
This adds no AST kind, format version, callable slot, lexical capture or parser
state permission. Generic callable normalization remains post-registry.

The retained authored oracle is
`dart/test/fixtures/mixed_value_control_contract.json`:34 success sources plus
helper/guard failure sources and independent direct controls. The initial native
run has27 first-native failures and7 healthy cases; it does not establish RED on
carriers skipped after the first assertion. The initial runtime repair passes32;
eager operands explain the remaining2. The public AST sentinel is separately
RED before its parser repair. The later positional-argument JSON assertion used
an incorrect value wrapper; that instrument-only error is corrected before GREEN.

Final new38 tests pass:34 literal cases, five eager AST headers/source spans,
two failure groups and an observer-identity group. Native, SpecFile-JSON and both
validated plan routes repeat with and without caller-owned trace; nested scopes
balance, helper/guard messages and diagnostic codes match direct controls, later
calls succeed, and the observer's exact object/stack and event prefix survive.
Callback/function parameter restoration, return_undef, dead branches, nesting,
first-match/default and once-only/lazy effect order have literal expectations.

Direct dependents pass79 unique tests across five files (78 in the combined run
plus the corrected emitted consumer). Fresh34 modules execute twice, legacy
switch outputs remain8/42/8/42, and two fresh generated faults retain their wire
codes/details and later healthy results. Normal file CLI success and its existing
terse failure boundary pass. The first CLI assertion incorrectly expected verbose
stderr; the next driver attempted to JSON-encode a GeneratedSourceCode enum.
Both are harness errors, corrected without changing runtime expectations. The
final fresh consumer passes. Selected runtime9, fatal analysis4 and non-writing
format4/zero changes pass. Both exact new book fences execute with assertions,
empty output and cursor1; mdBook renders with its already-deferred search warning.

Regenerate selected proof with the project Dart runner:

```sh
(cd dart && bash ../tools/run_dart_project_data.sh test --concurrency=1 \
  test/mixed_value_control_test.dart test/attached_switch_body_test.dart \
  test/action_ast_parser_test.dart test/callable_codeblock_literal_contract_test.dart \
  test/recognition_transaction_contract_test.dart \
  test/user_function_parser_context_boundary_test.dart)
```

Fresh consumers reuse the existing attached-switch scratch owner and remove only
their own directory in finally. Generated modules, logs, reports and rendered
book remain ignored on this repository volume. Exact examples are the two text
fences under `Dart mixed controls and local returns` in the flow-helper reference;
run them through the public parse/compile/engine APIs on input x and assert
`["continued","local"]` and7, matched true/cursor1. Full canonical/public parent
closeout remains2.9.2; this is focused implementation proof, not full Dart or
cross-backend admission. Perl2.9.3 is next P1 product work. Lifecycle27 and entry
policy3.2.3.1 retain their distinct owners. The stale TOOLBOX chunks-dereference
recipe is recorded with deferred SESSION52.3; printed dump/descriptor already
unblock this repair.

The cap also needs room for the completed verification and newly owned peer.
Only closed1.23 Findings moves verbatim to its existing regex card; all other
1.23 bytes remain in the task tree. The retained preservation fence above now
checks seven fields/corruption controls and every original Goal/Acceptance.

## Reproduce the Perl action-carrier intake

This diagnostic recipe reads the same authored sources and expected values. It
changes only no-edge E placement to the already healthy explicit self action;
marker nonbranch policy remains excluded. It reports observations, not acceptance
of known failures. At2119a1c9b the33 rows have7 matches/26 gaps. Lifecycle E zeros,
syntax-adapter errors and failed chunks capture are excluded from that count.

```sh
bash tools/project_data_run.sh perl -Iperl -MLinkedSpec -MJSON::PP - <<'PERL_MIXED_CONTROL_INTAKE'
use strict; use warnings;
open my $fh, '<:raw', 'dart/test/fixtures/mixed_value_control_contract.json' or die $!;
my $fixture; { local $/; $fixture = JSON::PP->new->utf8->decode(<$fh>); }
my $json = JSON::PP->new->canonical->allow_nonref;
for my $row (@{$fixture->{cases}}) {
    next if $row->{id} eq 'marker_nonbranch_policy';
    my $source = $row->{source};
    my $replacement = ' /x/ -> Top {';
    my $changed = ($source =~ s{ /x/\s+E \{}{$replacement});
    die "missing action carrier $row->{id}" unless $changed == 1;
    my (%ctx, $actual, $error);
    eval {
        my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%ctx);
        my $input = 'x'; $actual = $parser->(\$input); 1;
    } or $error = "$@";
    print $json->encode({id => $row->{id}, expected => $row->{value},
        actual => $actual, error => $error, last_error => $ctx{last_error}}), "\n";
}
PERL_MIXED_CONTROL_INTAKE
```

## Perl2.9.3 activation — November23

Dart2.9.1 is committedcd7805383 with all11 hooks, post-pointer, brief0 and
clean Git verified. P1 Perl2.9.3 now owns the existing33-source/26-gap repair.
No Perl behavior change or new acceptance is claimed by activation. The normal
producer and intended values remain the authored fixture and public recipe above.

Only remaining closed1.23 Comprehension/Verification move verbatim to its existing
regex card to allow activation metadata. The preservation producer above now
retains all old seven controls plus two additional exact-field corruptions:9
fields across3 records. Original source2119a1c9b and all original task contracts
remain authoritative; the earlier seven-field outcome is dated atcd7805383.

Before implementation, inspect the typed block/statement lowering and its source
fallback against the public malformed output. Reuse existing callable local-flow
contracts where appropriate; correlate function-MVP ownership. Keep lifecycle27,
marker nonbranch policy and entry/body3.2.3.1 separate. Canonical2.9.2 remains
deferred; normal/public fresh proof must complete this focused implementation.

## Bounded Perl implementation children — November23

Public return_descriptor on the original function_local_return source (only the
documented explicit action adapter applied) reports choose as its sole unresolved
helper, raw_perl_dependency_count0 and language_agnostic_action_ir_ready0. This confirms the existing value-oriented function MVP boundary recorded in
[[perl-deferred-control-and-metadata-prerequisites]]. The initial26 gaps include
this unsupported source; its authored expected value stays unchanged as the Dart oracle, not a new portable function-statement requirement. .2.9.3.3 retains the source/diagnostics and a supported value-function counterpart. Closure design PARSER-AUTHORING-APIS.6 stays deferred; no lexical capture is adopted.

Parent2.9.3 keeps its original Goal/Acceptance and is split for safe commits:
.3.1 if/while value statements, .3.2 switches/fallback and .3.3 complete focused
carrier/boundary closeout. Full canonical2.9.2 remains deferred. Only exact closed
1.24 narrative fields additionally route to its existing recognition card; the
retained producer now checks twelve fields/four records and corruption controls.

Perl child2.9.3.1 focused proof is terminal: new28/direct63 PASS, native/fresh22
sources twice in a fresh process, exact book2, guard/reuse, MVP diagnostics,
poisoned typed AST and syntax/render PASS. Fifteen original shared fixtures are
selected unchanged (13 failed before repair,2 healthy); all original33 remain
retained for later complete reconciliation. Switches/fallback3.2 and focused
closeout3.3 are pending; no complete26-gap or canonical closeout is claimed.
Current mechanism/recipes: [[perl-actionir-ast-block-value-lowering]].

## Typed value-switch activation — November23

If/while child2.9.3.1 committeda60b86107 after actual normal66026 exit0, all11,
explicit post-pointer0, brief0 and clean Git. Parent3.2 retains its full original
Goal/Acceptance and now has two safe compiler owners:3.2.1 typed eager values and
3.2.2 ordinary rule marker fallback/eager operands.3.3 retains the complete33
reference/carrier reconciliation. No implementation or contract is dropped.

New owner3.2.1 activates from that clean commit. The current normative guide and
attached-switch contract retain first-match and single-default fallback, including
default before a case. The separate marker outside-branch policy remains FUTURE5.
Only exact closed1.25 narrative fields additionally route to the existing recursive
authority card for required capacity; the retained check now covers15 fields/5
records with source equality/corruptions and all original Goal/Acceptance fields.

Typed-switch3.2.1 now passes38 top-level checks, including34 native sources, all34
in a fresh emitted process twice, both exact book examples and the full-body/
regex/scoped-return poison sentinel. All9 original selected value-switch sources
are unchanged. The current compiler is also covered by63 passing existing
if/while/AST/with checks from the prior combined run. That99-check command exits1
for an invalid proposed healthy legacy control and its dependent fresh batch;
the exact original is retained with P1 marker owner3.2.2, and the corrected
healthy plain-case counterpart passes in the final38. No whole-command99 GREEN
or full33/canonical closeout is claimed. Current mechanisms/recipes are in
[[perl-actionir-ast-block-value-lowering]].

Required new peer ownership puts the task collection143B over its unchanged cap.
Only closed1.26 Comprehension additionally moves verbatim to the same recursive
authority card. Its other fields remain source-identical. The retained producer
now checks16 selected field corruptions across6 records, plus all original task
contracts; no limit or verification tool changes.

The corrected final four-file focused run exits0 with101 checks. Syntax, task
metadata and both bounded histories pass. Canonical2.9.2 explicitly owns adding
the two new Perl regression files to its named CI selection; that deferred work
is not claimed complete by these ordinary implementation leaves.


Current original33 reconciliation, entrypoint instrument correction and repeat-coverage clarification: [[perl-actionir-ast-block-value-lowering]]. That existing canonical Perl home retains the complete3.3 record; canonical2.9.2 stays separate.

Service intake7 retains the three exact closed1.38 fields in the existing Dart gap card. The original17 records/51 controls, all original task contracts and every limit remain unchanged.
