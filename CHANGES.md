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

## 2026-12-10 — render finite Julia `cat` fragments in plain decimal

Julia writes shortest plain-decimal numeric text in `cat`, including integral
floats and subnormals. Native, generated-plan and fresh emitted cases pass.

## 2026-12-10 — render finite Dart `cat` fragments in plain decimal

Dart writes shortest plain-decimal numeric text in `cat`, including small
fractions and integral floating values. Exact integer digits stay intact.

## 2026-12-10 — render finite Lua `cat` fragments in plain decimal

Lua 5.4 and LuaJIT preserve shortest numeric text and omit exponents in
`cat`. Quoted fragments keep their exact characters.

## 2026-12-10 — render finite Perl `cat` fragments in plain decimal

Perl preserves shortest numeric text and omits exponents in `cat`.
Quoted strings keep their characters, including `"-0"` and `"1e+20"`.

## 2026-12-10 — return null after empty Lua single-choice action dispatch

Lua 5.4 and LuaJIT preserve the child's match and cursor while an empty
single-choice action falls through to null. A parent `E` can still read `retv`.

## 2026-12-10 — return null after empty Perl single-choice action dispatch

Perl preserves a selected child's match and cursor while an empty
single-choice action falls through to null. Explicit parent returns and
`E` retain their result. The book records the rule and remaining Lua work.

## 2026-12-10 — reserve Perl's contextual and diagnostic helper names

Perl rejects user-function declarations named `with` and `print_each`
with the existing function registry diagnostic. Helper-named parameters
and ordinary built-in calls keep their existing behavior.

## 2026-12-10 — verify reserved user-function names

The grammar chapter shows which gap-helper declarations Perl rejects and
how to use a helper name as a parameter. The Rust and Perl registry
differences have separate repair tasks.

## 2026-12-10 — document finite-number text differences

The book records exact public `cat` results for large magnitudes and
small fractions across the six runtime routes. Shared finite-number
spelling awaits a choice between plain decimal and normalized exponents.

## 2026-12-10 — preserve live Perl staged marker identities

Perl's recursive staged scheduler tracks processed markers only while
they live. Fresh markers can run after an address is reused, and lineage
travels with each newly stitched marker into its next depth.

## 2026-12-10 — retain Perl edge sources beside lifecycle members

Perl semantic queries keep each action or blind edge and its action
calls linked to their authored source when lifecycle members precede them.

## 2026-12-10 — report fluent and marker-only Perl lifecycle members

Perl semantic queries include fluent and marker-only lifecycle members
in the same authored order as braced blocks. Their excerpts include the
exact token or fluent source, including attached clauses.

## 2026-12-10 — project exact parsed Perl lifecycle blocks

Perl semantic queries report bare rule-item blocks as lifecycle `I`.
Explicit and bare blocks retain exact excerpts and order, including
blocks sharing a line with a rule mode, regex, other block, or comment.

## 2026-12-10 — retain explicit inline lifecycle records

Perl semantic queries include explicit rule lifecycle members written
after the header on the same line. Records preserve the authored member
text, UTF-8 ranges, and repeated marker order.

## 2026-12-10 — explain Perl parser input boundaries

The book distinguishes `.spec` validation from document input and compares
the entry position seen by a public parser and a direct descriptor handler.
It also explains the rule-count comparison in the bootstrap harness.

## 2026-12-10 — honor Perl compiler mode precedence

`Get` and `get_parser` accept a successful `parse_only` or `generate_only`
stop when `return_descriptor` is set. The factory retains the original
diagnostic and traces a genuine compiler failure as failed.

## 2026-12-10 — run timing utility regressions in Phase 0

Phase 0 runs the existing `gdcheck` and `ptchange` suites in fresh Perl
processes and checks that each one completes its assertions.

## 2026-12-09 — reserve ptchange outputs portably

`ptchange` reserves new filenames through exclusive creation and installs
completed output files through same-volume renames. Filename collisions
still fail before replacing existing outputs.

## 2026-12-09 — make ptchange execution portable

`ptchange` uses Perl on `PATH`. Omitting the constraint output writes
`.linkedspec-data/scratch/ptchange-of.txt` in the script's checkout.
Explicit relative paths resolve from the caller's working directory.

## 2026-12-09 — validate and protect ptchange outputs

`ptchange` keeps literal output names, checks write and close errors,
and rejects aliases and invalid destinations before replacing existing
outputs.

## 2026-12-09 — read literal ptchange input filenames

`ptchange` reads ordinary files with spaces, Unicode or punctuation in
their names. It reports input failures before creating outputs.

## 2026-12-09 — require one gdcheck DEFAULT pattern

The `uniquify` parser counts quoted DEFAULT patterns. An empty or
multi-pattern DEFAULT reports the existing error and exits with status 1.

## 2026-12-09 — mark every unmatched gdcheck row

gdcheck pairs repeated keys in occurrence order and marks all surplus
rows. It appends added rows in incoming order and retains the reference
rows and their removal masks for reporting.

## 2026-12-09 — compare signed gdcheck values within tolerance

`gd_check` uses the magnitude of the reference value to compute the
percentage tolerance. Equal negative values and both interval bounds
now pass the comparison.

## 2026-12-09 — preserve caller exceptions during Perl tracing

Lazy trace details preserve the caller's exception text or object identity,
including on nested calls. Callback failures still appear as `details_error`
with the original branch result.

## 2026-12-09 — preserve the cause of Perl compilation failures

Semantic diagnostics use the compiler's identified rule and report a
missing dependency only when the compiler supplies that cause. Known
diagnostic excerpts and the genuine missing-rule explanation are preserved.

## 2026-12-09 — clarify the generated plan's provenance

The Dart book identifies `spec:0` as the source of `generated_as` and
the selected rule as the authority for the handler family.

## 2026-12-09 — expose generated plans for rule-only specs

Semantic queries can follow `generated_as` to the selected entry's compiled
handler plan without a function definition. The plan exposes its handler
family and provenance while keeping generated source private.

## 2026-12-09 — run Perl repeated choices with only regexes

Perl now scans regex-only repeated choices up to their declared bounds,
reports the actual slots, and returns null. Emitted plans use `rep_acode`.

## 2026-12-09 — project rule calls without user functions

Semantic queries include attached action helpers, bindings and calls in
rule-only specs. Known E defaults and agreeing action shapes remain visible.

## 2026-12-09 — record the RGX warm-build release handoff

The vendor report records RGX's acknowledgement, pending release checks and
LinkedSpec's follow-up. Both roadmaps reflect approved Git-based RGX adoption.

## 2026-12-09 — retire superseded review books

Removed 37 idle generated renders and verified the current review and siblings.

## 2026-12-09 — identify rule-only call projection impact

Six runtime queries confirm that an unused function enables the missing call
records. The graph and runtime fixtures now have exact repair witnesses.

## 2026-12-09 — locate Julia calls within the attached action

Julia semantic queries cite the exact call and binding source inside each
attached action, including on lines with a grouped matcher or multiple edges.

## 2026-12-09 — finalize Rust ordered regex repetition at the maximum

Rust ordered regex loops enter E at a completed maximum. A zero upper bound
reaches E before matching, including for a single local regex.

## 2026-12-09 — collect only caller values from Perl child-entry edges

A repeated Perl choice still counts an empty action's accepted child
invocation toward its bound. The empty edge adds no result. Explicit zero and
null results and custom iteration hooks retain their behavior.

## 2026-12-09 — preserve indexed Julia repeated child entry

Julia forwards the incoming positive selector to the first repeated child
match, including gap preselection. The semantic index admits structural slot
events and rejects slot selections at a zero maximum.

## 2026-12-09 — preserve indexed Perl single-choice child entry

Perl single-choice children try the incoming positive selector. The selected
slot controls the action and semantic event, and misses retain rule finalization.

## 2026-12-09 — retain indexed Perl child entry through gap capture

Perl repeated children honor a positive entry selector when they capture
gaps. The selected match supplies its prefix, advances the committed gap
boundary, and supplies the next interstitial span or final tail.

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
