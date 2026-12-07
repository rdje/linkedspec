# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

## 2026-12-07 — validate complete Julia MCP handles and digests

The frozen Julia runtime uses absolute regex boundaries for handles and
source-reference digests. Both decoded tools reject final LF as invalid params.
The generated binding re-verifies byte for byte, and URI validation uses its
existing prefix check.

## 2026-12-07 — validate complete authored Julia progressive identifiers

Action compilation uses the private progressive registry's identifier predicates
for `dispatch_span` parser IDs and top names. Both LF and CRLF cases keep their
existing compiler diagnostics.

## 2026-12-07 — validate complete Julia progressive host identities

Progressive registry and dispatch match the whole field using the same allowed
characters as the neutral schema. All 102 carrier assertions pass. A separate
compile probe reproduced trailing newlines in authored `dispatch_span` operands.

## 2026-12-06 — validate Julia recognition tokens before child dispatch

`recognize_once` shares the token check used by staging, before explicit child
dispatch. Valid preflight consumes no attempt. Invalid staged and wrong-owner
tokens retain the authority's original invalidation and restoration semantics.

## 2026-12-06 — preserve Julia semantic observer failures through action calls

Julia consults the invocation-local observer failure before action and rule
catches interpret it as parser control flow or translate it into a diagnostic.
Recognition cleanup tracks failure independently of the thrown value, including
`nothing`. Native tracing and generated plans preserve the callback stack.

## 2026-12-06 — validate complete authored Julia parse_job identifiers

Action compilation checks entire quoted values for parser, top, result target,
node, payload and capability identifiers. All 12 former failures now report
their existing option-specific diagnostics for LF and CRLF. All 531 staged
Julia assertions pass.

## 2026-12-06 — align Julia staged host identity validation

The Julia staged registry and cache match complete neutral identifiers and
validate every allowed top before dispatch. The existing diagnostic boundaries
retain their fields and the frozen selectors now accept `expr:1` and
`expr/2.spec`. All 519 Julia assertions and the neutral contract pass.

## 2026-12-06 — validate Julia selected-slot modes before matching

`match_runtime_regex_slot` keeps slot and cursor diagnostic precedence, then
shares mode normalization with the ordinary matcher before calling the regex.
The focused regression distinguishes invalid modes from valid misses.
The adjacent cursor test now expects an empty result for zero `AND{,3}` groups,
as the clean activation and the Lua cursor contract already do.

## 2026-12-06 — clip Julia array and string bounds before addition

`drop_front` checks its count before forming an index. Array `slice` and
character `substr` bound widths by the remaining length. The 144 native and
restored assertions, 91 related assertions and six Perl reference assertions
pass. The substring catalog now agrees with the existing explicit-null fixture.

## 2026-12-06 — enforce the Julia input_slice signature

Action compilation and native runtime share the signature check. Native and
JSON-restored fixtures pass all 79 assertions after 27 baseline failures.
The focused cursor, typed-source and Perl checks pass. An exact baseline replay
confirms the result guard used by the migrated two-argument cursor test.

## 2026-12-06 — reject retired selectors in Julia callable bodies

Structural validation visits both callable body types. Ten initially accepted
programs now fail compilation with the exact retired-selector diagnostic.
Uniform-binding and callable consumer suites pass 82 and 482 assertions.
Broader generated and reconstructed proof stays open.

## 2026-12-06 — preserve complete Julia attached switch bodies

Parsing, resolution and execution share the retained switch body. The authored
switch fixture passes 80 assertions after 27 baseline failures. Direct 225 and
Perl 107 assertions pass. The normal Julia file CLI returns `8` for a trailing
assignment and rejects duplicate defaults. Broader carrier proof stays open.

## 2026-12-06 — detach native Dart semantic query rejection evidence

The rejection path snapshots plain JSON evidence for `page.after_id` and the
unsupported contract diagnostic. Seventeen new cases fail on the original
implementation and pass with the repair. The original eight cases and 55
focused tests pass. Constructor and broader carrier verification remain open.

## 2026-12-06 — return the verified RGX adoption result

The private reply linked the vendor's publication to LinkedSpec adoption
`741eb7240` and its committed canonical receipt. The upstream report records
the queued message and verification result.

## 2026-12-06 — adopt the verified RGX fix

Git updates LinkedSpec's embedded RGX checkout to the exact upstream fix.
The Rust matcher uses the normal combined and individual slot routes for
nested bodies. Focused tests retain the absolute capture spans, both member
positions, five CLI projections and document grammar behavior.

## 2026-12-06 — verify the exact published RGX revision

The remote RGX `main` ref exposed `bd49eab4` after the private handoff.
An exact isolated clone passed the public bootstrap and the locked
nine-case Cargo repro. The updated submodule policy and automatic review
require clarifying the scope of the embedded checkout update.

## 2026-12-06 — verify requested artifact cleanup

The render selector and Cargo cleanup both refused a held-open file.
Independent file metadata matched each removal plan. The Cargo accounting
counts internal hardlinks once. The current book, primary Rust CLI and
retained RGX repro passed their checks. Historical scratch stays under .26.

## 2026-12-06 — confirm the RGX handoff

The director chose private ReasonBraid delivery. RGX accepted ownership
and reports the nine-case reproducer and 21 API smoke tests passing.
The directed receipts and follow-up are in the report. The temporary
matcher stays until the pushed revision passes LinkedSpec's checks.

## 2026-12-06 — track the temporary RGX workaround

The public API reproducer observes the same two misses in two local builds
and a standalone Cargo replay. Automatic review rejected the public issue
submission. `.2.16.2` owns delivery, acknowledgement, vendor commitment and
removal of the split matcher after verification.

## 2026-12-06 — close long-string verification

The canonical gate executes the shared long-string recurrence in all six
native runtimes. The Rust file verifier also checks the relocated bundle
and atomic rejection. The receipt binds the independent parent closeout.
The historical objective audit binds the changed Dart, Julia and Lua
test sources to `.3.1` and checks each original test at its Git predecessor.

## 2026-12-06 — preserve long document strings

The reported string pattern uses possessive plain runs separated by escaped
units. Stock Rust rejects the new native recurrence. The fixed grammar passes
all six runtime suites and native verification of accepted files, relocation
and atomic rejection of an unterminated long string.

## 2026-12-06 — close fluent edge ownership verification

Rust and Dart reject blocks attached to unsupported fluent edge calls at
their authored line. Native CLI checks verify structured and continued edges
and the handbook's separate initializer. The canonical receipt binds the
edge-body parent closeout.

## 2026-12-05 — retire superseded review books

The held-file control rejects an active render. Independent allocation
and file counts match the reviewed plan for six obsolete renders. The
current book and sibling entries pass the post-removal inventory.

## 2026-12-05 — confirm the Rust document string-length gap

The shipped grammar accepts the 100-character control and rejects the
128-character ARCHWRIGHT input on the primary Rust CLI. On the same binary,
the proposed grammar preserves complete 128- and 4,096-character lexemes.
Both Rust verifiers reuse the 51-case corpus, whose longest expected quoted
lexeme is eleven characters. `SEXPR-DOCUMENT-INTEGRATION.3` owns the repair.

## 2026-12-05 — close function grammar verification

The parent closeout covers the named capture repairs, complete function
bodies and primary registration. The canonical receipt binds the exact
staged candidate. Historical source replay verifies the Git parents and
bytes of Lua diagnostic commit `16d0a894c` and five Dart matcher commits,
restores the original source images and rejects altered inputs.
Phase 0 verifies guarded Perl Array lowering and the fifteen-group
multiline regex plan. The historical audit restores the exact earlier
Phase 0 fixture before replaying its existing source stages.

## 2026-12-05 — match Rust comparison prefixes and braced suffixes separately

The matcher composes RGX captures for the authored structural patterns and
retains the match with the earliest start and authored slot. The five CLI
comparison fixture and 41 Rust checks pass. `.2.16` tracks the public RGX
behavior with the original combined pattern.

## 2026-12-05 — retain literal braces inside a helper pattern

The Perl operand check accepts a closing brace without a corresponding
scanned opener as pattern text. It still rejects unmatched parentheses and
brackets. The function audit card records the exact preimage and recurrence.

## 2026-12-05 — guard the closing slash of a parenthesized candidate

The definition shell checks the continuation before accepting a closing slash.
Dart compiles the authored lexical run. The public RGX token and full-pattern
controls, primary grouped-comma failure and repair owners are in the function
audit card. Rust comparison retains the activation output on the mixed fixture.
The rebuilt Rust primary command executes the handbook example.

## 2026-12-05 — recognize regex tokens in compared function bodies

The named body patterns require a balanced declaration after consuming regex
and comment tokens. Dart includes those authored tokens in its brace scanner.
Perl 71, Dart 34, five flat CLI ASTs and the book example pass. The mixed slash
case and Rust nested recognition retain `.2.14` and `.2.9` owners.

## 2026-12-05 — reserve the lifecycle fluent prefix at member starts

The bare target guard recognizes a complete lifecycle marker before a dot.
Dart keeps that guard when compiling the authored Unicode target prefix.
Perl and Dart regressions cover the ownership boundary. Commands and prior
failure details are in `docs/knowledge/self-hosted-grammar-ast-drift.md`.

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
