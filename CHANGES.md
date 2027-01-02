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

## 2027-01-01 — Publish the LinkedSpec Book through GitHub Pages

The Pages workflow builds the public book from `main`, uploads the rendered HTML, and deploys it to `https://rdje.github.io/linkedspec/`.

## 2027-01-01 — Parse complete Lispish input with the Perl runtime

`specs/LispishStrict.spec` supplies whole-document and one-form Perl entries. It keeps Lispish form values while reporting malformed input through typed status and cursor positions.

## 2026-12-31 — Check selected root spans in generated Perl

SESSION-STARTUP-READING.14.10 checks the root entry text and span after `/x/`
matches in native and independently loaded Perl. It covers both bare input
and a Unicode comment before the match.

## 2026-12-29 — Reclaim idle LinkedSpec artifacts

REPO-HYGIENE.48 removed the idle Rust build target, superseded book renders,
and one abandoned pre-commit workspace. The two archived bootstrap logs can
be decompressed to recover their original bytes.

## 2026-12-29 — Distinguish a written escape from a physical CR in Perl regex tests

SESSION-STARTUP-READING.34.5 tests the physical carriage-return match and
the written `\r` in the same comment context. The Perl integration chapter
now describes the quoted subject behavior for inline helpers.

## 2026-12-29 — Show the correct source lines in Perl validation errors

SESSION-STARTUP-READING.11.1 reports the actual following line and preserves
a source line containing only `0` in compiler diagnostic detail.

## 2026-12-29 — Locate ordinary Perl write errors in the action source

SESSION-STARTUP-READING.58.6 reports the failing selector's range in the
enclosing action for native and emitted Perl. The range counts Unicode
scalars and identifies the actual write even when earlier text repeats the
same selector.

## 2026-12-29 — Preserve the Perl child entry span after earlier input consumption

SESSION-STARTUP-READING.14.9 carries the selected match endpoint with its
captures. A later child reads, marks and rewinds to the original entry span
even after an earlier child has advanced the cursor.

## 2026-12-29 — Replay historical readiness after the digit-label call repair

SESSION-STARTUP-READING.14.8 records the exact Lua, Julia, Dart and Rust parser
successors and preserves the earlier source images for historical replay.

## 2026-12-28 — Pass each repeated Perl choice match to its child call

SESSION-STARTUP-READING.14.7 makes each repeated-choice action forward its
selected match to its child. A parent rule named `minfo` can collect returned
values and still pass the selected captures to an `LE` child.

## 2026-12-28 — Pass the selected Perl pipe match to a child call

SESSION-STARTUP-READING.14.6 preserves the entry text, groups and coordinates
seen by a child called from a single-choice action.

## 2026-12-28 — Record the hosted corrective checkpoints

HOSTED-CI.2.2.10 confirms the hosted Rust diagnostic carriers and Perl staged
AST suites pass on the corrective push. A later Rust MCP build exits 101.
The focused local replay passes, and both hosted debug retries stop at runner acquisition.

## 2026-12-28 — Keep digit-leading static rule calls exact

SESSION-STARTUP-READING.14.5 preserves exact rule labels such as `010` in
ordinary static calls on Rust, Dart, Julia and Lua. A missing `007` produces
the usual missing-rule diagnostic even when `7` exists.

## 2026-12-28 — Preserve Perl root choice entry matches

SESSION-STARTUP-READING.14.4 makes the first selected match supply the
entry text, groups and coordinates for a Perl root choice action. Later
matches update the rule's local values.

## 2026-12-28 — Accept pinned Unicode Perl edge targets

SESSION-STARTUP-READING.14.2.3.11 extends pinned Unicode rule-label admission
to Perl explicit action, explicit blind and bare edges. Indexed and grouped
action targets preserve the written label and their selector.

## 2026-12-28 — Preserve the staged-marker test on Perl 5.44

HOSTED-CI.2.2.9 keeps the modeled recursive marker address lookup effective
on the hosted interpreter. The ordinary `with` fixture also compares its
definedness result against the host predicate.

## 2026-12-28 — Confirm the hosted Rust carrier checkpoint

HOSTED-CI.2.2.8 records the successful carrier checkpoint and the later
Perl staged-AST failure in the corrective push run.

## 2026-12-28 — Call pinned Unicode rule labels in Perl actions

SESSION-STARTUP-READING.14.2.3.10 preserves the full child name in calls,
returns, assignments and indexed or pushed values in native and generated Perl.

## 2026-12-28 — Accept pinned Unicode rule headers in Perl

SESSION-STARTUP-READING.14.2.3.9 preserves leading and interior middle dots
and supplementary Unicode rule names in native and generated Perl.

## 2026-12-27 — Make offline Rust carrier CI use the fetched dependency versions

HOSTED-CI.2.2.7 seeds generated Rust workspaces from the repository lockfile.
Failed diagnostic carriers print the backend, exit code and stderr tail.

## 2026-12-27 — Record hosted selector replay success

HOSTED-CI.2.2.6 confirms exact selector replay on the corrective push.
The later staged diagnostic carrier failed and has a local offline reproduction.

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
