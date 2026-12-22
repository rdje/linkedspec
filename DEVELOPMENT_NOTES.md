# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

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

## 2026-12-14 — Dart needs the wrapper to check its close

Lifecycle validation retains the original outer block. Edges keep the
target, and attached forms rebuild the wrapper. Reject missing closes
before either transformation. Keep the final comment break when
rebuilding an attached branch, and verify ambiguous slash candidates
against the same lexical choice. The invalid slot fallback now follows
bare blocks. See docs/knowledge/perl-comment-newline-lowering-drift.md.

## 2026-12-14 — Rust action parsing keeps the authored source

Share the comment boundary with the brace scanner. Skip comment text at
statement and branch boundaries, including before a speculative slash
call retry. Leave expressions and lexically protected hashes intact.
A spaced nested write has the same span before a comment or semicolon.
The old regex separator assertion expected /x/i to lose its mode. Check
the exact payload and the existing helper result contract together.
See docs/knowledge/perl-comment-newline-lowering-drift.md.

## 2026-12-14 — Preserve the authored break and end the host comment

The splitter previously left CR inside a line comment. Ending the comment
in the DSL alone still lets generated Perl swallow the next statement.
Use the lexical modes again after lowering to replace only a terminating
standalone CR. Mask the comment in the validation view so a real closer
later in the same LF-delimited fragment remains visible. Preserve raw
hash quotes and the original source for diagnostics.

The same comment breaks all five peer commands on LF and CR. Independently,
Perl validation accepts a parenthesis in place of a brace because the
fragment scanner counts depth. See the exact controls in
`docs/knowledge/perl-comment-newline-lowering-drift.md` and .34.3/.34.4.

## 2026-12-14 — Preserve bare selector provenance

Both bare parsers previously consumed only positional indices. Share the
explicit selector reader, keep legacy plain and numeric JSON and pass the
authored name to validation, compilation and semantic lookup. When general
source checks are disabled, the action resolver still checks selector kind
and the blind branch checks ownership. This prevents a malformed explicit
or bare selector from falling back to slot zero. See
`docs/knowledge/perl-comment-newline-lowering-drift.md` for the focused
replay. A Dart CLI run produced the known wrapper setpgid warning tracked
by startup .7. The same command passed cleanly on repeat.

## 2026-12-14 — Slot candidate boundaries

A search for `=` in a bare member reached the comment and produced a
candidate slot name containing `#`. Restrict only the candidate name in
Rust, Dart, Julia and Lua. This leaves pattern bodies and the existing
invalid-name path alone. The shared CLI fixture uses `x#b` inside the
input to keep the hash away from public-entry trivia handling. Warm Julia
with `using LinkedSpecJulia` before comparing stderr after source edits.
See `docs/knowledge/perl-comment-newline-lowering-drift.md`.

## 2026-12-14 — verify a Rust replacement after allocation changes

The old Rust target stayed in quarantine when the replacement’s allocated
block count changed. The original aggregate could not distinguish individual
files. The recheck preserved that observation, reran the six tests and CLI
examples and compared SHA-256 payloads before and after disposal. The current
Rust and archived executables still work. Nested Git checkouts, package stores,
active or uncertain scratch and historical reader inputs remain protected.
See `docs/checkpoints/REPO-HYGIENE.37/` for the one-shot guards.

## 2026-12-14 — separate the helper span from the statement boundary

The raw statement includes the trailing comment. Its helper scanner event
covers only the call. RewritePipeline uses a unique original occurrence to
lower the helper in statement order and starts the next separator search
after the comment. This preserves literal twins and leaves diagnostic
ownership unchanged. See `docs/knowledge/perl-comment-newline-lowering-drift.md`.

## 2026-12-11 — preserve the next line when Perl emits a branch

The ControlFlow statement joiner places `; ` between ordinary statements.
When a trailing comment is present, it puts the
separator before the comment and ends the comment before emitting further
code. The early-default switch producer uses the same joiner when
reconstructing the branch source. Focused tests cover authored and
implicit separators, nested conditions, a terminal while comment and the
case/default order.

## 2026-12-11 — keep Perl assignment comments outside generated code

Perl's scalar lowerer keeps the original trailing comment outside the
generated binding wrapper. The rewrite pipeline finds the separator
position using the same splitter modes. Public statement arrays and
original-source event spans retain their shape. The focused suites cover
exact lowering, native and emitted values, unchanged statement frames and
source locations. Attached control bodies and unmatched helper calls have
separate owners .34.1.6 and .34.1.7.

## 2026-12-11 — keep the bare member and its comment separate

The Perl bare-member lookahead recognizes a comment boundary without
consuming it. The comparison grammar also recognizes this boundary for
anchored lifecycle blocks, preserving their priority. The supported-member
validation check admits a commented plain edge only at a physical start
or as the first member after a header. Two separate follow-ups own
regex-shaped comments in the peer front ends and named bare selectors in
Dart and Julia. Canonical verification remains at the parent boundary.

## 2026-12-11 — preserve Perl comment and quote boundaries in validation

The physical-line scans stop at a comment marker outside literals. The
validation view protects hash characters in raw quotes and preserves byte
content for compilation and diagnostics. The focused slash fixture now
expects its explicit Default finalizer on a miss, as the committed parser
already did. `.34.1.2` owns generated separator placement.
The bare-edge probe found a separate bootstrap lookahead issue.
`.34.1.3` retains the repair ahead of separator work.

## 2026-12-10 — share an empty single-choice CLI example

The fixture uses one child with a named slot and an explicit end result.
Each CLI case selects a parent through `--top-rule` and checks raw output and
process status. Full native, loaded, generated and traced lifecycle proof
remains with SESSION-STARTUP-READING.27.3.

## 2026-12-10 — bind an empty single-choice child result for Perl finalization

The generated entry-only arm consumed the child and discarded its value.
A Perl parent with `E` now captures that value in its invocation before
finalization. The binding is shared with the authored initializer and `E`.
Native and independently emitted parsers preserve the selected slots,
cursor, miss behavior, and fallthrough without a finalizer.

## 2026-12-10 — replay one decimal specimen through parser restoration and emission

The published spec and exact CLI fixture supply the common input and
expected result. Native, restored, generated-plan and emitted checks use
the same strings. Rust also replays the JSON-restored compiled model.
SESSION-STARTUP-READING.55.3 retains the canonical gate.

## 2026-12-10 — validate Rust function names after compiled-state reconstruction

The compiled registry could bypass the source declaration check and replace
`gap_text` on native execution. The emitter also accepted that registry.
The runtime and emitter now reuse the compiler's reservation predicate at
their own entry points. The existing generated error stages carry the
name-specific detail.

## 2026-12-10 — bound the lifetime of recursive Perl lowering callbacks

The method value lowerer captured its callback slots recursively. Those
references retained the invocation's dependency map. Strong local owners
now keep the callbacks available during lowering, and weak recursive
slots release them on return or exception. Package teardown alone had
little effect on the sampled suite memory.

## 2026-12-10 — make the decimal-text replay repeatable

The supplemental manifest uses the book's complete spec and checks
stdout bytes, the final newline, empty stderr, and exit zero. The same
manifest serves all six runtime variants. Shared carrier admission
remains with SESSION-STARTUP-READING.55.3.

## 2026-12-10 — keep long decimal digits out of Perl numeric tokens

The Perl handler failed with `Number too long` after typed lowering copied
the decimal digits into a host lexer token. The shared value emitter leaves
short expressions intact and converts long decimal digits in a numeric
expression. Source spans and deferred literals keep the authored spelling.

## 2026-12-10 — preserve the reference function namespace in Lua

The shared Lua validator checks declaration-only reservations on both ABIs.
The callable suite replays the exact error in parsed and JSON-restored
specifications. The CLI continues to accept those spellings as parameters.

## 2026-12-10 — preserve the reference function namespace in Julia

Julia checks the audited reference-only names in declaration validation. Its
action-helper catalogue stays responsible for calls. The variadic contract
tests replay the name-specific error before and after restoring `SpecFile`.

## 2026-12-10 — preserve the reference function namespace in Dart

The Dart validator includes the audited reference-only names in its function
registration check. ActionIR keeps its own catalogue for helper calls.
Parsed and restored declarations use the same name-specific diagnostic.

## 2026-12-10 — share Rust helper-name checks across validation and compilation

Parsed or rebuilt `SpecFile` definitions use the same helper-name check in
validation and compilation. A Rust test compares the reservation check with
the Perl ordinary, numeric alias, diagnostic and contextual catalogues.

## 2026-12-10 — verify shared-directory render cleanup

The December 10 selector checks references to individual render roots when
several share a parent. The existing identity and open-file checks guard
removal. An independent census and retained index checks match the plan.

## 2026-12-10 — expand Julia `cat` floating text

Julia routes `cat` floating fragments through its shortest host spelling,
then expands the exponent. The generic scalar formatter continues to serve
other helpers. Native, plan and fresh emitted cases cover receiver and
deferred calls, integer precision and both ends of the binary64 range.

## 2026-12-10 — expand Dart `cat` numeric text independently of JSON

Dart `cat` expands the shortest `num.toString()` spelling and preserves
native integer text. Native, restored and generated-plan checks cover
free calls, receivers, deferred bodies and binary64 extremes. The generic
scalar-string and numeric JSON helpers keep their existing behavior.

## 2026-12-10 — align Lua's numerical text with ADR0145

Both Lua ABIs use a `cat`-only formatter that finds shortest round-trip
digits before expanding scientific notation. Checks cover free calls,
receivers, deferred bodies, emitted source and binary64 extremes. Native
integer text and quoted strings keep their original digits.
