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

## 2026-12-24 — Honor statement substitution flags in Rust and Dart

Rust and Dart reject unsupported trailing flags before changing the scalar.
Dart handles extended spacing in either flag position. Focused carrier and
receiver checks cover the repair. Historical source binding follows in .59.6.

## 2026-12-23 — Verify scoped regex substitution across backends

LinkedSpec's reference shows scoped and ordinary substitutions, callback
binding protection, and Perl descriptor diagnostics. Historical CI checks the
exact new Julia and Lua sources. Follow-up .59.5 owns Rust and Dart flag gaps.

## 2026-12-23 — Fix scoped regex substitution in Lua

PUC Lua and LuaJIT select the scalar target in scoped `substr` and
`regex_subst` calls. Final and nonfinal callback writes honor the receiver
guard before substitution operands run.

## 2026-12-23 — Fix scoped regex substitution in Julia

The interpreter resolves the scalar target in scoped `substr` and
`regex_subst` calls before evaluating operands. Guarded writes fail in
final and nonfinal callback positions. Character slicing still returns a value.

## 2026-12-23 — Set the normal push cadence to 500 commits

The canonical policy and book record the 500-commit threshold after the
verified fast-forward to `a4eabffcd`. The 1.5 GB early trigger still applies.

## 2026-12-23 — Bind current inputs in historical CI

Historical CI recognizes the committed generated-output ignore rules and the
Dart substitution sources while checking the original source images.

## 2026-12-23 — Move a historical Rust test executable to ignored storage

The compiler-cache reader uses the verified local capture. The archived bytes
can be restored from Git, and the current test uses the normal Cargo entrypoint.

## 2026-12-23 — Move the staged recovery patch to ignored storage

The six-source checkpoint replays the generated patch in an isolated index
using a reachable parent and preserved draft inputs.

## 2026-12-23 — Move qualified Perl capture output to ignored storage

The historical source-anchor reader uses verified local command channels and
derived analysis. Its authored specimens and input archives stay available.

## 2026-12-23 — Move monitor seed data to ignored storage

The generated manifest and payloads now live in local project data. The
sealed reviewer verifies the reconstruction through a local entrypoint.

## 2026-12-23 — Retire the remaining November publication outputs

Both historical review commands read the packet from ignored project data.
The restoration command checks local copies against the original Git revision.

## 2026-12-23 — Move November publication outputs out of the tracked tree

The historical readers use verified local CI records and a local archive. The
archive's unique authored script is now a tracked source file.

## 2026-12-23 — Preserve published sources for historical claims

Three historical claim records now verify their inputs at the published base.
Every declared source has the same Git blob and file mode as before.

## 2026-12-23 — Resolve scoped substitution targets in Dart

Both statement spellings update the named scalar. A scoped call that targets an
active `map_leaves!` receiver fails before executing any substitution operand,
including when the call is the callback's final expression.

## 2026-12-23 — Reclaim post-CI build artifacts

Cleared the idle Cargo target and four superseded verification logs after the
mdBook gate. The managed CI scratch was already gone. Locked offline Cargo
resolution passed after the cleanup.

## 2026-12-22 — Remove mdBook size limits

Chapters can grow in size and number. The routing and reference checks still
verify maintained paths, content fingerprints and task ownership.

## 2026-12-22 — Reclaim idle local build artifacts

Removed the reproducible local Rust target, idle compiler intermediates and
superseded mdBook renders. Checked the selected paths for residue and verified
locked offline Cargo dependency resolution after cleanup.

## 2026-12-22 — Clear completed substitution test logs

The recurring cleanup removed the ignored Perl and Rust substitution logs
from managed scratch and verified that the selected paths were gone.

## 2026-12-22 — Guard Rust statement substitution targets

Rust rejects `regex_subst` and statement `substr` when the target is the
active `map_leaves!` receiver. The guard checks the resolved slot before
operand evaluation. Focused tests cover scoped targets, retained unrelated
effects, a successful retry and pure character slicing.

## 2026-12-22 — Repair Perl statement regex substitution

Perl accepts bare and quoted flags for `regex_subst` and its statement
`substr` alias. Callbacks can update a separate scalar, and attempts to
update the active receiver carry the typed guard diagnostic. Focused native
and emitted tests confirm substitution, literal replacement references,
malformed forms and pure character slicing.

## 2026-12-16 — Reclaim verified local artifacts

Removed the idle Cargo target, exact checkpoint and replay copies, abandoned
runs, and superseded logs. The Rust CLI rebuilt offline. The book explains
why historical checkpoint files account for the bulk of `docs`.

## 2026-12-15 — Close the receiver write guard repairs

The book walks through final and nonfinal guarded writes, detached leaf
edits, and source locations in emitted errors. The recurring mutation and
primary CLI matrices verify the completed receiver repair set.
Dart's self-hosted syntax parser also accepts line comments after bare edges
and explicit lifecycle blocks in the current grammar.

## 2026-12-15 — Retain typed receiver failures in emitted parsers

Emitted Dart, Julia, and Lua parsers preserve the receiver failure code,
source ID, and span as JSON in the generated error's `detail` string.

## 2026-12-15 — Locate guarded Rust writes in their codeblock definition

Rust receiver diagnostics carry the defining action or function through
native and generated execution. `copy` preserves a callable codeblock
and its definition when a rule or function returns it.

## 2026-12-15 — Locate guarded Lua writes in their codeblock definition

Lua receiver diagnostics identify the defining action or function. Contextual
callbacks passed through user functions keep their original scalar offsets.

## 2026-12-15 — Locate guarded Julia writes in their codeblock definition

Julia receiver diagnostics name the defining action or function and highlight
the attempted write there. Copies of identical-looking codeblocks keep their
own definitions after a call or spec restoration.

## 2026-12-15 — Locate guarded Dart writes in their codeblock definition

Dart's runtime reports the defining action or function and the authored
Unicode-scalar span. Copies retain their origin, including when another
codeblock has identical text.

## 2026-12-15 — Preserve authored offsets through Dart and Julia conditionals

Attached `when` and `otherwise` branches retain their source text.
Receiver-write diagnostics point to the executed binding across CRLF,
indentation and dotted fallback syntax.

## 2026-12-15 — Preserve authored whitespace in Dart and Julia lifecycle blocks

Plain braced lifecycle blocks and standalone initializers count physical
line breaks and interior spaces when locating executed receiver writes.

## 2026-12-15 — Preserve authored whitespace inside Dart and Julia edges

Braced edge code respects physical line endings, indentation and blank
lines. Receiver-mutation diagnostics count those characters when locating
an executed write.

## 2026-12-15 — Locate guarded Dart and Julia array-end writes

The diagnostic points to the receiver of the executed push or pop.
The attempted method remains available in the diagnostic.

## 2026-12-15 — Locate guarded Perl writes in deferred codeblocks

Perl reports the authored definition span for deferred assignments and
both deferred push forms. A copied or returned codeblock keeps the source
of its definition when it runs in another rule or outside its function.

## 2026-12-15 — Locate guarded Perl writes inside call arguments

Perl keeps the authored location of a guarded receiver write inside
`return` and `set` arguments. Labeled returns accept nested zero-argument
calls such as `map_leaves!()`.

## 2026-12-15 — Preserve Perl assignment lowering results

The scalar assignment lowerer keeps opaque callback results and missing
results intact. It reattaches trailing comments to generated Perl text.

## 2026-12-15 — Locate guarded Perl writes in their action

Perl's standalone and assigned `map_leaves!` callbacks now report the
executed receiver write at its authored action offset. The location
retains Unicode scalar coordinates through native and standalone emission.

## 2026-12-15 — Guard deferred Perl push destinations

A Perl codeblock now rejects `push` to an active `map_leaves!`
receiver before evaluating the operands or dispatching a child.
Pushes to other bindings continue to append to the current destination.

## 2026-12-15 — Guard deferred Perl scalar assignments

A Perl codeblock invoked by `map_leaves!` now rejects a scalar assignment
to the captured receiver before the right-hand side runs. Same-spelling
parameters still have independent slots. Native and emitted execution
return the typed receiver diagnostic.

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
