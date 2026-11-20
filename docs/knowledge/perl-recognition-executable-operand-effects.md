---
id: perl-recognition-executable-operand-effects
title: Perl recognition effects traverse authored executable operands and keep callable bodies inert
answers:
  - does Perl reject functions and contextual callbacks nested in recognition return values
  - why did Perl recognition policy miss calls inside RETURN payloads
  - how does Perl recognition policy distinguish inert literal bodies from executable operands
  - does Perl recognition effect repair change public descriptor metadata
  - where does Perl collect complete authored action sources for effect validation
date: 2026-11-20
status: implemented with focused checks; owner intervals4.2 and carrier closeout4.3 pending
tags: [perl, recognition, effects, compiler, callable, ActionIR]
evidence: "DART-STARTUP-READING.2.4.4.1: new21/selected79 Perl groups, all250 helper assignments, syntax and independent emitted2 PASS. Ten callable misses and an inert-data false rejection have focused GREEN; owner intervals and broad verification remain pending."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/recognition_nested_effects.t t/recognition_transaction_perl_contract.t t/recursive_observation_perl_contract.t"
  - "bash tools/project_data_run.sh perl -Iperl -c perl/LinkedSpec/RecognitionEffects.pm"
---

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
