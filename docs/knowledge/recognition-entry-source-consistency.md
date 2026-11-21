---
id: recognition-entry-source-consistency
title: Recognition entry repair preserves ordinary early returns and owning acceptance
answers:
  - why did a shared conditional recognition source disagree across backends
  - does binding recognize_once before if remove the entry discrepancy
  - how does recognition compare with an ordinary call to an early-return child
  - why is full recognition effect admission still open after the focused repairs
  - which new recognition consumers still need canonical discovery qualification
  - what is the repair target for recognition of an early lifecycle return
date: 2026-11-21
status: entry reconciliation3.2.1; Perl3/Rust4/carriers5 pending; full admission3.2.2 open
tags: [recognition, entry, parity, lifecycle, admission, dart, discovery]
evidence: "Normal source probes at d520cceead8c256a378ac82bc692a7c125bf697a compare direct/bound attempts and ordinary call state. The authored producer and fixtures retain the counterexample. Read-only Dart preflights reproduce existing24/25 blockers. That intake is not portable admission; the reconciliation below derives repair targets from existing authority."
reverify:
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

## Existing authority and bounded repair targets — 2026-11-21

This reconciliation selects repairs to existing behavior, not a new language
contract or a majority-output oracle. The original table above remains the
observed pre-repair state. No runtime check is rerun or claimed by this planning
slice. Its authority chain is:

- ADR0056 section11 executes the unevaluated static call once, observes its
  internal acceptance separately, stages that call's payload and leaves ordinary
  calls unchanged. An extra recognition-only regex selection can skip the call
  on a miss or alter the entry state before it runs; neither is the same path.
- Runtime Semantics sections2,3 and5.4 put I before child attempts and give
  lifecycle returns whole-rule authority. The existing
  [[rust-lifecycle-i-return-dispatch-parity]] repair explicitly exits before local
  matching. A caller's already selected entry remains distinct from a callee's
  local regex; removing an extra selection must not erase actual caller context.
- [[dart-accepted-null-return-provenance]],
  [[julia-accepted-null-return-provenance]] and
  [[lua-null-return-and-pure-observation-gaps]] preserve non-null whole-rule
  return authority, while requiring owning acceptance for null. This is already
  described publicly in the rule-modes chapter. Julia's authored
  `julia/test/null_return_acceptance_cases.json` distinguishes early I/LS null
  (unmatched at0) from early LS non-null (matched at0).
- The actual Julia `_runtime_returned` uses `accepted || value !== nothing`;
  Lua `_return_flow_matched` uses owning acceptance or a non-null payload.
  Together with Dart's recorded factory these mechanisms explain the observed
  peers. This is a bounded predicate check, not complete peer/carrier admission.

Thus, for the direct static-call child in the counterexample, an initial
`return(0)` accepts at the unchanged cursor on both p and x. It prevents `/p/`
from being attempted. False and empty String have the same acceptance rule;
their payloads keep their own kinds. An initial null return with no owning
accepted match remains unmatched. Null returned after a real accepted match is
still successful. Do not implement any of these by testing payload truthiness,
making all null returns succeed, or inheriting a stale previous match.

Required distinguishing controls for the repair leaves, with a fresh checkpoint
at0 and rollback on a miss (targets, not newly observed results):

| Child path | Input | Match / committed payload / final cursor |
| --- | --- | --- |
| Initial I returns0 before `/p/` | p or x | true / 0 / 0 |
| Initial I returns false before `/p/` | p or x | true / false / 0 |
| Initial I returns empty String before `/p/` | p or x | true / empty String / 0 |
| Initial I returns null before `/p/` | p or x | false / no staged payload / 0 |
| `/p/` succeeds, then E returns null | p | true / null / 1 |
| `/p/` misses, no early override | x | false / no staged payload / 0 |
| `/(?=p)/` succeeds, then E returns null | p | true / null / 0 |

The final row is legal one-shot zero width; it does not satisfy recursive or
repetition progress. Also retain non-null ordinary-call payload/cursor controls,
matched-null and actual minimum misses, partial-consumption rollback, caller
entry/local registers and marks, parser reuse, and true/false Bool kind. A
transaction must not gain a cursor advance absent from the actual child call.
Pure normal-null observation remains its separately defined completion rule;
it grants no blanket transaction match.

Bounded repair owners in `docs/tasks/DART-STARTUP-READING.md`:

- Repair3 (`.2.4.3.2.3`): remove Perl's recognition-only preselection, using the
  handler's actual owning acceptance. Preserve local structural matching and
  dependency dispatch through the normal handler, including local-regex-only
  rules that previously relied on the extra selection. Establish actual
  RED/GREEN before replacement; normal Get/file CLI, fresh emitted modules and
  direct recognition/lifecycle dependents must pass. Preserve ordinary calls.
- Repair4 (`.2.4.3.2.4`): publish Rust early whole-rule return acceptance without
  changing ordinary payload/cursor or losing caller return/match restoration.
  Use explicit return provenance and owning structural acceptance, including
  null; audit affected return exits before choosing the smallest mechanism.
  Prove native, reconstructed, generated-plan and fresh emitted routes.
- Repair5 (`.2.4.3.2.5`), after3/4: qualify shared direct/bound/ordinary sources,
  false/0/empty/null, actual success/miss and zero-width controls across six
  runtime routes and their supported carriers. Expand the authored producer
  and replace its explicitly historical Perl characterization only with the
  actual repaired target. Own any new defect rather than weakening expectations.

Full discovery/admission3.2.2 follows these repairs and Dart24/25. All original
parent3.2/51.1 requirements remain. There is no canonical PASS, carrier repair or
runtime fix in this reconciliation. No unresolved new product choice is needed
to begin repair3 under the existing authority above.

To make room for these owners without increasing the task cap, the completed
`.1.1/.1.2` Comprehension/Findings/Verification paragraphs are routed verbatim
from7374afdf2 to their existing canonical fact cards' dated historical sections.
Task pointers replace only those paragraphs. Status, scopes, digests, verification
declarations and commit references remain; historical proof is not reissued.

## Full Dart gate prerequisites are still real blockers

Read-only formatter verification returns1 for the same six files recorded in
[[dart-component-gate-sdk-compatibility]]: callable codeblocks, inter-match gaps,
recursive observation, repeated action results, source emission and Unicode rule
identity routes. Strict analysis returns2 with deprecated_implement at
matching.dart732/1203. No Dart file is modified by either probe. The mutating full
Dart runner is not launched as though those prerequisites were green.

Existing `.2.24.1/.2.24.2` own formatting and non-writing gate repair; `.2.25.1-.3`
own adapter compatibility/migration/admission. They now prevent the full Dart leg
required by3.2/51.1. Address only those blocking portions when scheduled after the
entry repair. Do not suppress warnings, downgrade the SDK or silently waive them.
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
