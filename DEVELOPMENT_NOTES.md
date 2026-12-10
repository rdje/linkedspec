# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-10 — expand Julia `cat` floating text

Julia routes `cat` floating fragments through its shortest host spelling,
then expands the exponent. The generic scalar formatter continues to serve
other helpers. Native, plan and fresh emitted cases cover receiver and
deferred calls, integer precision and both ends of the binary64 range.

## 2026-12-10 — expand Dart `cat` numeric text independently of JSON

Dart `cat` expands the shortest `num.toString()` spelling and preserves
native integer text. Native, restored and generated-plan checks cover
free calls, receivers, deferred bodies and binary64 extremes. The generic
scalar-string and numeric JSON helpers keep their existing behavior.

## 2026-12-10 — align Lua's numerical text with ADR0145

Both Lua ABIs use a `cat`-only formatter that finds shortest round-trip
digits before expanding scientific notation. Checks cover free calls,
receivers, deferred bodies, emitted source and binary64 extremes. Native
integer text and quoted strings keep their original digits.

## 2026-12-10 — share plain-decimal conversion between Perl `cat` routes

ADR0145 records the director's plain-decimal choice. Emitted actions and
deferred calls use one typed converter. A power-of-two fixture distinguishes
the nearest decimal from an adjacent candidate at the shortest precision.
Exact integer, signed zero, quoted text and binary64 extremes pass. Lua,
Dart and Julia rollout and composed verification have separate owners.

## 2026-12-10 — keep Lua child context separate from the single-choice result

The match attempt records whether the selected action had a body.
The selected empty `Pipe` action completes with null when no parent `E` runs.
Both ABIs check native and emitted values, cursor and slot evidence, child
misses, explicit return and an `E` that reads `retv`.

## 2026-12-10 — keep the parent result after single-choice child entry

The director selected null for an empty single-choice action when the
parent has no explicit return or `E`. ADR0144 records the decision. Perl
uses the existing entry-only ordinals so the child expression cannot
become the parent result during normal fallthrough. Native and emitted
fixtures distinguish cursor and slot evidence from the returned value.
Julia startup .2.16.11.3.4 owns the Lua repair.

## 2026-12-10 — validate Perl helper reservations before execution

The Perl registry delegates to the existing ActionIR name owners for
ordinary calls, diagnostic output and contextual helper contracts. Fixed,
final-codeblock and variadic declarations reject across runtime,
descriptor and emitted-source entry points. The existing diagnostic event
and contextual result are checked alongside helper-named parameters.

## 2026-12-10 — identify reserved user-function names

The fixed public declarations distinguish Perl reference reservations from
cached Rust validation. The Perl registry rejects the listed names with
exact collision detail. Controls preserve custom names, helper-named
parameters, and numeric alias rejection. Perl accepts `with` and
`print_each` declarations whose calls select built-ins. Startup .56.2 owns
the Rust repair, .56.4 the Perl repair, and .56.3 the shared closeout.

## 2026-12-10 — verify finite-number text at two magnitudes

Six public CLIs complete the same fixture. Perl renders the large positive
and negative control in scientific notation. A small fraction also differs
among Rust, Dart, Julia and both Lua ABIs. Rust uses the cached CLI.
The Perl scalar fixture passes 13 checks and the chapter renders the exact
comparison. Startup .55.2.2 awaits the director's notation choice.

## 2026-12-10 — bound Perl staged marker identity to object lifetime

Weak processed-marker references expire when their objects retire. The
scheduler carries only the just-settled depth's lineage into discovery.
The recorded public address-reuse model completes all 24 callbacks and
releases every unretained output marker. Five fixture assertions fail on
the old scheduler. All 184 focused groups pass after the change, with
same-live-marker, retained and diagnostic controls. .44.2 retains composed proof.

## 2026-12-10 — separate lifecycle spans from Perl edge matching

Edge matching gets a source view with parsed lifecycle ranges blanked
in place. Rule, regex and lifecycle source views keep their existing
coordinates. The edge and nested call excerpts come from original text.
Twenty-two assertions fail before the change. All 63 adjacent edge
assertions and all 25 static, query and call groups pass afterward.
The book example returns the edge excerpt and its `cat` call source.

## 2026-12-10 — use parsed positions for all Perl lifecycle members

The bootstrap's lifecycle tag selects braced, fluent, and marker-only
members for the existing optional source capture. The parser supplies
the full consumed span through attached branches. The projector preserves
markers, source order, and expected shapes. Twenty-one assertions fail
before the change. All 170 lifecycle assertions and 25 focused groups
pass afterward. The book example returns `I` and `I.return(7)` in order.

## 2026-12-10 — take lifecycle provenance from Perl bootstrap tokens

The bootstrap parser already separates explicit and bare lifecycle
blocks and retains each exact source. Its optional range output follows
the existing regex-token path through compilation to the semantic index.
Eight exact source assertions fail before the change. All 105 lifecycle
assertions and all 25 focused groups across three files pass afterward.
The rendered example returns both documented record excerpts.

## 2026-12-10 — scan explicit lifecycle header tails as rule members

The Perl static projector sends explicit lifecycle tails into the existing
member scanner and retains the original rule header span. Seven inline
markers and the multiline UTF-8 case give eight RED before the change.
All 40 new assertions pass, and the static and query suites pass 18
groups. The book renders the explicit forms. Startup .43.2 owns the
bare-block difference found in the five peer checks.

## 2026-12-10 — verify the public and direct Perl input examples

The four input controls retain their original results. The worked example
returns `8 0` for public and direct invocation. The bootstrap check's
predicate compares compiled rule and self-hosted paragraph counts. A
two-rule specimen gives two on each path. The rendered book matches these
boundaries, and .42 retains the compiler mode proof.

## 2026-12-10 — validate the result shape for the active Perl compile mode

Runtime and ParserFactory now check mode-only stops before descriptor
shape. The factory checks the existing structured error before tracing
a mode-only `undef` as success. The two public option matrices and
isolated controls give 16 RED then 74 PASS. Selected direct-dependent
groups bring the total to 205 assertions. The rendered book and its
source-capture example pass.

## 2026-12-10 — include the two timing utility suites in Phase 0

The focused selector rejects the absent utility group in the previous
tree. The new group invokes the existing suites through the Phase 0
subprocess helper. All four selected assertions, both standalone suites,
Phase 0 syntax and the rendered book pass. Startup .26.5 owns full CI.

## 2026-12-09 — reserve output names before installing staged files

A fixture subprocess simulates `EOPNOTSUPP` for hard links. The former
installer fails four assertions. Exclusive creation now resolves absent
filename aliases. Installation uses the reserved file's permission bits
and removes only new paths with the matching recorded identity on error.
`prove -Iperl t/ptchange.t` passes 74 assertions, including exact output
bytes under the simulated error. The updated book renders.

## 2026-12-09 — derive the ptchange default from the script checkout

The executable selects Perl through `PATH`. The existing checked scratch
directory also holds the default constraint file. An isolated script copy
and a separate caller directory reproduce the interpreter error and
caller-file overwrite. `prove -Iperl t/ptchange.t` passes 70 assertions
after six RED, and the updated book renders.

## 2026-12-09 — stage ptchange output files before installation

`ptchange` validates destinations and checks raw writes and closes in
repository-local scratch. Existing files are compared by device and
inode. Exclusive creation detects aliases for previously absent names,
including case variants. With no clock references, only the constraint
output is used. `prove -Iperl t/ptchange.t` passes 62 assertions after
22 RED. The rendered book describes valid paths and replacement behavior.

## 2026-12-09 — preserve literal ptchange input paths

`ptchange` replaces its shell read with a raw regular-file open and
checked read and close. The fixture retains both transformed constraint
text and its clock script across four input filename forms. Missing,
directory and empty inputs fail before writing either output.
`prove -Iperl t/ptchange.t` passes 25 assertions after 11 RED.

## 2026-12-09 — use array cardinality for gdcheck DEFAULT

`length(@EVAL)` counted digits in the scalar count. Numeric comparison
now requires one parsed pattern. Separate Perl processes verify the
existing exit status and diagnostic for zero, two and ten patterns, and
check valid DEFAULT and named sections. Four assertions fail on the
original code. `prove -Iperl t/gdcheck.t` passes all 66 assertions.

## 2026-12-09 — retain every unmatched row occurrence in gdcheck

Pair each key's rows in occurrence order. The surplus reference indices
receive removal masks, and surplus incoming indices are sorted before
copying those rows to the reference. Numeric comparisons continue to
require unique key pairs. Six assertions fail on the original code.
`prove -Iperl t/gdcheck.t` passes 56 assertions, including the signed
tolerance controls and exact masks in both directions.

## 2026-12-09 — compare against the magnitude of the reference value

The legacy numeric checker used a signed reference to compute the
percentage margin. Using its magnitude gives an inclusive interval
for either sign and keeps existing outside-range and exact masks.
`prove -Iperl t/gdcheck.t` passes 44 assertions after six RED. This covers
decimal and zero references, boundary pairs, both comparison modes, and
the existing invalid-column diagnostic. The one-line edit preserves
the original bytes elsewhere in `perl/gdcheck.pl`.

## 2026-12-09 — localize exception state in the Perl trace callback

The direct branch helper catches lazy details in a localized `$@` scope.
Eight assertions failed before the repair, including two nested-caller
identity checks. The direct/OwnerDispatch matrix now preserves all 20
incoming values while retaining callback counts, branch results and error
text. The rendered tracing chapter describes the same behavior.
The branch helper, generated non-repetition and CLI test files pass 16 groups.

## 2026-12-09 — use structured compiler failure evidence in Perl

The static projector now matches the compiler's `rule_label` or policy
`rule` to an authored rule. The dependency explanation requires the
specific missing-bare-target diagnostic and its rule and target. The
indexed ownership error retains its `Child[second]` span. An empty input
keeps its diagnostic without an invented rule or warning.
Four failure classes expose 13 RED assertions before the repair.
The static and public query files pass 17 groups afterward. The neutral
20 query digests, 22 entry responses and 128 mutations remain exact.
The book example passes 17 Get, generated emission and MCP assertions.
At source detail `none` the diagnostic still names `Child`. The text
request returns the compiler's exact summary.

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
