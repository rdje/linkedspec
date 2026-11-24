---
id: dart-recognition-effect-integration-gap
title: Historical Dart recognition effect gap now has a focused executable repair
answers:
  - why can a Dart recognized child write a binding before rollback
  - is the Dart recognition effect classifier connected to runtime execution
  - can Dart observation effects hide behind action or blind edges
  - which task owns Dart recognition effect integration
  - "where is the exact closed startup reading 1.43 narrative"
  - how can I reproduce Dart recognition binding write persistence
date: 2026-09-09
status: historical diagnosis; focused repair2.4.2 implemented, carrier closeout2.4.3 pending
tags: [dart, recognition, observation, effects, rollback, defects, startup]
evidence: "DART-STARTUP-READING.1.7 completes compiler reading and runs eight controlled native/authority probes. Direct classifyEffects rejects binding_write. Ordinary recognition nevertheless accepts a child's set(seen, 1), and rollback leaves the value 1; pure rollback retains 0. The special compiler closure rejects call(Observer) but permits action/blind transitions that enter Observer's lifecycle. Existing 74 selected tests pass. No other-backend or reconstructed/generated/emitted result is claimed by these new probes."
reverify:
  - "Run DART_RECOGNITION_EFFECT_PROBE below from the repository root."
  - "rg -n 'classifyEffects' dart/lib dart/test/recognition_transaction_contract_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test test/recognition_transaction_contract_test.dart test/recursive_observation_contract_test.dart"
---

# Original disconnected effect diagnosis

Current November20 implementation is owned by [[dart-recognition-effect-enforcement]].
The typed compiler/runtime policy passes its focused checks, including all60
strict intake cases. The source locations, results and sequencing language below
describe the original September diagnosis; they are not current implementation
claims. Carrier/public closeout remains2.4.3, with Perl peers separate2.4.4.

The private authority has the closed allowed/rejected effect vocabulary and a
working fixed-point classifier. At `dart/lib/src/runtime/recognition_transaction.dart:731`,
`classifyEffects` rejects an explicit `binding_write` graph. Searching
`dart/lib` finds its declaration only. The admitted consumer calls it directly
on neutral graph fixtures at `dart/test/recognition_transaction_contract_test.dart` at lines 668/672;
that proves the classifier itself, not integration with executable rules.

The compiler's additional observation policy scans `actionPayloads` at
`dart/lib/src/compiler/compiled_spec.dart:877-882` and closes effects through explicit rule/helper
calls at lines 939-981. It adds no structural action/blind targets. Its two
special flags cover observation writes and parser/staged dispatch; they do not
replace the neutral closed effect vocabulary.

At `dart/lib/src/runtime/interpreter.dart:3647-3657`, `ActionRecognizeOnceExpr` executes the child
before recording the attempt. Observation handling at 3663-3685 executes and
binds normally. Neither path calls the generic classifier. The checkpoint
state at 8009-8015 and its application at 8018-8029 contain cursor, anonymous
boundary and invocation marks; rollback at 8391-8410 restores that state.
Bindings are intentionally outside the permitted transaction snapshot.
The repair must enforce the rejected-effect contract before effects happen,
rather than silently broadening rollback into arbitrary binding snapshots.

| Probe | Original result |
| --- | --- |
| Ordinary `call(Observer)` inside Bridge | Compile rejects `binding_write` |
| Bridge action edge to Observer | Compiles, enters Observer I, returns `true` |
| Bridge blind edge to Observer | Compiles, enters Observer I, returns `false` |
| Pure action-edge control | Compiles and returns `true` |
| Child writes `seen=1` during recognition, then rollback | Returns `[true,1]` |
| Pure recognized child, then rollback | Returns `[true,0]` |
| Ordinary child call with the same write | Returns `[false,1]`; false is its payload |
| Authority receives an explicit binding-write graph | Rejects `recognition_effect_forbidden` |

Lifecycle records in the probe confirm the observer/child was entered; true
and false values alone are not used to infer dispatch. The write-after-rollback
case establishes a concrete forbidden effect and persistent state change.
It does not prove every other rejected family is reachable, nor does it establish
behavior on normalized/generated/emitted carriers or other backends.

`DART-STARTUP-READING.2.4.1` owns complete graph/contract reconciliation;
`.2.4.2` owns executable validation; `.2.4.3` owns carrier/public closeout.
All remain behind startup `.3/.4/.5`. The passing 74-test selection and historical
admission claims are qualified, not reclassified as proof of these missing paths.

Related: [[dart-recognition-transaction-dormant-red]],
[[dart-recursive-observation-admission]], [[dart-compiled-spec-state]],
[[recognition-transaction-neutral-contract]].

November20 intake2.4.1 reruns the original eight controls unchanged. The current
typed executable graph, inert-body false rejection, caller-supplied state and
reference reconciliation are owned by [[dart-recognition-effect-executable-contract]].
Use its symbol-based commands for current locations; line numbers above describe
the original September source. Implementation2.4.2 and carrier2.4.3 remain pending;
new Perl peer effects are separately scheduled2.4.4.

The script uses the native parser/compiler/result lifecycle evidence plus the
private authority's own classifier. All generated files stay under managed scratch.

```bash
bash tools/project_data_run.sh python3 - <<'DART_RECOGNITION_EFFECT_PROBE'
from pathlib import Path
Path('.linkedspec-data/scratch/dart17-effect-probe.dart').write_text("import 'dart:convert';\nimport '../../dart/lib/linkedspec_dart.dart';\nimport '../../dart/lib/src/runtime/recognition_transaction.dart';\nimport '../../dart/lib/src/runtime/source_location.dart';\n\nvoid main() {\n  for (final entry in <String, String>{\n    'ordinary_call': 'Bridge:\\n I { return(call(Observer)) }\\n',\n    'action_edge': 'Bridge:\\n -> Observer\\n',\n    'blind_edge': 'Bridge:AND\\n Observer\\n',\n    'pure_action_control': 'Bridge:\\n -> Observer\\n',\n  }.entries) {\n    final observer = entry.key == 'pure_action_control'\n        ? 'Observer:\\n /x/\\n I { return(false) }\\n'\n        : 'Observer:\\n /x/\\n I { value = observe_recognition(observation, call(Child)); return(value) }\\n';\n    final source = '''\nTop::\n I {\n  tx = recognition_checkpoint()\n  matched = recognize_once(tx, call(Bridge))\n  recognition_rollback(tx)\n  return(matched)\n }\n${entry.value}\n$observer\nChild:AND\n /x/\n''';\n    final row = <String, Object?>{'case': entry.key};\n    var phase = 'parse';\n    try {\n      final spec = parseSpecWithStagedUserFunctionDefinitions(source);\n      phase = 'compile';\n      final compiled = compileSpec(spec);\n      row['compiled'] = true;\n      final bridge = compiled.rule('Bridge')!;\n      row['bridge_action_edges'] = bridge.actionEdges.length;\n      row['bridge_blind_edges'] = bridge.blindEdges.length;\n      phase = 'engine';\n      final engine = LinkedSpecRuntimeEngine(compiled);\n      row['engine_created'] = true;\n      phase = 'execute';\n      final result = engine.execute('x');\n      row['value'] = result.value;\n      row['lifecycle_events'] = result.lifecycleEvents.map((event) => event.toJson()).toList();\n    } on Object catch (error) {\n      row['error_phase'] = phase;\n      row['error'] = error.toString();\n    }\n    print(jsonEncode(row));\n  }\n\n  for (final mode in ['write_rollback', 'pure_rollback', 'write_ordinary']) {\n    final childBody = mode == 'pure_rollback' ? 'return(false)' : 'set(seen, 1); return(false)';\n    final invoke = mode == 'write_ordinary' ? 'matched = call(Child)' : '''\n  tx = recognition_checkpoint()\n  matched = recognize_once(tx, call(Child))\n  recognition_rollback(tx)\n''';\n    final source = '''\nTop::\n I {\n  seen = 0\n  $invoke\n  return(array(matched, seen))\n }\nChild:AND\n /x/\n E { $childBody }\n''';\n    final row = <String, Object?>{'case': mode};\n    var phase = 'parse';\n    try {\n      final spec = parseSpecWithStagedUserFunctionDefinitions(source);\n      phase = 'compile';\n      final compiled = compileSpec(spec);\n      row['compiled'] = true;\n      phase = 'execute';\n      final result = LinkedSpecRuntimeEngine(compiled).execute('x');\n      row['value'] = result.value;\n      row['lifecycle_events'] = result.lifecycleEvents.map((event) => event.toJson()).toList();\n    } on Object catch (error) {\n      row['error_phase'] = phase;\n      row['error'] = error.toString();\n    }\n    print(jsonEncode(row));\n  }\n  final row = <String, Object?>{'case': 'authority_binding_write'};\n  try {\n    RecognitionTransactionAuthority(\n      sourceAuthority: SourceAuthority(sources: {'input': 'x'}),\n      sourceIdentity: 'input',\n    ).classifyEffects({\n      'entry': 'Child',\n      'rules': {\n        'Child': {'base': ['binding_write'], 'calls': <String>[]},\n      },\n    });\n    row['accepted'] = true;\n  } on Object catch (error) {\n    row['error'] = error.toString();\n  }\n  print(jsonEncode(row));\n}\n")
DART_RECOGNITION_EFFECT_PROBE
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart17-effect-probe.dart
```

## Historical task record .1.24 — routed November23

Exact completed reading narrative, preserved for task capacity only. Dated
observations below remain historical; current recognition repairs are linked above.

  Comprehension: Finish source-local recognition frame/gap synchronization, candidate/commit/tail transitions and detached entry slots. Checkpoint rejects any active stack token after restoration; attempts distinguish match presence from payload, terminal operations enforce exact attempt count, and misuse restores state before invalidation. Effect classification computes a recursive fixed point but its known production integration gap remains .2.4. Semantic observations detach two event kinds, hash UTF-8 input identity and use a synchronous optional sink; immutable derivation validates retained observations separately. Typed source uses private authority/source/scalar identities, exact code-unit boundary lookup, Unicode line/column/UTF-8 tables and ordered concatenation with owned-span validation. Staged entry definitions deep-own reusable snapshots/options, validate frozen registries, create fresh per-execution authority/cache and reject expired recursive contexts. .1.25 continues staged execution from line 307.
  Findings: No new runtime defect is established. Mandatory engineering-history draft rollover exposes two exhausted count controls; .5 owns the exact unapproved proposal. A concise new record preserves this completed slice within current limits, leaving 50 bytes below rollover; full comprehension stays here and in linked cards. Existing recognition .2.4, semantic wrapper .2.8, numeric .2.12 and typed input_slice .2.14/.2.15 owners retain their evidence. Correct the recognition card's nonexistent Dart source-location link to the existing typed-source rollout authority; prior dated facts remain unchanged. Private source authority validation does not repair input_slice arithmetic or admit a parser-builder API.
  Verification: Read recognition 484-965 through EOF, semantic_observation 1-113 through EOF, source_location 1-599 through EOF and staged_ast_enrichment 1-306 in full bounded outputs: 1,500 fragments / 48,312 baseline-identical bytes with unchanged digest. All 58 selected tests pass, including the existing gap primary and staged carrier consumers. The draft archive exactly preserves clean source lines 249-447 (199 lines / 31,079 bytes); routing rejects only files 27/26 and manifest lines 26/25. After verified restoration of only this uncommitted rollover, every old history byte remains unchanged and the root is 453 lines / 58,932 bytes. Range/retention audits, doctrines, histories, Knowledge and rendered-book proof belong to this commit.

## Closed reading .1.43 — exact retained narrative

Required quantifier-commit task headroom routes only these completed fields.
Original scope, activation, contracts and reading credit remain unchanged.

```text
  Comprehension: Recognition tests separate eight positive match/payload cases, cursor/boundary/mark commit/rollback, invocation-local gap snapshots and exact gap diagnostics; token escape, missing/repeated attempts, cross-owner use, nested checkpoint, reuse, discard and unwind restore/invalidate. Dedicated nodes retain unevaluated static children; effect and progress fixtures call authority methods directly. Native/reconstructed/generated false payloads and a strict offline independently resolved emitted caller pass. Recursive observation tests one non-eager node, five static failures, detached nine-field astral records, fresh invocation IDs, failed/zero-regex/action-edge child semantics, ordinary recursion cutoff, direct/mutual rejection and aborted diagnostic text. Its independently resolved offline emitted caller strictly analyzes one accepted false/astral case, without traced or failure-case emission. Repeated-action prefix binds fifteen unique role names, repetition metadata/eight modes/special cases, loaded/reconstructed/descriptor paths, and a fresh offline emitted caller with paired direct/traced results, two selected-slot trace records and stale-family rejection. That caller has no separate analyze command; remaining role bodies after 333 belong to .1.44.
  Findings: No new confirmed defect. Direct authority effect tests do not close production integration .2.4. Observation failure assertions inspect diagnostic text, not exception-object identity or every aborted observation record. Accepted emitted examples do not independently cover the complete failure matrix. All source-repair gates remain.
  Verification: Read recognition 217-919 through EOF in 235/234/234-line outputs, recursive observation 1-464 through EOF in two 232-line outputs, and repeated-action 1-333 in 167/166-line outputs: exact 1,500 fragments / 45,121 baseline-identical bytes and ordered digest. All 22 selected tests pass, including the three emitted consumers. Recognition neutral remains 138/250/58 with 9/9 complete, public 3/26/45 and guide 1/14/18; typed source is 14 complete/0 pending/231 mutations; repeated-action is eight modes/ten special/eight complete/zero pending/54 mutations. No other runtime or full CLI matrix is rerun. Full coverage/preservation, Knowledge/book/memory/histories, whitespace/staged scope and commit-hook doctrines govern the focused commit.
```
