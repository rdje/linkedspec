# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-09 — correct the documented source of generated provenance

The Dart paragraph entered at `72398d697`. Its projector and the current
staging test use `spec:0`. For `Top` and `Child` in `graph.spec`, compare
outgoing `generated_as` from the selected rule and from `spec:0`.
The latter yields one handler plan, whose family is available through
`list` with `record_kinds` set to `["generated_artifact"]`. Register each
index and replay both requests through Perl MCP `tools/call` at source
detail `none`. The decoded and stdio responses match the native replies.
One book assertion failed before the edit. All 29 assertions, the exact Dart
staging test and the HTML render pass afterward.

## 2026-12-09 — use compiled plan authority for rule-only specs

The function registry no longer gates native plan projection. Perl and Dart
compiler-plan accessors independently agreed on the graph, runtime and privacy
families used by the exact model. Failed compilation still exposes no plan.
The Dart graph, runtime and privacy groups were RED against the new model.
Focused Perl 11 and Dart 13 groups, Julia 529 assertions, and Lua 1,145
assertions per ABI pass. The Perl `prove` selection includes static and
call projection. The Dart `test` selection includes static graph and call
projection. Julia and both Lua ABIs run static graph and static remaining.
Neutral 20 query digests, 22 entry responses and
128 mutation controls pass. The rendered book and all 13 example assertions
pass, including selecting `Child` and adding an unused function.
One-worker `cargo test --lib semantic_index::static_projection::tests`
passes 10 tests, including exact graph/runtime, privacy and failure.
Carrier and MCP verification remain .22.3.

## 2026-12-09 — preserve the Perl handler for regex-only repeated choices

The public `OR{2}` control returned 0 at cursor 0 because RuleIR fell back
and SpecEntry emitted no handler. A known `E` already selected the repeated
path. Local regexes now carry the same planned handler without that hook.
Native and fresh source match Dart on the complete and below-minimum cases.
The compiler's graph plan now names `rep_acode` for `Child`. These checks
support the next rule-only provenance change under .22.3.1.
The three focused Perl files pass 154 groups after 17 RED assertions.
The exact book example passes 14 native and loaded assertions.

## 2026-12-09 — separate rule actions from function projection

The graph and runtime fixtures gain exact return records, spans and resolution
relations. Their source bytes and all 20 query digests stay exact. The call
pass refines known edge shapes and keeps literal shapes when its inference is
unknown. Known E defaults keep their authority over action shapes.
The exact book pair passes on all six paths. Focused Perl 11 static/call
groups and 114 observation tests, Dart 33 static/call and 25 observation
tests, Julia 699 static/call and 913 direct-dependent assertions, and Lua
1,901 assertions per ABI pass. One-worker Cargo passes 10 static and 3
direct observation tests. The neutral 20 queries, 22 entry responses and
128 mutation controls pass. The mdBook example passes its nine assertions.
The earlier warm-build claim keeps its experiment and exact input digests.
All ten inputs match its original report commit, `a3c3a8d6b`. The nine
pre-existing inputs also match the measurement revision `79ac10b5a`.
Startup .22.3 retains the generated-plan gate and carrier verification.

## 2026-12-09 — confirm the RGX preparation boundary

RGX's published integration guide supports reuse of compatible outputs and
calls for fresh generation after a transitive PGEN revision change. RGX will
provide a published hash after its paired warm build and compatibility check.
Startup .80.2.1 owns public revision verification and downstream replay.

## 2026-12-09 — verify review render disposal

The held-file control rejects an open index. The checked plan removes 37
superseded renders and confirms unchanged sibling inventories for 11 parents.
The Rust target census found 273 incremental .bin files in the warm cache,
which remains available. The retained review index passes its hash check.

## 2026-12-09 — scope neutral rule-call projection changes

All six public routes agree on the rule-only and unused-function pair.
Perl and Rust reproduce three missing records in each graph/runtime fixture.
The neutral baseline retains 20 query digests, 22 entry responses and 128
mutation checks. .22.2 owns independently deriving the affected envelopes and
repairing the native projections.

## 2026-12-09 — correlate Julia calls within parsed source extents

The private parser sidecar retains each edge's scalar extent. The semantic
projector scans only the attached source and preserves UTF-8 byte and scalar
column coordinates. Seven focused Julia groups pass 983 assertions after
the recorded wrong-source and trailing-comment failures. The exact book
query and separate execution agree. Carrier closeout remains .2.15.2.

## 2026-12-09 — check Rust ordered bounds before entering the matcher

Native and generated-plan regex execution apply the same bound check before
matching and before dispatching EX. The two focused Cargo maximum tests pass
with one worker. The rebuilt command replays the book's exhaustion, maximum
and minimum controls and reaches E at cursor 0 with either zero-bound form.
Canonical lifecycle proof remains with `SESSION-STARTUP-READING.27.3`.

## 2026-12-09 — skip default append for Perl empty child actions

Perl's repeated-choice emitter receives the entry-only dispatch ordinals
from RuleIR. The actual dispatched arm marks the iteration before entering
the child. The default append skips that iteration without altering the match
count or the lifecycle order. Six expected-value checks fail before the fix.
`prove -Iperl t/default_finalization.t t/repeated_action_result_perl_contract.t`
passes 115 groups after the fix. Result-slot isolation remains owned by
`SESSION-STARTUP-READING.14.2`.

## 2026-12-09 — forward Julia's first repeated child slot

The first attempt of a repeated choice uses the incoming compiled index
through the ordinary and gap-preselection routes. Later attempts use the
outgoing choice plan. The semantic projection derives structural eligibility
from the compiled entry edges and action-free local catalogues.

## 2026-12-09 — share the exact entry matcher across Perl choices

Single and repeated choice use the same compiled target and local slot.
Only repeated choice consumes the entry marker before its next attempt.
The single-choice miss path preserves its own lifecycle handlers.

## 2026-12-09 — commit Perl gaps for structural child selections

The repeated choice uses the same positive entry matcher with gap capture.
A structural hit installs the gap span and commits the usual boundary.
A selected action also attaches its outgoing slot provenance.

## 2026-12-09 — retain the action order in emitted Perl choice slot maps

The generated dependency slot map expands sparse local rows only for ordered
variants. Choice match indices continue to address authored actions, so the
observer and gap context read the selected slot with its selector provenance.

## 2026-12-09 — retain Perl indexed choice entry through repetition

The selected action scopes its resolved target and index to the active
invocation. The child reads the immediate caller's selection, preserving the
existing authored bindings and match registers. The first match uses the
child's local regex catalogue and dispatches only an action for that slot.
The SDK derives structural eligibility from compiled entry edges and local
choice catalogues, and rejects selected regex events at a zero maximum.

## 2026-12-09 — retain Dart indexed choice entry through repetition

The repeated choice path forwards the positive entry index on its first
attempt. Gap preselection and ordinary execution share the same index.
The observed index admits structural entries for reachable choices and
rejects zero-maximum slot events with or without action edges.

## 2026-12-09 — restore rule-level LX in repeated Perl AND actions

The repeated variant retains `LX` in its outer handler. The inner ordered
worker reports a slot miss separately from its return value. The outer
handler applies the minimum or exhaustion route and gives an explicit
`LX` return whole-rule authority. The established recognition outcome and
completed groups remain available when the hook falls through.

## 2026-12-09 — preserve caller-owned matching for Perl Default targets

The Perl Default local handler no longer needs `E` to run a scan. Plain
action edges carry the intent of their synthesized target call through
native and emitted dispatch. Without `E`, the target's preamble still
uses the selected entry while the new matcher leaves the cursor with the
caller. An authored child call runs the local matcher after entry.

## 2026-12-09 — finalize Rust regex choices at their maximum

The native and generated Rust regex-choice loops check the bound before
matching and install the tail for `E` at the maximum. The zero-cap witness
used to consume one `x` before `EX`. The exact book source, unflagged
choices, separate emitted modules and neighboring minimum and blind routes
pass focused checks. Ordered maximum completion remains separately owned.

## 2026-12-09 — finalize Lua ordered regex repetition at its maximum

The maximum check includes regex choices and ordered groups. Blind dispatch
keeps its existing route. The stale choice fixture now checks `LX` below the
minimum and explicit `E` at the maximum. Both ABIs pass focused and fresh
generated value and slot checks.

## 2026-12-08 — finalize Julia ordered regex repetition at its maximum

The regex handler tests the same maximum for choices and ordered groups.
The existing choice minimum fixture checks `LX` below its minimum and `E`
at its maximum. Freshly loaded modules verify return values and slot positions.

## 2026-12-08 — finalize Dart ordered regex repetition at its maximum

The regex handler uses the bounded completion route for choices and ordered
groups. The existing choice minimum fixture now checks `LX` on a failed
minimum and `E` at the maximum. Native, restored, plan and emitted checks pass.

## 2026-12-08 — identify a warm Cargo fingerprint invalidation

Both Cargo invocations used the same target, test profile and pins. Each
reported the missing PGEN JSON parser and compiled RGX and its consumers.
The reported file was absent after both successful invocations. The vendor
report tracks the public repair and the pending RGX pin.

## 2026-12-08 — run repeated Perl AND IT at group scope

RuleIR recognizes `IT` beside a repeated AND regex as a rule lifecycle
block. For a rule with zero edges, `IT` also makes the ordered regex
handler eligible. Native and emitted execution use the required local slots.

## 2026-12-08 — restore repeated Perl AND start and end hooks

The ordered worker distinguishes explicit LE returns from group-local edge
returns with a private flag. Recognition follows the same return targets.
The group-start LS runs in the outer loop, including the final failed attempt.

## 2026-12-08 — finalize repeated Perl AND rules

The ordered worker keeps match captures in the rule scope. The outer loop
records acceptance by completed groups and runs `E` after falling-through
`EX` or at the maximum. Emitted source carries local slot rows for zero-edge
repetitions. `.27.2.10.5` holds the focused native and emitted proof.

## 2026-12-08 — verify the admitted choice lifecycle

The original Dart and Julia fixtures return an empty log under the fixed
interpreters. The admitted fixtures now return the final tail in E and
guard against LX at the maximum. The Dart nine-role consumer passes.
Julia passes 135 assertions across admitted and independently emitted
execution, using one shared source for the lifecycle fixture.

## 2026-12-08 — finalize Lua regex choice at its maximum

The shared Lua interpreter installs the tail for E at a completed bound.
The admitted lifecycle fixture now verifies its final log in E. Both ABIs
pass 425 assertions through native, generated and emitted carriers and
the exact book example. `.27.2.10.4.6` owns corresponding Dart and Julia
fixture corrections. Closed boolean-task details remain at `d87bc450d`.

## 2026-12-08 — finalize Julia regex choice at its maximum

The Julia interpreter installs the tail for E at a completed bound and
uses EX on satisfied exhaustion. Nine distinguishing assertions failed
before the repair. All 112 focused assertions and the exact book source
pass. Rust retains its assigned host handoff; Lua is next.

## 2026-12-08 — finalize Dart regex choice at its maximum

ADR 0045's distinguishing probe confirms Perl's separate exhaustion and
maximum routes. Dart now reaches E directly at its maximum and installs
the gap tail for E. Four focused groups pass, with native and generated
plan cases and strict analysis. Julia, Rust and Lua retain separate
owners. Full earlier task records remain available at `5c2dcdfc7`.

## 2026-12-08 — stop exhausted Perl repeated choices

REP_ACODE now uses one exhaustion path with and without E. The runtime
stops on a miss or a stationary iteration and checks the cap before
entry. Recognition analysis uses the same exits. All 88 focused groups
pass. Four fixtures agree with Dart and Julia. The exact book example
returns one action at cursor 0. Full older task notes remain at `2c57256bd`.

## 2026-12-08 — finalize repeated Perl OR rules

RuleIR gives local and action choices the same rule-level E. REP_ACODE
retains the last accepted registers and lets a satisfied EX fallthrough
reach E once. Partial recognition now reports a miss. Focused proof
passes 83 groups across native, fresh, branch and ownership checks. Six
shared fixtures agree with Dart and Julia. EX differences remain owned
by `.27.2.10.4`. Full older Rust boundary notes remain at `3d9f0af53`.

## 2026-12-08 — correct match evidence for Perl OR fallback

Shared single-choice emission records match evidence only when the matcher
returns a record. A legacy `LX` fallthrough still dispatches action zero.
Two RED groups reproduced phantom slots and a false successful
`recognize_once`. All 75 focused groups and the exact book example pass.
Compacted Rust checklist details remain in Git at `e8c9a3c79`.

## 2026-12-08 — finalize Perl single-choice regex rules

The Perl `|` handler routes `E` through rule scope and reports a selected
slot only for a match on this path. It preserves action and LX early
returns. `.27.2.10.2` owns phantom observations in the older no-E route.
All 73 focused groups pass and six fixtures agree with Dart and Julia.
The compacted Rust task notes retain their full text in `e748022e3`.

## 2026-12-08 — finalize non-repeating Perl AND at rule scope

RuleIR retains `E` at rule scope and selects the existing structural AND
handlers for a finalizer with zero edges. The older adjacent route read a
shared scalar through the per-regex collector. The direct E route yields
null on side-effect-only completion, with per-regex I storage still owned
by `.14.2`. All 63 focused groups pass. Five fixtures agree with Dart and
Julia. The full compacted Rust notes remain at `3d3342b73`.

## 2026-12-08 — normalize entry-only Perl Default fallthrough

The compiled entry block once fell through to its last Perl expression.
The entry-only Default suffix returns null and preserves the descriptor's
selected-handler metadata. Perl, Dart and Julia agree on the caller value
and explicit zero. The shipped spec and S-expression descriptors have no
entries in this handler shape. All 86 focused groups pass.

## 2026-12-08 — scan local regexes before Perl Default finalization

The compiled handler uses the declared local alternation, records owned
slot identities, and runs its exit phases after exhaustion or a zero-width
match at the cursor. The recognition graph follows the same lifecycle.
The parent entry match and the child's later scan remain distinct. A
pre-landing probe caught temporary names shadowing authored bindings, now
covered through native and generated execution. All 59 focused groups pass.
The compacted Rust task notes retain their full original text in `6e66704d9`.

## 2026-12-08 — finalize lifecycle-only Perl Default rules

Perl previously emitted only the preamble when Default had no regexes or
edges. Dart and Julia confirm `LS`, `EX`, `LX`, and `E` in order. The selected
handler phase list supplies emission and validation while preserving early
returns, null fallthrough, and default source-plan identity. All 50 focused
groups pass. The compacted Rust task notes reference the unchanged full
record in `fc8569532`.

## 2026-12-08 — validate Perl AND finalizers

The AND recognition graph starts its success continuation at `E`. Required
misses and early action returns retain their own terminal paths. Seven groups
exposed the omission and 48 focused groups pass with the repair.

## 2026-12-08 — finalize Perl Default action handlers

Default action-edge exhaustion runs LX before E. The regression pairs
native and emitted completion, explicit returns and capture-gap tail data.
The recognition flow now follows LX fallthrough into E. Compile-time checks
cover a valid rollback in E, forbidden output before that rollback and an
explicit LX return that bypasses E. All 32 focused groups pass.

## 2026-12-08 — finalize single-slot Perl AND actions

Carry the compiled `E` into the single-slot handler's success path. The
native and generated parsers agree on the end value and the early return
and miss controls. All 18 focused groups pass.

## 2026-12-08 — finalize ordered Perl AND actions

Preserve `ecode` in the ordered AND handler and expose the last match to
`E`. The failing native and fresh cases now agree with their peers. All 29
focused Perl groups pass, including repeat finalizers and partial misses.
The single-slot action handler has a separate repair under .27.2.2.

## 2026-12-08 — retire superseded review books

An open index blocked its candidate. The verified idle plan then removed
34 render trees, 3,060 files and 919,392,256 allocated bytes. Independent
checks confirmed residue absence, the current index hash and sibling inventories.

## 2026-12-08 — reconcile Perl lifecycle handlers

The ordered AND handler selects both authored slots on `ba`, then returns
an empty collection because its builder discards `ecode`. Dart and Julia
return the authored E value. The checkpoint also separates Default finalization
and regex-adjacent E classification into distinct repair paths.

## 2026-12-08 — verify Julia grouped named selector routes

The same selector name resolves to different compiled positions in each
target. The static graph and the single-stream MCP proof cite exact source.
The focused run passes 609 Julia assertions. Canonical .2.18.2 remains pending.

## 2026-12-08 — project typed authored selectors in Julia

The static graph reads `EdgeTarget` and resolves relations through the
compiled matcher position. Four text decoys and three correlation errors
reproduce the old behavior. The focused static and named-selector suites
pass 1,205 assertions. Carrier and canonical proof remain under .2.18.2.

## 2026-12-08 — verify mixed matcher carrier routes

The retained Julia example distinguishes compiled `Child[2]` from the
public slot `regex:rule:Child:1`. Native and emitted execution and both
MCP dispatch routes agree on the observed Unicode source and value shape.

## 2026-12-08 — parse named matchers after same-line blocks

Valid named declarations retain priority. The two body parsers consume
recognized members before applying the invalid-name diagnostic. Julia's
named semantic projection remains owned by .2.18.1.

## 2026-12-08 — project grouped Dart matcher sources

The staged Dart parser can retain exact regex columns for semantic queries.
Typed compiled occurrences give each grouped matcher its own span and
retain both structural neighbors of a filtered action anchor.

## 2026-12-08 — observe eligible Dart structural slots

The interpreter and semantic graph share the AND matcher plan. The graph
counts all events required by a complete group, including shared action
targets. Repeated child entry parity remains owned by Julia .2.16.11.

## 2026-12-08 — admit Dart direct slot observations

Private compiled edge evidence serves observed shape and source queries.
Published direct dispatch identifies the rule. Native checks distinguish
anchored and edge-only selection, a miss, and conflicting shared actions.

## 2026-12-08 — correlate filtered Dart matcher positions

Dart now retains compiled slot identity before assigning public slot IDs.
Three native controls cover numeric and named selectors after a filtered
matcher, dispatch without slot publication, and rejection of forged ordinals.

## 2026-12-08 — correlate Dart named selectors

Static projection compares typed selector provenance with compiled target
identity. Named self-selectors retain their matchers and observed events
cite the resolved source. Numeric and lexical source controls pass.

## 2026-12-08 — reconcile Dart observed result shapes

The immutable Dart projection compares all selecting edges and possible
early or final returns. Fourteen native cases cover shared slots, required
matches and lifecycle exits. Named slot construction is next.

## 2026-12-08 — reconcile Dart default action shapes

Dart now compares complete static action descriptors. Focused native
queries cover unknown alternatives, nested collections and repetition.
Observed shapes and slot topology have independent repair leaves.

## 2026-12-08 — correlate Rust named selectors

Typed compiled selector kinds replace numeric substring scanning. Named
self-targets retain their published matcher. Exact native and query checks
cover grouped targets with shared label prefixes.

## 2026-12-08 — project grouped Rust regex declarations

The parser captures exact regex offsets for semantic queries. The projector
uses authored and compiled occurrence order and retains the existing ranges
for single-regex members. Unicode function masking preserves original offsets.

## 2026-12-08 — observe eligible Rust structural slots

Structural evidence follows the native AND steps, action-free choice and
compiled positive entry selectors. The observed index distinguishes
structural source evidence from action returns and counts required ordered groups.

## 2026-12-07 — admit Rust direct slot observations

Direct action edges retain their resolved compiled target as private evidence.
Shared direct and indexed selections contribute compatible shapes. Native
observations reject wrong owners, sibling slots and unrelated rules.
