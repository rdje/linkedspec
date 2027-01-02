# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2027-01-01 — Build the book with its GitHub Pages base path

The Pages workflow reads the deployed base path and supplies it to the managed mdBook build. The generated 404 page uses that path for navigation and assets. The workflow uploads the ignored HTML directory using the Pages deployment action.

## 2027-01-01 — Reuse one source position index per Lispish stream

Pass the same match-info hash on each descriptor call over one unchanged input scalar. The generated preamble creates the source authority on the first call. Document children share their parent's authority. The verifier checks the constructor count, absolute offsets and exact values across both strict Lispish entries.

## 2026-12-31 — Derive the root entry span from the generated-source fixtures

The root `I` fixture observes entry state before selection. In the action
fixture `/x/` selects one scalar, so the entry ends one position past its
start. The `\n# β\n` prefix contributes five scalar positions and two line
breaks. Both execution routes check selection, the entry mark and rewind.

## 2026-12-29 — Verify the December 29 cleanup boundaries

The scratch cleanup checked open paths and the Cargo target lock before
removal. Managed scratch was eligible only after its recorded process group
had exited. Locked offline Cargo metadata passed with the dependency store
still present.

## 2026-12-29 — Supply the actual carriage return in the Perl pattern regression

The December quoted-value repair preserves backslash plus `r` in the inline
subject. Source dumping and independent Perl matching confirm that this
subject returns `0` for a literal-CR pattern. A subject containing the actual
CR returns `1`, including when the statement ends in a comment.

## 2026-12-29 — Select adjacent Perl validation lines by their physical index

`Validation::get_dsl_context` counts newlines before the reported position
and reads adjacent source rows by index. The formatter checks line length so
a neighboring `0` is included in the callback and public compiler detail.

## 2026-12-29 — Supply the selected source origin to Perl nested-write lowering

The ordinary assignment lowerer gives the typed nested-write parser the
selected statement's original action offset. `BindingRuntime` receives each
authored selector range from the generated handler, so its failure order and
typed error fields continue to come from the same structural walk.

## 2026-12-29 — Carry the selected Perl endpoint through child calls

The Perl emitter records the selected endpoint immediately after matching.
The entry readers, marks and rewind resolve that endpoint from the incoming
match. Anonymous capture-slice operations advance `$IPOS` as their own
boundary, and recognition bookkeeping reads the invocation cursor.

## 2026-12-29 — Bind historical replay to the digit-label parser repair

The audit verifies the parser sources in `.14.5` against their committed
parent and exact successor images. The Lua, Julia, Dart and Rust readers
restore the same historical inputs after checking those identities. The
Rust corruption controls also reject the immediate pre-repair source.

## 2026-12-28 — Keep the Perl repeated choice match through the iteration

The repeated-choice template declares `$minfo` in the iteration so the
action and its lifecycle callbacks can pass the selected record into calls.
A rule whose result scalar is also named `$minfo` uses a private reference
for return capture and collection. `.14.9` owns a separate span defect when
a later child receives that record after an earlier child consumes input.

## 2026-12-28 — Keep the Perl pipe's selected match through dispatch

The single-choice emitter declares the reserved match record in handler
scope. The matcher sets the record and the same lexical supplies child call
arguments. The matcher `do` block previously hid the record from the
subsequent dispatch.

## 2026-12-28 — Isolate a later failure in the corrective hosted run

The job on published `2e3272e327` advances through the repaired Rust carrier
and Perl staged-marker checks. Its later Rust MCP build fails before a test
result appears. An isolated local build of the published sources, using the
hosted Cargo profile settings and exact lockfile, passes the MCP unit tests.
GitHub canceled both debug retries during macOS arm64 runner acquisition.

## 2026-12-28 — Resolve bare digit-leading rule operands before numeric parsing

The first bare operand of `call` uses its full pinned rule label when it starts
with an ASCII digit. Rust, Dart, Julia and Lua already carry symbol names
through the rule dispatcher and the compiled form. The action scanners keep
the token on that existing path.
Number parsing and ordinary argument parsing continue to handle arithmetic and
quoted calls.

## 2026-12-28 — Initialize entry registers after a root choice selects a match

The Perl emitter uses the invocation's parent identity and initializes its
entry registers from the first selected match. Definedness keeps empty captures
and falsey text available to later actions. The existing source-location
boundary writer records the selected end offset.
Dot BUG-006 has a separate owner for exact digit-only static calls across
Rust, Dart, Julia and Lua. The Perl pipe child handoff has its own task.

## 2026-12-28 — Share pinned rule-label validation across Perl edge forms

The Perl validator and bootstrap use the same complete target token as
declarations. Pinned membership rejects invalid non-ASCII candidates before
lowering. Explicit and bare action blocks share target-list parsing, and
selector and fluent method parsing use their own syntax. Empty action edges
call the exact child key through the common renderer with the existing
entry-only flag. The original Dot BUG-004 inputs now pass through the normal
Perl compiler.

## 2026-12-28 — Exercise recursive marker identity through dynamic calls

The four recursive identity reads use dynamic `refaddr` dispatch.
The original model now runs on both tested Perl interpreters.
Historical diagnostic replay validates the revised runtime and verifier
before restoring their committed source preimages.
The ordinary `with` fixture derives the definedness expectation from Perl's
native scalar. The deferred result has its own numeric expectation.
Phase 0 uses native predicate expectations in the affected raw comparison
and receiver assertions and retains its exact historical source preimage.

## 2026-12-28 — Reproduce the hosted Perl address-model failure

Perl 5.44.0 compiles the imported `refaddr` into a builtin operation.
The direct call bypasses the local substitution used by the staged-marker
test. The dynamic call control reaches the substitute and the isolated
staged-AST suite passes. The permanent-address control still fails.

## 2026-12-28 — Resolve exact Unicode rule names in Perl action calls

The method-value path and compatibility contracts use pinned rule-label
membership when lowering a static callee. The exact rule key reaches the
handler in either descriptor layout. Historical objective replay checks
the current compatibility source and restores its committed preimage.

## 2026-12-28 — Use pinned Unicode membership during Perl header admission

Validation and bootstrap share the complete header token. The pinned
classifier checks the accepted character class. The emitter applies the
host lexical check separately when selecting private storage.

## 2026-12-27 — Seed each required offline Rust generated workspace

The carrier helper copies the repository lock before Cargo resolves the synthetic
package. The shared driver preserves the exit status while exposing bounded
stderr. Historical replay validates the revised source and retains its Git preimage.

## 2026-12-27 — Reproduce hosted offline carrier resolution

The emitted Rust workspace lacks a lockfile. With only the fetched locked
archives, the resolver rejects the yanked cached version. Seeding the child
from the parent lock reproduces the warm-cache observations.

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
