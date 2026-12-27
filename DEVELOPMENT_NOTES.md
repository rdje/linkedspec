# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-27 — Align staged function-shell rule headers

The paragraph entry and lookahead use the pinned label class. Its portable end assertion works in Unicode mode, and valid `fn` rule headers take precedence over the malformed-function pattern.

## 2026-12-27 — Quote exact Perl child keys

Use the common key renderer for the child lookup. Quoted labels resolve the
native rule record or standalone coderef in the emitted expression. The
lexical-key call form keeps its source. A `010` target with a distinct `8`
rule exercises the silent octal misdispatch as well as compilation errors.

## 2026-12-27 — Give Perl blind calls private result storage

Select the internal name after lowering and resolving authored variables.
Bind the exact compiler-owned assignment prefix and its `retv` copy before
the post-call block. Single and repeated handler collectors share that name.
Preserve the authored parent label in descriptors and trace events.

## 2026-12-27 — Verify local artifact and checkout recovery

The secondary Perl worktree's staged patch reconstructs its exact index
against the saved base. Its ignored files are backed up with their metadata.
The guarded Cargo clean leaves locked offline metadata available and the
canonical CI receipt continues to match the published revision.

## 2026-12-27 — Pin the selector checkpoint gzip writer

The selector reader recreates historical sorted JSON from exact binary
references. Write the gzip stream with level 9, zero time and an empty
filename, then check the original archive length and SHA-256.
Historical replay verifies both Perl compiler transitions and the Rust
quoted-string source transition before restoring their prior source images.
The repeated-action checker verifies the capture and collection wiring in
the Perl repeated-choice emitter.

## 2026-12-27 — Decode quoted values in the Rust expression parser

The quote scanner identifies the original literal boundary. The expression
parser decodes backslash, double quote and single quote into the stored
string value. Native actions, fluent calls and compiled-state carriers
read that value. The S-expression document reader keeps its raw lexemes.

## 2026-12-27 — Share the exact Perl repeated AND storage name

Both the outer repetition and its local AND coderef receive the selected
legal storage name. Slot matching still uses the authored rule key, and a
successful group can contribute a null action result.

## 2026-12-27 — Reserve Perl argument and default variable spellings

The single underscore is a valid rule label and a valid character in Perl
identifiers. The complete spellings `@_` and `$_` are reserved Perl variables.
Use private generated storage for `_` and preserve the label in descriptor
keys and entry selection.

## 2026-12-27 — Use private storage for repeated Perl choices

The repeated-choice template uses the compiler-selected name for its rule
scalar and collection. The shared choice lookup uses the exact authored key
for the matcher table. Regex-only repetition retains its null result, and
repeated actions keep their ordered result list.

## 2026-12-27 — Quote rule labels at Perl dependency-slot access

The same key renderer covers the native compiled rule's dependency references
and the standalone descriptor's dependency-slot map. LinkedRE receives the
exact parent and target labels when matching a required slot.

## 2026-12-27 — Use private collection storage in ordered Perl AND

The ordered structural template uses the selected Perl storage name for
collection declaration, each slot push, and the final returned array. Match
and slot identity still use the authored label. When the second required
match misses, the handler returns null at the first successful match cursor.

## 2026-12-27 — Separate Perl handler storage from public rule keys

Regex-only Default and single structural AND emit a legal internal
storage name when the rule label cannot name a Perl lexical. The name
avoids authored storage and collection spellings. Descriptor keys quote
such labels as strings, preserving distinct spellings such as `009` and
`9` through entry selection and standalone execution.

## 2026-12-27 — Make the generated Perl source encoding self-contained

Once the compiler has collected the generated source chunks, it enables
UTF-8 in the preamble if any chunk contains non-ASCII text. The captured
and standalone sources share that preamble. The regression checks exact
Unicode labels and source identity by executing the emitted bytes.

## 2026-12-26 — Use shared return capture in explicit Perl blind AND emission

The optional regex section of `and_bcode` now captures executable returns
with the same pass as active AND slots. The low-level regression executes
the emitted handler with an explicit match and a miss, exercising literal
data, nested returns, the match bridge and child collection.

## 2026-12-26 — Separate Perl action results from authored rule-name bindings

When a preamble already declares the rule-name scalar, capture uses a
private slot. A filled slot holds the returned value, including null.
Effects-only actions keep the rule-variable fallback, and each repeated
iteration gets its own capture slot.

## 2026-12-26 — Derive blind AND source from the current rule

`SpecEntry` used package regex and I-block values when assembling a blind
AND variant. The focused case seeds each value and both together, checks
exact source equality, and exercises matching inputs through native and
independently loaded handlers.

## 2026-12-26 — Capture complete executable Perl returns

Three active handler templates now share a token-aware capture pass over
lowered Perl. It skips quoted tokens and nested subroutine bodies, distinguishes
identifiers and bare hash keys, and retains action-level return assignment.
The focused regression exercises native and independently loaded handlers.

## 2026-12-26 — Keep the Perl rule result scalar invocation-local

Selected AND I-block and repeated-action handlers wrote through the package
scalar when the preamble lacked a lexical declaration. Both now reuse the
common declaration helper. Native and freshly loaded regressions seed the
package scalar and check it alongside the collected values and cursor.

## 2026-12-26 — Exercise historical fixture replay from a fresh import

The standalone recovery starts with no historical-image module loaded. The
gap directive stage now initializes it before resolving the predecessor.
The reference-scope test constructs the composed reader immediately after
import and checks that it exposes the original fixture bytes.

## 2026-12-26 — Align the gap-capture AST fixture with string preservation

The canonical Perl gap-capture suite exposed a stale empty directive value.
The permanent grammar explicitly returns `@capture_gaps` and the repaired
Perl emitter preserves it. The current fixture checks the full AST and the
historical audit restores the old fixture from its exact activation commit.

## 2026-12-26 — Emit the parsed string value across Perl lowering routes

Dot's original CRLF literal reaches the Perl AST with both authored
backslashes. Reusing the DSL token in generated Perl reinterpreted those
bytes, and host interpolation also changed the self-hosted directive text.
The Perl emitter now quotes the parsed value for both typed and fallback
string routes. Source reconstruction keeps its DSL spelling. The multiline
regex controls use physical input or literal line endings for their subjects.

## 2026-12-26 — Remove the task-narrative fixture's legacy scratch dependency

The original control raised `FileNotFoundError` against a fixture checkout
with the old parent absent. Both controls pass with their temporary directories
under the managed Python run. The historical CI support verifies the new test
source and reads the activation bytes for its earlier source binding.

## 2026-12-26 — Locate the fresh runner's task-narrative failure

Actions run `51898180251` was triggered by the push of `300a954d3` to `main`.
It passed full checkout, runtime setup, the E4 doctrine pass and the task-index
fixture. The task-narrative fixture then passed its initial source checks and
raised `FileNotFoundError` when opening a temporary directory under a legacy
parent. The same parent occurs in both controls. HOSTED-CI.2.2.3 owns routing
those fixtures to the managed run and preserving their historical source.

## 2026-12-26 — Retire the isolated RGX test checkout

The standalone replay had already verified the published RGX fix. The replay
clone and the registered submodule were both at `bd49eab4`, with separate
Git directories. The director authorized the exact replay directory for
deletion. Git status, open-file checks and the post-removal pin passed. The
standalone Cargo lockfile remains next to the retained replay inputs.

## 2026-12-26 — Verify local cleanup against retained Git inputs

The guarded cleanup removed the idle Cargo target and old CI logs. It matched
portable chunks and restored executables against committed objects and matched
completed replay files against the archive manifest. Selected output was
absent after removal and the locked offline Cargo metadata matched exactly.
The vendor replay contains a separate Git checkout. Two older candidate patches
reference versions outside current Git refs and remain available.

## 2026-12-26 — Verify clean checkout and native temporary-file behavior

The clean pre-push run reproduced a fixture mismatch. With no staged
differences in the copied index, the nested source guard fired before the
output guard. A staged comment in the fixture's private `.gitignore` selects
the intended mode while leaving its working bytes identical. Historical replay
binds the changed fixture and retains the exact earlier source.

The hosted retry proved fresh checkout and dependency setup. It reached the
shared gate and exposed missing historical Git objects and the system
`mktemp` behavior on a separately mounted checkout. Explicit templates keep
verification files on the checkout volume. Full checkout supplies claim and
replay inputs. RGX bootstrap logging stays in managed scratch and a failure
prints its tail to Actions.

## 2026-12-26 — Verify repository activation independently of workflow state

GitHub reported `ci.yml` as active and returned no run for the initial
`main` push. The repository Actions permissions endpoint returned
`enabled: false`. Enabling Actions there produced a true readback and GitHub
accepted a manual run for the published revision. The next `main` push tests
automatic dispatch on the enabled repository.

## 2026-12-25 — Prepare a clean hosted runner for the shared gate

The canonical containment test requires macOS and temporary directories on a
different filesystem from the checkout. The hosted workflow mounts a sparse
APFS checkout volume. Full ancestry and on-demand file contents avoid the
historical artifact payloads. Setup fetches the source blobs needed by the
offline task-index tests before running the unchanged canonical gate.
The task tree owns hosted mount, cold dependency, and completion verification.
Historical replay validates the changed doctrine driver and supplies its prior
bytes to the artifact, monitor, and declaration checks that pin them.

## 2026-12-25 — Keep task limits on individual reader views

Opening `.18` reproduced the old aggregate byte rejection. An isolated store
above all three retired thresholds passes while an oversized part fails.
Historical replay admits the reviewed registry and partition checkers before
supplying the earlier gate images.
The staged-input comparison uses the historical registry and FUTURE task
family for its old-checker control. Both checks use the same staged fault.
Reference-scope controls exercise each historical source stage separately.

## 2026-12-24 — Bind the Lua bounds repair to its committed source

The historical verifier admits the interpreter from `b8c281d64` after
checking its first parent and preimage. It supplies the original audit
image to the historical reader. A previous interpreter and an altered
successor each fail the check. The milestone requires a canonical receipt
for the exact staged candidate.

The first canonical run rejected the current Phase 0 fixture. The Perl
count lowerings changed emitted-source assertions in `8273e6aca` and
`9ccdf8f5a`. The reader verifies both commit parents and complete file
images before restoring the older fixture.
The isolated historical recovery audit passes with the revised reader.

The next canonical run passed historical recovery and stopped in
`t/actionir_ast_parser.t`. The `take` test expected a bare count assignment.
The probe showed that a grouped return reaches the AST seam before the
count is serialized for compatibility lowering. The test now supplies an
AST count of two for source text containing one and executes the lowered
Perl against three values.

## 2026-12-24 — Check Perl source starts before host conversion

A native nonnegative whole-number start beyond the source now returns
`undef` before the host converts it. The exact-end empty result, quoted
in-range start and negative-offset compatibility remain covered by the
Unicode native and emitted cases. The CLI checks the book examples.

## 2026-12-24 — Bound wide Perl array starts and counts

The array helpers share the native whole-number count check. Slice compares
its width with the remaining elements before forming the last index. The
focused regression checks large starts and counts in free and receiver forms
with Perl Get and emitted code. It also checks the existing quoted-count
results and evaluates an explicit width once even at an out-of-range start.

## 2026-12-24 — Preserve Perl whole counts that display in scientific notation

Perl now recognizes a native finite whole number independently of its string
spelling. A source slice bounds the width before forming the end offset.
Explicit front-drop counts keep scalar evaluation and compare with the array
length before selecting elements. A quoted count still follows the prior
compatibility handling. The Unicode source case and array controls pass with
Perl Get and freshly loaded emitted code.

## 2026-12-24 — Check Cargo resolution after reclaiming its target

The guarded clean found no external hardlinks or active readers and removed
the idle target. Cargo's dry run counted all 57,409 names. The inode census
counted 18,586 unique files and agreed with `du -x -k -s rust/target` on
10,988,752,896 allocated bytes. The project-data wrapper recreates the empty
target directory for later invocations. With `CARGO_CACHE_RUSTC_INFO=0`,
locked offline `cargo metadata` matched before and after and left it empty.
The cleanup also removed one superseded test transcript. The passing focused
transcript remains available.

## 2026-12-24 — Keep Lua array index arithmetic in bounds

The Lua runtime clips widths before adding the start and caps front-drop
counts before forming the first retained index. The test distinguishes a
missing suffix from a valid empty result. It also checks the unchanged source
array and both helper spellings through the existing Lua carriers.

## 2026-12-24 — Share the Rust array bounds example across carriers

The example covers clip, empty, zero-count and omitted-count results with an
independent expected value. Adjacent take and drop helpers check the same
oversized count. The emitted module runs in the existing standalone crate
harness, alongside restoration and generated-plan checks in the caller.

## 2026-12-24 — Preserve historical source views after flag repairs

Dart records the exact parent and successor. Rust updates the existing
product successor admission. The historical verifier reuses the original
predecessors and rejects drift. Full CI is deferred to the next milestone
or clean push under .59.7.

## 2026-12-24 — Apply extended substitution spacing once in Dart

The statement path validates trailing flags and reuses the slash pattern's
existing `x` normalization. Applying it again would discard a space that was
escaped in the authored regex. Tests exercise both flag placements with the
existing target selector and receiver guard.

## 2026-12-23 — Replay substitution source boundaries

The audit admits the committed Julia interpreter and records the Lua
parent/successor pair. Historical images still resolve to their existing
sources. The focused replay rejects modified current inputs and the Julia
predecessor used in place of its current image.

## 2026-12-23 — Share Lua substitution dispatch across callback positions

The Lua statement path selects the scoped binding and its operand offset before
applying the existing receiver guard. Final calls require the flags operand to
enter that path. Both ABIs pass the scoped CLI, carrier and receiver checks.

## 2026-12-23 — Resolve scoped substitution once in Julia

The Julia dispatcher uses the selected scalar name and operand offset for
the receiver guard and substitution. Flagged calls can take the statement path
as the final expression of a callback. The scoped CLI probes and the focused
scalar, generated and receiver suites verify the behavior.

## 2026-12-23 — Verify the fast-forward publication boundary

The push reused the promoted exact-HEAD CI receipt. GitHub reported a
fast-forward from `3e04f083` to `a4eabffcd`, then an independent ref read
matched the published commit. The director's new 500-commit trigger follows
that publication under the existing byte policy.

## 2026-12-23 — Bind source successors before historical verification

The historical verifier refused the updated ignore rules and Dart substitution
inputs. Its exact source stages now verify Git parents and content digests for
the ignore-rule chain and the Dart interpreter, and admit the corresponding
Dart action contract image. Negative controls reject altered inputs.

## 2026-12-23 — Separate the compiler test capture from its source

The historical reader verifies the decompressed executable identity from
the ignored mirror. Its original Git blob and the locked offline Cargo
target serve exact historical restoration and current regeneration.

## 2026-12-23 — Replay a staged draft from a reachable parent

The original patch predated the reachable landing parent. Only the two
named draft preimages differ among touched paths. Isolated replay verifies
the recorded patch digest and exact result blob IDs, rejects modified inputs,
and leaves the live index untouched.

## 2026-12-23 — Preserve the Perl source-anchor reader after untracking captures

The qualified command captures and derived analysis now live in ignored project
data. The final reader restores the identity of its archived source from Git
and observes the same source anchors and rejection controls through local inputs.

## 2026-12-23 — Preserve the local monitor seed inverse

The generated manifest matches Git and every payload part matches the recorded
size, digest and mode. The local reader links those files into managed scratch
for the original sealed verifier. Its default recovery is unchanged from the
pre-move run. The raw original was absent in both runs.

## 2026-12-23 — Restore publication outputs from their original revision

The November publication capture is historical data. Both reviewers read their
verified local inputs. `packet_artifacts.py` restores missing outputs and checks
existing file bytes and modes against the capture commit. The archive comparison
confirmed the remaining source members before untracking.

## 2026-12-23 — Retire six tracked publication outputs

The copies under `.linkedspec-data/historical-artifacts/` match the original
index bytes and file modes. The publication and parent-route readers use those
copies after the tracked paths are removed. A standalone source file preserves
the archived publication recipe.

## 2026-12-23 — Verify published claim input identities

The first outgoing commit contains generated CI outputs. Three historical
claims can use the published base for their existing input hashes. Git supplied
identical regular-file modes and blob IDs for every selected path. The claim
reader accepted the published source and rejected the root-commit control.
Three product claims and the artifact CI stage still need source migration.

## 2026-12-23 — Share Dart substitution target and statement resolution

Scoped Dart calls resolve the binding after the rule label. Flagged calls keep
their mutation role at the end of a callback. Recognition classification and
execution agree on the target and statement role. The three direct Dart suites
and changed-file analysis pass, and the primary CLI runs the book example.

## 2026-12-23 — Retire output after canonical CI

The managed CI runner removed its 13.1 GiB workspace when it exited. The
separate Cargo target remained available until the mdBook commit completed.
Cleanup verified the target was idle before using Cargo, checked offline
resolution afterward, and kept the committed receipt and successful transcript.

## 2026-12-22 — Admit mdBook growth without a size ceiling

ADR `0146` moves the CI chapter into the uncapped mdBook reference scope and
gives standalone guide paths their existing individual limits. Public reference
admissions can grow by adding pages. Historical objective checks bind the two
changed routing and reference sources to their reviewed predecessors in Git.
The first canonical run also exposed missing replay provenance for the committed
Perl and Rust substitution repairs. The successor reader verifies those exact
Git sources before returning the original audit inputs.

## 2026-12-22 — Reclaim idle local build artifacts

The December 22 cleanup checks both pathname and inode to refuse a held file.
It fingerprints the selected metadata before disposal. The archived Cargo targets
have retained executable and package inputs, so only recognized standalone
compiler files qualify there. The current target can be rebuilt with the locked
manifest and repository-local Cargo store. See `docs/checkpoints/REPO-HYGIENE.40/REVIEW.md`.

## 2026-12-22 — Share the Rust substitution target selector

`SESSION-STARTUP-READING.59.2` uses one target selector in the parser, receiver
write guard and substitution dispatcher. The checker uses the actual binding
identity and the parser's authored call span. The existing slot and operand
selection works for both spellings and scoped calls. The substitution fact card
records the old CLI outcome and the focused Cargo command.

## 2026-12-22 — Share Perl regex substitution statement lowering

`SESSION-STARTUP-READING.59.1` gives whole ActionIR statements and callback
ASTs the same literal recognizer and emitter. The authored path checks flags
and makes `$0` refer to the current match. The existing required dependency
callbacks keep their private semantics. A callback guard uses the target
node's authored span and the actual binding slot. Run
`prove -Iperl t/regex_substitution_statement.t` to compare native and standalone
emitted behavior. The Knowledge Map card retains the original discrepancies.

## 2026-12-16 — Verify local artifact disposal

`REPO-HYGIENE.38` removed 21,590,999,040 allocated file bytes. The two cleanup
recipes verify idle paths, reconstruction and residue. Cold Cargo rebuilt the
CLI offline in a managed target and returned the expected JSON. Historical
reader paths remain with `.26` and Git-tracked checkpoint classification with
`TYPE-REFERENCE-BOOK.1.2.23.4.45.3`.
