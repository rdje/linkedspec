---
id: dart-recognition-effect-enforcement
title: Dart validates executable recognition effects before child work and preserves staged return isolation
answers:
  - is Dart recognition effect validation connected to compilation and execution
  - how does Dart reject structural action and blind recognition effects
  - why does trim_each in a statement reject inside recognition but its value form succeeds
  - does recognize_once publish the child payload through retv before commit
  - are Dart recognition tokens checked before executing an attempted child
  - how does Dart validate caller constructed compiled recognition state
  - why are seven legacy names absent from the recognition helper assignments
  - are recognition token match and payload bindings rule local outside lifecycle I
  - do repaired Dart recognition effects survive reconstructed generated and freshly emitted carriers
  - does the Dart emitter serialize execution actionAst or normalized source bodyElements
date: 2026-11-20
status: implementation and focused carriers complete; full DART-STARTUP-READING.2.4.3.2 deferred
tags: [dart, recognition, effects, compiler, runtime, staging, contract]
evidence: "DART-STARTUP-READING.2.4.2 replaces the observation-only JSON scan with typed graph and interval validation. The strict authored oracle passes all60 cases. Four focused files pass102 tests, including live mutable-state controls, missing/repeated/post-terminal preflight, contextual statement mutations and retv isolation. Changed-file analysis passes. Broader carrier/public/canonical proof is not inferred."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test test/recognition_effect_carriers_test.dart test/recognition_effect_policy_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh test test/recognition_effect_policy_test.dart test/recognition_effect_expectations_test.dart test/recognition_transaction_contract_test.dart test/recursive_observation_contract_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh run tool/recognition_effect_oracle.dart"
  - "bash tools/run_python_project_data.sh tools/check_recognition_transaction_contract.py"
---

## Shared policy and executable graph

`dart/lib/src/action/recognition_effects.dart` assigns the closed neutral vocabulary
to typed expressions, evaluated operands and statement profiles. The explicit
helper assignments match every one of the neutral contract's250 helper rows.
Seven source-boundary compatibility names in the broader Dart known-name set are
retired; their recognition effect remains unknown. The recurring test freezes
that exact difference rather than granting new names permission by default.

`dart/lib/src/compiler/recognition_effect_policy.dart` builds actual rule and
registered-function graphs from payload ASTs and structural action/blind targets.
Function calls remain dynamic_callable while their bodies also contribute effects;
this preserves the earlier binding_write diagnostic for observation inside a
called function. Inert codeblock data does not contribute executable bodies or
attempt roots. Complete switch bodies retain their ordinary statements, while
legacy body-null projections keep their existing path.

Compilation validates every recognize_once root, transitive rule/function closure
and owner checkpoint-to-terminal interval. Direct/mutual recursion reaches a fixed
point. Owner analysis retains alternative active/terminal states through attached,
marker and inline control paths; it does not prune according to input or constant
conditions. Initial lifecycle payloads run first; non-initial payload states close
conservatively across possible repetition/selection. Intrinsic result bindings
are exempt; ordinary writes while active are not. Unknowns fail closed. Existing
compiler diagnostics retain `code:effect owner=... target=...` spelling and missing
observation-rule errors retain their established code.

`compileSpec` calls the policy after existing serialized-state contracts.
`LinkedSpecRuntimeEngine._parse` validates actual compiled state before rule entry.
Fresh attempted/active child dispatch checks the current graph again; changed ASTs
cannot borrow stale contracts/source/body metadata. The neutral authority's
classifyEffects method now delegates to the same stateless graph function used by
production, without constructing a fake source authority.

## Runtime boundaries and contextual mutations

Typed statement/expression/helper boundaries reject forbidden work while a token
is active. Mutation publication, output and callable invocation also check after
evaluated operands, since an operand can open a transaction. Direct intrinsic
bindings remain permitted and register with the existing rule-local scope in all
payload phases. An I/E control found that E previously overwrote all three caller
names with null, true and the child payload; that observed RED is repaired. Token,
match-result and commit-result bindings now temporarily shadow and restore caller
bindings on rule exit. This uses rule-local lifetime handling, not transaction
snapshots of arbitrary bindings. A value block that completes its transaction before
its enclosing ordinary assignment remains valid; one leaving it active rejects.

The value helper trim_each is pure. Its dropped-value statement form with a bare
array target updates the binding through the runtime's statement lowerer and adds
aggregate_write. The same profile applies to filter_nonempty, lowercase_each,
uppercase_each, uniq, split_each and filter_match at their supported arities.
Void scalar-target substr/regex_subst substitution adds binding_write. Value forms
retain their original helper effect. Normal action lists honor the typed dropsValue bit. Immediate value scopes and
function/callback bodies use the executor's final-value role; nested control bodies
retain their statement role. Classification carries both modes. A pure final
value-block transform initially produced a false rejection (observed RED); the
final test admits it and rejects a non-final transform, even with a forged false
dropsValue bit. Source text and descriptive contracts do not authorize those roles.

The initial ordinary trim_each control returns trimmed data, while its recognized
variant wrongly compiled: an observed RED before the profile repair. New tests
retain the ordinary mutation, reject the recognized statement and admit detached
value transforms. Scalar substitution has an ordinary successful control and a
recognition rejection too. No neutral schema/helper reassignment was made.

The authority's validateAttempt shares its ownership/status check with attempt.
The interpreter calls it before child dispatch. Trace controls show no attempted
Probe entry for missing, repeated or post-terminal token use, while the ordinary
call control does enter Probe. Existing exact token diagnostics remain intact.

The recognized child's payload also used to overwrite the caller's retv, including
through nested ordinary calls. A public native rollback control returned child
instead of prior: observed RED. The attempt now saves/restores the caller register
around child execution, including errors; the token alone stages the child value.
Commit explicitly returns it. This is parser-register isolation, not binding or
object rollback; cursor/boundary/invocation-mark snapshots retain their scope.

## Evidence and limits

The original60-case strict oracle moved from45 gaps to GREEN. The final102-test
selection includes the authored intake plus the existing recognition/observation
consumers; their existing emitted controls execute, but new negative/staging
carrier admission is still2.4.3-owned. Marker owner-interval and switch common-tail
controls exposed intermediate REDs before the final path interpretation. Four
runtime guards are distinguished by changed owner statements after admission;
another callback changes a child's AST after admission, and a changed value
operand opens a transaction before its pending assignment. Exact code/effect and
absence of forbidden output are asserted. These finite mutations are not a claim
about every possible concurrent host modification.

Only ordinary source effects and the bounded captured-output/raw-state controls
are executed. Unsafe source negatives whose compile rejection is absent are never
run by the oracle. The final private/native checks do not constitute full CI,
complete cross-backend proof or a historical replay of the final new test file
against an old implementation. Authored producers/expectations stay in Git;
generated programs, logs, book output and SDK caches stay ignored and local.

For fresh file-CLI controls, export authored source programs with the oracle's
`--programs` option, save pure_falsey_commit and output under ignored storage, and
invoke the documented primary command with `--spec-file ... --input x`. The pure
case exits0 with `false\n` and empty stderr; output rejects at compilation, exits1
with empty stdout and `linkedspec: parser compilation failed\n`. A missing-token
source compiles but exits1 at invocation with the corresponding invocation error,
empty stdout and no child output. The three current file-process controls pass.

[[dart-recognition-effect-executable-contract]] owns the authored graph contract.
[[dart-recognition-effect-integration-gap]] retains the original diagnosis and
producer. Perl callable/owner omissions remain pending2.4.4; other backends keep
their separate owners. Full integrated verification stays startup51.1 after the
agreed product repair set. No public API, descriptor, generated format or submodule
pin changed in this leaf.

## Focused supported-carrier integration — 2026-11-20

DART-STARTUP-READING.2.4.3.1 adds
`dart/test/recognition_effect_carriers_test.dart`:18 groups pass, and its combined
selection with the effect policy passes94 tests. The strict oracle remains60/60;
changed-file analysis passes. This advances focused carrier evidence only. The
earlier implementation counts above remain their own bounded selection, and full
direct-dependent/public/canonical closeout stays2.4.3.2/51.1.

Eight source negatives are reconstructed through normalized SpecFile JSON before
compilation. Positive native/reconstructed/generated routes preserve false payloads,
detached final-block transforms, inert forbidden bodies, rollback/commit retv
isolation and ordinary writes after a terminal. Non-final statement mutation still
rejects. A graph derived from actual typed payloads and action/blind targets rejects
the transitive Leaf binding write; deleting that real edge admits the disconnected
control. Native and saved-plan execution reject the complete changed graph before
matcher/output observations. A generated output callback also changes the child
after admission, and the live guard rejects before forbidden output.

Ten fresh emitted modules are independently analyzed and run in one offline probe
package: six positive cases, three forbidden-source loads and one detachment case.
The emitter serializes source bodyElements, reconstructing them through
SpecFile.fromJson/compileSpec when the module is first used. Replacing those source
elements with forbidden binding, statement or output work therefore fails at load
with the existing generated compile wrapper. Replacing only execution actionAst
can safely emit the original pure source instead. This is explicit source
detachment, not permission for the replaced AST to run. Generated runtime rejection
retains its existing execution wrapper and source identity. No public format or
production change was needed. Scratch modules/package/cache are repository-derived,
ignored and deleted after each test; logs are local output. No historical replay
of the new consumer against the pre-repair implementation is claimed.
