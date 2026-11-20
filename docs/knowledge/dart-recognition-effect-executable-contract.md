---
id: dart-recognition-effect-executable-contract
title: Dart recognition effect repair follows typed executable paths and preserves inert data
answers:
  - which Dart expressions and rule edges must recognition effect validation visit
  - which diagnostic and phase does the Dart recognition effect oracle require
  - may an inert codeblock contain forbidden recognition effects
  - are transaction result bindings ordinary forbidden writes
  - does Perl reject callable effects and owner writes during recognition
  - how do I rerun the Dart recognition effect intake
date: 2026-11-20
status: authored expectations; native2.4.2/focused carriers2.4.3.1 complete; broad3.2 deferred
tags: [dart, recognition, effects, compiler, runtime, perl, contract]
evidence: "DART-STARTUP-READING.2.4.1 adds an authored typed traversal declaration and source/public compiled-state witnesses. At intake, fixture/neutral tests passed and the strict product oracle remained RED. Native implementation2.4.2 is now focused-checked; no complete carrier admission is claimed."
reverify:
  - "cd dart && bash ../tools/run_dart_project_data.sh test test/recognition_effect_expectations_test.dart"
  - "cd dart && bash ../tools/run_dart_project_data.sh run tool/recognition_effect_oracle.dart"
  - "bash tools/run_python_project_data.sh tools/check_recognition_transaction_contract.py"
---

## Authority and executable ownership

November20 implementation update: [[dart-recognition-effect-enforcement]] records
the shared stateless classifier, typed graph/owner analysis, runtime preflight and
staged register isolation. The strict oracle is now GREEN; original intake
observations below remain historical; focused carriers3.1 are now covered, with broad3.2 still deferred.

The closed vocabulary and helper assignments come from
`capability_conformance/recognition_transaction_contract.json`, ADR0056's
recognition-transaction section and the capture/marks book. The authored
`dart/test/fixtures/recognition_effect_expectations.json` declares the concrete
ActionExpr family, evaluated operands and containers. Its source-shape check
compares declarations to `dart/lib/src/action/action_ast.dart`; removal, a new
expression, a new direct operand and a new inherited operand all fail the check.
This is a regression intake, not a second production classifier.

Production validation must consume typed executable fields. `CompiledRule.actionPayloads`
combines action/blind payloads, all lifecycle payloads and plain slots. Actual
structural calls are `actionEdges.targets` and `blindEdges.target`, independently
of payload helper calls. `dependencyRefs`, payload contracts, source/code and
bodyElements are descriptive projections and cannot authorize a different AST.
The source carrier called `plain` in this fixture normalizes to lifecycle I.
Runtime does not directly execute `plainActionPayloads`; its current read is the
passive-terminal test. No plain-slot execution defect is asserted from that fact.

Close static rule calls to a fixed point, including direct/mutual recursion,
structural cycles and unselected control branches. Validate recognize_once roots
inside executable registered function bodies too. Invoking a registered function,
bound callable or contextual callback within recognition is rejected regardless
of its body's apparent purity. Unknown calls/nodes/graph references fail closed.
Complete switch bodies are authoritative; cases/default/args are projections,
with the existing body-null legacy fallback preserved. Argument wrappers and
access/path records are containers, not unknown expression kinds.

Codeblock literal/argument construction is inert pure data. Its body/signature
must not donate executable effects or recognition roots. Eager block values and
receiver-mutation callback execution have different ownership; their evaluated
bodies/operands remain covered. The current generic compiler JSON scan enters
an inert literal containing observe_recognition and falsely rejects binding_write.
The `inert_observation_body` positive witness owns this repair under2.4.2.

Direct checkpoint/attempt/commit result bindings belong to the intrinsic. The
already-admitted Perl fixture explicitly uses `matched=recognize_once(...)`.
Ordinary writes between checkpoint and terminal remain forbidden, including in
the owner before or after the attempt. Post-terminal payload publication is
allowed. Preserve cursor, anonymous-boundary and invocation-mark snapshots;
binding/object rollback is not a substitute for effect validation.

## Diagnostics and input boundaries

Source witnesses require compile rejection before engine execution with exact
`recognition_effect_forbidden` or `recognition_unknown_effect` plus the expected
effect. Preserve existing compiler owner/target attribution and typed runtime
rule/origin fields. Mixed-effect priority is not selected by single-effect
witnesses. `authored_diagnostic` and `external_or_host` have no dedicated current
Dart source node/helper: test their rejection with neutral authority graphs,
without inventing host execution syntax.

Caller-constructed CompiledSpec can carry a changed executable AST with stale
contracts/source/code/body metadata. Validate actual executable state at engine
or execution admission before child effects. A second witness mutates the shared
rules map after allocating the engine: rejection or execution of a defensively
detached, previously admitted pure graph is safe. Any print/say event fails the
oracle. RuntimeParseResult.output is separately checked as the single result
projection; it is not the diagnostic output sink. A synthetic output mutation
fails even when the returned pure value is unchanged. Raw compiled AST must fail
with the recognition unknown-effect diagnostic before evaluation, rather than
merely reaching the generic unsupported-expression error.

`dart/tool/recognition_effect_oracle.dart` defaults to strict normative checking.
It does not execute source cases whose required compile rejection is absent.
Recursive positive graphs are compile-only. The bounded caller-state probes use
only output capture/raw rejection; no host/exit/unbounded operation is executed.
`--intake` reports gaps explicitly and is not feature admission. The original
eight producer controls in [[dart-recognition-effect-integration-gap]] were also
rerun unchanged; new fixture names mirror their semantics, not their exact bytes.
Focused reconstruction/generated/emitted proof is now2.4.3.1; its recipes and limits
are in [[dart-recognition-effect-enforcement]]. Broad closeout2.4.3.2/full51.1 stay deferred.

## Reference reconciliation and distinct repair ownership

November20 repair update: [[perl-recognition-executable-operand-effects]] closes
the nested function/callback and inert-body policy paths with focused4.1 proof.
The comparisons below describe intake behavior; owner writes remain4.2 pending.

Public Perl Get rejects ordinary/action/blind observation and the recognized
child's binding write, and accepts the pure control and inert literal bodies.
It also accepts `function_call`, `contextual_callback`, `active_owner_write` and
`owner_write_before_attempt`, contrary to the closed contract. These are compile
acceptance observations; their unsafe bodies were not executed for this intake.
`return_descriptor` shows only RETURN for the first two child bodies, with the
call preserved inside args.payload and no fallback/unresolved-helper count.
`perl/LinkedSpec/RecognitionTransactionPolicy.pm::validate_rule_rows` classifies
those top-level canonical events, and its final check validates only recognized
callee effects. `_validate_transaction_shape` checks token order/terminals/escape,
without checking ordinary effects in the owner's active interval. Those are the
two identified mechanisms, not evidence of general Perl effect completeness.
P1 peer repair2.4.4 follows focused Dart carriers2.4.3.1. Existing token
escape21, invalidation38, boolean-kind39 and unwind40 retain their own scope.

Reproduce the selected compile comparison using authored source inputs only:

```sh
(cd dart && bash ../tools/run_dart_project_data.sh run tool/recognition_effect_oracle.dart --programs) > .linkedspec-data/recognition-effect-programs.json
bash tools/project_data_run.sh perl -Iperl -MJSON::PP -MLinkedSpec - .linkedspec-data/recognition-effect-programs.json <<'PERL'
use strict; use warnings;
open my $fh, '<', shift or die $!;
my $rows = do { local $/; JSON::PP->new->decode(<$fh>) };
my %selected = map { $_ => 1 } qw(ordinary_call action_edge blind_edge write_rollback pure_rollback function_call contextual_callback inert_unknown_body inert_observation_body active_owner_write owner_write_before_attempt);
for my $row (@$rows) {
 next unless $selected{$row->{id}};
 my %ctx; my $source = $row->{source};
 my $d = LinkedSpec::Get(\$source, return_descriptor => 1, runtime_ctx_ref => \%ctx);
 my $rewriter = ref($d) eq 'HASH' ? $d->{spec}{Child}{meta}{action_rewriter} : {};
 print JSON::PP->new->canonical->encode({id => $row->{id}, compiled => ref($d) eq 'HASH' ? 1 : 0, error => $ctx{last_error}, events => $rewriter->{canonical_action_ir_events}}), "\n";
}
PERL
```

Keep generated programs/logs ignored and repository-local. This intake changes
no production evaluator, neutral schema, published admission status or other
backend. Existing passing finite consumers do not establish complete enforcement.
