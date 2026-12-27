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

## 2026-12-27 — Accept pinned Julia rule headers during staged loading

SUPPORTING-SOURCE-READING.2.22 fixes BUG-003 in the shared function shell.
Julia file loading recognizes leading digits, middle dots and other pinned
rule-label characters while extracting top-level functions.

## 2026-12-27 — Preserve exact Perl child rule keys

SESSION-STARTUP-READING.14.2.3.8 resolves child labels such as `009` and `010`
in native and generated Perl. Blind edges, bare blind edges and authored
`call(...)` select the written rule name.

## 2026-12-27 — Preserve Perl blind-call parent labels

SESSION-STARTUP-READING.14.2.3.7 preserves parent labels such as `9Top` and `_`
in native and generated Perl blind-call rules. Result collection and `retv`
use the same private storage across single and repeated handlers.

## 2026-12-27 — Reclaim verified idle artifacts

REPO-HYGIENE.46 removes idle build and replay outputs and retires a duplicate
LinkedSpec checkout after verifying its recovery files.

## 2026-12-27 — Restore exact selector archive replay

HOSTED-CI.2.2.5 pins gzip encoding so the checkpoint reconstructs the
original archived bytes across Python defaults.

## 2026-12-27 — Record the hosted selector checkpoint failure

HOSTED-CI.2.2.4 confirms the published task-narrative repair and follows
the hosted run to its selector archive compression failure.

## 2026-12-27 — Decode documented Rust action string escapes

SUPPORTING-SOURCE-READING.2.21 decodes the three documented escape pairs
under either quote delimiter. Written unknown escapes retain their characters.

## 2026-12-27 — Preserve rule labels in Perl repeated AND actions

SESSION-STARTUP-READING.14.2.3.6 preserves digit and combining-mark starts
when repeated AND action groups collect results in generated Perl.

## 2026-12-27 — Compile the single-underscore rule label in Perl

SESSION-STARTUP-READING.14.2.3.5 preserves `_` in Default, structural AND
and repetition, using a distinct internal Perl variable name.

## 2026-12-27 — Preserve rule labels in Perl repeated-choice handlers

SESSION-STARTUP-READING.14.2.3.4 preserves digit and combining-mark starts
when a Perl rule repeats regex-only matches or collects action results.

## 2026-12-27 — Preserve rule labels on explicit Perl AND edges

SESSION-STARTUP-READING.14.2.3.3 uses exact labels when an AND action
selects a dependency slot. Digit-leading parents can target distinct
numeric labels such as `009` and `9`.

## 2026-12-27 — Preserve ordered AND rule labels in generated Perl

SESSION-STARTUP-READING.14.2.3.2 preserves rule labels with digit and
combining-mark starts during ordered AND collection and required-slot matching.

## 2026-12-27 — Preserve rule labels that cannot name a Perl lexical

SESSION-STARTUP-READING.14.2.3.1 makes the selected Default and AND
handlers accept digit-leading, digit-only and combining-mark-leading labels.
Native compilation and standalone sources preserve the authored selectors.

## 2026-12-27 — Declare UTF-8 in generated Perl modules with Unicode text

SESSION-STARTUP-READING.14.2.2 lets a fresh Perl process load emitted
UTF-8 bytes and preserve Unicode rule labels and source identity.

## 2026-12-26 — Preserve literals in explicit Perl blind AND match sections

SESSION-STARTUP-READING.14.1.2 applies literal-safe return capture when
an explicitly supplied blind AND match section runs a per-regex I-block.

## 2026-12-26 — Preserve authored Perl variables during action result capture

SESSION-STARTUP-READING.14.2.1 separates each captured result from an
authored working variable with the same name as the rule.

## 2026-12-26 — Isolate generated Perl blind AND handlers from package state

SESSION-STARTUP-READING.10.1 builds blind AND handlers from the authored
child calls and rule lifecycle. Generated source stays identical across
seeded and unseeded compiler package state.

## 2026-12-26 — Preserve Perl action literals during result capture

SESSION-STARTUP-READING.14.1.1 preserves strings, pattern contents and
nested callable returns in AND I-blocks and repeated Perl actions.

## 2026-12-26 — Isolate Perl action result storage

SESSION-STARTUP-READING.14.3 gives the single-regex AND and repeated-action
handlers a rule result scalar local to each invocation.

## 2026-12-26 — Initialize cold historical fixture replay

SUPPORTING-SOURCE-READING.2.20 initializes the historical-image reader before
the gap directive fixture stage and checks the composed reader from a fresh import.

## 2026-12-26 — Verify the preserved gap directive

SUPPORTING-SOURCE-READING.2.19 expects the authored `@capture_gaps` text in
the current Perl gap-capture AST fixture and keeps the original fixture in
historical replay.

## 2026-12-26 — Preserve DSL string values in Perl

SUPPORTING-SOURCE-READING.2.4 preserves parsed strings through native and
generated Perl. Quote escapes, literal backslashes and sigils now agree with
the DSL's parsed values in returns, bindings and aggregate fields.

## 2026-12-26 — Route task-narrative fixtures to managed scratch

HOSTED-CI.2.2.3 moves both scratch allocations into the existing Python
managed run. Focused fixture and historical-source checks pass.

## 2026-12-26 — Observe the hosted main push through completion

HOSTED-CI.2.2.2 verifies the automatic `main` run through completion. The
shared gate reached the task-narrative fixture and detected a missing
scratch parent. HOSTED-CI.2.2.3 owns the repair.

## 2026-12-26 — Remove the completed RGX replay checkout

REPO-HYGIENE.45 removes the director-authorized disposable RGX replay checkout.
The registered RGX submodule and its Gitlink still resolve to `bd49eab4`.

## 2026-12-26 — Reclaim idle builds and verified local copies

REPO-HYGIENE.44 removed 16.24 GB of allocated local files while preserving
offline dependency resolution. The hosted check continued independently.

## 2026-12-26 — Repair canonical CI on clean hosted checkouts

HOSTED-CI.2.2.1 stages a private task-index control, fetches the Git objects
required by historical checks, and gives Knowledge Map verification explicit
managed scratch templates.

## 2026-12-26 — Enable Actions in the GitHub repository settings

HOSTED-CI.2.1 verified the repository-level Actions setting and the initial
manual run. HOSTED-CI.2.2 owns the push after repository activation.

## 2026-12-25 — Restore GitHub-hosted CI

HOSTED-CI.1 enables `main` pushes, pull requests, and manual runs. The runner
prepares the dependencies and calls the shared canonical gate. HOSTED-CI.2
owns observation of the published run and its GitHub completion.

## 2026-12-25 — Let the task store grow

LIVE-DOCUMENT-PRESSURE-CONTAINMENT.18 removes aggregate file, line, and byte
ceilings. Task parts and reader indexes retain their own bounds.

## 2026-12-24 — Close the slice bounds milestone

SESSION-STARTUP-READING.60.3 registers the reviewed Lua interpreter and
Perl Phase 0 fixtures for historical replay and documents the shared array
slice results. The ActionIR array-count regression compares the lowered
result with the count set in the AST. The canonical gate verifies the exact
candidate.

## 2026-12-24 — Bound Perl input_slice starts

SESSION-STARTUP-READING.60.2.5 returns `undef` for native whole-number
source starts beyond the input. Focused native, emitted and CLI checks
cover the exact end, beyond-end starts and existing compatibility cases.

## 2026-12-24 — Honor wide Perl array starts and counts

SESSION-STARTUP-READING.60.2.4 applies the whole-number bounds to `slice`,
`take`, `take_last` and `drop_back`. Focused native, emitted and CLI checks
pass for the documented results and the ordinary count controls.

## 2026-12-24 — Clip wide Perl source widths and front-drop counts

SESSION-STARTUP-READING.60.2.3 uses the remaining text or array length to
bound a large whole numeric count. Native and emitted parsers pass the
same checks, including controls for the existing quoted-count behavior.

## 2026-12-24 — Reclaim idle Rust build output

REPO-HYGIENE.43 removed 10.24 GiB across the idle Rust target and a
superseded log. The selected paths had no file residue, and
locked offline Cargo dependency metadata matched before and after.

## 2026-12-24 — Clip Lua array bounds before calculating indices

Lua bounds large slice widths and front-drop counts before addition. Both
Lua ABIs pass the native, generated and emitted checks. The book records the
shared signed-maximum result.

## 2026-12-24 — Verify array slice bounds through Rust carriers

The book and the Rust regression share one executable slice example. The
native, restored, generated and independently compiled routes preserve the
exact arrays for extreme counts and leave the source array intact.

## 2026-12-24 — Bind reviewed Rust and Dart substitution sources

Historical replay accepts the reviewed flag repair and reuses the recorded
predecessors. The isolated recovery audit checks altered and stale inputs.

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
