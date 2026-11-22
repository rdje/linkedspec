---
id: dart-complete-gate-current-failures
title: Complete Dart verification reconciles four contract failures and the storage census
answers:
  - which four Dart tests fail complete component verification on November 21
  - why is complete Dart SDK admission still pending after strict analysis passes
  - who owns the Dart next family alias and hash receiver gate failures
  - why did Dart accept a bare intermediate method through receiver prefix parsing
  - why did canonical Dart gate repair reach a Rust observation fixture failure
  - why does canonical10 fail private factory capture comparisons
  - who owns seven generated factory observation inputs still tracked in Git
  - which canonical11 Phase0 failures block the non-writing Dart gate repair
date: 2026-11-22
status: canonical24.2 committed; original failures resolved; public25.3 separately receipt-bound
tags: [dart, ci, runtime, parser, corpus, defect]
evidence: "Complete1 reports3332 passing tests/four failures. Focused contract repairs follow; complete2 passes3340 tests then exposes storage census25-to27 drift. Complete3 passes every real stage and tracked package byte preservation. Exact staged canonical24.2 and original SDK/public25.3 admission remain separate."
reverify:
  - "bash tools/run_python_project_data.sh tools/test_dart_format_verification.py --complete"
---

## Current owner and schedule

November22 closeout:24.2 landed at
`a81be13032715fb67530939940058426e89982f5` after actual canonical13 exit0,
full Phase0 1035 PASS, original factory91/32270 PASS and complete Dart/source
preservation PASS. All eleven normal commit doctrines and the promoted exact-HEAD
receipt pass; Git and the commit brief were clean. The dated failure narrative
below is retained. Current public SDK admission remains25.3; full3.2/51.1,
entry/body policy and deferred artifact/history repair retain their owners.

`DART-STARTUP-READING.2.24.2` owns all four as P1 blockers to its complete-gate
acceptance. This activates only the work needed to repair and verify these
reached failures. The original25.3 and3.2/51.1 requirements remain intact;
other deferred maintenance remains deferred. No test expectation may be relaxed
without resolving the actual contract and distinguishing runtime from fixture
behavior. The separate director entry/body question remains unanswered.

The actual command above, after the reached Perl marker repair, reports:

| Case | Exact test and observation | Impact / next investigation |
| --- | --- | --- |
| D1 | `dart/test/runtime_interpreter_test.dart`, `statement next skips to the next rule iteration`: expected `keep`, actual `skip`, input `skipkeep`. | The existing action-edge fixture no longer exhibits its admitted skip/keep behavior. Trace action ownership, return provenance and rule iteration; historical fixture context is [[standalone-lifecycle-block-audit]]. |
| D2 | `dart/test/rule_local_cursor_execution_test.dart`, `every neutral family spelling spends its entered policy`: `word_and_upper_open_body`, live route expected null, actual empty list. | Family/cursor admission is blocked. Inspect the exact authored body and entry-return contract before deciding whether runtime or expectation is wrong. |
| D3 | `dart/test/punctuation_light_zero_arg_contract_test.dart`, `retained identifiers and excluded forms do not broaden`: `intermediate_generic_receiver` expected ActionRawExpr, actual ActionFluentChainExpr. | Punctuation-light exclusion proof is blocked. Compare the actual typed AST and executed behavior with [[punctuation-light-zero-argument-calls]]. |
| D4 | `dart/test/corpus_manifest_test.dart`, `executes full checked-in corpus gate`: `terse_2_3_5_2_hash_receiver_value_chains` on `xhello` returns null in the last result slot instead of0. | The reference-shaped corpus result differs. Trace the exact helper/receiver and arity contract through normal execution; do not edit reference data merely to make the test pass. |

Use each named test for focused reproduction before its repair. The complete
command is the final component boundary after the bounded repairs; do not rerun
the canonical doctrine/CI pipeline between individual implementation changes.

## D2 — max-only repetition fixture

The exact failing headers are `Top:AND{,3}` and `Top::AND{,3}`. The established
rule-mode contract and book define their implicit minimum as0. On `prefix x`,
consume mode cannot take the later `x`, but zero iterations are permitted;
the correct result is an empty collection. The test's blanket null expectation
for every consume family is wrong for these two rows. Preserve all36 rows and
every native/normalized/generated route, give only these max-only rows their
contractual empty-list result, and keep all genuine minimum misses unchanged.
The exact named test now passes across all36 rows and its native, normalized
and generated routes. Repeat non-writing format changes0. No runtime or
entry/body policy changes. The first new switch layout required formatting;
that instrument/layout correction is not another product RED. Full component
and canonical admission remain pending; the other focused corrections follow.

## D3 — observed intermediate alias tree

Before repair, with Dart implementation bytes identical to e00770976, the public probe
`parseActionExpression('values.sorted.count()').toJson()` returns a fluent chain
whose receiver is another fluent chain: its inner sorted call has no arguments
and source `sorted`, without parentheses. The parenthesized control
`values.sorted().count()` instead has two ordinary calls in one chain.
`data.child.count()` shows the same nested bare-call pattern, not a field-access
node. These observations distinguish the path before changing parser behavior;
the neutral final-only exclusion remains authoritative. Trace receiver-prefix
parsing shows the cause: the reverse method walk stops at any unparsed segment,
although its intended receiver fallback is for indexed values. It reparses a
bare method prefix as a complete expression, granting it terminal alias status.
Restrict that fallback to indexed segments, preserving actual indexed receivers
and contiguous parenthesized chains. The new baseline control passes indexed
native/normalized/generated execution, while two intermediate-alias tests fail
before repair. The narrow guard now passes34 tests across the complete
punctuation consumer, core AST parser and Count-result composition consumer.
Module/test fatal analysis and repeat two-file formatting pass. The original
neutral exclusions remain unchanged; no broader property-access decision or
fresh whole-component admission is introduced.

## D4 — copy/null contract and corpus oracle

The exact final expression is `missing.copy().count_keys()`. Normal current
Perl Get on the unmodified corpus source independently returns the same final
null as Dart, with all six earlier values unchanged and no context error.
Replacing only that expression with `{}.copy().count_keys()` returns0 on Perl,
distinguishing a missing value from a valid empty Hash.

ADR0138 explicitly preserves null/missing reads through copy, and requires
continuations to dispatch on the copied kind, rejecting incompatible container
consumers. The stored0 conflicts with that accepted target. The identical Dart
original/empty-Hash controls independently return null/0. Correct only the
seventh authored expected value to null, retaining the original source/input
and all six healthy values. This is a contract/reference-based oracle repair;
the corpus is not regenerated from implementation output. No runtime or new
copy policy change is needed. The exact full checked-in corpus unit test passes,
checking all105 manifest cases. This is not the later standalone corpus CLI stage.

## D1 — action-choice candidate ownership

Caller-owned debug tracing shows the original source selects Skip's regex at0,
advances to4, and has no eligible second candidate. Both next spellings with or
without the terminator have the same outcome; explicit attached return proves
the action executes. Adding only `/keep/ -> Top` admits the existing keep slot
and gives keep/cursor8. The existing [[dart-active-edge-body-candidate-ownership]]
contract intentionally restricts non-AND action choices to authored outgoing
edges, while preserving full regex catalogs. Do not restore untargeted execution
to satisfy this obsolete fixture.

Retain its original keep/cursor8 assertions and bind keep explicitly. A second
normal-source test covers both next spellings and separators through native,
SpecFile-JSON reconstructed and generated-plan routes. A later assignment stays0
with next and becomes1 when next is removed, distinguishing real control flow
from natural repetition. Both next tests and the directly related line-boundary
test pass (three tests total); runtime code is unchanged. The added test needed
formatting, which is an instrument/layout correction, not another product RED.
The Perl probe returns null for both candidate forms and does not distinguish
this Dart case; no fresh Perl parity verdict follows. This source has no
recognition transaction and settles no part of the separate entry/body decision.

## Scope of the observation

Complete run3 exits0: format247 files/zero changes, fatal analysis clean,
all3340 tests pass, storage27 owners/47 locked packages, primary CLI66/66 in
each default/POSIX environment, standalone corpus105/105 and the real complete
producer's final tracked-package-byte-preservation marker. No selector or stage
is removed. This verifies the complete component; exact canonical24.2 and the
original public/signature/carrier acceptance25.3 remain separate.

Complete run2 passes non-writing format, fatal analysis and all3340 discovered
tests, including the four repaired failures. It then exits1 at the storage
census: `tools/test_dart_project_data_storage.sh` declares25 owners while current
maintained sources contain27. The two omitted owners are
`dart/test/primary_cli_trace_levels_test.dart` and
`dart/test/regex_brace_blocks_test.dart`. Both allocate through systemTemp under
the managed wrapper and delete their own workspace in finally; the latter uses
the existing package configuration for emitted execution.24.2 owns registering
only those two paths and proving the unchanged containment/offline checks.
The remaining CLI and standalone corpus stages were not reached by run2.

The formatter is non-writing and the analyzer retains fatal infos/warnings.
Discovery uses one worker and no selectors. Fresh emitted callers and the other
tests that passed retain their individual scopes; a mostly passing test run is
not complete component admission. The gate stops at the failed test command,
so later storage, primary CLI and standalone full-corpus stages are unverified
by this run. Canonical7 previously passed historical/neutral checks but stopped
at Perl; it is not a receipt for the current candidate.

Logs, probe outputs and tool fixtures stay ignored on the repository volume.
Retained authored sources, these recipes and the existing contract consumers
are the regeneration inputs; no output snapshot or proof payload is tracked.

## Reached Rust observation fixture — canonical9

Canonical9 passes all11 doctrines and the staged-AST, progressive, gap-capture
and recognition runtime routes, then exits101 at one of the seven Rust recursive
observation tests. Its six other cases pass. The target fixture expects
`source_location_recursive_observation_target`, but `Child::AND /x/` follows
the `Top` block on the same physical line. The line-anchored canonical grammar
declares only `Top`; raw-body validation correctly rejects the leftover text.

24.2 owns the bounded fixture repair. Two public parse/validate controls retain
the original compact sources and their grammar rejection. The unchanged
target/operand diagnostic assertions remain RED before moving the two child
headers to new lines, then the exact named test passes; rustfmt also passes.
No runtime, observation policy or entry/body decision changes. All five static
diagnostic expectations, seven test identities and six other test bodies are
retained. Full current seven-case proof is required at the staged canonical boundary.

The exact e00770976 predecessor is retained by one new source view with four
corruption denials. All earlier image, declaration, storage, numeric, CI,
progressive, alias and Dart-storage controls remain. The composed historical
recovery is separate from current runtime admission. See
[[rust-recursive-observation-admission]] for the contract and scoped outcome.

The actual composed recovery passes with714 governance/runtime9, all earlier
controls and zero healthy forbidden reads/tracked writes; the new Rust view's
four corruptions reject. This does not replace complete current-runtime proof.

## Reached private-factory fixture blocker — canonical10

Canonical10 passes the complete current Rust observation consumer7/7 and
typed-source4/4, then reaches the original91 private-factory suites. That command
exits1:91 files,32,260 assertions, seven failing files/158 failed assertions.
The first reported differences comprise156 diagnostic source coordinates and
the warm/cold observations of one defined-target fallback case. These are first
differences, not proof that every later field agrees. No canonical receipt exists.

P1 owner24.2 repairs this reached boundary before landing. The seven consumers
are actionir_flow_required_capture and actionir_control_{single,ifwhile,switch,
output,kind,calls}_capture under t/. Preserve all original cases, full native
records and authority assertions. Current FlowExpr always invokes typed value
lowering after direct-access rejection, including literals with no function-call
parse. Trace the once-only predicate contract before calibrating that one case;
do not restore obsolete behavior merely to satisfy a frozen observation.

These consumers read seven Git-tracked generated native-data.json.gz outputs
from PERL-PRIVATE-FACTORY-CAPTURE.4.0 and5.1.2 through5.6. Their authored instruments
are unchanged from capture (exact SHA-256 verified). The inspected4.0/5.6 Perl
input namespaces match their named Git source revisions byte-for-byte. The
artifact guard covers declared destinations; these seven destinations were
never declared, so its PASS did not establish absence of undeclared outputs.

The bounded source-only repair verifies all658 Perl source identities across
the seven original94-file namespaces against capture declarations. Actual
warm/cold replay matches every complete retained observation on this host.
tools/factory_history.py now regenerates records from those authored Git
sources and unchanged instruments in disposable ignored same-volume workspaces;
t/lib/LinkedSpecTest/FactoryHistory.pm supplies them to the seven consumers.
Seven exact ignored/declaration destinations replace their tracked-output
dependency. Only those seven outputs are untracked; every local byte is retained.
Unavailable historical objects must fail explicitly, never substitute current
sources or manufacture replay. Coordinate comparisons may map only unchanged
statements in their original named routine, plus two exact reviewed callback-
wrapper statement pairs from the factory migration, bound to both source
identities. Retain diagnostic text, paths and unmapped-line failures. Controls
reject changed statements/routines/wrappers. The single defined-target row
receives an authored delta: one scalar value-lowering callback and VALUE result.
All other native fields and every original authority assertion remain exact.

The reached seven files plus normal literal-predicate entrypoints pass eight
files/8542 assertions. The artifact guard passes26 controls, including seven
forced additions in a private worktree/index and real-index preservation. Only
the guard's original e007 source is an earlier CI support input: one source
view/six denials preserves it. Seven fixtures are outside the old milestone
inputs and need no source wrappers. Original91 passes32269 assertions and all
137 syntax checks. After relocating the new replay tool into tools/ to match
the existing tools-only storage census, all seven direct consumers pass8522
assertions. Storage15/52 and the current guard view/six denials pass; the book
renders. Fresh exact staged canonical proof still governs landing. The initial
eight-source view was unnecessary for the seven fixtures; its in-flight recovery
was stopped/collected143 and supplies no proof. Canonical CI performs the fresh
composed recovery against the final candidate; no extra standalone audit follows.
Broad classification,
other capture capsules and outgoing history repair stay with deferred45.3.6.

## Reached Phase0 blocker — canonical11

The unchanged candidate passes fresh recovery, the original91 factory suites
with32269 reported TAP tests, and both primary CLI66-case environments. Its
full Phase0 command then completes1035 top-level tests with48 failed groups
(exit48; canonical gate exits1). The whole gate stops before its complete Dart
branch; direct complete-Dart proof remains separately scoped. No receipt exists.

P1 owner24.2 immediately investigates and repairs this reached blocker before
landing; public25.3 and broader maintenance remain deferred. Reproduce through
the original `prove -v -Iperl t/phase0_regression.t` entrypoint after focused
repairs. Retain all1035 groups, their original cases and accepted contracts.
At the frozen e007 fixture, the failed top-level numbers are:
135,360-361,365-369,548,551,554-556,609-612,615-618,633-634,637-640,
669-670,721-722,736-737,739-740,751-752,757-758,760-761,763-764,766-767,
769-770,864. These identify the actual failed population, not a common cause.

Eight groups exercise malformed-handler and injected runtime-parser failures.
Observed injected fixtures instead receive recognition_unknown_effect during
compiler admission, before their intended runtime error assertions. Thirty-nine
groups compare fluent/structured control-flow and helper descriptors; several
descriptor builds return undef before readiness comparisons. The final group
checks preserved semicolons in a line comment. Public Get/context/source probes
must distinguish actual compiler defects from obsolete or incomplete fixtures.
Do not globally refresh expectations, accept undef descriptors, bypass unknown-
effect admission or change the pending entry/body decision to obtain GREEN.

Public probes separate real handler compilation failures from the injected-row
admission failures: the marker switch lacks a generated branch-header terminator;
the structured helper example emits malformed else placement; the comment fixture
fails bootstrap parsing. The first bounded runtime repair is marker separators:
3 RED/27 healthy assertions become48 GREEN. Cause/recipe and remaining scope:
[[perl-newline-switch-close-terminator-gap]]. Other failed groups remain open.

The helper witness also reaches the existing source-location obligation in
[[perl-residual-replacement-source-frames]]. Before this repair, RewritePipeline finds
each replacement in rewritten text from offset0, separately from its original-
source lookup. Its emitted helper bodies already contain else tokens. Owner24.2
must repair the portion blocking these actual Phase0 forms, preserving original
event ownership and existing provenance requirements. The broader deferred
source-origin program is not closed or activated by this observation.
The current public observer confirms the wrong rewritten occurrence: an else
inside generated replace_substr code is selected instead of the authored marker.
The exact new marker book example separately returns8 with source unchanged.

The bounded24.2 replacement repair uses actual private origins for primary
canonical events and tracks edits to the rewritten frame. Existing residual
continuation stays on its current path; this slice does not consume every nested
interval or claim the separate producer-bound residual program complete. Preserve
family order, callback arguments/references and public packets. Source-identical
native/fresh controls must distinguish authored literals from generated helper
text and retain the previously accepted nested capture continuation.

Primary mapping passes all8 source profiles; the original39 structured groups
then pass35/fail4. The four deep/multi-case nested groups reveal another bound
owner defect: CanonicalEvents takes the first equal-text queued helper without
checking the current statement frame. The outer default/endswitch consequently
carry real inner-marker coordinates. Scope24.2 now includes that reached queue
selection repair; preserve opaque-helper behavior, pending family order and
exclusive handling, and validate the actual outer occurrence before using it.

The queue repair passes the new9 source profiles and unchanged private-origin10
(19 reported TAP tests). All39 original structured groups plus discovery pass40
with the original Phase0 bytes unchanged at that point. Direct AST/switch files
pass36; native and fresh emitted modules retain reuse behavior.

The remaining eight runtime fixtures and comment group now pass focused replay
(nine groups plus discovery). Six handler injections first delegate actual
compilation, preserving private source/shape admission. The missing-descriptor
case captures the actual legacy descriptor after normal compilation, confirms
Top exists, then removes it before invocation. All17 original diagnostic assertions
remain. An actual Leaf-only source with requested Top instead reaches entry
selection; it cannot substitute for the intended descriptor-resolution fault.

The malformed named-handler source now asserts the accepted immediate
compiler_pipeline/rule_handler_compile rejection, syntax detail and file identity;
see [[perl-literal-predicate-admission]]. The original same-line commented brace
remains as a bootstrap rejection control. LF before that brace admits all eight
original comment metadata/substitution assertions. No runtime policy changes.

All1034 named groups plus discovery remain; only nine reviewed groups change.
Every other group is byte-identical. The historical reader adds an exact
nine-group inverse before the unchanged two/twenty/six stages. The independent
producer passes10 new and all8/12/11 prior denials, retains every original DSL
input and preserves diagnostic assertion order. No historical result/table changes.
CI admits only the original Dart wrapper change plus primary-test syntax/execution
registration; all10 CI denials remain. The two runtime modules and switch file
are outside the earlier149-input milestone source set; no speculative wrappers
are added. Full1035, fresh recovery and exact canonical receipt govern landing.

## Canonical12 — one native dispatch coordinate

The exact112-path candidate passes all11 doctrines, fresh recovery714/runtime9
and every earlier control, including the new nine-group inverse/ten denials,
with healthy original-log reads/tracked writes0. Staged-AST, progressive, gap,
recognition and typed-source/observation runtime sequences pass, followed by MCP,
semantic, root/cursor/callable and the new primary9/receiver487 consumers.
The original factory91 population completes32269 reported TAP tests with one
failure: assertion1989 in t/actionir_factory_capture.t. The exact non-CODE
pipeline error points to physical RewritePipeline line573; its frozen expected
coordinate is489. The dispatch statement itself is identical to the admitted
e007 source. All seven source-replay replacement files pass; no broad output
refresh follows. Gate exits1 before the remaining stages; no receipt exists.

P1 owner24.2 must bind the expected location to the unchanged statement in its
named routine and actual owned source, preserving complete messages, filename
membership, all native records and immediate callback release. Keep historical
payloads/claims unchanged and reject unmapped or changed statements; original
public25.3 and broad45.3.6 work remain deferred. Focused and new exact canonical
proof are required before landing.

A direct complete nine-row probe comparison confirms only four coordinate suffixes
differ; every other field remains equal. The exact dispatch statement is present
once in the same named routine in both the admitted e007 module and current
loaded source. The current fixture derives those two coordinates and projects
only expected errors, retaining complete actual diagnostics and both frozen data
files byte-for-byte. No line number is stripped or capture refreshed. All2065
original assertions remain plus an independent source-coordinate subtest; focused
2066 passes. The helper fails closed on changed/ambiguous/foreign source sites
and coordinate/message/row controls distinguish weakened comparisons. These
three authored fixture/helper paths are outside the earlier149 milestone sources,
so no speculative historical source wrappers are added. Original91 selection
and137 preflight inputs stay intact; new helper syntax is exercised on require.
Details: [[perl-factory-capture-framework]].
