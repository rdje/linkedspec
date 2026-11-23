---
id: dart-hash-splice-pairing-gap
title: Dart hash construction copies explicit splice tokens before pairing
answers:
  - "which Dart hash splice regression runs in canonical CI"
  - "does Dart hash splice proof execute fresh emitted modules"
  - "how does Dart hash splice proof reject missing cases or fake source"
  - "does Dart spec validation reserve flat_array as a builtin helper name"
  - "what is the Dart hash constructor splice token contract"
  - "does current Perl still reject hash flat meta map splices"
  - "which helper forms splice into Dart hash constructors"
  - "does Dart recognize harray as a builtin constructor alias"
  - "where is the exact Dart startup reading 1.19 record"
  - why does Dart hash flat produce a container text key
  - does Dart hash preserve pairs following a splice
  - does Dart hash support flat_array key value tokens
  - which task owns Dart hash splice order and duplicate repair
date: 2026-11-23
status: constructor carrier regression implemented; canonical receipt governs public closeout
tags: [dart, runtime, hash, harray, constructor, flat, splice, startup, defect]
evidence: "DART-STARTUP-READING.2.11.3 retains the unchanged29 fixture/original9 and4 boundaries. Five admission groups pass: real native/SpecFile probe, exact population and8 result corruptions,2 actual source/expectation counterexamples, validated native/restored plans repeated twice, independently analyzed fresh29 emitted modules with two calls each plus an actual emitted-source RED and restored GREEN. Ordinary discovery and explicit canonical CI run the authored consumer/probe/fixture. Whole exact canonical receipt is required at commit; broader FUTURE5 policies and other-backend admission remain separate."
reverify: "From dart, run bash ../tools/run_dart_project_data.sh test --concurrency=1 test/hash_constructor_splice_test.dart; source/probe/fixture and precise scope below. Public closeout also requires the exact staged canonical gate with the complete Dart gate selected."
---

# Hash splice pairing and ordering

Current contract and November23 observations are recorded below. The September9 intake and its replay assertions are historical.

## September9 dated intake

Dart evaluates all hash-constructor arguments, pairs their raw values, then separately
merges explicit map-splice arguments. A leading or middle map can therefore become a
host container-text key, consume the following key as its value and lose the following
ordinary field. Applying every map merge last also overrides a later authored duplicate.

A leading flat_array result is likewise paired as one container value. Hash splice
classification accepts flat and flat_hash, but omits flat_array; the merge path also
accepts only maps. The array constructor uses a separate token-expansion path.

The nine cases below use meta = {"a": 1} before the expression in a zero-regex Top action
edge targeting Done: /x/, on input x. This lets the edge select Done's regex; it does not
rely on entry matching Top's own regex. See [[top-rule-is-ordinary-rule-entered-first]].

| Expression | Dart native and reconstructed value | Perl facade value |
| --- | --- | --- |
| hash("a", 1, "b", 2) | {"a":1,"b":2} | {"a":1,"b":2} |
| hash("b", 2, flat(meta)) | {"b":2,"a":1} | null |
| hash(flat(meta), "b", 2) | {"{a: 1}":"b","a":1} | null |
| hash("p", 0, flat(meta), "b", 2) | {"p":0,"{a: 1}":"b","a":1} | null |
| hash(flat(meta), "a", 2) | {"{a: 1}":"a","a":1} | null |
| hash("a", 2, flat(meta)) | {"a":1} | null |
| hash(flat(meta)) | {"a":1} | null |
| hash(flat_array(["a", 1]), "b", 2) | {"[a, 1]":"b"} | {"a":1,"b":2} |
| hash("payload", meta, "b", 2) | {"payload":{"a":1},"b":2} | {"payload":{"a":1},"b":2} |

All Dart cases compile with empty helper-contract diagnostics and return matched=true,
cursor=1 on both carriers. Perl's six map-splice cases lower the complete body to
LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:hash and return null. Both the complete-body
call_spec_handler_subst output and Get's generated handler contain that sentinel;
runtime context has no last_error. Isolated return-only lowering lacks the preceding
binding-kind context and is not a reliable substitute for that complete-body proof.

The Perl flat_array control succeeds, as do plain pairs and the ordinary nested map.
Its map results are an already-owned helper-context limitation, not an expected
replacement for Dart's map-splice output. [[hash-helper-odd-arity-current-behavior]]
and FUTURE-PARITY-BACKLOG.5 retain those portable decision boundaries.
[[lua-flat-array-hash-splicing]] and [[lua-runtime-harray-construction]] record Lua's
ordered explicit-splice behavior; this slice does not freshly execute Lua.

## Repair ownership and proof limits

DART-STARTUP-READING.2.11.1 resolves exact expectations with the existing helper caveat
owner. .2.11.2 repairs the Dart splice stream and .2.11.3 owns carrier/public closeout
after startup .3/.4/.5. Preserve explicit syntax, ordinary nested values, last-authored
duplicate order, once-only evaluation and deep copying. Direct/receiver aliases, empty
and multiple splices, odd-shape policy and effect/copy controls require repair proof.

The 122 selected Dart tests pass, including existing emitted/CLI consumers; they do not
cover this newly measured boundary. New defect proof here covers native and SpecFile-JSON
Dart plus Perl's Get facade and inspected generated source. It does not establish fresh
Dart generated/emitted execution or other backend output.

## Historical intake replay

This recipe pins the September9 outputs. It was not replayed against an old checkout in this slice; its six Perl sentinel assertions no longer hold after the separate generic-flat repair. Use the current authored producers below for current behavior.

```bash
bash tools/project_data_run.sh python3 - <<'DART_HASH_SPLICE'
from pathlib import Path
import json
Path(".linkedspec-data/scratch/dart119-hash-cases.json").write_text("[[\"plain_pairs\",\"hash(\\\"a\\\", 1, \\\"b\\\", 2)\"],[\"trailing_map\",\"hash(\\\"b\\\", 2, flat(meta))\"],[\"leading_map\",\"hash(flat(meta), \\\"b\\\", 2)\"],[\"middle_map\",\"hash(\\\"p\\\", 0, flat(meta), \\\"b\\\", 2)\"],[\"leading_duplicate\",\"hash(flat(meta), \\\"a\\\", 2)\"],[\"trailing_duplicate\",\"hash(\\\"a\\\", 2, flat(meta))\"],[\"sole_map\",\"hash(flat(meta))\"],[\"leading_flat_array\",\"hash(flat_array([\\\"a\\\", 1]), \\\"b\\\", 2)\"],[\"nested_map_value\",\"hash(\\\"payload\\\", meta, \\\"b\\\", 2)\"]]\n")
Path(".linkedspec-data/scratch/dart119-hash-probe.dart").write_text("import 'dart:convert';\nimport 'dart:io';\nimport '../../dart/lib/linkedspec_dart.dart';\nvoid main() {\n  final cases = jsonDecode(File('.linkedspec-data/scratch/dart119-hash-cases.json').readAsStringSync()) as List;\n  for (final entry in cases) {\n    final expr = entry[1] as String;\n    final source = 'Top::\\n -> Done { meta = {\"a\": 1}; return($expr) }\\n\\nDone:\\n /x/\\n';\n    final row = <String,Object?>{'case':entry[0],'expression':expr};\n    try {\n      final spec = parseSpec(source);\n      final ast = parseActionExpression(expr);\n      row['diagnostics'] = resolveActionExpressionContracts(ast).diagnostics.map((d) => d.code).toList();\n      for(final carrier in ['native','spec_json']) {\n        final result=LinkedSpecRuntimeEngine(compileSpec(carrier=='native' ? spec : SpecFile.fromJson(spec.toJson()))).parse('x');\n        row[carrier]={'value':result.value,'matched':result.matched,'cursor':result.cursorCodeUnit};\n      }\n    } catch (error) { row['error']=error.toString(); }\n    print(jsonEncode(row));\n  }\n}\n")
Path(".linkedspec-data/scratch/dart119-hash-probe.pl").write_text("use strict;\nuse warnings;\nuse JSON::PP;\nuse LinkedSpec;\nmy $J=JSON::PP->new->canonical(1)->allow_nonref(1);\nopen my $fh, '<', '.linkedspec-data/scratch/dart119-hash-cases.json' or die $!;\nmy $raw; { local $/; $raw=<$fh>; } close $fh;\nmy $cases=$J->decode($raw);\nfor my $item (@$cases) {\n  my ($name,$expr)=@$item;\n  my $source=\"Top::\\n -> Done { meta = {\\\"a\\\": 1}; return($expr) }\\n\\nDone:\\n /x/\\n\";\n  my $row={case=>$name,expression=>$expr};\n  my %ctx;\n  eval {\n    $row->{lowering}=LinkedSpec::call_spec_handler_subst('Top',\"meta = {\\\"a\\\": 1}; return($expr)\");\n    my $emitted;\n    my $parser=LinkedSpec::Get(\\$source,runtime_ctx_ref=>\\%ctx,dump_parser_source=>1,parser_source_ref=>\\$emitted);\n    open my $out, '>', \".linkedspec-data/scratch/dart119-hash-$name.pl\" or die $!;\n    print $out $emitted; close $out;\n    my $input='x';$row->{value}=$parser->(\\$input);\n    $row->{context_error}=$ctx{last_error};\n    1;\n  } or $row->{exception}=\"$@\";\n  print $J->encode($row),\"\\n\";\n}\n")
DART_HASH_SPLICE
bash tools/run_dart_project_data.sh run .linkedspec-data/scratch/dart119-hash-probe.dart > .linkedspec-data/scratch/dart119-hash-dart.log 2>&1
bash tools/project_data_run.sh perl -Iperl .linkedspec-data/scratch/dart119-hash-probe.pl > .linkedspec-data/scratch/dart119-hash-perl.log 2>&1
bash tools/project_data_run.sh python3 - <<'DART_HASH_SPLICE_VERIFY'
from pathlib import Path
import json
cases=json.loads(Path('.linkedspec-data/scratch/dart119-hash-cases.json').read_text())
dart=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart119-hash-dart.log').read_text().splitlines()]
perl=[json.loads(line) for line in Path('.linkedspec-data/scratch/dart119-hash-perl.log').read_text().splitlines()]
expected=[
 {'a':1,'b':2}, {'b':2,'a':1}, {'{a: 1}':'b','a':1},
 {'p':0,'{a: 1}':'b','a':1}, {'{a: 1}':'a','a':1},
 {'a':1}, {'a':1}, {'[a, 1]':'b'}, {'payload':{'a':1},'b':2},
]
assert len(cases)==len(dart)==len(perl)==len(expected)==9
for index,((name,expr),d,p,value) in enumerate(zip(cases,dart,perl,expected)):
    assert set(d)=={'case','expression','diagnostics','native','spec_json'},d
    assert d['case']==p['case']==name and d['expression']==p['expression']==expr
    assert d['diagnostics']==[]
    assert d['native']==d['spec_json']=={'value':value,'matched':True,'cursor':1},d
    assert set(p)=={'case','expression','lowering','value','context_error'},p
    assert p['context_error'] is None
    emitted=Path(f'.linkedspec-data/scratch/dart119-hash-{name}.pl').read_text()
    assert p['lowering'] in emitted,(name,p['lowering'])
    if 1<=index<=6:
        assert p['value'] is None and 'LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:hash' in p['lowering'],p
    else:
        assert 'LINKEDSPEC_UNSUPPORTED_ACTIONIR_HELPER:hash' not in p['lowering']
        wanted={'a':1,'b':2} if index in (0,7) else {'payload':{'a':1},'b':2}
        assert p['value']==wanted,p
print('PASS nine exact Dart native/reconstructed results and nine source-backed Perl facade comparisons')
DART_HASH_SPLICE_VERIFY
```


## Closed startup reading .1.19 — preserved November23

These original reading fields are retained verbatim from clean fda2020a3.
Scope, baseline digest, tier, selected checks and commit stay in the task tree.
This is historical source preservation for observer2.8.1 commit headroom,
not fresh runtime verification or completion of the associated repair.

```text
  Comprehension: Explicit writes and helper mutations guard identity before evaluating operands; push distinguishes implicit edge/rule accumulators from explicit targets. Array construction expands explicit splice values while hash construction pairs raw arguments before a map-only merge. Diagnostic/logical arity checks precede effects; fluent receiver dispatch selects copied typed views. Split/substitution/end mutations rebind only their documented statement shapes. Capture helpers project through source authority, update marks/cursors only after successful projection, and boundary capture selects the earliest valid target match. Eager logical arguments differ from lazy coalesce. The range ends inside passive action-child tracing; .1.20 finishes dispatch and begins supporting value helpers.
  Findings: Nine Dart native/reconstructed controls and nine source-backed Perl comparisons establish constructor splice pairing/order loss. Leading/middle map splices create container-text keys and lose fields; late map merging defeats authored duplicate order; flat_array is not recognized as a hash splice. Perl's flat_array control succeeds, while six map forms lower to its already-owned unsupported hash sentinel. New .2.11.1-.2.11.3 own Dart contract reconciliation, repair and carrier/public proof alongside FUTURE-PARITY-BACKLOG.5, which also already owns the three dropped array-transform rebindings seen here.
  Verification: Read interpreter 5175-6674 in six complete 250-line outputs. All 1,500 fragments / 43,446 bytes remain baseline-identical with pinned digest unchanged. All 122 selected tests pass, including existing emitted and CLI consumers. Nine exact native/reconstructed outputs and nine Perl facade/source comparisons pass; new Dart emitted or other-backend results are not inferred. The splice-classifier diagnostic excerpt beyond 6674 adds no whole-file reading credit. Exact ranges, retained evidence, doctrines, histories, Knowledge and rendered-book proof belongs to this commit.
```


## Contract activation — November23

DART-STARTUP-READING.2.11.1 activates from clean80039216c9 after actual normal67883 exit0/all11/post-pointer/brief0/clean. Existing catalog/flow-helper and dated Lua records specify syntax-directed explicit constructor splicing, ordinary nested values, left-to-right evaluation and last-authored duplicate values. Freeze independent expectations and reverify current public Dart/Perl observations before implementation2.11.2. Preserve the nine original sources and all broader FUTURE-PARITY-BACKLOG.5 odd-arity/map-to-array order decisions. Full carriers/public admission stay2.11.3-owned. No runtime code or generated format changes in this contract leaf. Exact closed1.30 narratives route verbatim to their existing semantic card for required capacity; the preservation fence now retains ten complete records/thirty fields/corruptions and all original contracts/limits.


## Resolved paired-token contract — November23

DART-STARTUP-READING.2.11.1 freezes the authored fixture
`dart/test/fixtures/hash_constructor_splice_contract.json`:29 literal expectations,
including the unchanged nine original bodies/carrier and twenty focused extensions.
These expectations come from the existing helper catalog, flow-helper chapter and
Lua's dated syntax-directed splice contract, not from accepting current Dart output.

- Evaluate arguments once in authored order. Explicit direct or terminal receiver
  `flat`, `flat_array` and `flat_hash` results contribute their Array members or
  Hash key/value entries to a constructor token stream before pairing.
- Ordinary aggregates occupy one copied value position. Empty explicit splices
  contribute no tokens. Pair the resulting stream, rather than raw arguments.
- A later authored pair or splice overrides an earlier duplicate value. Constructed
  nested values stay isolated from subsequent source writes under Dart's existing
  recursive-copy contract; a source evaluated before a later rebind keeps its value.
- Map insertions in this fixture occur between complete pairs. Ordered Array tokens
  can bridge a key/value position while leaving a paired final stream. This selects
  no portable map-to-array iteration sequence or unpaired-token policy.

The independent examples cover leading/middle/trailing and multiple splices, both
Array and Hash sources, direct/receiver forms, duplicates, empty sources, ordinary
nesting, Bool/null/zero, evaluation order, source snapshots and nested isolation.
`hash` is the current Dart constructor name. Inventory finds `harray` unresolved;
this repair grants no new builtin name or user-function namespace collision.

Four separate boundary inputs retain removed-selector rejection, current direct
odd-arity behavior, expanded odd tokens and the name inventory. Only the first is
a portable rejection assertion here. Broader odd-arity/wrong-source/flat-arity and
map-list ordering remain FUTURE-PARITY-BACKLOG.5-owned; observed compatibility
outputs do not decide those policies.

## Pre-implementation November23 baseline and resolved peer/source investigation

The Dart public producer completes all33 rows with empty stderr. All29 positive
bodies have no helper-contract diagnostics, match input x at cursor1 and agree
between native and SpecFile reconstruction. Twenty differ from the independent
values; nine match. The ordered-effect case already reports KVSTW while losing
constructor fields, distinguishing evaluation order from the pairing defect.
Removed `hash(meta)` rejects at compile before execution with
`aggregate_selector_removed`. Direct odd input retains only its paired prefix;
expanded odd input currently returns an empty object. Those last two are dated
Dart observations, not portable expectations. `harray` reports unknown_helper.
No Dart runtime implementation or emitted/full carrier proof is claimed.

Current Perl public Get returns all nine original expected values, with no context
error and no complete-body hash sentinel. The historical discrepancy is explained
by the existing SPEC-LANGUAGE-SELF-CONTAINMENT.1.1.6 generic-flat repair after the
September intake: [[perl-generic-flat-runtime-values]] and
[[perl-hash-constructor-nested-values]] retain its owner and mechanism. Current
MethodLowering's typed generic-flat branch evaluates once and dispatches on Array
versus Hash before exposing members in constructor list context. This is fresh
nine-case evidence, not fresh proof of the earlier whole suite or other contexts.

The first source observer reported false whole-body inclusion even for plain pairs.
Actual public Get capture shows why: `perl/LinkedSpec/ActionIR/MethodLowering.pm:1864` wraps assignment with
binding-presence bookkeeping, while direct substitution leaves that prefix bare.
The returned constructor lowering is unchanged. The corrected producer checks its
actual return suffix from the complete-body lowering against captured emitted
source: all nine match. It claims return-payload inclusion, not whole-body/module
identity or fresh emitted execution. The original failed inclusion observations
remain a separate uncredited epoch; they are an instrument error, not product RED.

Run from the repository root, redirecting outputs into ignored repository storage:

```sh
bash tools/run_dart_project_data.sh run tools/probe_dart_hash_splice.dart --check dart/test/fixtures/hash_constructor_splice_contract.json
bash tools/project_data_run.sh perl -Iperl tools/probe_perl_hash_splice.pl dart/test/fixtures/hash_constructor_splice_contract.json
```

At the pre-implementation baseline, Dart --check exited1 for the twenty unimplemented expectations; ordinary
collection without --check exits0 and reports observations. Perl exits0 with all
nine values and actual emitted return inclusions. Neither command is a canonical
CI or cross-backend admission gate. Implementation2.11.2 below makes the Dart
expectations pass without changing them. Carrier/public2.11.3 owns full supported
routes, registration of the authored probe/fixture and designated canonical proof.


## Implemented Dart repair and focused proof — November23

DART-STARTUP-READING.2.11.2 activates from clean contract commit e3850691b
(normal96413 terminal0/all11/post-pointer/brief0/clean). `_callHash` now evaluates
each argument once, immediately copies its contribution and expands authored
splice values through the existing container-token helper before pairing.
The second, out-of-order map merge is removed. Pair insertion follows the copied
token stream, so ordinary nested containers, earlier source snapshots and later
duplicate values retain their intended values.

Hash classification keeps existing flat/flat_hash roles and adds the catalog's
one-source `flat_array(source)` / zero-extra `source.flat_array()` shape.
The existing variadic `flat_array(array("p","q"),"r")` Hash-value regression
remains an aggregate value. This preserves compatibility while its broader arity
policy stays with FUTURE-PARITY-BACKLOG.5; it does not define variadic portability.
A needed once-only snapshot is taken before later arguments can mutate its source.

The unchanged fixture and producer complete the same33 rows. All29 positive
expectations now pass on both native and SpecFile reconstruction, with empty
helper diagnostics, matched=true and cursor1. This resolves the original20 RED
while keeping the nine previously matching controls. The ordered-effect value
remains KVSTW; nested-source mutation and earlier-source snapshot controls pass.
Removed hash(meta) still rejects during compile with aggregate_selector_removed.
Direct odd input and expanded odd tokens currently retain only the paired prefix;
the expanded-odd observation changed from an empty object when its list began to
splice. Neither observation selects the portable unpaired-token policy. Harray
inventory remains unknown_helper, with no new builtin alias.

Six selected existing Array/Hash-helper and uniform-binding tests pass, including
variadic Hash-value compatibility, ordinary constructors and selector rejection.
Selected fatal analysis and format pass. Run from the repository root:

```sh
bash tools/run_dart_project_data.sh run tools/probe_dart_hash_splice.dart --check dart/test/fixtures/hash_constructor_splice_contract.json
cd dart
bash ../tools/run_dart_project_data.sh test test/runtime_interpreter_test.dart test/uniform_binding_contract_test.dart --name '^(executes (array|hash) helpers.*|exact aggregate selectors fail at the Dart compile boundary|dead fluent and unused function selectors also fail compilation|generated boundaries reject caller-constructed selector AST|retained aggregate constructors and literals still execute)$'
```

These are focused implementation checks. Generated-plan/fresh emitted routes,
source/population controls, permanent registration and canonical/public admission
remain2.11.3-owned; no new Perl or other-backend admission is inferred. The original
nine-case Perl comparison remains dated contract-leaf evidence. Exact closed1.31
narratives move verbatim to their existing semantic card only for required task
capacity, extending the source-preservation fence to eleven records/thirty-three
fields/corruptions without changing original goals, acceptances or limits.


## Supported carriers and recurring admission — November23

DART-STARTUP-READING.2.11.3 activates from clean repair commit6d79b3cbb
(normal53102 terminal0/all11/post-pointer/brief0/clean). The authored consumer
`dart/test/hash_constructor_splice_test.dart` retains the exact ordered29 case
identities, original9 population, original carrier and four separately scoped
boundary inputs. Fixture, probe and runtime bytes remain unchanged from6d79b3cbb.
Ordinary Dart test discovery and the explicit hash-constructor stage in
`tools/run_ci_local.sh` execute the consumer. The canonical preflight requires
all three authored input/producer/consumer paths.

Five focused groups pass. The actual probe --check process returns all33 rows;
all29 positive values/diagnostics/match/cursor controls pass natively and after
SpecFile reconstruction. Eight altered result rows independently reject omitted
or duplicate identities, wrong values, false matches, wrong cursors, a premature
selector failure, a different selector failure and Bool-to-zero substitution.
Two separate ignored fixture copies change the actual body or expected value;
the real probe exits1 and returns the distinguishing observed value in each case.
This tests the producer, rather than accepting precomputed expected transcripts.

Validated generated plans execute each case twice from both native and JSON-
restored specs, including ordered effects, early snapshots and nested isolation.
A fresh offline caller package imports29 actual emitted modules. Fatal analysis
passes and each module executes twice against the independent expected values.
Replacing the actual first module with different emitted body code but the same
logical source identity changes both observed values and fails the original
oracle. Restoring the original module then passes all29 again. No whole-module
identity is inferred from descriptive source text, and no Perl success is inferred
from these Dart carriers. The two original odd-token probes retain observations,
not portable value expectations; removed-selector rejection is checked at the
precise compile phase, and harray remains an unknown builtin.

`_checkFunctionRegistry` in `dart/lib/src/validation/spec_validator.dart` already
rejects user function names colliding with known helpers/controls; flat_array was
already reserved. Runtime function resolution retains valid other names before
helper dispatch. This repair introduces no new builtin name or alias. Existing
variadic Hash-value compatibility retains its original focused owner/evidence;
the complete Dart component gate includes its existing regression.

The fresh caller uses a relative path dependency and ignored repository-volume
storage. Its uniquely owned files are removed after each completed test; the
source recipe regenerates them. The output destination is declared in the artifact
policy. An actual forced addition in a private index/object store rejects the
output under the existing base policy, while authored input passes and the real
index remains unchanged. No generated modules, captures or proof payloads enter Git.

Run the recurring consumer from the repository root:

```sh
cd dart
bash ../tools/run_dart_project_data.sh test --concurrency=1 --reporter expanded test/hash_constructor_splice_test.dart
```

At public closeout, stage the exact complete candidate and run the canonical gate
in approved host execution after checking total host RAM:

```sh
LINKEDSPEC_RUN_DART=1 bash tools/run_ci_local.sh
```

Its exact-candidate receipt and normal hooks govern admission. The complete Dart
gate supplies component analysis/format/tests, default/POSIX primary CLI and full
corpus checks. Neither the focused five groups nor a Dart carrier result alone
establishes whole-project or other-backend verification. Broader odd/flat-arity/
wrong-source/map-list policy remains FUTURE-PARITY-BACKLOG.5-owned. Exact closed1.32
narratives retain36 source/corruption controls over twelve records under unchanged
contracts/limits; this is only the task-capacity prerequisite for this leaf.


### First canonical boundary and minimum storage prerequisite

Canonical92786 passed all11 doctrines, artifact26 and the source/Knowledge controls,
then stopped1 in document-pressure-restoration storage review before backend/Dart/
CLI/corpus execution. The exact Perl temporary-owner census reported only
`t/mixed_marker_control_perl.t`, `t/mixed_value_if_while_perl.t` and
`t/mixed_value_switch_perl.t` as unexpected. Their existing File::Temp directories
already use repository-local scratch and CLEANUP; the curated inventory omitted
the new producers. This leaf owns only those three required declarations and
focused census/review proof before a new exact canonical attempt. The broader
Perl recurring-suite registration/formal closeout remains2.9.2-owned and deferred.
The failed log remains separate and supplies no success receipt or full-gate claim.


The minimum repair adds exactly those three sorted entries to
`doctrine/project_data_storage/perl_temporary_owners.json`, preserving all prior
members and the original schema/owner. The exact census now passes38 files;
storage_inventory.py's four exact populations and distinguishing rejection controls
pass, as does the real Perl allocation/device/trace/CLI-workspace cleanup oracle.
The test producers and allocation paths are unchanged. A separate complete
canonical retry is still required; original failed log/epoch is retained.

The original top-level document-pressure-restoration review now exits0 as well,
including its input/snapshot/history corruption controls. This is focused proof
of the repaired failed boundary, not a substitute for the complete canonical retry.

### Second canonical boundary and exact source views

Retry30661 passes that storage review, all eleven doctrines and the source controls,
then stops1 in isolated historical-objective recovery on an unreviewed action
parser. The existing scanner image predates committed mixed-controlcd780. Focused
checks also reject the interpreter's committed observer/control/hash successors
and this candidate's CI/Perl-owner edits. This leaf owns only their exact source
admissions needed to finish constructor qualification. Product sources stay fixed.

The source checker passes with every earlier control population retained and
eleven new constructor/four runtime denials. The complete isolated producer62367
then exits0 after repairing one missed predecessor-view caller. Original134
inputs/84,613,241 bytes,22 recovery controls,714 governance denials and zero healthy
forbidden reads/writes remain. These are historical-integrity/source checks, not
fresh runtime execution or a whole canonical result. Exact stages, original Git
validators, the independently checked switch-fixture evolution and limits live in
[[three-objective-language-readiness]]. A new complete staged canonical run is
still required; both failed canonical logs remain separate and uncredited.


### Third canonical boundary: current native diagnostic statements

Retry32723 passes storage, all eleven doctrines and isolated historical recovery,
then the exact five-group Dart hash stage. It later fails the91-suite private
factory population: three native consumers differ in20 fatal line coordinates,
and the pipeline fixture exits after1988 assertions because its exact dispatch
matcher predates the early-switch fallback arm. The failed32198-test run has no
receipt and does not prove the later complete Dart component/CLI/corpus stages.

Committedba129 inserted four lines before unchanged validation statements;
committed2f0 moved the same ordinary callback selection and arguments into its
fallback arm. This leaf repairs only those reached test prerequisites. The
pipeline helper admits the exact old and current statements in the same unique
routine; actual native invocation independently identifies its diagnostic site.
Its existing changed/duplicate statement, foreign/duplicate routine, file, line,
kind and message controls still reject weakened comparisons.

The three consumers reuse FactoryHistory's same-routine unchanged-statement
mapping and full-row comparison. New authored recipes pin the original5.0,
5.1.0 and5.1.1 Git revisions and unchanged instruments. Each regenerated warm/cold
observation matches the complete original local payload before untracking it.
Only these three verified generated outputs lose tracking; local bytes remain,
with exact ignored destinations and an artifact declaration. Tests regenerate
from the recipes rather than read the outputs. Missing history still fails
explicitly; this is same-host replay without a portable toolchain claim.

Focused four fixtures pass4202 assertions, and the existing coordinate
shift/changed-statement/routine/two-wrapper controls pass. Broader artifact/history
repair remains deferred; a fresh complete staged canonical run is required.

```sh
bash tools/run_python_project_data.sh tools/factory_history.py control_foundation --check-retained
bash tools/run_python_project_data.sh tools/factory_history.py control_expansion --check-retained
bash tools/run_python_project_data.sh tools/factory_history.py control_attached --check-retained
bash tools/project_data_run.sh prove -Iperl t/actionir_control_foundation_capture.t t/actionir_control_expansion_capture.t t/actionir_control_attached_capture.t t/actionir_factory_capture.t
```

The optional --check-retained commands compare preserved local migration bytes;
ordinary tests require only the declared Git source objects and authored sources.
