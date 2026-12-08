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

## 2026-12-06 — keep Dart semantic query rejections serializable

Dart raw queries retain detached JSON evidence. Rejected cursor and contract
values outside the JSON domain appear as `null` in the response.

## 2026-12-06 — return the verified RGX adoption result

LinkedSpec sent RGX the adoption commit and supporting verification privately.

## 2026-12-06 — adopt the published RGX recursive match fix

LinkedSpec pins RGX `bd49eab4` and retires the temporary Rust split matcher.
The comparison parser preserves full nested bodies through the authored regex.

## 2026-12-06 — verify the published RGX fix through the standalone repro

RGX revision `bd49eab4` matches both formerly missing nested inputs
over their full spans and passes all seven controls.

## 2026-12-06 — reclaim superseded local review outputs

Removed 24 superseded book renders and the standalone RGX repro build,
totaling about 702 MiB of allocated file space.

## 2026-12-06 — record RGX repair commitment

RGX accepted the private recursive match report and reports a passing
candidate. LinkedSpec awaits the pushed fix for verification and adoption.

## 2026-12-06 — prepare the RGX recursive match report

The standalone RGX reproducer records two missing nested matches and
seven passing controls. The vendor report tracks delivery and the eventual
removal of the temporary Rust comparison matcher.

## 2026-12-06 — verify long quoted strings

Canonical verification closes the shared long-string repair. The focused
Rust file checks cover exact lexemes, relocation and atomic rejection.

## 2026-12-06 — preserve long quoted s-expression strings

The complete document grammar preserves long quoted strings, including
Unicode, escapes and multiline source spelling, across the supported backends.

## 2026-12-06 — verify fluent edge body ownership

Canonical verification closes Rust and Dart edge-body diagnostics and
confirms that a separate initializer still runs before its edge.

## 2026-12-05 — document the Rust long-string rejection

The complete document grammar rejects the confirmed 128-character quoted
string on Rust. `SEXPR-DOCUMENT-INTEGRATION.3` tracks the repair.

## 2026-12-05 — verify function grammar compatibility

Canonical verification closes the fixed and variadic capture repairs in the
comparison grammar and primary function registration.

## 2026-12-05 — preserve complete Rust comparison bodies

The comparison parser retains nested function and attached bare edge bodies.
It also keeps the next rule after a mixed division and regex body.

## 2026-12-05 — preserve grouped regex braces in Perl helper operands

Grouped patterns such as `/(a,b),c}/` match literal braces in inline
lifecycle blocks and user function bodies.

## 2026-12-05 — preserve division before a regex in function declarations

Perl keeps both operands when division precedes a regex on the same line.
The focused comparison fixture agrees on Perl, Dart, Julia and Lua.

## 2026-12-05 — preserve regex braces in self-hosted function bodies

Fixed and variadic declarations keep complete regex literals and comments
within their body text. An unclosed declaration can leave a later rule
visible to the comparison parser.

## 2026-12-05 — preserve indented lifecycle fluents in the comparison grammar

Lifecycle calls retain their marker and complete source when indented with
spaces or tabs. Marker-prefix rule names still produce bare child edges.

## 2026-12-05 — run standalone Perl explicit with callbacks

Perl invokes explicit and bound callbacks in standalone helper and receiver
`with` calls. Discarding the result keeps callback effects and restores the
caller's prior binding.

## 2026-12-05 — run standalone Perl contextual with blocks

Perl lowers attached and parenthesized contextual calls through ordinary
value discard. Helper and receiver forms evaluate once and keep caller
effects while their block returns remain local.

## 2026-12-05 — diagnose detached Rust continuation blocks

Rust diagnoses a brace suffix on a dotted edge continuation before it can
become initialization. Plain continued chains and separate initialization
retain their normal dispatch.

## 2026-12-05 — keep Dart fluent edge blocks out of initialization

Dart rejects an unowned braced fluent remainder on an explicit edge or
dotted continuation. The parser reports the authored line before
invocation. Structured edges and independent initialization still run.

## 2026-12-05 — keep Rust fluent edge blocks out of initialization

Rust rejects a braced same-line remainder after a generic explicit fluent
edge and reports its source line. Supported attached control branches and
separate initialization remain valid.

## 2026-12-05 — diagnose contextual with on fluent edges

Perl diagnoses an attached `.with()` block during edge normalization and
reports the rule, target and line. Structured value calls and attached
conditional edges retain their execution behavior.

## 2026-12-05 — preserve rest-only variadic declarations

The self-hosted grammar retains the rest name, empty fixed parameter list,
minimum arity zero and complete braced body. Padded signatures match the
dedicated shell, and fixed-prefix variadic declarations retain their shape.

## 2026-12-05 — contain unsupported Perl function control

Direct statement controls in Perl functions now use the established
unsupported-helper diagnostic. The caller keeps its control flow. Returned
conditional value blocks retain their local return behavior.

## 2026-12-05 — preserve fixed empty parameter captures

Zero-argument fixed definitions retain their complete braced bodies and a
null parameter field in the comparison AST. Named captures retain nonempty
parameters and accept padding in an empty signature.

## 2026-12-05 — verify named captures on bare fluent edges

The existing named captures preserve the full fluent chain when the selector
is absent, numeric, or named. Focused coverage checks all three comparison
nodes and their selected-slot behavior in the Perl primary parser.

## 2026-12-05 — preserve attached bare fluent blocks

The comparison AST keeps exact attached block text in `code` on bare fluent
edges. All five CLIs agree on short-body nodes. The existing Rust nested
recognition gap and Perl fluent `with` compile failure have separate repair owners.

## 2026-12-05 — preserve self-hosted typed function declarations

The self-hosted tree retains both final-codeblock declaration forms, complete
body text, and staged source spans. The definition and lifecycle tests pass,
and the five primary CLIs agree on the mixed source fixture.

## 2026-12-05 — escape literal braces in the Perl handler rewrite

The Perl compiler loads quietly with global warnings enabled. Generated child
handler references retain their existing source and behavior.

## 2026-12-05 — encode native Perl trace text at byte sinks

Decoded Unicode trace text reaches routed files and raw consoles as UTF-8.
Mirror mode continues to honor a console's configured encoding.

## 2026-12-05 — lower grouped Perl numeric values

Ordinary Perl assignments accept grouped numeric calls. A grouped binding
before an index produces a diagnostic that points to the direct read form.

## 2026-12-05 — bound legacy Perl parser discovery

Legacy bare-name lookups skip implicit build and Git storage, choose duplicate
names in path order, and work after loading PathSearch from a relative path.

## 2026-12-04 — preserve Perl reducer input kinds

Array reductions preserve the original element types in JSON. The new book
example returns a numeric minimum alongside the original string array.

## 2026-12-04 — return numeric Perl array reducer selections

Perl min, max and odd median convert selected numeric text to a number.
Integral results work directly as Array indexes. Selected Booleans retain their kind.

## 2026-12-04 — retire superseded review book renders

The daily cleanup removed verified idle renders. The book displays the dated
cleanup record from its maintained source.

## 2026-12-04 — isolate Perl scalar Array helper inputs

Perl Array helpers no longer read host arrays when given numeric or string
scalars. Normal Array inputs retain their values and call behavior.

## 2026-12-04 — preserve Perl numeric array constructor values

`array(3)` constructs `[3]` in Perl, including when a helper consumes it.
Typed number emission keeps zero-padded numeric literals decimal.

## 2026-12-04 — retain Lua statement-control diagnostic fields

Lua runtime diagnostics carry the code, reason, control keyword, and action
kind when malformed statement control rejects execution.
