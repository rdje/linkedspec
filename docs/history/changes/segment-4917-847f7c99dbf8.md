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
