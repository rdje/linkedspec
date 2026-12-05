# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-05 — admit callback values through standalone with

Typed with calls use the existing value-discard route. Its helper precheck
validates callback operands while the existing value lowerer owns
invocation and scope. The computed-read admission stays contextual.

## 2026-12-05 — select standalone contextual with in ActionIR

The value-drop scanner recognizes contextual blocks on typed helper and
receiver calls. Existing `with` lowering owns scope, argument validity and
local returns. The new path preserves statement source framing. Explicit
and bound callback values remain owned by supporting .2.13.
The preimage computed-read exclusions fail compilation. Their test now
catches emission errors and inspects raw dependencies before compilation.

## 2026-12-05 — check Rust standalone fluent remainders

A rejected continuation still reaches the standalone fluent parser. The
body remainder check now diagnoses its brace suffix using the method's
physical line. Existing explicit edge messages and normal continuation
collection remain intact.

## 2026-12-05 — check Dart edge and continuation remainders

The body readers diagnose brace suffixes after explicit edges and
standalone fluent chains before collecting an initial lifecycle node.
The standalone check also covers continuations the edge collector
declines. Supporting `.2.12.3` owns the remaining Rust continuation.

## 2026-12-05 — check Rust fluent remainders during body collection

Both body-entry loops check the edge remainder before it can become a
lifecycle item. Block-boundary lookahead still recognizes the candidate
edge after a preceding initializer. The parser reports the actual method
and line before runtime invocation.

## 2026-12-05 — keep contextual with out of fluent label injection

The bootstrap preserves the terminal attached method for RuleIR. The
normalizer diagnoses contextual `with` at the rule-edge boundary before
the label-injected source reaches the host compiler. Separate owners cover
Perl standalone value discard and Rust/Dart detached explicit edge bodies.

## 2026-12-05 — preserve variadic capture participation

Named reads keep later fields independent of the optional fixed list. Dart
uses the authored prefix for both fixed and variadic structural matches,
forwarding participating names and retaining the positional placeholder.
Supporting `.2.9` covers the pre-existing Rust nested variadic comparison
miss. The public RGX probe isolates the character-class prefix interaction.

## 2026-12-05 — contain unsupported Perl function control

The Perl value-oriented function MVP rejects direct control nodes before
source fallback. This prevents a host return inside an inline function body
from exiting the calling parser. The existing value-block compiler retains
the supported local return path.

## 2026-12-05 — preserve fixed empty parameter captures

The canonical fixed rule uses named reads after the optional parameter list.
Dart compiles the fixed prefix from that rule and forwards its named captures.
Primary conditional return failures have P1 owner supporting .2.10.

## 2026-12-05 — reconcile bare fluent capture history

`7186055aa` already supplies named target, selector and chain reads. The
parent revision shows why a missing numbered capture shifted the chain.
Current regression covers the header boundary and primary slot selection.

## 2026-12-05 — preserve attached bare fluent blocks

The comparison handler projects the existing `blkBEF` capture only when a
block is present. Dart view assertions now match the authored named fields.
Separate probes locate the Perl `with` lowering failure and the Rust nested
recognition failure at its public RGX boundary.

## 2026-12-05 — preserve self-hosted typed function declarations

The self-hosted grammar uses named signature fields and linked open/close
edges for typed functions. Source slices retain nested braces and lexical
islands. The returned shell matches the dedicated grammar's staged shape.
Primary compilation keeps normalization and dispatch through its registry.

## 2026-12-05 — escape literal braces in the Perl handler rewrite

The compiler matches handler-table braces as literal characters. The cold
`perl -w` check is in the trace suite. Native and independently loaded
emitted calls agree, and the generated source compares byte for byte.

## 2026-12-05 — encode native Perl trace text at byte sinks

The Perl writer encodes character payloads into a copy for raw file and
console sinks. A selected text layer accepts the original characters. The
native regression joins the existing trace CLI suite. Compiler brace warnings
under `-w` reproduce before trace setup and have a separate .2 owner.

## 2026-12-05 — lower grouped Perl numeric values

Startup .87.4 uses typed ordinary lowering for the existing numeric calls
inside balanced parentheses. A bare binding wrapped before brackets gets the
same corrective diagnostic in native and emitted execution. The tests retain
the raw AST boundary and validate function-local reads and explicit host code.

## 2026-12-05 — bound legacy Perl parser discovery

Startup .96 prunes generated subtrees before visiting descendants, remembers
the module path at load, and stores the ordered discovery directories once.
The isolated regression covers cache growth and extra roots. A guarded public
probe observes the real checkout root before File::Find can descend.

## 2026-12-04 — preserve Perl reducer input kinds

Startup .99 traced changed JSON kinds to numeric flags cached on aliased
operands. Compiled loops and the deferred runtime use local operands, and
deferred median sorts a copy. The native and emitted regression exercises all
six reductions across calls, receivers and deferred forms.

## 2026-12-04 — return numeric Perl array reducer selections

Startup .95 routes the compiled and deferred selectors through one conversion.
Array writes distinguish the old string flags from numeric results even when
JSON looks the same. The direct and receiver call difference on input string
serialization is independent and owned by .99.

## 2026-12-04 — retire superseded review book renders

REPO-HYGIENE.30 matched independent file and allocation counts to the
reviewed plan. The open-file control refused one render. After removal, the
current render and other entries in selected parent directories matched.
The cleanup record is included in the book's development chapter.

## 2026-12-04 — isolate Perl scalar Array helper inputs

Startup .98 reproduced numeric and quoted scalar host-array reads through
native and emitted parsers. The shared extractor declines digits. The
computed last, membership and join paths only dereference reference values.
Focused Array selection, constructor and book checks pass.

## 2026-12-04 — preserve Perl numeric array constructor values

Startup .94 reproduced host Array reads in native and emitted parsers.
The wrapped-symbol classifier declines digit-only constructor arguments.
Typed numeric code emits decimal values for padded source. The direct
constructor and AST suites, fresh book module and render cover the changed
paths. Startup .98 owns distinct bare-number helper behavior.

## 2026-12-04 — retain Lua statement-control diagnostic fields

LUA-STARTUP-READING.2.7.3 reproduced loss of nested diagnostic fields on both
Lua hosts. The shared wrapper keeps the four authored error fields alongside
the existing rule and function context. The exact fixture, generated error
controls, worked example, and book render pass. .2.7.2 owns canonical replay.

## 2026-12-04 — independently verify complete Lua harray members

The preimage drops all seven malformed members and still resolves the
contracts successfully. Both supported runtimes now return exact authored
spans. Compiled and reconstructed routes retain the same diagnostic. A bad
generated payload fails during load, with source identity and parser text.
Nested and empty harrays and the `hash` helper agree across routes.

## 2026-12-04 — independently verify complete Lua quoted literals

The prior parser accepts the malformed direct controls. Both supported Lua
hosts now reject them. The composed check covers the same Unicode action span
with validation enabled, disabled, and after typed JSON reconstruction.
A deliberately altered generated payload keeps source identity and underlying
parser error text. Valid quote twins and both rendered book examples pass.

## 2026-12-04 — independently replay the Lua diagnostic sink example

PUC Lua 5.4.8 and LuaJIT reproduce the old zero-event failure and pass the
corrected README example and 119 diagnostic assertions each. The book renders
the shared example. Canonical CI first rejected the Lua interpreter successor,
then the isolated replay rejected a gap-capture fixture comment. Eight exact
Git transitions preserve the original interpreter and fixture images. The
isolated replay passes all original recovery controls and rejects altered Lua inputs.
The staged-diagnostic guard validates the same Lua fixture lineage and retains
its independent seed comparison. The isolated audit checks both guard versions.
The normal staged-diagnostic carrier probe passes across all supported routes.
The fourth canonical run exposed an obsolete uniform-binding documentation
anchor from `17fc7931c`. The guard checks the current indexed-write planner
and detached result wording, with a changed-snapshot rejection control.

## 2026-12-04 — verify Lua progressive span-dispatch guidance

Both Lua runtimes pass the admitted carrier and direct authority suites.
The neutral contract, discovery checks, and both rendered chapters pass.

## 2026-12-03 — verify Lua write vivification guidance

Both Lua runtimes pass 525 assertions. Neutral write and public mutation checks
pass, and the book renders the retained-frame guidance.

## 2026-12-03 — verify Lua typed-source consumer guidance

Both Lua runtimes pass the typed-source suite. The neutral checker, exact
ordinary and canonical command counts, and rendered guide pass.
The first commit check caught a four-line overflow. The guide now fits the existing cap.

## 2026-12-03 — reconcile Lua admission histories

Both runtimes pass semantic admission, alias and typed-source checks. The two
neutral checkers, rendered book and byte-exact archive retrieval pass.

## 2026-12-03 — verify obsolete book render cleanup

The held-file control rejects the candidate, the reviewed inventory matches
disposal, and all 18 roots are absent. The current book rebuilt successfully.

## 2026-12-03 — verify Lua semantic source and derivation guidance

Both Lua runtimes pass the source, static graph and derivation suites. The
import check, neutral semantic contract and mdBook pass.

## 2026-12-03 — verify Lua observation callback guidance

Both admitted Lua runtimes pass the native and emitted observation suites.
Bare host controls reproduce the PUC 5.5 nil-error conversion.

## 2026-12-03 — verify Lua semantic projection and query guidance

The selected compilation, call, staged, query and String join tests pass
on both Lua runtimes. The neutral semantic checks and mdBook pass.

## 2026-12-03 — verify Lua mutation and numeric guidance

Both Lua runtimes pass eleven selected groups. The neutral scalar and
binding checks pass, and the mutation chapter renders.

## 2026-12-03 — verify Lua capture and helper guidance

Twelve focused groups pass on each Lua runtime. Both neutral checks pass,
and the tree traversal guidance renders.

## 2026-12-03 — verify Lua matching and trace guidance

Both Lua runtimes pass the native regex, raw error and root-route checks.
The root contract passes and the trace chapter renders.

## 2026-12-03 — verify Lua callable and emitter guidance

The emitted book example and 449 callable assertions pass on each Lua
runtime. The callable signature and generated-source checks pass.

## 2026-12-03 — verify Lua frontend and registry guidance

The book examples pass on PUC Lua 5.4.8 and LuaJIT. Both runtimes recognize
all current governed action names. Language coverage and mdBook pass.

## 2026-12-03 — verify Lua CLI and corpus guidance

The Lua package suite passes on PUC Lua 5.4.8 and LuaJIT. Five primary
process cases pass with `POSIXLY_CORRECT` unset and set. Both updated
book chapters render.

## 2026-12-03 — verify Lua descriptor source identity guidance

Both Lua runtimes pass the descriptor, cursor and root route consumers. The
loaded fixture checks the file's logical source ID before aligning it for
descriptor comparison. Both neutral/public checkers and mdBook pass.

## 2026-12-03 — verify Lua observation and root selection guidance

PUC Lua 5.4.8 and LuaJIT pass the observation, root routes and root admission
consumers. The typed-source and root public checks pass, and both updated
book chapters render.

## 2026-12-03 — verify Lua span dispatch, recognition and storage guidance

Both Lua runtimes pass the span and recognition consumers. The storage oracle
checks all three native modules for each ABI. Both public contract checkers
pass, and the capture and source locations chapter renders.

## 2026-12-03 — verify Lua MCP admission guidance

The Lua MCP binding and exact twelve-role consumer pass on PUC Lua 5.4.8 and LuaJIT.
The current ledger confirms five implementations, six runtimes and complete rollout.
The public semantic introspection chapter renders.

## 2026-12-03 — verify Lua gap-capture rollout guidance

The gap consumer passes 392 assertions on PUC Lua 5.4.8 and LuaJIT. The neutral
and public gap checks pass, and mdBook renders.

## 2026-12-03 — verify Lua function and callable guidance

The exact projection example and 449 callable assertions pass on PUC Lua 5.4.8
and LuaJIT. Neutral signature and callable checks pass, and mdBook renders.

## 2026-12-03 — verify Lua Unicode and fluent guidance

The focused rule-label and body-fluent consumers pass 179 and 168 assertions
on each Lua host. The Unicode contract and rendered semantic chapter pass.

## 2026-12-03 — verify Lua entry-rule diagnostic precedence

The native and emitted writer-failure cases both fail before the repair. The
124 route and 99 core assertions pass afterward on both Lua hosts. The shared
root contract check and mdBook pass.

## 2026-12-03 — independently replay Lua trace scope cleanup

Both hosts pass the committed trace selection and the independent nested,
typed exit and partial mirror cases. The pre-scope entry-rule decision can
still lose its diagnostic when the writer fails. `.2.30.6` owns that repair.

## 2026-12-03 — verify Lua trace entry cleanup

Three original cases fail on both Lua hosts before the repair. All 23 selected
trace cases and 1,028 staged assertions pass afterward. The exact book example
passes on PUC Lua 5.4.8 and LuaJIT, and mdBook renders.

## 2026-12-03 — verify Lua runtime trace exit precedence

Before the repair, four selected trace cases and one staged assertion lost the
primary error on each host. A sole generated exit-marker writer failure also
left indentation. All twenty trace cases and 1,028 staged assertions now pass
on PUC Lua 5.4.8 and LuaJIT. The staged contract checker and book pass.

## 2026-12-03 — verify Lua trace controls and failure boundaries

The selected trace cases, exact public reproductions and validation example
pass as recorded on PUC Lua 5.4.8 and LuaJIT. mdBook renders. The open native
parse-exit and failed-enter repairs precede independent trace verification.

## 2026-12-03 — verify Lua staged authoring guidance

The staged consumer passes on PUC Lua 5.4.8 and LuaJIT. The staged neutral and
public contract checks pass. The rendered v1 adapter guidance links to the v2
assignment form.

## 2026-12-03 — verify Lua frontend and loader guidance

The native resolution and language capability contract checks pass. The exact
markerless book example passes with PUC Lua 5.4.8 and LuaJIT, and mdBook renders.
Early frontend and cursor measurements retain their original scope.

## 2026-12-03 — align the public introduction with staged parsing

The About description and book introduction use the common `.spec` format and
current backend names. The staged authoring contract owns the annotated
assignment and precompiled-registry boundary described by the overview.

## 2026-12-03 — verify Lua wording against its recorded admissions

The README examples and callback evidence metadata match their prior authored
bytes. The Lua documentation task remains open for later stale facts, with
parser and frontend wording first.

## 2026-12-03 — distinguish Lua admission history from current command guidance

Keep the recorded gate totals at their admission checkpoints. The README now
points to the standard package command for current results, and the linked
runtime guidance follows the admitted cursor, callable and observation owners.

## 2026-12-02 — reject malformed capture ranges without replacing stored pairs

The private store checks original keys and finite ordered byte endpoints before
publishing the detached copy. Lookup rejects non-finite indices. Source bounds
and UTF-8 scalar boundaries still belong to typed source authority.

## 2026-12-02 — establish the private capture-range invariant

The native bridge emits one compact range per participating capture. The
matching wrapper records it, and the staged declaration converts it using typed
source authority. Reconstructing a spec creates fresh native match ranges.

## 2026-12-02 — check all derived provenance segment keys

The declaration validates complete raw key membership and copies the verified
one-based extent. This keeps holes or extra keys from disappearing before
typed span construction and preserves dense segment order.

## 2026-12-02 — keep staged provenance diagnostic labels out of materialization

The direct span validator uses caller-supplied strings for source resolution.
It computes fallback labels only when raising a typed declaration diagnostic.
The same function validates each ordered-derived segment.

## 2026-12-02 — close trace scopes on the formatter type-error path

The invalid result branch uses the shared failed-scope exit. A nested test
observes the restored parent indentation and the original diagnostic even
when the inner exit writer throws. Successful details still render unchanged.

## 2026-12-02 — protect error rendering and trace exit delivery

The failed-scope helper protects rendering, closes the scope with a fallback
description when needed, and raises the original error value. The emitter
decrements indentation before attempting exit delivery. Successful scopes
continue to surface their writer errors.

## 2026-12-02 — observe the failed action's own binding frame

The Lua write fixture uses the existing package-private evaluator to retain
the context after failure. The assertions compare binding presence and value
from that execution, alongside its diagnostic and effect order. The public
runtime-route checks remain in the suite.

## 2026-12-02 — distinguish build intermediates from retained outputs

The cleanup checks Rust cache headers, old monitor pack receipts and mdBook
output markers before deletion. Same-user `lsof` rejects held files. The
archived Rust executables keep their hashes and produce the same settings value.
Historical replay limitations and the executed recipes are in
`docs/claims/REPO-HYGIENE.27.json`.

## 2026-12-02 — remove observation sentinel fields explicitly

The malformed-event helper deletes a field when its override is `NIL` and
assigns all other values directly. Fixture probes now see absence on both Lua
hosts and preserve false, JSON null and an ordinary table.

## 2026-12-02 — reuse dense-list validation during invocation copying

`clone_runtime_value` checks every tagged array before `ipairs`, including
arrays reached through a harray. The existing typed cycle check still covers
dense self-references. The public invocation tests reproduce the former
silent truncation and verify typed rejection, caller preservation and dense
false and null items.
The original staged notes exceeded the task collection cap. The owning task
points to the existing Knowledge Map card for the full graph evidence.

## 2026-12-01 — detach Lua codeblock normalization

The signature normalizer copies the supplied function, payload and
parse job before changing their fields. Existing sidecar serialization
detaches the retained output. The late job-drift control compares the
entire caller node batch after the typed error.

## 2026-12-01 — derive Lua function lines from source

The function shell records LF boundaries during its Unicode scalar walk.
Projection checks endpoint lines before normalizing codeblock metadata.
Existing body-span equality covers the payload and job spans. Source-slice
provenance keeps its own source-derived coordinates.

## 2026-12-01 — verify generated copies and their readers

REPO-HYGIENE.25 matched scratch documents by Git path, mode and blob.
Some historical consumers resolve an input tree through report JSON.
The cleanup restored those copies from Git and checked complete input
manifests. REPO-HYGIENE.26 owns clean-checkout replay for those consumers.
