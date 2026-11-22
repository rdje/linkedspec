---
id: perl-recognition-executable-operand-effects
title: Perl recognition effects traverse authored executable operands and keep callable bodies inert
answers:
  - does Perl reject functions and contextual callbacks nested in recognition return values
  - why did Perl recognition policy miss calls inside RETURN payloads
  - how does Perl recognition policy distinguish inert literal bodies from executable operands
  - does Perl recognition effect repair change public descriptor metadata
  - where does Perl collect complete authored action sources for effect validation
  - does Perl enforce owner effects between checkpoint and terminal
  - why did attached Perl branches lose recognition terminals
  - why does conditional recognize_once report no attempt on Perl
  - how are exclusive dispatch assignments classified in recognition effects
date: 2026-11-22
status: operands/selected owners/carriers focused-checked; broad verification pending
tags: [perl, recognition, effects, compiler, callable, ActionIR]
evidence: "4.1: new21/selected79 and all250 helper assignments PASS. 4.2.1: focused owner27/dependents79, syntax and fresh emitted2 PASS; initial owner REDs and attached-terminal false rejection repaired. Later sequencing was pending at4.2.1; current completion is linked below. Carrier4.3 is now focused-checked; broad verification remains pending."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/recognition_owner_effects.t t/recognition_nested_effects.t t/recognition_transaction_perl_contract.t t/recursive_observation_perl_contract.t"
  - "bash tools/project_data_run.sh perl -Iperl -c perl/LinkedSpec/RecognitionEffects.pm"
---

Carrier4.3 now passes9 composed Get/file-CLI/emission groups, with14 generated-source
contract groups, syntax and exact book-source agreement. Three fresh modules are
reused twice; [[perl-recognition-effect-carriers]] owns the recipe and limits.

Later canonical24.2 exposes a duplicate binding effect on the exclusive staged
marker annotation. Current repair and original143-test preservation are owned by
[[perl-staged-ast-enrichment-carriers-admission]]; the historical21-group proof
below keeps its original scope.

Literal/admission4.4 now passes focused84 groups plus four selected Phase0 groups
and bootstrap. Statement/control constructors and immediate handler rejection
are canonical in [[perl-literal-predicate-admission]]. Conditional4.5 now has
focused repair in [[perl-conditional-recognition-attempt]];4.6 is focused-checked in
[[perl-and-per-regex-lifecycle-dispatch]]. Broad proof remains open; readiness
[[recognition-entry-source-consistency]] owns the newly exposed entry discrepancy.

## Selected-handler update — November20

Non-REP lifecycle paths now have focused repair2.4.4.2.2.1; final22/5/106, syntax,
fresh emitted2 and book2 pass. REP2.2.2 now adds focused33/direct133, syntax and
eight emitted controls; [[perl-recognition-repetition-owner-flow]] owns its
counted paths and dedicated binding repair. Earlier
sections retain their original boundaries. Actual selected-IR flow, reference
replay limits and P1 per-regex-only dispatch4.6 are canonical in
[[perl-recognition-selected-handler-flow]].

## Mechanism and repair

Get/return_descriptor originally accepted a recognized child's
`return(ident(7))` and `return(with(1) { return(value) })`. Both produced only a
canonical RETURN event, with the executable call stored as text in args.payload.
RecognitionTransactionPolicy classified that top-level event as staged_return
without inspecting its value. The new regression observed ten callable misses
through return, array/hash/index/block/control/fluent operands and callbacks.
No unsafe negative body was executed.

Nested inert data exposed the opposite error: the unmatched scanner event for
`call(Missing)` inside `return(is_defined({|| obs=observe_recognition(call(Missing)) }))`
was added to the graph and caused recognition_unknown_effect. The actual literal
body is data and never dispatches Missing during construction.

The compiler now supplies a private source sidecar to RecognitionTransactionPolicy.
RuleIR::EmitContext records the existing authored source units already passed to
its action rewriter. Those units preserve full expression/control ownership and
already separate exact compiler-created bridge/marker code from authored code.
Collection is local to the compilation, resets at each rule-emission frame and
is absent from public descriptors and emitted source. It does not reconstruct
action ownership from overlapping scanner snippets or introduce a new wire field.

RecognitionEffects parses these units through the existing ActionIR AST parser
with the current function registry. Its explicit helper assignments match the
neutral250 call rows and new names remain unknown. Registered function calls and
supported callback invocation are dynamic_callable; static rule calls extend the
recursive graph. Only evaluated typed operands contribute effects. Literal and
metadata-approved final callback bodies remain inert data. Complete attached
control bodies are traversed without counting their descriptive projections twice.
Unknown nodes fail closed. Dedicated transaction results stay exempt from ordinary
binding writes, and their static operands are not eagerly evaluated.

Statement transforms with bare targets add their actual aggregate mutation;
void scalar-target substitution adds binding_write. Immediate value-block final
expressions retain value semantics. Existing structural dependency references
still close the rule graph, and the existing ordered portable diagnostic selection
is retained. Legacy direct policy callers without the private source sidecar keep
their previous canonical-event path; normal Get/emission uses the authored units.

## Verification boundary and limits

The consumer checks the closed helper assignments, negative source construction,
pure values and inert data, and ordinary registered calls. Two freshly emitted
positive modules execute in independent Perl processes. The selected recognition
and recursive-observation consumers are direct dependents; broader verification
remains deferred. The final selection passes79 groups across three files, including21 in the new consumer; changed-module syntax passes. No complete feature admission is inferred.

Initial positive fixtures used an E hook omitted by the selected Perl handler
shape; emitted dumps showed that mechanism. Corrected controls use an executable
I path. A cross-rule array visibility assumption was removed from a detached-value
control, an unsupported duplicate definition was removed, and the independent
process footer was corrected. These fixture errors are not counted as product
defects or evidence that the missing callable rejections were repaired.

Owner checkpoint-to-terminal effects remain DART-STARTUP-READING.2.4.4.2. Focused
carrier/public closeout remains4.3 and full direct-dependent/canonical verification
remains2.4.3.2/51.1. Existing token lexical-order21, invalidation38, boolean-kind39
and unwind40 retain their separate owners. No transaction snapshots, runtime
authority, public API/descriptor/generated format, rollout or submodule pin changed.
The new consumer is not a historical replay of all final cases against old code.
Generated probe source, packages and logs remain ignored repository-local data.

Related: [[dart-recognition-effect-executable-contract]],
[[perl-recognition-transaction-integration]], [[cursor-transaction-authored-contract]].

## Owner intake and separate standalone defect — November20

Initial Get controls accept14 forbidden owner placements before repair: ordinary
writes before/after attempt, aggregate/void-transform/substitution effects, output,
registered calls, attached/marker conditions, unbounded control, transitive ordinary
calls, consecutive initial chunks and a later E hook. These are compile-only
negative observations. The complete owner repair is split into4.2.1 initial/control
intervals and4.2.2 actual later handler sequencing; neither intake closes it.

A healthy attached-terminal proposal instead reports recognition_terminal_required:
the descriptor contains IF/ELSE but no nested rollback events. The first slice
needs a private typed event view to expose those terminals. Existing quoted-token,
cached-regex and runtime token defects retain their separate owners.

The proposed active-safe statement `is_defined({|| print("NEVER") })` exposes a
separate lowering/admission defect. In an I block between checkpoint and attempt,
Get returns CODE but runtime_ctx_ref.last_error reports rule_handler_compile;
the emitted handler retains raw `{||` syntax and invocation returns undef. Returning
the same predicate is already healthy in4.1. An inline literal in an attached
if condition has the same handler failure. DART-STARTUP-READING.2.4.4.4 owns P1
intake/fix after4.3: establish statement/control profiles, provide correct
lowering or clear rejection, and make failed handlers visible at admission.
The healthy owner control constructs cb before checkpoint and uses
if(is_defined(cb)) afterward. Read and mark statements independently return0.

A suspected partial-source emission issue was falsified: the rejected nested
function source produces a structured exception and no returned source. No
emission defect or history-repair task is inferred from static code inspection.

## Initial owner intervals — focused repair4.2.1

RecognitionOwnerEffects walks the typed initial units in execution order with a
set of unallocated/checkpoint/attempted/terminal states. A shallow effect guard
runs before and after evaluated operands, so an operand cannot open a transaction
and leave its enclosing write unguarded. Static rule effects use the existing
recursive closure. Direct intrinsic-result binds remain dedicated operations.
Ordinary writes before allocation or after a terminal remain valid.

Attached and marker if/switch forms retain every possible branch, without using
matcher input to prune paths. Switch common statements execute in lexical order;
case tests after a selected branch are skipped. Immediate blocks retain local
return states, lazy coalescing retains earlier stop states, and inert literal or
metadata-approved callback bodies remain data. This is initial-unit analysis,
not the later selected-handler model, subsequently implemented by4.2.2.

A private typed token-event view exposes attached-body terminals omitted by the
old scanner projection. Basic single-token/static-target/raw-use checks remain;
actual typed control paths check terminal linearity. When both old and new paths
reject, the old invalid-program diagnostic wins. Later-phase transaction shapes
retain their existing validator until4.2.2. No public metadata/wire field changes.
Quoted-token/cached-regex21 and runtime38/39/unwind40 remain separately owned.

The baseline intake observed14 forbidden owner placements (13 initial, one later
E hook) admitted, and a healthy attached-terminal form falsely rejected. The
later E witness was retained for4.2.2, now implemented separately. Focused checks pass106 outer groups: the final owner27 consumer plus79
direct-dependent groups, with two independently executed fresh
emitted positive controls. Invalid emission returns no source and retains the
existing generated_source_emit_failed wrapper with the effect cause in detail.
Private operand-state cases include lazy stops and early returns. The final
inline-if/switch private controls pass the separate26-group owner rerun;
this is not a historical replay of every final case. Broader3.2/51.1 stays deferred.

Reverify the focused owner/operand/dependent selection:

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/recognition_owner_effects.t t/recognition_nested_effects.t t/recognition_transaction_perl_contract.t t/recursive_observation_perl_contract.t
```

## Conditional-attempt intake — historical; focused repair4.5

Current lowering and nested-terminal repair: [[perl-conditional-recognition-attempt]].
The original intake below describes the pre-repair discrepancy;4.6 and broad
verification remain separate.

The accepted-form example in ADR0056 section11 and the public capture chapter uses
if(recognize_once(tx,call(Child))) after checkpoint. Normal Get rejects this with
recognition_attempt_count/count0. The unchanged scanner's _scan_attempt accepts
only a direct matched=recognize_once(...) statement; the new private token view
likewise retains result-bound forms. This is a source-form/contract discrepancy,
not proof that the child failed at runtime. No unsafe body was invoked.
DART-STARTUP-READING.2.4.4.5 owns P1 reconciliation and normal/CLI/emitted repair
proof after4.4; the public chapter identifies the working bound-result form.
The full canonical form and other backends are not re-adjudicated here.

## Signature edge caught before landing

The intermediate token view treated an intrinsic name as sufficient to construct
a token event. Get admitted checkpoint(1), rollback(tx,1) and a bound
commit(tx,1) during the working repair; none was invoked. Exact intrinsic arity
and required result-binding shape now produce a private invalid-form marker on
failure. Basic validation rejects it even when no valid token event exists;
legacy invalid-program diagnostics still win when available. Five authored
signature controls are in the final27-group owner run. The earlier105/26 evidence
predates this guard. The expanded four-file run exposed one incorrect new error
expectation; the corrected final owner27 and the other79 groups pass separately.
The canceled pre-commit attempt landed no commit and bypassed no hook.

## Exclusive dispatch assignments — November22

The closed dispatch-call predicate is shared by ordinary call collection and
exact scalar-assignment recognition. parse_job and dispatch_span lower to
dedicated nodes whose effects are parser_registry_or_staged_dispatch; they must
not gain a second generic binding_write. Operand validation stays with their
dedicated owners, while indexed targets, wrapped calls and other writes keep
their binding effects and precedence. Both exact/spaced forms are independently
checked through normal Get descriptors before testing transaction refusal.
Current repair proof is294 nested/staged/progressive groups plus86 dependents,
with clean syntax; exact canonical admission remains required. Scope/cause:
[[perl-progressive-span-dispatch-carriers]] and
[[perl-staged-ast-enrichment-carriers-admission]].
