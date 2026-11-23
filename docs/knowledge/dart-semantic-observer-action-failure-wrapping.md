---
id: dart-semantic-observer-action-failure-wrapping
title: Dart action child calls replace semantic observer errors and stacks
answers:
  - "where is the exact Dart startup reading 1.16 record"
  - "does Dart preserve semantic observer failures inside action child calls"
  - "why does a Dart semantic callback expose RuntimeSemanticObservationSinkFailure"
  - "which task owns Dart semantic observer error identity loss"
  - "do direct and blind Dart semantic observer failures preserve original stacks"
date: 2026-11-23
status: focused repair implemented; canonical/public parent closeout deferred2.8.2
tags: [dart, semantic-introspection, observation, callback, errors, DART-STARTUP-READING]
evidence: "DART-STARTUP-READING.2.8.1; original six native controls retained. Eleven authored sources expose54 native/reconstructed/plan failures and54 each public-generated/fresh-emitted identity failures before repair. One semantic wrapper rethrow arm passes focused202; selected6/fatal5/format/book-example/render pass below. Canonical parent .2.8.2 remains deferred."
reverify: "Run the November23 focused commands for current behavior. DART_OBSERVER_ACTION and its verifier retain the historical pre-repair oracle and intentionally no longer describe repaired output."
---

# Action-block wrapping interrupts observer passthrough

The September diagnosis and pre-repair replay below are historical. The
November23 section records the focused repair and current reproduction.

The current callback contract in [[dart-semantic-runtime-observation-authority-map]]
requires the exact original caller error object and stack after trace scopes close.
Six public native engine controls compile ordinary source, install a typed semantic
observer and throw a sentinel object with a separately retained StackTrace.

| Route / failure event | Same error and stack? | Result |
| --- | --- | --- |
| Direct rule / selected regex slot | Yes / Yes | Original StateError |
| Direct rule / final result | Yes / Yes | Original StateError |
| Blind-dispatched child / selected slot | Yes / Yes | Original StateError |
| Explicit call(Child) inside Top lifecycle I / child selected slot | No / No | RuntimeInterpreterException naming the private wrapper |
| Same explicit call / final Top result | Yes / Yes | Original StateError |
| Same explicit call / observer records without throwing | No failure | matched true, value ok, child slot then final Top event |

The failing source uses `I { return(call(Child)) }`. Its callback sees the same
child slot event as the blind control, but the failure unwinds through the enclosing
action block. _emitSemanticObservation wraps the caller error and stack privately.
_executeActionBlock explicitly rethrows the diagnostic-output failure wrapper, returns,
next, exits and runtime exceptions, but has no semantic-observer wrapper arm. Its broad
catch translates that wrapper into a new runtime exception, so outer _parse cannot
recognize and unwrap it. The resulting diagnostic exposes only the wrapper type string,
losing the original error and stack.

This is distinct from a failure at final Top result, emitted after action execution;
that control reaches the correct outer passthrough. Existing semantic route tests and
the selected 100-test interpreter/recognition/gap/slot/observation suite pass, including
emitted consumers, but do not cover this callback-inside-action composition.

`DART-STARTUP-READING.2.8` owns passthrough repair, nested action/function/control-route
inventory, native/reconstructed/generated/emitted positive and failure controls, original
object/stack identity, trace closure and public evidence. Startup .3/.4/.5 remain required
before implementation. These six probes are direct public native execution; no fresh
generated/emitted or other-backend reproduction of this defect is claimed.

## Exact reproduction

```sh
bash tools/project_data_run.sh python3 - <<'DART_OBSERVER_ACTION'
from pathlib import Path
Path('.linkedspec-data/scratch/dart116-observer-probe.dart').write_text(r'''import 'dart:convert';
import '../../dart/lib/linkedspec_dart.dart';

const direct = 'Top::\n /x/\n E { return("ok") }\n';
const child = 'Child:\n /x/\n E { return("ok") }\n';
const blind = 'Top::\n => Child\n E { return("ok") }\n' + child;
const called = 'Top::\n I { return(call(Child)) }\n' + child;

void run(String name, String source, String? failKind) {
  final sentinel = StateError('observer-sentinel');
  final originalStack = StackTrace.fromString('observer-sentinel-stack');
  final events = <Object?>[];
  final out = <String, Object?>{'case': name};
  final compiled = compileSpec(parseSpec(source));
  try {
    final result = LinkedSpecRuntimeEngine(compiled).parse('x',
      semanticObservationSink: (event) {
        final row = event.toJson();
        events.add(row);
        if (row['event_kind'] == failKind) {
          Error.throwWithStackTrace(sentinel, originalStack);
        }
      });
    out['accepted'] = true;
    out['value'] = result.value;
    out['matched'] = result.matched;
  } catch (error, stack) {
    out['accepted'] = false;
    out['same_error'] = identical(error, sentinel);
    out['same_stack'] = identical(stack, originalStack);
    out['error_type'] = error.runtimeType.toString();
    out['message'] = error.toString();
    if (error is RuntimeInterpreterException) out['diagnostic'] = error.diagnostic?.toJson();
  }
  out['events'] = events;
  print(jsonEncode(out));
}

void main() {
  run('direct_slot_failure', direct, 'regex_slot_selected');
  run('direct_final_failure', direct, 'rule_result');
  run('blind_child_slot_failure', blind, 'regex_slot_selected');
  run('called_child_slot_failure', called, 'regex_slot_selected');
  run('called_child_final_failure', called, 'rule_result');
  run('called_child_success', called, null);
}
''')
DART_OBSERVER_ACTION
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart116-observer-probe.dart > .linkedspec-data/scratch/dart116-observer-probe.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_OBSERVER_ACTION_VERIFY'
from pathlib import Path
import json, hashlib
rows=[json.loads(s) for s in Path('.linkedspec-data/scratch/dart116-observer-probe.log').read_text().splitlines()]
names=['direct_slot_failure','direct_final_failure','blind_child_slot_failure',
'called_child_slot_failure','called_child_final_failure','called_child_success']
assert [r['case'] for r in rows]==names
def slot(label):
    return dict(contract_id='linkedspec-semantic-execution-observation-v1',
    event_kind='regex_slot_selected',rule_label=label,target_rule=label,regex_index=0,
    position=1,input_identity=None,status=None)
final=dict(contract_id='linkedspec-semantic-execution-observation-v1',event_kind='rule_result',
rule_label='Top',target_rule=None,regex_index=None,position=1,
input_identity='input:sha256:'+hashlib.sha256(b'x').hexdigest(),status='succeeded')
expected=[]
for i,name in enumerate(names):
    events=[slot('Top' if i<2 else 'Child')]
    if i in [1,4,5]: events.append(final)
    row=dict(case=name,events=events)
    if i==5:
        row.update(accepted=True,value='ok',matched=True)
    elif i==3:
        detail="action block failed in rule Top: Instance of '_RuntimeSemanticObservationSinkFailure'"
        row.update(accepted=False,same_error=False,same_stack=False,
        error_type='RuntimeInterpreterException',message='RuntimeInterpreterException: '+detail,
        diagnostic=dict(type='runtime_parser',stage='runtime_execution',owner_stage='dart_runtime',
        summary='Dart runtime interpreter failed',detail=detail,top_rule='Top',rule_label='Top',
        handler_source_label='dart_runtime:rule:Top'))
    else:
        row.update(accepted=False,same_error=True,same_stack=True,
        error_type='StateError',message='Bad state: observer-sentinel')
    expected.append(row)
assert rows==expected,(rows,expected)
print('PASS six exact pre-repair native semantic-observer controls; action child-call identity loss remains open')
DART_OBSERVER_ACTION_VERIFY
```

## Closed startup reading .1.16 — preserved November22

These original reading fields are preserved verbatim from the closed .1.16
record. Scope, baseline digest, tier, selected checks and commit remain in the
task tree. This is historical reading evidence, not new observer verification.

```text
  Comprehension: Rule execution handles initialization, blind/regex dispatch, return/error capture and nested recognition/binding/register cleanup. Blind AND retains implicit ordered child values; repetition owns lifecycle order and progress/min/max handling. Capture-enabled regex repetition installs a candidate before LS and commits the post-LE cursor before IT, while unflagged order stays unchanged. Selected slot identity drives trace/semantic events, action edges dispatch once and repeated explicit values are collected. Lifecycle I pre-registers owned bindings. Action statements distinguish attached/marker if/switch and attached while; value-block flow begins here and continues at .1.17.
  Findings: Six public native controls confirm semantic observer failure identity loss only when a selected-slot callback unwinds through an explicit action child call. Direct/blind/final-result controls preserve the original object/stack; a successful call returns ok. _executeActionBlock translates the private semantic failure wrapper before _parse can restore it. New .2.8 owns gated passthrough and carrier/trace cleanup proof; exact replay is in docs/knowledge/dart-semantic-observer-action-failure-wrapping.md. Existing .2.1 switch and .2.4 effect defects remain owned.
  Verification: Read interpreter 675-2174 in six complete 250-line outputs. All 1,500 fragments / 43,183 bytes remain baseline-identical with pinned digest unchanged. One hundred selected tests pass, including existing emitted gap/recognition/semantic consumers and the gap primary route. All six exact pre-repair observer assertions pass via public native parse. No fresh emitted/other-backend reproduction of the new defect is inferred. Exact ranges, retained evidence, doctrines, histories, Knowledge and rendered-book proof belongs to this commit.
```


## November23 — action-mediated callback repair

Owner `DART-STARTUP-READING.2.8.1` starts from clean fda2020a3. Its only
production change adds `_RuntimeSemanticObservationSinkFailure` to the explicit
rethrow arms in `_executeActionBlock`. The outer parse boundary retains the
original caller object and StackTrace; public generated helpers retain their
own semantic marker so ordinary generated-error translation cannot replace it.
No wrapper payload, public signature, event schema or generated format changes.

The catch audit covers native emission and outer parse restoration, rule
try/finally cleanup, contextual/receiver bindings, bound-callable parameter
restoration, user-function store restoration, recursive-observation rethrow and
recognition-frame teardown. The other broad interpreter catch parses a function
body; it does not execute a caller callback. Existing diagnostic-sink, runtime
error, recognition and return/next/exit branches stay unchanged.

Authored inputs live in dart/test/fixtures/semantic_observer_action_cases.dart.
Eleven exact source/value/cursor/event controls cover direct, blind, I/E lifecycle,
action-edge, nested child calls, attached if/while, bound/contextual callbacks and
legal pure-function arguments. The native/reconstructed/plan matrix observes54
selected-slot identity REDs and89 passing controls. Public generated helpers and
fresh offline emitted modules each validate154 exact named report rows and expose
54 selected-slot identity failures, preserving other observations and trace balance.
The authored caller probe is copied unchanged into the isolated caller; outputs,
trace files, package data and reports stay ignored and are cleaned by its owner.

The first test draft assumed a LOW parse trace label; current parsing emits HIGH.
That instrument-only assertion was corrected before the54 product REDs were
recorded. No product trace-level repair or93-failure claim is made.

After the two-line production repair, the initial145 tests pass. A repeated pure-
function denial/no-observation control then joins the directly affected semantic,
diagnostic, trace, recognition and callable tests:202 pass. Tests check StateError,
caller RuntimeInterpreterException and opaque Object identity plus the exact
retained stack. They also reuse engines/emitters after failure, validate balanced
scopes and indentation, and require fresh ordered observations on later calls.

A selected-slot callback failure omits final completion. A callback failure while
receiving the final result retains that already-delivered event. Pure functions
continue to reject parser-state calls in their bodies; caller-side argument
execution remains legal. The book's existing exact-identity promise now has child-
call examples and focused composition coverage. Parent `.2.8` stays open;
`.2.8.2` owns deferred canonical/public closeout under director22/24. Fresh
other-backend repair, complete startup admission and zero remaining defects are
not established by this focused leaf.

Current reproduction from repository root:

```sh
cd dart
bash ../tools/run_dart_project_data.sh test test/semantic_observer_action_failure_test.dart test/semantic_index_runtime_observation_routes_test.dart test/semantic_index_runtime_observation_test.dart test/diagnostic_output_contract_test.dart test/trace_test.dart test/recognition_transaction_contract_test.dart test/user_function_parser_context_boundary_test.dart test/callable_codeblock_literal_contract_test.dart --concurrency=1
```


Final focused validation adds six explicitly selected runtime control/diagnostic
checks; all pass. Fatal analysis of the five changed Dart files reports no issues,
and non-writing format reports zero changes. The exact public-book program runs
with assertions enabled and empty stdout/stderr; mdBook render exits0. Its existing
search-index-size warning remains secondary work. These checks complete the
focused implementation; they do not substitute for deferred canonical2.8.2.


## Book status synchronization — November23

The prelanding next-task review found that
`docs/linkedspec-book/src/overview/project-status.md` still described the observer
failure and the already committed Unicode-order defect as current limitations.
The API chapter and canonical repair cards had been updated, but their separate
status capsules had been missed. This is documentation drift, owned and corrected
by2.8.1 before landing. The two capsules now distinguish focused observer proof
from deferred2.8.2 closeout, and committed2.5.2 canonical proof from unproven
native-produced supplementary keys. Historical reading observations remain dated
evidence. No runtime, test or public contract changed for this correction.

The second normal commit attempt was deliberately stopped after identifying this
defect, rather than for its elapsed time. Git retained HEADfda2020a3 and the full
candidate. The corrected book rerender passes (the existing search-index size
warning remains deferred); source admission declarations are refreshed before
reviewing and retrying normal hooks. Broad
startup/public closeout remains separately owned; this is a bounded consistency
repair for these completed features.

## Normal commit task-cap prerequisite — November23

The first normal observer commit is rejected by the existing aggregate task-source
cap. The clean activation had almost no spare task space; adding the owned
implementation/closeout records crosses that bound. This is a concrete blocker
to landing the already-passing product fix, owned inside `.2.8.1` under director24.
The remaining failed hook is stopped; HEAD and every working file are retained.

Only the necessary closed reading fields from `.1.18`, `.1.19` and `.1.20` move
to their existing callback/hash/numeric fact cards. Task nodes retain their
stable metadata and three direct pointers. All original IDs, Goals, Acceptances,
selected checks, scopes, baseline digests and commits remain intact. Limits,
registries, tools and active product contracts are unchanged. The historical
text is source, not fresh execution or current parity proof.

This authored check compares the nine literal fields with committed source,
rejects an in-memory corruption of each, and verifies that every other byte of
the three closed task records is unchanged. Run it through the project wrapper:

```sh
bash tools/project_data_run.sh python3 - <<'DART_OBSERVER_TASK_HEADROOM_RUN'
import re
from pathlib import Path
source = Path('docs/knowledge/dart-semantic-observer-action-failure-wrapping.md').read_text()
blocks = re.findall(r'```python\n(# DART_OBSERVER_TASK_HEADROOM\n.*?)\n```', source, re.S)
assert len(blocks) == 1
exec(compile(blocks[0], 'retained-observer-task-headroom-check', 'exec'))
DART_OBSERVER_TASK_HEADROOM_RUN
```

The command executes this exact authored fence without creating tracked output:

```python
# DART_OBSERVER_TASK_HEADROOM
import re
import subprocess
from pathlib import Path

base = subprocess.check_output([
    'git', 'show',
    'fda2020a3ef6e2269753a8e6e0a7b1276e28d133:docs/tasks/DART-STARTUP-READING.md',
]).decode('utf-8')
current = Path('docs/tasks/DART-STARTUP-READING.md').read_text()
homes = {
    'DART-STARTUP-READING.1.18': 'docs/knowledge/dart-callback-helper-recursion-identity-gap.md',
    'DART-STARTUP-READING.1.19': 'docs/knowledge/dart-hash-splice-pairing-gap.md',
    'DART-STARTUP-READING.1.20': 'docs/knowledge/dart-large-number-helper-corruption.md',
}

def node(text, leaf):
    match = re.search(r'^- ID: `'+re.escape(leaf)+r'`\n(.*?)(?=^- ID: |^## |\Z)', text, re.M|re.S)
    assert match, leaf
    return match[0]

payloads = {home: Path(home).read_bytes() for home in homes.values()}
fields_by_home = {}
for leaf, home in homes.items():
    old = node(base, leaf)
    fields = list(re.finditer(r'^  (Comprehension|Findings|Verification):[^\n]*(?:\n    [^\n]*)*\n', old, re.M))
    assert [field[1] for field in fields] == ['Comprehension', 'Findings', 'Verification']
    fields_by_home[home] = [field[0].encode('utf-8') for field in fields]
    expected = old
    short = leaf.removeprefix('DART-STARTUP-READING.')
    for field in fields:
        expected = expected.replace(field[0], f'  {field[1]}: Exact historical .{short} narrative: {home}.\n', 1)
    assert node(current, leaf) == expected, leaf

def exact(payloads):
    return all(payloads[home].count(field) == 1
               for home, fields in fields_by_home.items() for field in fields)

assert exact(payloads)
red = 0
for home, fields in fields_by_home.items():
    for field in fields:
        changed = dict(payloads)
        changed[home] = changed[home].replace(field, b'CORRUPTED CLOSED FIELD\n', 1)
        assert not exact(changed)
        red += 1
assert red == 9
assert subprocess.check_output(['git', 'diff', 'HEAD', '--',
    'doctrine/readme_stability/routes.jsonl',
    'scripts/check_task_tree_partitions.pl',
    'tools/check_task_narrative.py']) == b''
print('PASS three exact closed records/nine verbatim fields; nine corruption REDs; limits/tools unchanged')
```

After this preservation check, run `bash scripts/check_task_tree_metadata.sh`
and the ordinary staged integrity checks. The normal per-leaf commit must pass
all hooks again. Broader verification remains deferred to `.2.8.2`.
