# CHANGES

This stable path is the bounded current change hot shard. Exact accepted history through atomic 178/300 is
immutable and repository-local; new accepted slices are prepended here as complete `## ` records.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/changes/manifest.jsonl`](docs/history/changes/manifest.jsonl)
- Read all archived history: `perl tools/read_document_history.pl --surface change_history --all`
- Search archived history: `perl tools/read_document_history.pl --surface change_history --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface change_history --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface change_history --apply`

The stale task-tree artifact2 reference was corrected after preserving whole publication2 and its actual readonly0; canonical verification was deliberately superseded143. Publication3 and artifact4 bind the corrected candidate; prior outputs stay frozen.

## 2026-12-09 — preserve sparse Perl choice slot identity in emitted parsers

Emitted Perl choices report the same logical slot as loaded parsers for a
sparse action list. Ordered handlers keep their complete required slots.

## 2026-12-09 — preserve the first Perl repeated child selector

Unflagged Perl repeated choices honor the caller's positive selector on the
first attempt in loaded and emitted parsers. Later matches use the ordinary
choice plan. An entry slot without an action still matches and the semantic
index can resolve its observed regex source.

## 2026-12-09 — preserve the first Dart repeated child selector

Dart repeated choices use the incoming positive selector on the first
child attempt. Later attempts use their ordinary action matchers, and the
semantic index accepts the resulting structural slot event.

## 2026-12-09 — restore LX in repeated Perl AND action rules

An authored `LX` runs at rule scope below the minimum or after a satisfied
exhaustion whose `EX` falls through. The maximum still goes directly to `E`.
Fallthrough preserves consumed input and the results of completed groups.

## 2026-12-09 — restore Perl Default scans without an end hook

Perl Default rules can scan local regexes without `E` and return null on
fallthrough. Plain numeric action edges retain their entry preamble and
the caller's slot sequence. An explicit child call runs the child's scan.

## 2026-12-09 — finalize Rust regex choices at their maximum

Rust repeated regex choices run `E` with the final gap at a completed
maximum. Zero completes before matching and leaves the entire input as the
tail. Satisfied matcher exhaustion still runs `EX`.

## 2026-12-09 — finalize Lua ordered regex repetition at its maximum

PUC Lua and LuaJIT run `E` when a repeated regex AND reaches its maximum.
`EX` still handles matcher exhaustion after a satisfied minimum.

## 2026-12-08 — finalize Julia ordered regex repetition at its maximum

Julia repeated regex AND runs `E` at a completed maximum, including zero.
It runs `EX` when the matcher exhausts its groups after the minimum.

## 2026-12-08 — finalize Dart ordered regex repetition at its maximum

Dart repeated regex AND runs `E` at a completed maximum, including zero.
It runs `EX` when the matcher exhausts its groups after the minimum.

## 2026-12-08 — reproduce a warm PGEN dependency rebuild

Two unchanged Cargo builds reported the same missing generated input.
The upstream report includes the reproducer, private delivery, and PGEN's
published repair reference. RGX adoption and downstream verification are tracked.

## 2026-12-08 — run repeated Perl AND IT at group scope

`IT` follows a completed AND group in either placement. A local rule can
return from `IT` with only regex declarations and that hook.

## 2026-12-08 — restore repeated Perl AND start and end hooks

`LS` runs before each ordered group attempt and `LE` runs after each matched
slot whose action falls through. A hook return supplies the rule value.

## 2026-12-08 — finalize repeated Perl AND rules

Repeated Perl AND runs rule-level `E` after complete groups satisfy the
minimum, retains the last selected match, and preserves recognition when
a later group misses. Native and freshly emitted parsers use the same slots.

## 2026-12-08 — verify the admitted choice lifecycle

The Dart and Julia admission fixtures verify the selected item phases and
the tail available in `E` at the repetition maximum.

## 2026-12-08 — finalize Lua regex choice at its maximum

PUC Lua and LuaJIT run `E` at the repeated regex-choice maximum.
`@capture_gaps` supplies the tail to `E`.

## 2026-12-08 — finalize Julia regex choice at its maximum

Julia repeated regex choices run `E` at the maximum. `@capture_gaps`
supplies the tail to `E`.

## 2026-12-08 — finalize Dart regex choice at its maximum

Dart repeated regex choices run `E` at the maximum, including a zero
maximum. `@capture_gaps` makes the unconsumed tail available to that hook.

## 2026-12-08 — stop exhausted Perl repeated choices

Perl repeated action rules collect results only for actual choices. `EX`
fallthrough ends the scan, a zero maximum tries no choices, and an
iteration that leaves the cursor stationary ends the scan.

## 2026-12-08 — finalize repeated Perl OR rules

Repeated regex choices run `E` at rule scope after successful completion.
Finalization retains the last selected match, and recognition reports a
miss if the rule falls below its required count.

## 2026-12-08 — correct match evidence for Perl OR fallback

A legacy single-choice `LX` fallthrough still runs the first action. A
miss now emits zero regex slot events and reports a failed recognition.

## 2026-12-08 — finalize Perl single-choice regex rules

Perl `|` rules run `E` after an accepted slot's action and `LE`, or after
`LX` on a miss. Local regexes supply the choice for rules with zero edges.

## 2026-12-08 — finalize non-repeating Perl AND at rule scope

An `E` block after a regex now finalizes the completed Perl AND rule.
Rules with only structural regex slots run the same required matching and
retain the cursor on a miss.

## 2026-12-08 — normalize entry-only Perl Default fallthrough

Perl Default rules with only entry setup return null on fallthrough.
Explicit returns and diagnostics from `I` retain their existing behavior.

## 2026-12-08 — scan local regexes before Perl Default finalization

Perl Default rules with `E` and zero outgoing edges scan their local regexes.
They retain the last match and report the selected slots through native and
generated execution.

## 2026-12-08 — finalize lifecycle-only Perl Default rules

Perl Default rules can run `LS`, `EX`, `LX`, and `E` with zero regexes and
edges. Emission and recognition validation use the same lifecycle order.

## 2026-12-08 — validate Perl AND finalizers

Perl accepts recognition transactions that finish in `E` after successful
single-slot or ordered AND actions. Required-slot misses still use `LX`.

## 2026-12-08 — finalize Perl Default action handlers

Perl Default action handlers run `E` after dispatch ends and `LX` falls
through. The finalizer can read the last local match and complete an active
recognition transaction.

## 2026-12-08 — finalize single-slot Perl AND actions

The Perl single-slot AND action handler runs its rule end block after a
successful match and action fallthrough.

## 2026-12-08 — finalize ordered Perl AND actions

Completed non-repeating ordered AND action sequences run their end block.
The finalizer can read the last local match and return an explicit value.

## 2026-12-08 — retire superseded review books

Removed 34 idle generated mdBook renders and refreshed the cleanup record.

## 2026-12-08 — reconcile Perl lifecycle handler behavior

Documented the confirmed Perl lifecycle gaps and clarified that the
outgoing-edge rule applies to action-edge dispatch.

## 2026-12-08 — verify Julia grouped named selector routes

Julia grouped named selector relations and observed matcher spans recur
through execution carriers and MCP.

## 2026-12-08 — project typed authored selectors in Julia

Julia semantic queries resolve named and grouped action-edge selectors.
Unindexed edges retain their rule target when adjacent text looks indexed.

## 2026-12-08 — verify mixed matcher carrier routes

Julia mixed matcher evidence agrees across native, loaded, reconstructed,
generated-plan, emitted, and MCP routes, including exact source spans.

## 2026-12-08 — parse named matchers after same-line blocks

Julia and Dart accept a named regex following an action or lifecycle
block on the same line and retain its exact compiled matcher position.

## 2026-12-08 — project grouped Dart matcher sources

Dart semantic queries publish each matcher on a shared line with its
own source range and exact compiled position.

## 2026-12-08 — observe eligible Dart structural slots

Dart observations include eligible structural matches with exact source.
Incomplete ordered groups and repetitions report unknown final shapes.

## 2026-12-08 — admit Dart direct slot observations

Dart observed queries correlate direct action edges to their compiled
matchers and compare all actions when direct and indexed edges share a slot.

## 2026-12-08 — correlate filtered Dart matcher positions

Dart static and observed queries resolve compiled matcher positions to the
published slots when an earlier matcher is filtered from the graph.

## 2026-12-08 — correlate Dart named selectors

Dart semantic queries preserve the indexed form and resolved matcher for
named selectors, including grouped targets and reordered declarations.

## 2026-12-08 — reconcile Dart observed result shapes

Dart observed queries combine compatible action and lifecycle returns.
Runs with too few selections report an unknown final shape.

## 2026-12-08 — reconcile Dart default action shapes

Dart static queries report the shape common to action branches and keep
explicit repetition arrays and known exit defaults.

## 2026-12-08 — correlate Rust named selectors

Rust static and observed queries use the compiler's resolved slot for named
selectors, including reordered declarations and matchers on a shared line.

## 2026-12-08 — project grouped Rust regex declarations

Rust static and observed queries retain each matcher on a shared line
with its own source range and exact compiled position.

## 2026-12-08 — observe eligible Rust structural slots

Rust observations include structural matches with exact source. Incomplete
ordered matches and repetitions report conservative final shapes.

## 2026-12-07 — admit Rust direct slot observations

Rust observations accept the exact published slot selected by a direct
action edge while static queries retain the authored rule dispatch.

## 2026-12-07 — correlate filtered Rust matcher positions

Rust static edges and observed slots now resolve through compiled positions
when a preceding matcher is filtered from the public index.

## 2026-12-07 — reconcile Rust observed result shapes

Rust observed queries compare compatible action and lifecycle returns.
Shared slots and runs below the required minimum report conservative shapes.

## 2026-12-07 — reconcile Rust default action shapes

Rust static queries report the shape common to action branches and keep
array defaults for explicit repetitions and declared `E` defaults.

## 2026-12-07 — observe eligible Lua structural slots

Lua observations now include structural matchers that ran without an
action. Incomplete ordered groups report conservative final shapes.

## 2026-12-07 — correlate compiled Lua slot observations

Lua observations resolve compiled matcher positions to the exact public
slot, including rules with filtered parent matchers.

## 2026-12-07 — admit Lua direct slot observations

Lua observed queries use the exact slot selected by a direct edge.
Static queries retain the authored rule dispatch.

## 2026-12-07 — reconcile Lua observed result shapes

Lua observed queries compare compatible action and lifecycle returns.
Shared slots and completed observations with insufficient entry evidence
report conservative shapes.

## 2026-12-07 — reconcile Lua default action shapes

Lua static rule queries now use the shape shared by all action branches.
Mixed repetitions retain an array with unknown elements, and a known
`E` return still supplies the static default.

## 2026-12-07 — retain Perl regex slots on shared lines

Perl static queries and observations now give distinct source ranges to
regex declarations sharing a rule header or body line.

## 2026-12-07 — correlate filtered Perl regex slots

Perl static selections and observed events now use the compiler's slot
position to find the exact published regex source after filtering.

## 2026-12-07 — project Perl named regex selections

Perl semantic queries now link authored named selectors to their resolved
regex slot, with exact matcher source for static and observed queries.

## 2026-12-07 — admit exact Perl direct slot observations

Perl accepts slot observations from direct edges when the resolved compiler
slot can be correlated with published source evidence.

## 2026-12-07 — reconcile Perl observed result shapes

Perl's derived execution and slot records now use compatible action and
lifecycle shapes. Ambiguous exits and insufficient selections give unknown.

## 2026-12-07 — reconcile Perl default action shapes

Perl static rule facts report an unknown default when action branch shapes
disagree. Repetition retains its array shape with unknown elements.

## 2026-12-07 — finish Perl AND misses after a non-returning LX

Perl now returns a normal miss after a non-returning LX in an ordered
action handler. Regenerate standalone Perl parsers to update the branch.

## 2026-12-07 — finish Rust regex-only AND misses at LX

Rust now returns the local miss when a single required regex fails in a
non-repeating AND rule without action edges. Completed parses still reach E.

## 2026-12-07 — finish Lua regex-only AND misses at LX

PUC Lua and LuaJIT now return the local miss after a required regex fails in
a non-repeating AND rule. A consumed prefix stays consumed.

## 2026-12-07 — finish Dart regex-only AND misses at LX

Dart now returns the local miss when a required regex fails in a non-repeating
AND rule without action edges. An explicit LX return and the consumed prefix are preserved.

## 2026-12-07 — retire superseded December 7 review books

Removed 23 idle generated mdBook renders. The current book and the other
entries in each reviewed directory remain available.

## 2026-12-07 — finish Julia regex-only AND misses at LX

Julia now treats a missing required regex as a local miss in a non-repeating
AND rule without action edges. An explicit LX return and the cursor stay available.

## 2026-12-07 — finish Rust single-action AND misses at LX

A required single-slot AND action miss now keeps its LX result or returns
null. The native parser and generated Rust parsers preserve the cursor.

## 2026-12-07 — finish Dart AND action misses at LX

Dart returns null after a required slot misses in a non-repeating AND action
rule unless LX supplies a result. An already consumed prefix stays consumed.

## 2026-12-07 — finish Lua AND action misses at LX

On PUC Lua and LuaJIT, a non-repeating AND action miss now finishes at LX
and preserves any consumed prefix and explicit hook result.

## 2026-12-07 — finish Julia AND action misses at LX

A non-repeating Julia AND action rule preserves an explicit LX result.
A required-slot miss with no LX return remains a miss.

## 2026-12-07 — infer Julia observed lifecycle result shapes

Julia keeps the static default shape and reports an unknown observed result
when compatible lifecycle or action exits disagree.

## 2026-12-07 — infer Julia rule shapes across action branches

Julia checks every action branch when inferring a rule result shape. A
repetition with conflicting action shapes reports unknown array elements.

## 2026-12-07 — preserve Julia regex slots sharing a line

Julia semantic queries report each same-line structural regex with its own
source range. An adjacent cross-rule parent matcher keeps its edge ownership.

## 2026-12-07 — report supported Julia observed slot shapes

Julia reports a concrete slot-event shape only when the compatible edges
agree. Conflicting edges still identify the exact target slot and source.

## 2026-12-07 — correlate observed Julia regex slots

Julia runtime observations use the exact static slot and authored source when
compiled indices differ from the published structural order.

## 2026-12-07 — correlate mixed Julia regex slots

Julia semantic queries retain structural slots after cross-rule parent
matchers. An indexed edge points to the exact public occurrence.

## 2026-12-07 — validate complete Julia MCP handles and digests

Julia rejects malformed MCP handles before decoded lookup and validates complete source digests.

## 2026-12-07 — validate complete authored Julia progressive identifiers

Julia rejects trailing line breaks in authored `dispatch_span` parser IDs and top names.

## 2026-12-07 — validate complete Julia progressive host identities

Julia rejects malformed progressive IDs, top names and fingerprints at their host boundaries.

## 2026-12-06 — validate Julia recognition tokens before child dispatch

Julia rejects invalid `recognize_once` tokens before the requested child executes.

## 2026-12-06 — preserve Julia semantic observer failures through action calls

Child-slot observer failures retain the original value and stack through runtime cleanup.

## 2026-12-06 — validate complete authored Julia parse_job identifiers

Julia rejects trailing line breaks in authored `parse_job` identifiers during compilation.

## 2026-12-06 — align Julia staged host identity validation

Julia validates whole staged IDs and digests and checks every allowed top rule.

## 2026-12-06 — validate Julia selected-slot modes before matching

Julia rejects malformed low-level selected-slot modes even on a regex miss.

## 2026-12-06 — clip Julia array and string bounds before addition

Large valid counts now clip safely in Julia `drop_front`, `slice` and `substr`.

## 2026-12-06 — enforce the Julia input_slice signature

Julia requires two positional arguments for `input_slice` and rejects invalid signatures before operand effects.

## 2026-12-06 — validate Julia callable-body selectors

Julia rejects retired aggregate selectors inside explicit and contextual callable bodies.

## 2026-12-06 — preserve complete Julia attached switch bodies

Julia preserves ordinary statements and mixed branches in attached switches.
Malformed branch headers and duplicate defaults fail during action parsing.
