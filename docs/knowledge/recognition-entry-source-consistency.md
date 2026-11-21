---
id: recognition-entry-source-consistency
title: Recognition entry selection and ordinary handler calls need an explicit shared contract
answers:
  - why did a shared conditional recognition source disagree across backends
  - does binding recognize_once before if remove the entry discrepancy
  - how does recognition compare with an ordinary call to an early-return child
  - why is full recognition effect admission still open after the focused repairs
  - which new recognition consumers still need canonical discovery qualification
  - what is the repair target for recognition of an early lifecycle return
  - why was the no-preselection entry repair withdrawn
  - does recognize_once select an incoming rule entry or execute only its handler body
date: 2026-11-21
status: entry interpretation withdrawn by3.2.3.0; decision3.2.3.1 pending; independent diagnostic6 next
tags: [recognition, entry, parity, lifecycle, admission, dart, discovery]
evidence: "Normal source probes at d520cceead8c256a378ac82bc692a7c125bf697a compare direct/bound attempts and ordinary call state. The authored producer and fixtures retain the counterexample. Read-only Dart preflights reproduce existing24/25 blockers. That intake is not portable admission. Counterevidence at c8a667576949e51c5aaf8de082ebc44b1e7adadf withdraws the inferred no-preselection target; incoming entry versus body execution needs a director decision."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= perl -Iperl tools/probe_perl_recognition_entry.pl"
  - "env -u POSIXLY_CORRECT CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 JULIA_NUM_THREADS=1 CARGO_NET_OFFLINE=true bash tools/probe_recognition_entry_consistency.sh"
  - "bash tools/run_dart_project_data.sh format --output=none --set-exit-if-changed --language-version=3.9 dart"
  - "bash tools/run_dart_project_data.sh analyze --fatal-infos --fatal-warnings dart"
---

## Source counterexample, not a new portable oracle

`tests/recognition_effect_integration/conditional.spec` uses the complete Perl
example from the focused conditional repair. Its child has an initial
`I { return(0) }` before `/p/`. The bound twin differs only by assigning the attempt
result before `if`. The ordinary-call control returns the child value and cursor
without a transaction. All sources are authored inputs, not generated snapshots.

The manifest's expected transaction bytes characterize the current Perl example.
They were initially tried as common expectations, but that does not make them a
ratified portable target. Its suite name and producer now explicitly state that
boundary. Do not re-bless the five other routes or silently select a winner from
this fixture. The exact probe is deliberately RED while the discrepancy exists.

For both transaction forms, normal file CLI results are:

| Runtime | Input p | Input x | Ordinary call on p and x |
| --- | --- | --- | --- |
| Perl | `[1,0,1]` | `[0,null,0]` | `[0,0]` |
| Rust | `[0,null,0]` | `[0,null,0]` | `[0,0]` |
| Dart | `[1,0,0]` | `[1,0,0]` | `[0,0]` |
| Julia | `[1,0,0]` | `[1,0,0]` | `[0,0]` |
| PUC Lua | `[1,0,0]` | `[1,0,0]` | `[0,0]` |
| LuaJIT | `[1,0,0]` | `[1,0,0]` | `[0,0]` |

The ordinary result is `[payload,cursor]`; transaction results are
`[matched,payload,cursor]`. Perl Get independently confirms its three source
forms, actual cursor, no exception and no hidden context error. The first shared
matrix also passes Perl's default/POSIX four transaction cases, then fails Rust's
two p cases; x controls pass. A separate sequential run reaches the remaining
backends rather than mistaking fail-fast matrix termination for their execution.

The retained producer runs all six routes sequentially against six source cases
and returns nonzero if any route differs from the Perl characterization. Native
adapters and temporary workspaces are routed and removed by the existing wrappers.
No old checkout/environment replay or generated-carrier parity is claimed here.
The tested Rust binary is rebuilt through the published workspace command with
one Cargo worker; other repositories and dependency internals are untouched.

## Mechanisms and repair ownership

This is not evidence that Rust failed to parse a direct condition: its bound twin
has exactly the same outcome. The source mechanisms explain the distinct axes:

- Perl RecognitionTransactionRuntime::attempt_static preselects local callee
  regexes with consume policy before calling the handler. Its local-match flag
  can report acceptance even when that handler's initial return exits before its
  own matcher. Ordinary `call(Child)` has no such preselection in this source.
- Rust Engine's RecognizeOnce executes the rule directly and reads its invocation
  completion. The initial I-return exits before matching; the recognition frame
  starts unaccepted and no matcher/outcome note changes it on that path. The CLI
  trace proves compile/invoke success only; the causal account comes from the
  actual execute_rule_inner/return macro and RuntimeContext completion sources.
- Dart `_executeRule` likewise exits from initial I before matching, but `_returned`
  reports a match for every non-null return value, including numeric0. The Julia
  and Lua rows above establish their observed results; this intake does not claim
  a complete implementation audit of their matching predicates.

ADR0056 section11 requires one unevaluated static `call(Rule)`, an independent
strict match channel and the payload that the ordinary explicit call would return.
The intake requires existing return/entry authority and admissions to settle
early-return acceptance and cursor ownership before changing implementations.
A majority of runtime outputs or the old Perl example alone is insufficient
authority; the reconciliation below supplies the existing contract chain.

P1 `DART-STARTUP-READING.2.4.3.2.1` reconciles that contract through ordinary
call, initial return, actual regex success/miss and zero-width controls; decide what
can be derived from existing authority, and split bounded backend/carrier repairs
before code changes. Cover false/0/empty/null result channels and cursor/register
state through supported normal/reconstructed/emitted paths. Own each confirmed
defect through a verified fix. Ask the director only for a real unresolved contract
choice after producing concrete accepted/rejected examples. Do not change ordinary
call behavior merely to make transactions agree, and do not hide the discrepancy
by substituting an easier child fixture.

## Counterevidence — entry and body are separate stages

Owner: `DART-STARTUP-READING.2.4.3.2.3.0`; contract decision:
`DART-STARTUP-READING.2.4.3.2.3.1`. The proposed removal of selection is withdrawn.
Every production module and pre-existing consumer changed by that experiment is
restored byte-for-byte to clean `c8a667576949e51c5aaf8de082ebc44b1e7adadf`.
No runtime repair or portable target is admitted by this correction.

The preceding3.2.1 interpretation confused the child's incoming entry selection
with matching performed inside its handler. Its conclusion that I-before-local-
matching forbids all earlier entry selection was too strong. The earlier
non-null/null target table and backend repair directions are superseded here;
they remain available in Git at c8a667576. The I-order, return-channel and
owning-null facts retain their actual scopes, not the inferred equivalence.

[[rust-lifecycle-i-return-dispatch-parity]] explicitly describes a parent consuming
an entry before the child's I block. [[rust-action-edge-child-return-dispatch]]
explains why passive terminal handlers must not re-search an already consumed
edge. ADR0044 preserves child-owned seek/consume policy; ADR0056 section11
requires separate acceptance and payload channels and leaves ordinary calls
unchanged. Its ordinary-call payload wording does not explicitly define whether
that comparison starts before entry selection or in the selected entry context.
The existing Perl transaction consumer also relies on entry selection before a
different child-body matcher. These are real contract constraints, not a runtime
majority vote or permission to replace that consumer with an easier grammar.

The normal Get producer `tools/probe_perl_recognition_entry.pl` retains six
authored layouts and both call modes. It prints actual values/errors, with no
portable expected oracle. Valid rows on the restored runtime have no exception
or context error. Ordinary arrays below are `[payload,cursor]`; transaction
arrays are `[match-marker,committed-payload,cursor]`. The marker records current
Perl projection, not strict Boolean-kind admission. Misses are committed here to
show the retained cursor; an explicit rollback restores its checkpoint instead.

| Layout | Input | Ordinary call | Current Perl transaction |
| --- | --- | --- | --- |
| I returns0 before entry `/p/` | p | `[0,0]` | `[1,0,1]` |
| Same | x | `[0,0]` | `[0,null,0]` |
| I returns null before entry `/p/` | p | `[null,0]` | `[1,null,1]` |
| Entry `/c/`, body targets `/d/`, returns0 | cd | `[null,0]` | `[1,0,2]` |
| Same | d | `[0,1]` | `[0,null,0]` |
| Passive `/(?=c)/`, no body | c | `[0,0]` | `[1,0,0]` |
| Same | x | `[0,0]` | `[0,null,0]` |
| Self-slot `/p/` action returns null | p | `[null,1]` | `[0,null,1]` |
| Same | pp | `[null,1]` | `[1,null,2]` |
| Caller selected h; Child I returns entry_text before `/p/` | hp | `["h",1]` | `[1,"p",2]` |
| Same | hx | `["h",1]` | `[0,null,1]` |

The final pair distinguishes payload/context meaning, which a constant0 payload
cannot. The mixed entry/body layout is the exact shape used by the admitted
`t/recognition_transaction_perl_contract.t` neutral-token source: Child's entry
is c, its action targets Payload's d, and its body returns the requested falsey
value. Removing entry selection makes those cd attempts miss. The body-less
zero-width source loses acceptance too. Neither failure is repaired by testing
payload truthiness or by changing an expected result to a miss.

An experimental no-preselection implementation passed narrow direct/fresh
controls but failed those existing cases, so it is withdrawn. Its prototype,
generated modules and logs are ignored local diagnostics, with no durable
historical replay or admission credit. The committed baseline producer, unchanged
contract consumer, canonical dispatch records and restored source retain the
live distinguishing evidence. The first diagnostic dump reader and fresh-file
loader also needed instrument corrections; those failed attempts are not product
RED evidence. The branch control used numeric eq on text; the toolbox lowers it
to `==`, while str_eq lowers to string `eq`. That fixture error is likewise not
an engine defect.

### Concrete director decision, before backend changes

1. **Preserve separate entry selection then handler-body execution.** This keeps
   current Perl/reference source behavior and the mixed/passive admissions.
   An initial I return runs after entry selection and before local body matching;
   its accepted null/falsey payload is independent of truthiness. The selected
   entry can change entry_text and cursor. Clarify the ordinary-payload guarantee
   relative to that selected context, while keeping ordinary call behavior.
   Other backends require bounded entry/return repairs. Self-slot re-matching
   and caller-selected entry reuse must be made explicit, not silently guessed.
2. **Make recognition execute the ordinary handler-call path from the current
   state.** This keeps the literal body-call comparison and the zero-width
   early-return model proposed in3.2.1. It changes current Perl recognition and
   the mixed/passive source cases above. Decide how passive regex-only targets
   are recognized without quietly changing ordinary calls or substituting easier
   fixtures. Any desired unification of ordinary-call behavior is a broader
   explicitly owned contract change, not an incidental adapter edit.

Recommendation: preserve the existing entry/body distinction for compatibility,
then specify entry reuse, policy and payload context precisely. This is a
recommendation, not a settled language decision. Neither option is activated by
this intake. The director needs to resolve this genuine repository-contract
ambiguity before entry implementation continues. Record the decision and split
all affected Perl/Rust/Dart/Julia/Lua and carrier work under3.2.3.1; retain the
original full3.2/51.1 scope. Do not choose by whichever tests are easiest to pass.

### Independent P1 diagnostic repair

The restored c8 runtime also fails the existing
`t/recursive_observation_perl_contract.t` group `dedicated authored lowering and
static policy`. Invalid target, operand and arity still reject, but report
`rule_handler_compile` instead of the portable recursive-observation policy
codes/context. The producer's three diagnostic rows reproduce it independently
of the withdrawn entry changes. P1 `DART-STARTUP-READING.2.4.3.2.6` owns the
repair and can proceed while the entry decision is pending. Preserve real
compiler-error rejection and malformed-program refusal; full admission stays
blocked until this required consumer passes.

Repair6 now runs the shared observation policy before the affected handler's
eval and preserves portable context through both compiler reporting layers.
Normal/fresh/emission regressions and genuine failed-handler controls govern
its focused closeout; see [[perl-recursive-observation-admission]]. This does
not resolve the entry decision or grant full3.2/51.1 admission.

To fit the unchanged task cap, completed `.1.3-.1.5` authored narrative is routed
verbatim from c8a667576 to existing canonical cards, with explicit historical
labels. Only their narrative fields become pointers; scopes, baseline digests,
verification declarations and commit references remain. No old proof is rerun or
reissued by routing it. Deferred recipe maintenance26 owns the confirmed
TOOLBOX2.2 ARRAY/scalar mismatch; the verified scalar-output API unblocks this
product investigation now. Other maintenance remains deferred under24.

## Full Dart gate prerequisites are still real blockers

The earlier read-only formatter check returned1 for six files. Repair24.1 now
formats exactly those files and passes repeat verification, source-equivalence
controls and47 affected tests; see [[dart-component-gate-sdk-compatibility]].
The historical strict-analysis probe returns2 for deprecated_implement at
matching.dart732/1203; adapter25 remains unresolved. The full Dart runner also
retains its mutating format stage until24.2. No complete gate is claimed green.

Existing25.1 owns adapter compatibility before migration25.2 and full25.3 proof.
The non-writing gate24.2 also needs that complete-proof boundary. These are
concrete prerequisites for the full Dart leg of3.2/51.1; entry repair retains its
separate required decision. Do not suppress warnings, downgrade the SDK or waive
any remaining obligation.
The facade exports RuntimeRegexAlternative, whose constructor and regex field use
RegExp; compileRuntimeRegex itself is not exported by that facade. Thus a proposed
Pattern/Match migration must assess that public type boundary under .2.25.1 and
obtain the already-required explicit decision if a public signature must change.
This intake does not select or implement that migration.

## Consumer discovery and full admission remain owned

The current canonical script's explicit selection does not name the following
new feature consumers, and no named include was identified in the inspected
selected roots. This is a bounded source qualification, not the separate complete
loader/population audit owned by TYPE4.1.1/4.1.2:

- Perl: recognition_nested_effects, recognition_owner_effects,
  recognition_handler_effects, recognition_rep_handler_effects,
  recognition_effect_carriers, literal_predicate_admission,
  conditional_recognition_attempt, and_per_regex_lifecycle,
  unicode_recognition_operands and trace_ruleir_planning (`t/*.t`).
- Dart: recognition_effect_expectations_test, recognition_effect_policy_test and
  recognition_effect_carriers_test (`dart/test/*.dart`). Ordinary complete Dart
  discovery includes these; canonical's default exact selections do not.

An initial integration edit was withdrawn after the readiness failures. The
canonical script remains byte-identical to activation. The authored reproduction
is deliberately a probe, not a newly admitted gate.
`DART-STARTUP-READING.2.4.3.2.2` must qualify actual selection, register the intended
consumers and execute the complete parent3.2/51.1 dependent/public/canonical scope
after entry and SDK blockers are repaired. It retains cat/fluent, deferred-body,
switch, trace and source-tail coverage; no earlier scope is discarded. Parent3.2
and parent4 remain open, and existing focused proof retains its original limits.

To fit the unchanged task budget, this intake factors only the completed55 reading
predecessor lines into Parent1's exact chain. Independent comparison verifies each
old dependency and preserves every other child byte and prior verification field.
No cap, historical evidence or required proof is waived.

The first commit hook rejected the probe's unrooted Cargo-target fallback. It now
derives that fallback explicitly from REPO_ROOT, matching the existing primary
matrix. The known-failing hook group was stopped before landing and supplies no
complete-doctrine PASS; normal hooks are rerun. Managed runs already initialize
CARGO_TARGET_DIR, so this correction does not change the observed source results.
