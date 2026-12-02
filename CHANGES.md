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

## 2026-12-02 — validate complete Lua derived segment arrays

LUA-STARTUP-READING.2.29.2 rejects incomplete or mixed-key segment arrays before copying.
## 2026-12-02 — validate original Lua staged provenance fields

LUA-STARTUP-READING.2.29.1 rejects non-string source IDs and provenance labels
before constructing spans, with the original typed diagnostic attribution.

## 2026-12-02 — close Lua trace scopes on invalid formatter results

LUA-STARTUP-READING.2.30.2 closes the failed scope before raising the existing
type diagnostic. Focused standalone and nested trace tests pass on both hosts.

## 2026-12-02 — preserve primary Lua errors during trace exit

LUA-STARTUP-READING.2.30.1 preserves operation and formatter failures when
delivering their trace exit also fails. The worked validation example and
focused trace tests pass on PUC Lua 5.4.8 and LuaJIT.

## 2026-12-02 — check Lua bindings after failed nested writes

LUA-STARTUP-READING.2.35.1 checks the frozen binding presence and value after
structural and expression failures. The dual-host write suite passes.

## 2026-12-02 — reclaim verified idle local artifacts

REPO-HYGIENE.27 removes superseded book renders, standalone Rust compiler
intermediates and unused monitor packs. The retained Rust consumers pass.

## 2026-12-02 — correct missing-field observation fixtures

LUA-STARTUP-READING.2.34.1 removes the designated fields in the Lua malformed
observation fixtures. The projection suite passes on PUC Lua 5.4.8 and LuaJIT.

## 2026-12-02 — validate nested Lua invocation arrays

LUA-STARTUP-READING.2.33.1 rejects keyed and sparse tagged argument arrays before
copying them into an invocation frame. Focused SDK and runtime checks pass on
PUC Lua 5.4.8 and LuaJIT.

## 2026-12-01 — preserve caller codeblock definitions

LUA-STARTUP-READING.2.32.1 leaves supplied function records intact on
successful and rejecting codeblock projection. Both Lua hosts preserve
the canonical output and typed job-drift diagnostics.

## 2026-12-01 — validate Lua function source lines

LUA-STARTUP-READING.2.31.2 checks supplied definition, body and source-slice
provenance lines against the original source. Both Lua hosts preserve valid
multiline spans and reject coherent false sidecar lines.

## 2026-12-01 — reclaim verified generated storage

REPO-HYGIENE.25 removes idle Rust outputs, superseded book renders,
compiled caches and verified generated copies. The archive, offline
Cargo metadata, historical reader manifests and mdBook render pass.

## 2026-12-01 — validate Lua native function payload versions

LUA-STARTUP-READING.2.31.5 checks supplied payload versions before
native function-body dispatch. Both Lua hosts preserve version-one
payloads and accept omitted payloads.

## 2026-12-01 — validate Lua function-body parse-job versions

LUA-STARTUP-READING.2.31.4 requires version one in function-body jobs
during supplied projection, native dispatch and direct execution.
Both Lua hosts preserve valid job values and reject malformed versions.

## 2026-12-01 — validate Lua staged function payload versions

LUA-STARTUP-READING.2.31.1 rejects invalid supplied payload versions in
function projection and staged composition. Both Lua hosts pass fixed,
variadic and final-codeblock controls.

## 2026-12-01 — preserve JSON null in Lua staged markers

LUA-STARTUP-READING.2.27.2 preserves direct and nested JSON null during
marker detachment. Both Lua hosts retain the exact values and pass the
cycle, live-value and atomic-node controls.

## 2026-12-01 — reject Lua staged marker cycles

LUA-STARTUP-READING.2.27.1 rejects root and nested marker cycles at the
repeated table. Both Lua hosts preserve shared acyclic values, live-key
diagnostics and one-node marker accounting.

## 2026-12-01 — reject malformed Lua staged arrays

LUA-STARTUP-READING.2.25.1 rejects extra keys and gaps in tagged Lua
arrays before copying or hashing. Seed creation preserves the registry's
typed field diagnostic. The regression and existing staged checks pass
on both Lua hosts.

## 2026-12-01 — reject non-finite Lua edge selector metadata

LUA-STARTUP-READING.2.23.4 validates `authored_selector` on both edge
target types at construction, reconstruction, and projection. Both Lua
hosts pass the regression and affected normalization and body checks.

## 2026-12-01 — clean completed mdBook renders

LUA-STARTUP-READING.2.24.15 removes five superseded local renders and keeps
the current render. The daily cleanup record is current.

## 2026-12-01 — reject non-finite Lua AST payload numbers

LUA-STARTUP-READING.2.23.2 rejects infinities and NaN in function payloads
and body ASTs before copying or projecting them.

## 2026-12-01 — reject malformed Lua typed AST arrays

LUA-STARTUP-READING.2.23.1 checks membership before copying function arrays
or reconstructing AST string and object lists. Holes and extra keys reject.

## 2026-12-01 — validate supplied Lua AST fields

LUA-STARTUP-READING.2.22.1 rejects explicit false for two selector fields and
four list fields. Native and reconstructed AST construction agree.

## 2026-12-01 — keep non-finite Lua offsets out of diagnostics

LUA-STARTUP-READING.2.21.1 rejects infinities before creating a private source
position or range error. Compatibility positions and spans still return nil.

## 2026-12-01 — reject false Lua generated-plan contract values

LUA-STARTUP-READING.2.20.1 defaults the contract only when omitted. Explicit
false now receives the existing string validation error on both Lua hosts.

## 2026-11-30 — gate shared entry selection explanations

LUA-STARTUP-READING.2.19.4.5 adds eleven authored sources and 22 exact answers
to the neutral and native semantic query checks on six runtime legs. The
original semantic contract, model, and MCP transport inputs stay byte-exact.
Lua's generated AND plan now retains the single-action family when compilation
appends a child matcher for an inline action.

## 2026-11-30 — explain every successful Julia entry selection

JULIA-STARTUP-READING.2.17.1 emits the entry decision and two steps for every successful Julia selection. Focused tests cover typed and neutral queries, privacy, failed selection, complete projections and all twenty frozen responses.

## 2026-11-30 — explain every successful Dart entry selection

LUA-STARTUP-READING.2.19.4.4 emits the Dart entry decision and two steps for every successful selection. Thirty-nine focused tests, twenty frozen responses and the runnable book example pass.

## 2026-11-30 — explain every successful Rust entry selection

LUA-STARTUP-READING.2.19.4.3 emits the entry decision and two ordered steps for every successful Rust selection. Typed and neutral queries match, all twenty frozen responses remain exact, and the unknown selector retains its failed outcome.

## 2026-11-30 — explain every successful Perl entry selection

LUA-STARTUP-READING.2.19.4.2 emits entry explanations even in single-rule and function-bearing specs. Full static and call projections, four direct Perl suites, twenty frozen responses and the book example pass.

## 2026-11-30 — report unknown Perl semantic selectors

LUA-STARTUP-READING.2.19.4.1 preserves the compiler's entry resolver result during semantic construction. An unknown `top_rule` yields a failed snapshot with the authored rule headers, null entry facts and a selection diagnostic.

## 2026-11-30 — explain every successful Lua entry selection

LUA-STARTUP-READING.2.19.2 emits the existing entry decision and two steps even for a single rule or a spec with functions. Both Lua hosts pass public selection, failed-selection, privacy, full projection and book checks with all twenty frozen response digests intact.

## 2026-11-30 — bound Lua entry explanation coverage

LUA-STARTUP-READING.2.19.1 verifies the entry explanation gap on both Lua hosts and establishes the existing decision shape for every successful selection. All twenty frozen query hashes agree in the proposed model comparison.

## 2026-11-30 — retain bare edges in the self-hosted grammar

SESSION-STARTUP-READING.57.6.2 preserves the same bare-edge diagnostic fields after a header and on a body line. Dart accepts the exact canonical cursor patterns. The four self-hosted corpus fixtures reference the canonical source.

## 2026-11-30 — preserve Perl bare edges after rule headers

SESSION-STARTUP-READING.57.6.1 preserves the first bare member after a rule header in the primary Perl parser, with its selector and physical line intact.

## 2026-11-30 — admit Perl indexed bare action bodies

SESSION-STARTUP-READING.57.5 lets numeric and named bare actions on their own line carry a block or fluent continuation and select the written slot. AND keeps its action-ownership diagnostic.

## 2026-11-30 — honor explicit Lua action target slots

LUA-STARTUP-READING.2.18.1 makes Lua match explicit action edges by the written target slot. Both Lua hosts pass focused Default, OR, AND, source and book checks.

## 2026-11-30 — preserve authored Lua call and binding source

LUA-STARTUP-READING.2.17.1 preserves exact call and binding excerpts when a matcher or regex literal contains the same call-like text. Both Lua hosts pass the focused semantic and book checks.

## 2026-11-30 — resolve Lua indexed regex relations

LUA-STARTUP-READING.2.16.4 links indexed edges to the actual retained regex records. Both Lua hosts pass focused duplicate, forward and backward target, public lookup and rule dispatch checks.

## 2026-11-30 — retain same-line Lua regex slots

LUA-STARTUP-READING.2.16.3 reports each structural regex on the same line with its exact source bytes. Both Lua hosts pass the focused graph, query and duplicate-slot checks.

## 2026-11-30 — correlate mixed Lua regex slots

LUA-STARTUP-READING.2.16.1 keeps structural regex records attached to their compiled occurrences when a rule also has parent matchers. Both Lua hosts pass the focused static graph, query and book checks.

## 2026-11-30 — keep false in rejected Lua query evidence

LUA-STARTUP-READING.2.15.1 preserves a supplied Boolean false in the diagnostic or cursor portion of a rejected raw query. Both Lua hosts pass focused evidence, rejection and zero-cost checks.

## 2026-11-30 — clean consumed test copies

LUA-STARTUP-READING.2.24.14 removes six reproducible book examples and one Perl module preimage from local test storage. All seven paths are confirmed absent.

## 2026-11-30 — preserve typed null in Lua diagnostics

LUA-STARTUP-READING.2.14.1 preserves typed null through semantic compilation and diagnostic projection. Both Lua hosts pass focused scalar and nested null, false, empty collection and detachment checks.

## 2026-11-30 — clip wide Lua input slices

LUA-STARTUP-READING.2.13.3 clips `input_slice` widths before calculating the end. Both Lua hosts return the available Unicode suffix or the empty string at end. Focused input-cursor, typed-location and book checks pass.

## 2026-11-30 — preserve wide Perl remainders

LUA-STARTUP-READING.2.13.5.2 keeps the divisor's sign and exact native integer results for `num_mod`, including whole operands wider than the native integer range. Focused Get, helper and book checks pass.

## 2026-11-30 — preserve Perl rounding at half boundaries

LUA-STARTUP-READING.2.13.5.1 rounds from the represented fraction and keeps exact held integers. Direct `LinkedSpec::Numeric`, Get, receiver regressions and the mdBook example pass.

## 2026-11-30 — preserve Lua quotients and divisor-signed remainders

LUA-STARTUP-READING.2.13.1.4 preserves large exact whole-number quotients in PUC Lua and computes signed remainders on the values each Lua runtime represents. The focused public, neutral and book checks pass.

## 2026-11-30 — preserve Lua products across signed boundaries

LUA-STARTUP-READING.2.13.1.3 preserves wide PUC Lua integer products and returns zero for any fully validated product containing zero. Both Lua hosts pass the focused product regression and mdBook example.

## 2026-11-30 — preserve Lua sums and means across signed boundaries

LUA-STARTUP-READING.2.13.1.2 preserves signed sums, differences, ranges and exact integer means. Both Lua hosts preserve a finite mean when its floating sum overflows. Public and book examples pass.

## 2026-11-30 — preserve Lua absolute value and rounding

LUA-STARTUP-READING.2.13.1.1 preserves the positive magnitude of PUC Lua's smallest integer and rounds from the represented fraction. Both hosts pass the unary regression, scalar contract and mdBook example.

## 2026-11-30 — reject non-finite Lua recognition positions

LUA-STARTUP-READING.2.12.1 rejects non-finite frame positions, marks and progress operands before storage or comparison. Private snapshots and live finite repetition diagnostics pass on both Lua hosts.

## 2026-11-30 — preserve represented Lua integers in JSON

LUA-STARTUP-READING.2.11.1 encodes PUC Lua integers directly as decimal numbers, including the signed limits. LuaJIT keeps its existing floating-point behavior. Codec, copy and book checks pass on both hosts.

## 2026-11-29 — preserve false child push values

LUA-STARTUP-READING.2.10.1 appends a child's whole value in both accumulator forms when the index is omitted. On both Lua hosts a returned `false` remains Boolean and indexed lookups pass their existing controls.

## 2026-11-29 — validate invocation active names

LUA-STARTUP-READING.2.8.27 rejects false `active_names` with the typed dense-list diagnostic. Both Lua hosts preserve ordered call paths and recursion errors.

## 2026-11-29 — validate Lua prefix positions and regenerate the classifier

LUA-STARTUP-READING.2.8.25 rejects false prefix positions with the existing nil-label result. Native preparation regenerates the ignored classifier at its existing load path from the pinned Unicode sources. The canonical gate verifies the migration and the prior source images.

## 2026-11-29 — validate the optional Lua function parser

LUA-STARTUP-READING.2.8.23 rejects false parser arguments before consulting the bundled cache. Both Lua hosts keep one-time bundled construction and accept typed supplied parsers through direct and staged parsing.

## 2026-11-29 — validate Lua function frontend option tables

LUA-STARTUP-READING.2.8.21 rejects false options with existing typed errors on nine function routes. Both Lua hosts preserve one-time parser construction, source identity, caller tracing, staged bodies and invocation frames.

## 2026-11-29 — validate Lua trace options and fields

LUA-STARTUP-READING.2.8.19 rejects false trace option tables, levels and sink modes with typed errors. Invalid emitter options leave the trace file intact. Both Lua hosts preserve valid boolean flags, numeric thresholds, quiet reset and ordered tracing.

## 2026-11-29 — validate Lua staged registry option tables

LUA-STARTUP-READING.2.8.17 rejects false with existing typed table errors at the five staged registry entry points. Both Lua hosts preserve body parsing, sorted queues, immutable stitching and pipeline tracing.

## 2026-11-29 — validate Lua staged initial call counts

LUA-STARTUP-READING.2.8.15 rejects false initial call counts in the staged recursive authority. Both Lua hosts preserve exact valid counts and reject exhausted seeds before dispatch.

## 2026-11-29 — validate Lua spec validator option tables

LUA-STARTUP-READING.2.8.13 applies validator defaults only to omitted options. Both Lua hosts preserve strict, trace and successful pipeline behavior and reject false with the existing typed table error.

## 2026-11-29 — validate Lua parser and loaded engine options

LUA-STARTUP-READING.2.8.11 rejects false options at the parser and both loaded engine entry points. Caller options, source IDs, derived names and paths, and normal parse results pass on both Lua hosts.

## 2026-11-29 — validate Lua generated execution options

LUA-STARTUP-READING.2.8.9 rejects false across direct and traced generated calls, emitted module calls and execution-failure construction. Values, callback behavior and caller option tables pass on both Lua hosts.

## 2026-11-29 — validate Lua MCP constructor option tables

LUA-STARTUP-READING.2.8.7 rejects explicit false in deployment-policy and registration-options constructors on both Lua hosts. Omitted and valid tables, field checks and the existing decoded-server contract pass.

## 2026-11-29 — reject false Lua matching defaults

LUA-STARTUP-READING.2.8.5 rejects false cursors and register options through existing typed errors. Both Lua hosts preserve numeric clamping, Unicode boundaries and register state.

## 2026-11-29 — clean consumed Lua test extracts

LUA-STARTUP-READING.2.24.13 removes five ignored Lua test selections after reproducing their exact bytes from committed test source. The residue check confirms all five are absent.

## 2026-11-28 — reject false Lua runtime option tables

LUA-STARTUP-READING.2.8.3 validates supplied runtime option tables on five public routes. Omitted and empty tables, false parse values and caller-owned trace options retain their behavior on PUC Lua and LuaJIT.

## 2026-11-28 — reject false Lua iteration limits

LUA-STARTUP-READING.2.8.1 rejects an explicit false `max_iterations` through the existing typed error. Omitted and positive limits, while cutoffs and rule-local cursor execution pass on both Lua hosts.

## 2026-11-28 — retain Lua attached switch body diagnostics

LUA-STARTUP-READING.2.7.1 resolves the full authored attached-switch body in order. Five previously omitted diagnostics are covered, including duplicate default bodies and a caller-constructed node. Valid contracts appear once and malformed runtime structures still fail before the subject runs.

## 2026-11-28 — reject incomplete Lua harray members

LUA-STARTUP-READING.2.6.1 rejects a pairless member in a harray literal and identifies its exact source span. Both Lua hosts pass the formerly silent omissions, complete literal and block controls, and the normal compiler and runtime check.

## 2026-11-28 — enforce complete Lua ActionIR string literals

LUA-STARTUP-READING.2.5.1 rejects adjacent quoted values and missing unescaped closing quotes with typed, source-attributed errors. Existing escapes and valid strings keep their values. The direct parser, normal compiler, and focused dependent checks pass on both Lua ABIs.

## 2026-11-28 — fix the executable Lua diagnostic sink example

LUA-STARTUP-READING.2.4.1 gives the Lua diagnostic example a self-contained engine that emits the event it asserts. The README and mdBook share one snippet. Both Lua hosts preserve the parse result and pass the exact event and quiet-output checks.

## 2026-11-27 — verify declared Lua runtime conformance

LUA-STARTUP-READING.2.2.2 verifies the complete Lua gate on PUC 5.4.8 and LuaJIT, including 269 package groups per host, primary CLI checks, the 105-fixture corpus and repository-local storage. The historical audit accepts the exact committed alias-parser repair while preserving the original image and both source corruption controls.

## 2026-11-27 — clean duplicate local Lua logs

LUA-STARTUP-READING.2.24.12 removes three ignored stdout copies with byte-identical retained outputs and verifies absence. The Rust incremental cache is preserved.

## 2026-11-27 — assert Lua joined String continuations

LUA-STARTUP-READING.2.2.4.10 expects uppercase text after joining an Array. The full affected group, joined String tests and worked example pass on both Lua hosts.

## 2026-11-27 — assert Lua Hash Number continuations

LUA-STARTUP-READING.2.2.4.9 verifies addition after `count_keys()` and `has_key()` in the Lua Hash views group. Both hosts retain stored-null presence, key order and copied values.

## 2026-11-27 — distinguish copied missing and empty values

LUA-STARTUP-READING.2.2.4.8 expects null from a missing copy's Hash-only chain and zero from an empty Hash copy. The copy group and dependent cases pass on both Lua hosts. Perl agrees on the worked pair.

## 2026-11-27 — assert Lua aggregate Number continuations

LUA-STARTUP-READING.2.2.4.7 expects `scores.sum().add(1)` to return 13 in the Lua aggregate group. Both hosts pass the original aggregate controls and the compatible result examples.

## 2026-11-27 — assert Lua tree reduction continuations

LUA-STARTUP-READING.2.2.4.6 checks that Hash and Array reductions pass their String results to `.trim()`. Both Lua hosts pass the traversal groups, reduction suite and worked example.

## 2026-11-27 — give the Lua rewind fixture an incoming match

LUA-STARTUP-READING.2.2.4.5 uses caller-owned `é` as the child entry and `ab🙂` as the local match. Both supported Lua hosts verify distinct rewind starts, stacked restoration and the other Unicode cursor controls.

## 2026-11-27 — select the keep edge in the Lua next fixture

LUA-STARTUP-READING.2.2.4.4 explicitly adds the keep slot to the action choice. Both Lua hosts return `["keep",0]` at cursor 8 and skip the remainder of the first action. Removing `next()` sets the second result to `1`.

## 2026-11-27 — anchor the Lua boundary trace fixture

LUA-STARTUP-READING.2.2.4.3 attaches the traced action to its parent regex. The complete test captures `gap `, records the boundary and cursor events and preserves traced and untraced result equality on both hosts.

## 2026-11-27 — assert Lua minimum-miss results

LUA-STARTUP-READING.2.2.4.2 checks the established null result on minimum misses in the native and generated Lua package groups. Native parsing preserves failure status and the consumed cursor. Both selected groups pass on PUC Lua and LuaJIT.

## 2026-11-27 — enforce final-only Lua method aliases

LUA-STARTUP-READING.2.2.4.1 rejects a bare method before a later call or postfix index. Final aliases and explicitly parenthesized methods before indexing retain their supported forms. The neutral alias group and computed-selection routes pass on both Lua hosts.

## 2026-11-27 — correct zero-minimum Lua cursor expectations

LUA-STARTUP-READING.2.2.3 expects an empty Array for the anchored miss in the two max-only AND cases. This restores the live and JSON-restored cursor test on both supported Lua hosts. Positive minimum cases keep their existing contract.

## 2026-11-27 — verify supported Lua regex diagnostics

LUA-STARTUP-READING.2.3.2 compares committed raw and typed matching failures to PCRE2 and verifies ordinary CLI rejection and success on both supported hosts. The mdBook distinguishes these checks and current Lua deployment from older PUC 5.5.1 results.

## 2026-11-26 — preserve Lua regex compile diagnostics

LUA-STARTUP-READING.2.3.1 formats the PCRE2 offset in C and passes it to Lua as text with the provider diagnostic. The public matching API keeps its typed error fields. The focused native, public and helper checks pass on PUC Lua 5.4.8 and LuaJIT.

## 2026-11-26 — verify the PUC Lua native build pair

LUA-STARTUP-READING.2.2.1 checks the PUC Lua 5.4.8 executable, pkg-config metadata and compiler-selected header before creating native output. Each mismatch has its own diagnostic. The existing LuaJIT route builds and loads all three modules.

## 2026-11-26 — remove consumed Lua parser preimages

LUA-STARTUP-READING.2.24.11 checked four ignored local preimages against their exact Git inputs, removed those copies and verified their absence.

## 2026-11-26 — enforce Lua fluent ownership

LUA-STARTUP-READING.2.24.10 collects continued methods with their edges or lifecycle markers. Source validation rejects detached chains at their authored line, while parser inspection and raw-suffix diagnostics retain their typed nodes and text.

## 2026-11-26 — preserve Lua compact multiline literals

LUA-STARTUP-READING.2.24.5.2 preserves literal spaces, line endings and regex parentheses in compact multiline arguments. Both Lua hosts produce the same value for the braced and compact book forms.

## 2026-11-26 — preserve Lua multiline block literals and origins

LUA-STARTUP-READING.2.24.5.1 preserves multiline quoted bytes and reads successors at the physical closing line. Both Lua hosts execute the book's braced initializer with its literal indentation.

## 2026-11-26 — preserve Lua fluent argument boundaries

LUA-STARTUP-READING.2.24.2.1 reports incomplete calls at their opening line. The compact argument reader separates division from adjacent regexes. Both Lua hosts pass the focused checks and the book examples.

## 2026-11-26 — reject unclosed Lua edge and handler blocks

LUA-STARTUP-READING.2.24.1.1 reports unclosed edges and attached handlers at their opening line before producing executable code. Both Lua hosts reject the incomplete book example and run its closed twin.

## 2026-11-26 — preserve Lua same-line blocks before named slots

LUA-STARTUP-READING.2.24.9 preserves slash assignments inside same-line lifecycle and edge blocks. Named slots retain their source and validation. Both Lua hosts execute the book initializer with a same-line assignment and a following named slot.

## 2026-11-26 — separate Lua division from later regex operands

LUA-STARTUP-READING.2.24.8 preserves action statement and argument boundaries between division and later regexes. Grouped patterns keep their literal commas and semicolons. Both Lua hosts pass the focused checks and execute the book example.

## 2026-11-26 — preserve Lua inline header source

LUA-STARTUP-READING.2.24.7 keeps authored literal bytes in inline rule bodies. A quoted slash now gives the same value on the header and on the following line. Both Lua hosts pass the focused tests and execute the public book example.

## 2026-11-26 — validate Lua lifecycle regex braces

LUA-STARTUP-READING.2.24.4.1 excludes closed regex operands from lifecycle balance checks and validates each block independently. Genuine missing and extra braces remain errors in programmatic and restored specs. Both shared regex examples execute on PUC Lua 5.4.8 and LuaJIT.

## 2026-11-26 — preserve regex braces in Lua outer blocks

LUA-STARTUP-READING.2.24.3.1 distinguishes closed regex operands from structural braces during outer block collection. Capture preserves multiline literal whitespace. Existing malformed diagnostics remain stable while the validator repair is pending. Focused tests and the executed edge example pass on PUC Lua 5.4.8 and LuaJIT.

## 2026-11-26 — verify Julia regex braces through supported routes

JULIA-STARTUP-READING.2.21.2 exercises regex braces, grouped classes and physical line origins through native, staged, restored, generated, file, CLI and semantic routes. Missing delimiters retain their diagnostics. The shared regex-brace and division examples now document Julia CLI results. The exact canonical receipt governs Julia admission.

## 2026-11-26 — verify Julia compact arguments through supported routes

JULIA-STARTUP-READING.2.20.2 verifies compact argument source and values through native, staged, restored, generated, file, CLI and semantic routes. Unfinished calls preserve the next rule and keep the original validation diagnostic. The public book adds a continued action-edge example. The exact canonical receipt governs this admission.

## 2026-11-26 — reject unsupported Rust member suffixes

SESSION-STARTUP-READING.97 reports extra text after ordinary rule members at source parse with its physical line. Standalone fluent chains forward recognized siblings and malformed tails. The native file pipeline and both CLI source options reject the malformed form. The focused suites and executed book examples pass.
