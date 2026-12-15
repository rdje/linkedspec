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

## 2026-12-15 — Verify generated Rust receiver failures

The generated plan and independently compiled modules preserve the typed
receiver guard error, executed source span and selector rejection order.
Peer probes confirmed the existing Perl codeblock guard gap.

## 2026-12-15 — Locate guarded Rust mutation calls

In `map_leaves!` callbacks, mutating helper and array-end method failures
point at the executed call site even when an earlier branch contains
another write. Helpers highlight the call and methods highlight the target.

## 2026-12-15 — Locate guarded Rust assignments

Rust reports the target of an executed scalar assignment or append in
a `map_leaves!` callback, including when a skipped branch, comment or
regex contains the same spelling. Current compiled JSON carries the
same location in Unicode scalar offsets.

## 2026-12-15 — Guard final Rust callback assignments

Rust rejects a write to the active map_leaves! receiver even as
the last callback expression. Native tests, the CLI examples and
the rendered book pass. Repeated write locations remain under .58.4.

## 2026-12-15 — Bound Rust array slices

A start past the last element yields an empty array. A huge count
keeps the available tail. Helper and receiver tests, CLI controls
and the rendered book pass. Broader verification stays with .60.2
and .60.3.

## 2026-12-15 — Rust newline separators after reads

Rust now compiles a variable or indexed read followed by a new
statement on the next line. Calls, indexes and fluent methods can
still continue a read. Both parser modes, native and restored
execution, generated v2, the CLI and book examples pass focused checks.

## 2026-12-15 — Perl action delimiter errors

A closing parenthesis can no longer end a brace block. Perl reports
the found and expected characters on the first mismatched line.
Focused validator, Get, CR comment, helper and book checks pass.
Public signoff remains with .34.

## 2026-12-15 — Lua statement and comment boundaries

Both Lua variants preserve statements across comments and require
a real closing brace. The shared example now passes focused checks
on all six commands. Emitted Lua, reconstructed source, newline and
literal controls and the book pass. Public signoff stays with .34.

## 2026-12-15 — Julia action comment boundaries

Julia now preserves the next statement across commented lines and
rejects unclosed edges before execution. Literal hashes and indentation
inside multiline quotes survive. The focused Julia suites, emitted
execution, primary examples and book pass under .34.3.3.

## 2026-12-14 — Dart action comments and closing braces

Dart preserves execution around line comments and rejects unfinished
edges before discarding their wrappers. A regex assignment inside a
bare child stays in that block. Focused Dart, analysis, CLI, generated
source and book checks pass under .34.3.2.

## 2026-12-14 — Rust action comments

Rust preserves statements around line comments across LF, CRLF and CR.
Focused command, source, compiled plan and parser checks pass. The regex
boundary test now checks the modes introduced in d42199d00. The book
shows a commented action shared by Perl and Rust. See .34.3.1.

## 2026-12-14 — Perl action comments at standalone CR

Perl now runs the statement after a CR-terminated comment in native and
emitted handlers. The splitter keeps source offsets, and only comment
terminators need LF in generated Perl. CR, frame and multiline focused
suites pass. The mdBook records the peer CLI failures under
SESSION-STARTUP-READING.34.3. Full signoff remains with .34.

## 2026-12-14 — Bare selectors in Dart and Julia

`Child[needed]` can select a named pattern under OR with or without a trailing
comment. Both compilers reject malformed selectors and indexed bare AND calls
even when general validation is disabled. Focused native, reconstructed,
semantic, emitted and CLI checks pass. The mdBook example renders.
SESSION-STARTUP-READING.34.1 retains broader verification.

## 2026-12-14 — Comments after bare children

Rust, Dart, Julia and Lua leave `Child#=/z/` to bare-edge parsing. The new
`tests/lifecycle/bare-member-comments.json` cases pass on Perl and all
affected primary commands, including Lua 5.4.8 and LuaJIT. They cover
tight LF, spaced CRLF, standalone comments, a hash in a genuine pattern
and invalid slot rejection. The mdBook example renders. Public signoff
remains with SESSION-STARTUP-READING.34.1.

## 2026-12-14 — reclaim idle local build and review outputs

`REPO-HYGIENE.37` replaced the Rust target after a locked offline build,
then removed obsolete compiler files, logs, renders and one outgoing estimate.
The CLI examples, archived consumer checks, removal census and book pass.
See `docs/claims/REPO-HYGIENE.37.json` for accounting and replay limits.

## 2026-12-14 — preserve Perl helper separators before comments

`SESSION-STARTUP-READING.34.1.7` lets a complete helper call end at a
line comment in Perl actions and lifecycle blocks. The implicit separator
now matches an authored semicolon on LF and CRLF. Live and emitted
regressions, tracing, event order and both book CLI examples pass.

## 2026-12-11 — preserve comments in Perl attached control bodies

`SESSION-STARTUP-READING.34.1.6` preserves line comments when Perl joins
branch statements. The next statement and the generated closing braces
stay outside the comment. The same boundary applies to early-default
switch reconstruction. Native and emitted LF and CRLF cases pass, as do
adjacent if/while and switch suites and the exact book example.

## 2026-12-11 — preserve Perl scalar assignment separators before comments

`SESSION-STARTUP-READING.34.1.2` places generated LF and CRLF separators
before trailing scalar assignment comments. The comment follows any
generated binding presence code. Quoted and regex hashes, raw host quote
delimiters, and `$#` retain their meaning. Native and emitted checks and
the exact mdBook example pass.

## 2026-12-11 — preserve Perl bare edges before line comments

`SESSION-STARTUP-READING.34.1.3` retains plain, block, and fluent bare
members before a trailing comment in the Perl bootstrap and the comparison
grammar. Validation preserves selectors and original source locations.
An unquoted `#` ends a potential regex-slot name. The focused cursor,
validation, self-hosted lifecycle, and gap suites pass. The Unicode
rule-label contract and mdBook build pass.

## 2026-12-11 — preserve Perl validation around inline comments

`SESSION-STARTUP-READING.34.1.1` ignores commented delimiters and apparent
edges during structural validation. Raw Perl quotes retain their lexical
boundaries. Focused validation, native and emitted parser checks, and the
mdBook render pass.

## 2026-12-10 — verify empty action results across primary commands

`SESSION-STARTUP-READING.27.3.2` uses one named-entry spec for empty action
fallthrough, explicit return, parent `E` and repeated collection. The
supplemental manifest passes on all six variants and the mdBook renders.

## 2026-12-10 — preserve the Perl empty-edge child value for E

`SESSION-STARTUP-READING.27.3.1` lets Perl's single-choice finalizer read the
empty edge's child result through `retv`. The native and emitted finalization
suite, exact book CLI example, and book render pass.

## 2026-12-10 — verify plain decimal across parser carriers

The shared decimal fixture returns the same strings through the tested
native, restored and emitted parser paths. The book explains the examples'
binary64 precision and shows how to preserve authored digits as text.

## 2026-12-10 — enforce reserved helper names in compiled Rust parsers

Rust rejects a compiled user function that uses a reserved helper name.
Native execution, generated-plan execution, source emission, and generated
source loading apply the same check. Valid `gap_text` calls keep their
captured text.

## 2026-12-10 — release Perl action lowering state

Perl releases its recursive action compiler callbacks after a result or
an exception. Focused lifetime and native/emitted cases pass. The full
Perl scalar numeric suite passes.

## 2026-12-10 — retain the plain-decimal CLI fixture

The `cat` example and supplemental manifest check eleven exact strings
through the primary commands, including finite binary64 extremes.
The standard CLI case list is unchanged.

## 2026-12-10 — compile long Perl decimal literals

Perl actions accept full decimal spellings of finite binary64 extremes.
Native and freshly generated parsers preserve the numeric value and quoted
text. The shared eleven-string CLI replay passes on all six runtimes.

## 2026-12-10 — reject reference helper names in Lua function declarations

Lua 5.4 and LuaJIT reject the audited reference compatibility and lowering
spellings in parsed and restored user function declarations.

## 2026-12-10 — reject reference helper names in Julia function declarations

Julia rejects the reference's compatibility and lowering spellings in user
function names, including declarations from restored specifications.

## 2026-12-10 — reject reference helper names in Dart function declarations

Dart rejects the reference's compatibility and lowering spellings in user
function names. The same check applies to a restored specification.

## 2026-12-10 — reject reserved helper names in Rust function declarations

Rust rejects `gap_text`, `entry_slot` and the other audited helper names at
registration and before direct compilation reads the function body.

## 2026-12-10 — retire superseded review books

Removed 17 idle generated mdBook renders with exact allocation and residue
checks. The current review and warm compiler data remain available.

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
