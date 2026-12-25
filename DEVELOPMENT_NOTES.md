# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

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

## 2026-12-15 — Bind receiver guard closeout to the canonical receipt

Run `tools/run_ci_local.sh` with the six-runtime mutation and primary CLI
matrices enabled. The native and emitted receiver fixtures cover authored
source IDs, executed spans, binding identity and operand ordering. Keep the
dated pre-repair observations in the shared guard knowledge card.
The reference-scope replay exposed missing committed source successors.
The replay now validates those parents and images before exposing the
archived inputs. The storage census also admits `t/ptchange.t`, which
already allocates under the checkout's managed scratch root.
The isolated historical audit checks the committed Dart parser, Phase0
fixture and runtime/test source images before restoring the earlier audit
views. The recovered logs and dated runtime results stay intact.
The diagnostic-carrier check validates the exact Perl marker-identity and
Julia host-identity source transitions above the original hard-cap inputs.
The selector scanner recognizes the committed Perl dependency-release
fixture and its two unchanged mocked selector inputs by exact digest.
Phase0 now expects DSL validation to identify the rule after an unclosed
action when its apparent closing brace is inside a comment. Its multiline
helper and staged enrichment subprocess plans cover the added regressions.
The Perl signed-selector fixture checks the authored action coordinates
for callable failures through native and independently emitted execution.
The Perl receiver-copy probe injects its typed operand into the parsed
return statement and gives the typed and source receivers different values.
Perl statement parsing forwards the original trim slot with its offset.
The `set` path scopes the value AST around the existing callback dispatch.
The main CLI matrix passed. The separate Unicode case exposed Dart's stale
complete-line suffix after `f4eb11196`. Four current structural regex forms
now stop before the trailing hash comment and retain their prior match spans.
The audit checks the matcher against the closeout activation and current bytes.

## 2026-12-15 — Preserve receiver diagnostics in emitted error details

Dart, Julia, and Lua encode the runtime receiver diagnostic when wrapping
an execution failure. The generated error's outer identity and existing
string-valued `detail` field carry both locations. Direct and traced probes
through fresh emitted modules cover the same cross-rule callback.

## 2026-12-15 — Keep Rust codeblock origins across runtime copies

Rust scopes the receiver source ID to the active authored definition.
The codeblock value retains that ID through cloning. The focused probe
also exposed the single-argument `copy` fallback to an empty array for a
codeblock. The existing direct-copy path now handles that value kind.
The shared guard card records native and generated checks.

## 2026-12-15 — Keep Lua codeblock origins across runtime copies

Lua uses a weak identity association for source IDs on runtime codeblocks.
The user-function registry preserves the authored base offset of contextual
copies. Map-leaves, callable, and parser-context checks pass on PUC 5.4.8
and LuaJIT. The shared receiver guard card records the exact regressions.

## 2026-12-15 — Keep Julia codeblock origins across runtime copies

Julia carries the compiled body and defining source ID with the runtime body
record. The eight-field JSON form remains stable. The focused contract exposed
six wrong origin and span results with repeated literal text. See the shared
receiver guard knowledge card for the native and restored checks.

## 2026-12-15 — Keep Dart codeblock origins across runtime copies

Dart keeps the defining ID and typed body with each codeblock value.
Explicit and contextual bodies use containing Unicode-scalar coordinates.
The generated-plan engine retains the diagnostic. .58.2.8.5 owns the
separate emitted wrapper loss. The shared receiver guard knowledge card
records exact Dart, Julia and Lua reproductions.

## 2026-12-15 — Compile attached conditionals from authored source

Dart and Julia slice the original conditional and lower dotted fallbacks
as braced statement controls. Dart's inline header passes the authored
suffix into that reader. Changed guard probes, literal boundaries and
generated routes retain their typed behavior. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Compile plain lifecycle bodies at authored coordinates

Plain braced lifecycle declarations share the source-preserving body path
with braced edges. Both explicit and shorthand initializers report spans
after CRLF and interior spaces. The attached conditional recurrence has a
separate repair owner in .58.2.10. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Compile braced edge interiors from authored text

Dart maps brace boundaries back to physical source lines. Julia uses the
collected wrapper and restores the opening line's suffix. Both fix offsets
after CRLF and indentation. The corresponding lifecycle probe still
links to normalized code, with repair owned by .58.2.9. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Use the typed receiver span for guarded array writes

Dart and Julia pass the variable node's span to the guard for all four
array-end methods. Repeated calls after a non-BMP character distinguish
the executed binding from an identical skipped call. .58.2.7 owns the
separate CRLF offset drift and .58.2.8 owns missing source identities.
See docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Carry codeblock definition source through invocation

The emitted codeblock attaches its defining action or function ID to
the existing origin table. Copying retains provenance, and deferred
push uses the typed call span for both destination checks. Function
lowering retains the typed payload's original body coordinates.
See docs/knowledge/perl-dynamic-codeblock-receiver-guard-gap.md.

## 2026-12-15 — Carry typed call arguments into Perl lowering

Return and set lower the original argument nodes from the selected
statement's source offset. Set's positional assignment callback keeps
its input contract. The legacy labeled-return scanner admits empty
nested parentheses before handing the typed call to lowering. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Append assignment comments to source strings

Scalar assignment lowering reattaches a nonempty trailing comment only
to defined, non-reference source. The AST shortcut preserves callback
identity and the fallback preserves `undef`. The required-capture suite
and the native/emitted standalone-CR comment tests pass.

## 2026-12-15 — Keep original Perl receiver callback coordinates

The selected canonical event supplies the statement origin. MethodLowering
passes that offset to the parser and retains the typed assigned or
discarded value for emission. Public and independently emitted execution
agree on the guarded assignment span. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md for
focused proof and the separately owned argument and deferred paths.

## 2026-12-15 — Resolve deferred push destinations before evaluation

CodeblockRuntime checks the resolved destination slot before either push
operand runs. The child form uses the second operand as its destination.
Successful calls retain the publication check and read the container
after operand evaluation. See
docs/knowledge/perl-dynamic-codeblock-receiver-guard-gap.md.

## 2026-12-15 — Guard existing deferred scalar slots before evaluation

CodeblockRuntime checks the resolved scalar reference before evaluating
the assignment RHS. Absent slots still allocate at publication, and
parameters continue to shadow their caller slots.
See docs/knowledge/perl-dynamic-codeblock-receiver-guard-gap.md.

## 2026-12-15 — Check generated Rust guard detail before closeout

The emitted-source test helper compiles five guarded examples in one
fresh crate. The plan checks independently authored spans first. The
fresh modules must return the same typed payload. A Perl Get probe again
accepts a write through a separately invoked codeblock under .19.
See docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Carry Rust mutation call locations through evaluation

The parser and guard share the binding-write classification. Mutating
helper expressions retain the parenthesized call range, and array-end
calls retain the bare receiver range. The existing identity check still
rejects an active receiver before any write operands run.
See docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Preserve authored Rust assignment targets

The parser records `target_span` on scalar assignment and append nodes.
The runtime uses this range after resolving the active binding. A copied
compiled AST retains it, and older serialized nodes without the field still
load. The residual helper and method lookup defect is owned by .58.5.
See docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Share the guarded assignment path

Use eval_expr for value-block results, retaining the rejection of
checkpoints as final values. Track call depth when activating the
guard so a deeper codeblock reports its own target location.
Repeated spellings can still select the wrong source span. See
docs/knowledge/rust-final-value-assignment-receiver-guard-gap.md.

## 2026-12-15 — Avoid adding slice offsets

Skip the requested prefix in the owned array snapshot, then take
at most the requested count. This also avoids a second deep copy.
The CLI reproduction and numeric compatibility controls are in
docs/knowledge/rust-array-slice-boundary-panics.md.

## 2026-12-15 — Keep suffix lookahead local

Both plain names and the last index consumed the statement break.
Restore the cursor unless an allowed continuation follows. Nested
write spans still use character positions. The CLI comparison and
control cases are in docs/knowledge/rust-bare-variable-newline-consumption.md.

## 2026-12-15 — Preserve expected closers across rule fragments

Share the stack within one validation trial. Keep quote opener offsets
in source coordinates and give callable signature pipes precedence.
See docs/knowledge/perl-comment-newline-lowering-drift.md.

## 2026-12-15 — Preserve Lua statement positions and the final comment break

The outer reader and validation must ignore commented braces before
the statement parser can see the right block. Retain the block text
for character spans, split outside quotes and patterns, and restore a
break before rebuilding a commented branch close. Reproduction and
controls are in docs/knowledge/perl-comment-newline-lowering-drift.md.

## 2026-12-15 — Preserve lexical state across Julia action lines

An open quote must survive LF. A line comment must stop at LF or CR.
Check grouped slash continuations so a division with a trailing comment
cannot claim the opening slash of a later /x/ operand. Keep the final
break before rebuilding an attached branch. See
docs/knowledge/perl-comment-newline-lowering-drift.md.
