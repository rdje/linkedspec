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

## 2026-11-25 — verify Julia suffix behavior across supported routes

JULIA-STARTUP-READING.2.19.2 verifies source, restored AST, staged, loader, CLI, semantic and generated routes. It preserves the intrinsic error in an initial action when a header-shaped suffix is also malformed. The raw tail stays available for validation. A separate Rust suffix-loss defect is owned by SESSION-STARTUP-READING.97. The exact staged canonical receipt governs this admission.

## 2026-11-25 — retain unsupported Julia rule-body suffixes

JULIA-STARTUP-READING.2.19.1 sends unrecognized member text to validation with its physical line. Body fluent chains forward following elements and reject incomplete method identities. Focused checks cover default and strict validation, compilation, accepted comments and continued chains. Supported-route admission remains .2.19.2-owned.

## 2026-11-25 — preserve multiline Julia compact calls

JULIA-STARTUP-READING.2.20.1.2 preserves multiline literal whitespace and closing-line body elements in compact calls and attached conditions. An unfinished call reaches validation at its opening line and keeps the next rule available. Focused checks cover LF, CRLF, following-rule recovery and existing caller forms.

## 2026-11-25 — preserve single-line Julia compact arguments

JULIA-STARTUP-READING.2.20.1.1 shares action delimiter matching across compact argument readers. Literal parentheses, quoted slashes, regexes and division retain their source in same-line calls and conditions. Inline rule headers keep the original body substring. Focused parser and runtime checks pass. Multiline assembly and malformed recovery remain under .2.20.1.2.

## 2026-11-25 — recognize grouped Julia action regexes

JULIA-STARTUP-READING.2.21.4 retains grouped regexes with literal class parentheses through action parsing and native execution. The scanner shares the existing grouped regex check, recognizes POSIX class names and preserves division and statement boundaries. Focused and direct suites pass. Broader route verification remains .2.21.2-owned.

## 2026-11-25 — preserve regex braces in Julia outer blocks

JULIA-STARTUP-READING.2.21.1 collects complete braced actions when a closed regex contains braces. It keeps authored block source and multiline regex whitespace, and retains division, following-rule and malformed-input boundaries. Focused parser, validation and execution checks pass. JULIA-STARTUP-READING.2.21.4 owns the separate failure to lower a grouped regex with an unpaired class parenthesis.

## 2026-11-25 — distinguish Julia lifecycle braces from regex braces

JULIA-STARTUP-READING.2.21.3 skips closed regex operands during lifecycle balance validation. Native compact actions with literal, escaped, class and tested grouped braces retain their source and execute. Reconstructed malformed blocks and explicit/shorthand EOF controls keep typed errors. Outer braced collection and multicarrier admission remain separate leaves.

## 2026-11-25 — bound Julia typed AST integers

JULIA-STARTUP-READING.2.28 raises field-specific SpecAstException for native decoded integers outside the signed Int range. Required fields, optional values and numeric authored selectors share the guard. Ordinary native/JSON round trips, compile/execute, integer endpoints and existing type errors are covered. The focused regression passes after reproducing host overflow. The compiler chapter explains the decoded-value boundary.

## 2026-11-25 — retain reference admissions as source

JULIA-STARTUP-READING.2.29 retires the tracked generated reference-scope index. Maintained decisions, facts and book pages retain bounded authored admission rows with approved fingerprints and owners. The checker compares the exact staged candidate with the previous approved source, and the artifact gate rejects forced additions to the former output destination. The verified Julia integer repair resumes after this infrastructure leaf.

## 2026-11-25 — validate exact Julia function source coordinates

JULIA-STARTUP-READING.2.22.2 validates definition/body lines from exact scalar offsets and requires singleton source_slice body provenance matching the validated body. One private source index also serves stripping. Frozen692 moves267 RED/425 healthy to GREEN; direct3131 gives3823 focused assertions. Unicode/LF/CRLF/CR/empty/EOF, copied-text identity, trace/error/input preservation and both neutral callable contracts pass. Normal test discovery, book and exact closed-node/card/contracts with3 corruption controls are updated. The first commit was superseded143 with unchanged HEAD/no process residue to repair an executable closing label in the retained recipe; complete-fence replay now passes. Broader2.22.3 stays deferred; next product2.28 guards generic AST integer conversion.

## 2026-11-25 — validate projected Julia numeric metadata

JULIA-STARTUP-READING.2.22.1 excludes booleans and checks integer range before conversion across projection metadata, requires version1 for both function-body sidecars and protects error-node line conversion. Fixed/final-v1 and variadic-v2 retain their contracts. Corrected1918 passes after599 RED/1319 controls against exact c026b preimage with verified restoration; direct1213 gives3131 focused assertions. Neutral contracts, exact narrative/intake/card/contracts and4 corruption controls pass; book renders. Draft oracle/runner setup errors are disclosed in the canonical card. The retained replay recipe persists a verified backup/recovery record before replacement; its normal and injected-failure fixture passes. Generic AST native overflow remains separately owned2.28, P2 after source-coordinate2.22.2; broader2.22.3 is deferred.

## 2026-11-25 — validate complete Julia function identifiers

JULIA-STARTUP-READING.2.24.1 replaces the shared dollar anchor with strict whole-string anchors across nine registry/projection callers. Function and ordinary/variadic/final-codeblock parameters reject newline suffixes before namespace checks, retaining exact values and existing exception types. Frozen546 passes after72 RED/474 controls; direct537 gives1083 focused assertions. Both neutral contracts, exact prior-node/card/contracts with3 corruption controls and rendered book pass. New regression enters normal discovery. Broader2.24.2 stays deferred; next product2.22.1 fixes projected numeric metadata. Normal history rollover retains exact older records without changing limits.

## 2026-11-25 — require real Julia named regex identities

JULIA-STARTUP-READING.2.23.1 rejects named/nothing before anonymous-slot lookup and rejects unresolved names even when general source validation is skipped. One private resolver preserves the existing portable diagnostic and exact source context. New643 passes after26 RED/617 controls; direct gap/duplicate/root gives1162 total, with Unicode and historical positional defaults intact. The normal test runner includes the regression. Its evolution preserves the prior shared diagnostic claim at actual78091187 with69 byte identities and all other claim fields unchanged; no fresh carrier/canonical replay is implied. Closed reading text routes verbatim with whole-node/card/contract preservation and3 corruption controls. Broader2.23.2 remains separate; next product2.24.1.

## 2026-11-25 — reject missing Dart named regex identities

DART-STARTUP-READING.2.23.1 shares guarded named-slot resolution between validation and compilation, including validateSource:false. Null can no longer match an anonymous slot; unresolved names cannot fall back to slot0. Exact existing portable diagnostics retain source/owner/line/target/authored data. Authored50 moves24 RED/26 healthy to GREEN; selected88, neutral gap/identity and analysis/format pass. Exact Unicode identity, historical numeric/unindexed defaults and the compiled structural guard remain intact. Book/Knowledge explain the native/JSON boundary; broader2.23.2 remains deferred. Next confirmed product counterpart: Julia2.23.1.

## 2026-11-25 — correlate Dart numeric edge selectors from parsed ownership

DART-STARTUP-READING.2.22.1 removes whole-member arrow/name searching from semantic edge projection. Parsed numeric selectors preserve indexed0, regex/quoted decoys and shared groups; the compiled identity guard is unchanged. The final authored21 moves14 RED/7 healthy to GREEN; direct semantic49 gives70 PASS, with parsed/compiled/runtime checks and exact Unicode/CRLF source spans. Selected analysis/format and neutral6/20/128 pass. The book and canonical indexed-edge card explain the behavior. Broader supported-carrier/MCP/other-backend proof stays2.22.2/70.3-owned; no broad CI run or parity claim. Next product2.23.1.

## 2026-11-24 — adopt hard diagnostic limits through production carriers

DART-STARTUP-READING.2.17.3 adopts ADR0143 in the neutral contract and all normal carriers: original66 plus624 fresh observations pass, with exact logical UTF-8 accounting, entry/caller narrowing, sibling/depth exhaustion, atomic terminal failure and fresh invocation state. Neutral38/134/public130, frozen17 oracle tests,12 carrier capture faults and an actual four-route Lua clamp regression distinguish the repair. Existing five consumers change only inventory expectations, including the Rust terminal-code vector; original11 and native implementations remain exact. Complete existing consumers pass Perl143/Rust3/Dart19/Julia491/Lua891 per interpreter. Native test discovery and canonical/recurring proof are registered. Canonical retry enrolls one existing Perl and two new Python temporary owners without changing allocation. Both standalone collectors enter the standard managed run before Perl calls. Exact source views retain historical CI, contract and committed runtime predecessors; all earlier controls and81 new denials pass. Exact staged canonical receipt governs acceptance; explicitPUC5.4.8/JIT are supported proof hosts, default Lua2.2 and Dart node-charge2.30 remain separate.

## 2026-11-24 — enforce hard staged diagnostic byte limits in Lua

LUA-STARTUP-READING.2.26.2 enforces ADR0143 through both native schedulers, prepared failures and entry/post resource probes. Frozen57 cases pass410 assertions per runtime after31 RED/26 healthy cases; existing native339, original11 and four-file syntax pass on explicit localPUC5.4.8 and LuaJIT. The original64 consumer input and all other bytes are preserved except its selected oracle. All five native repairs now pass focused checks; shared vocabulary/carriers/runner registration and canonical adoption remain pending. Default toolchain guards/full conformance stay2.2-owned.

## 2026-11-24 — enforce hard staged diagnostic byte limits in Julia

JULIA-STARTUP-READING.2.14.2 enforces ADR0143 through both native schedulers with one diagnostic counter, complete fallback recheck and fixed terminal failure. Frozen53 cases pass390 assertions after31 RED/22 healthy cases; original native9 pass255, and original11 plus call-boundary13 pass. Prepared cancellation/clock validation now shares the budget. Original64 compatibility input and all other consumer bytes are preserved. Lua and full carrier/shared/canonical adoption remain pending.

## 2026-11-24 — enforce hard staged diagnostic byte limits in Rust

DART-STARTUP-READING.2.17.5 enforces ADR0143 through Rust one-depth/recursive settlement and prepared/preflight errors. One synchronous diagnostic counter preserves callback authority and the public resource record; fallback recheck precedes exact debit or fixed terminal failure. Frozen39 plus existing native2 move26 RED/15 healthy to41 GREEN; original11, crate check and format pass. Original64 input and the entire prior consumer are preserved apart from the selected expectation and two focused entrypoints. Full carrier/shared adoption remains deferred; Julia follows the settled shared decision.

## 2026-11-24 — enforce hard staged diagnostic byte limits in Perl

DART-STARTUP-READING.2.17.4 enforces ADR0143 through both Perl entrypoints and fatal preflight. A required diagnostic counter replaces both undef bypasses without enabling one-depth recursion; complete fallback recheck and exact debit precede policy settlement. Frozen 39 controls move 25 RED/14 healthy to GREEN; unchanged legacy143, original11 native rows, preflight2/one-depth3 target oracle and syntax pass. Other ports and executable/carrier/canonical adoption remain pending; next Rust2.17.5.

## 2026-11-24 — enforce hard staged diagnostic byte limits in Dart

DART-STARTUP-READING.2.17.2 enforces ADR0143 through Dart one-depth and recursive schedulers: one invocation budget, exact record debit, complete fallback recheck and fixed61-byte terminal error when neither fits. Frozen39 new/19 legacy tests move26 RED/32 controls to58 GREEN; direct call-counter19, original11 native rows, fatal analysis and format pass. Other ports and executable/carrier/canonical adoption remain pending; next Perl2.17.4.

## 2026-11-24 — settle the staged diagnostic hard-cap repair contract

DART-STARTUP-READING.2.17.1.2 settles the selected hard-cap repair target: logical records charged once, complete fallback rechecked, and terminal code/phase error capped separately at128 JSON bytes. No runtime, machine artifact or admission changes. Perl preflight2/one-depth3 controls reproduce four violations and one fitting control; source92 and target examples govern focused validation. Next Dart2.17.2, then Perl2.17.4/Rust2.17.5 and the existing Julia2.14/Lua2.26 owners; executable/canonical adoption follows the feature repairs.

## 2026-11-24 — separate semantic action call sources from matcher text

Dart semantic source2.20.1 excludes the exact parsed same-line matcher literal and its preceding declaration from typed action call lookup and fails closed on a mismatched literal. Original17 pass after12 RED/5 controls; four inline controls catch and verify a pre-landing guard correction. Expanded21/call/query yield31 selected, with fatal analysis/format. Original9 public/typed/runtime rows differ only in two corrected call/binding references: bytes44–51 become70–81. Array traversal and broader2.20.2 remain deferred; next2.17.1.2 adopts the director-selected hard diagnostic cap.

## 2026-11-24 — validate original staged provenance field types

DART-STARTUP-READING.2.19.1 captures source_id/provenance values once and validates their original string types before constructing typed positions. Safe diagnostic labels remain separate; valid literal placeholder strings and every ordered-derived segment retain their semantics. Original17 records/source maps/origin are unchanged; independent neutral mismatches move6→0. Unchanged26 pass after14 RED/12 controls; staged19/call19 yield64 selected, with fatal analysis/format. Broader2.19.2 remains deferred; next product2.20.1 fixes semantic source correlation.

## 2026-11-24 — reject exhausted staged calls before incrementing

DART-STARTUP-READING.2.18.1 checks seeded call authority before incrementing or spending dispatch work. The attempted-call diagnostic saturates at the signed maximum; ordinary next-count errors remain unchanged. Original four plus sibling/depth/exceeded/adjacent-work/ordering controls pass19 after6 RED/13 controls; existing19 produce38 selected, with fatal analysis/format PASS. Byte policy is unchanged and its actual659739 audit capture is frozen historically. Near-limit carrier2.18.2 remains deferred; next independent product2.19.1 validates provenance field types.

## 2026-11-24 — audit shared staged diagnostic byte limits

DART-STARTUP-READING.2.17.1.1 retains11 authored cases across Perl/Rust/Dart/Julia/both Lua hosts:66 observations and42 independently rejected byte-cap controls. Original seven, entry narrowing, copies, all failure policies and lineage are explicit. No runtime or schema changes. The book qualifies the shared gap; Perl/Rust repairs join existing Dart/Julia/Lua owners after decision2.17.1.2. Separate marker-node drift is deferred2.30. Native replay, selected Dart analysis/format and84 source-preservation controls pass.

## 2026-11-24 — preserve literal inline flags in Dart regex classes

DART-STARTUP-READING.2.29.1 routes inline modifier recognition through the existing compound-class-aware token walker, removing the duplicate scanner and obsolete flag predicate. Literal i/m/s and scoped-looking text inside classes retain their bytes and do not set options. Real modifier grammar, global scoped-flag lifting, explicit option merging and public/schema fields remain unchanged.

Unchanged44 tests move26 RED/18 controls to GREEN through public/native/actual JSON routes; named65/lower80/direct8 produce197 selected, with fatal selected analysis/format passing. Perl13 public regex/Get/source cases pass, including12 shared outcomes and the explicit existing scoped-policy contrast. All5 compound probe rows now agree, and original3 adjacent outputs remain byte-identical. Exact input/book and78 closed-field preservation controls retain original contracts/caps. Book/live/roadmap records agree; wider2.29.2/2.28.2/2.16.2 and CI registration remain deferred. Next product2.17.1 reconciles staged diagnostic byte accounting.

## 2026-11-24 — preserve literal text during Dart named-capture normalization

DART-STARTUP-READING.2.28.1 limits Python-style capture translation to executable tokens outside escaped text/classes. A private lexical walk serves named and lower-bound passes with separate unchanged grammars, preserving recognized nested POSIX tokens through their inner close. Literal P survives positive/compound classes and remains excluded by negated classes. Real capture identity, source, options, offsets, tie order and host errors retain controls.

Original56 pass after25 RED/31 controls. Review found a compound POSIX gap before landing: the incomplete normal50234 was safely stopped with actual1 and HEAD unchanged. Three retained extensions produce7 RED/58 controls, then unchanged expanded65 GREEN. Lower80/direct8 yield153 selected; fatal analysis/format, Perl19 regex/Get/value/context/source and exact original16/four-error/book checks pass. The initial Perl Unicode source observer correction remains disclosed. An authored five-row public compound probe confirms named repair and separately owns inline literal loss under next2.29.1; real inline flags remain a control. Book/live/roadmap records agree, closed1.44/.45 narratives retain75 exact preservation controls and unchanged limits. Broader2.28.2/CI registration stays deferred; no fresh emitted/primary or canonical admission is inferred.

## 2026-11-24 — preserve literal regex text during Dart lower-bound normalization

DART-STARTUP-READING.2.16.1 replaces unconditional {,n} replacement with escape/class state and ASCII-digit token scanning. Real lower bounds still normalize; escaped braces and class members retain their authored meaning. Source/capture identity, alternative order, Unicode offsets, options and malformed-pattern error boundaries remain intact. Other normalization policies are unchanged.

Unchanged80 tests pass after29 RED/51 controls; direct matcher8, fatal selected analysis and format also pass. Original6 source inputs are retained exactly, with independent Perl6 regex/Get/source controls. The source observer now checks dependency, slot and recognition map roles rather than a stale global occurrence count. Required adjacent inspection owns a separate literal-P loss under next product2.28; the retained public producer's3 results remain identical. Book examples and canonical/live docs are synchronized. Wider2.16.2 and registration of the new Perl reference producer remain deferred; no fresh emitted/primary or full CI is claimed.

## 2026-11-24 — reject typed input_slice receivers before effects

DART-STARTUP-READING.2.15.3.1 closes the reproduced Dart/Perl receiver defect without adding an overload. Perl returns its existing unsupported-helper marker/undef and unready descriptor; Dart raises its existing unsupported fluent method exception before receiver, operands or preceding chain methods execute. Valid free calls/result chains and raw-Perl concatenation remain compatible. Raw keyword source dependencies stay disclosed even when effects are suppressed.

Final unchanged authored inputs move Perl19 from11 RED/8 controls and Dart17 from6 RED/11 controls to GREEN. Direct selections pass Perl57/Dart84; fatal selected Dart analysis and nonmutating format pass. Perl tests actual Get/source/descriptor, Dart native/actual JSON restoration. Initial observer assumptions and a broad-guard compatibility failure are disclosed canonically. Book examples explain the existing different rejection APIs. All-backend parent/carrier admission2.15.2 and Perl CI registration remain deferred; next product2.16.1 repairs regex normalization. No new fresh emitted execution or full CI is claimed.

## 2026-11-24 — preserve typed diagnostic operands in Perl

DART-STARTUP-READING.2.15.4 adds one typed print/say/print_each bridge before source fallback, reusing existing ControlFlow arity/error/emission constructors. Original argument ASTs, once-only order, block-local returns and print_each binding kinds are retained. Valid printed input_slice/substr operands now compile; affected emitted parsers require regeneration. No AST/generated-format or receiver-overload change is made.

Corrected original18 moves14 RED/4 controls to18 GREEN; expanded21/direct82 pass. Sixteen native positive sources and16 independently loaded modules called twice prove values/effects, Unicode, clipping, cursor stability, nested/outer preflight and typed-source authority. Actual post-repair source confirms outer do materialization; the raw-host-do contrast remains unsupported. The first source-equality observer failure is disclosed in the canonical card. Source/card/book/live records and57 verbatim preservation controls retain original contracts/limits. Receiver2.15.3 is next; broader2.15.2 remains deferred.

## 2026-11-24 — own the deferred parsing-service and AST agenda

PARSER-AUTHORING-APIS.7 preserves the director's DBIQNP discussion and gives lifecycle/results, mixed AST operations, provenance/refinement, operational guarantees and one structured-format workflow bounded deferred owners8-12. The canonical intake and public book separate existing foundations from proposed workflows. No API, AST schema, transport or implementation is adopted. DART2.15.4 remains the next product repair after clean arity2700aaff9.

Only necessary closed1.38 narrative moves verbatim to its existing Dart gap card; the preservation fence extends to54 controls with all original contracts and limits unchanged. Focused documentation checks and normal hooks govern landing; no runtime, performance or broad admission proof is claimed.

## 2026-11-24 — reject malformed input_slice calls before effects

DART-STARTUP-READING.2.15.1 enforces the existing two-positional-argument signature on Dart and Perl. Zero/one/surplus calls and colon-keyword arguments now produce typed helper_arity_mismatch before their operands run. Dart removes its whole-input/suffix fallbacks; Perl replaces raw undefined-helper or compilation fallbacks and rejects the previously tolerated bare leading scope token. Whole input remains input_text(). Valid slicing, count conversion and logical diagnostics retain their contracts.

New Dart18 passes after8 controls/10 failures; Perl17 passes after the corrected7 controls/10 failures. Actual JSON-restored Dart and native Perl Get/source retain Unicode, maximal width, end, result chains and once-only child-rule sink events. Direct selection passes Perl41 and Dart80 plus cursor1, syntax/fatal analysis/format. Printed eager operands and unsupported receiver composition are separately owned2.15.4/.3; broader2.15.2 admission stays deferred. Next product work is the P1 eager-output composition repair after clean landing.

## 2026-11-24 — clip Dart slice widths before adding offsets

DART-STARTUP-READING.2.14.1 shares one private end calculation across array slice, scalar substring and typed input slicing. Accepted widths are clipped to the remaining length before addition, preserving valid suffixes instead of wrapped RangeErrors or typed nulls. Count conversion, optional/null/Boolean substring behavior and the separate statement regex path retain their existing contracts.

Original6+typed8 source identities are exact. New49 tests move from33 passing/16 failing to49 passing on native/actual JSON-restored SpecFile, with direct/receiver, end/empty/Unicode, copy and once-only controls. Direct8/fatal analysis/format and current public Perl14 values/kinds/context/actual source lowerings pass. The exact retained reference recipe regenerates only ignored outputs; book examples bind to passing source inputs. Broader2.14.2 admission remains deferred under22/24; arity2.15.1 is next, with no whole-input overload granted.

## 2026-11-23 — apply scalar order across Dart lexical helpers

DART-STARTUP-READING.2.13.2 imports the existing scalar comparator at eight runtime seams: Array sorted scalar text, Hash sorted key/value views, six string relations and four Hash callback loops. Frozen53 now pass through native/actual JSON-restored SpecFile, fixing31 intake ordering failures. Copies, lexical numeric conversion, equality, prefixes, distinct Unicode spellings, callback scopes/effects and final bang rebinding retain their existing behavior.

New ordinary54 tests move from23 passing/31 failing to54 passing. The unchanged reviewer and actual source/oracle RED controls, direct54, fatal analysis/format and rendered book pass. Frozen4 input hashes remain unchanged. Closed1.35 narratives are preserved verbatim in their existing selector card, with45 controls and original contracts/limits retained. Wider carrier/canonical2.13.3 stays deferred under22/24 while product2.14.1 proceeds; qualified Perl source2.13.4 is unchanged. Generated outputs remain ignored/local.

## 2026-11-23 — freeze Dart scalar lexical ordering expectations

DART-STARTUP-READING.2.13.1 authors53 lexical inputs with the exact original8 identities. Native/actual JSON-restored SpecFile reproduces31 ordering failures with22 controls, including four Hash callback traversal paths. The eight-seam inventory separates scalar helpers/key views/callback loops from numeric median and independently governed MCP bytes. Unicode scalar order, prefixes, equality, distinct composed/decomposed text, lexical numeric conversion, copies and once-only effects are frozen before runtime2.13.2.

The independent reviewer validates actual typed intake values and changed source/oracle RED controls. Public Perl43 values/source lowerings agree;42 have clean producer output. One noncharacter source emits strict-Unicode traces despite returning its lexical value. The observer captures rather than hides those traces; the first non-JSON peer epoch is uncredited. Direct Encode/SourceLocation six controls establish its separate source/diagnostic owner2.13.4, deferred under24. Direct45, fatal analysis/format, book and source-preservation/history checks pass. Runtime, neutral schema, generated format and CI remain unchanged; generated observations stay ignored/local.

## 2026-11-23 — preserve Dart finite numeric arithmetic and text

DART-STARTUP-READING.2.12.2 implements the unchanged61-case contract. Integer folds/sums use exact private intermediates before bounded projection, exact integral division remains integer, and abs/round/modulo/range/mean/median avoid wrap or saturation. Finite whole doubles convert only within [-2^63,2^63); scalar text retains wide magnitude and strips only redundant terminal .0. Public results remain int/double/null; count/index conversion and mixed comparison policy are unchanged.

New ordinary64 tests move from30 passing/34 failing to64 passing. The independent61-case/native/JSON-round-tripped reviewer and actual source/oracle RED controls pass, as do neutral1/direct26, fatal analysis/format and rendered numeric book. Frozen fixture/probe/reviewer hashes are unchanged. Three closed1.34 fields retain exact source bytes in their existing card;42 preservation controls and original contracts/limits pass. Generated logs remain ignored/local. Wider carrier/canonical admission2.12.3 is deferred under22/24 while product2.13 proceeds; no full verification claim is made.

## 2026-11-23 — freeze Dart finite numeric boundary expectations

DART-STARTUP-READING.2.12.1 retains the exact original11 and authors61 total cases with value/kind/sign/zero/text expectations. Native and JSON-round-tripped SpecFile routes reproduce32 corruptions with29 controls; the original six failures/five agreements remain. Added coverage exposes integer remainder511/-512 instead of1 and max-int average/even-median-1. The conversion/arithmetic inventory follows actual numeric, text, key, diagnostic and index callers, distinguishing execution from source-only inventory. Runtime code is unchanged;2.12.2 implements next and2.12.3 owns wider carrier/public admission.

Public Perl13 prove the original11 finite values plus two qualified comparisons and exact actual source lowerings, without context errors. Both Perl/Dart retain mixed max-int/upper-double eq1/lt0; the initial mathematical0/1 draft was not reference-reconciled and receives no normative credit. Deferred2.12.4 owns the pending precision/coercion decision. Scientific/full-decimal text policy remains separate. The corrected observer retains current accepted-null provenance; Perl comparison coerces a copy so recorded text stays String.

The independent reviewer validates all61 observations and original source identity, then actual source/oracle mutations fail a healthy42 control. Fatal analysis/format, neutral1/direct26 and rendered numeric book pass. Exact closed1.33 fields move verbatim to their canonical card;39 preservation/corruption controls retain all original contracts/limits. Generated outputs remain ignored/local; no proof payload is tracked. Constructor0a9cfa1e7 is confirmed clean with exact landed39-path identity, promoted canonical receipt, normal11 and brief0. A stale overview callback paragraph is logged under its already-deferred2.10 closeout, without activating it.

## 2026-11-23 — register Dart constructor carrier and source regression

DART-STARTUP-READING.2.11.3 retains the unchanged29/original9 and4 boundary inputs. Five admission groups pass: actual probe population/native/SpecFile values,8 corrupt-result controls,2 changed-source/oracle inputs, validated native/restored plans twice, and29 fresh analyzed emitted modules with two calls each. A different actual emitted body with the same logical identity fails the original oracle; restoring it passes again. Ordinary discovery and explicit canonical CI require/run the authored probe, fixture and consumer.

Generated callers use relative dependencies and ignored repository-volume storage; only source recipes/concise outcomes are retained. An actual forced ignored addition rejects in a private index/object store while authored source passes and the real index stays unchanged. Exact staged canonical receipt with the complete serial Dart gate/CLI/corpus governs public closeout. Broader FUTURE5 caveats and other-backend admission remain separate. Book/canonical facts are updated; exact closed1.32 narratives retain36 source/corruption controls under unchanged contracts/limits. Next product2.12.1 resolves numeric corruption expectations.

Canonical attempt92786 stopped before backend/Dart/CLI/corpus because the storage inventory omitted three existing mixed-control Perl temporary owners. This leaf adds only those entries: exact38-file census, four-population rejection controls and real Perl allocation/trace/CLI cleanup pass. The failed log remains separate; a new exact canonical retry is required. Broad Perl2.9.2 closeout stays deferred.

Retry30661 passes that boundary, then reaches stale historical source guards. Exact committed parser/runtime successors and candidate CI/owner views now preserve all prior images, inputs and controls. Focused source checks pass with eleven new constructor/four runtime denials. Isolated62367 exits0 with original134 inputs/84,613,241 bytes,22 recovery controls,714 governance denials and zero healthy forbidden reads/writes. This is historical integrity; whole canonical/Dart admission still requires a new exact staged run. Details: docs/knowledge/three-objective-language-readiness.md.

Retry32723 passes the exact Dart hash5 stage and original isolated recovery, then exposes stale native diagnostic coordinates in three consumers and the pipeline matcher. Minimum test-helper repair retains complete original observations and unchanged production. Four focused fixtures pass4202 assertions. Three exact warm/cold historical regenerations match their original local payloads before verified untracking; recipes/ignore rules retain regeneration and local copies. No broader cleanup or canonical success is inferred; fresh exact CI remains required. Details: docs/knowledge/dart-hash-splice-pairing-gap.md.

## 2026-11-23 — preserve Dart hash splice tokens and authored order

DART-STARTUP-READING.2.11.2 evaluates/copies each argument contribution and expands explicit splice tokens before Hash pairing, removing the late map merge. Canonical one-source flat_array and zero-extra receiver splices join existing flat/flat_hash roles; existing variadic Hash-value behavior remains compatible under separately owned arity policy. Ordinary containers remain nested, later duplicates win, and earlier source snapshots/nested isolation are retained.

Unchanged29 expectations pass on native/SpecFile from20 baseline mismatches/9 controls; same33 rows and selector compile rejection are retained. Six selected Array/Hash/binding regressions, fatal selected analysis and format pass. Expanded odd tokens now retain only the paired prefix, a Dart observation rather than portable policy. Full generated/emitted/carrier/public admission stays2.11.3-owned. Worked book examples and canonical facts are synchronized; exact closed1.31 narratives preserve33 source/corruption controls under unchanged task contracts/limits.

## 2026-11-23 — freeze Dart hash-constructor splice expectations

DART-STARTUP-READING.2.11.1 retains the nine original bodies/carrier and adds twenty independent constructor expectations plus four qualified boundaries. Explicit direct/receiver splice values expand before pairing; ordinary aggregates stay nested, later duplicates win, and ordered effects/source snapshots/deep isolation are retained. Broader odd-arity/map-list policy remains separately owned; no new Dart harray builtin is granted. Runtime code is unchanged and implementation2.11.2 remains next.

Current Dart native/SpecFile baseline has20 mismatches/9 matching outputs with valid diagnostics/match/cursor controls. Current Perl instead passes all nine original values and emitted return-payload checks: the existing1.1.6 generic-flat repair explains the change from September. An initial whole-body inclusion observer failed because Get instruments assignment presence; the corrected return-granularity observer passes9, preserving the original uncredited epoch. Authored probes/fixture, selected fatal analysis and Perl syntax pass; no fresh emitted/full admission or old-revision replay is claimed. Exact closed1.30 narratives retain30 source/corruption controls under unchanged contracts/limits.

## 2026-11-23 — reconcile all original Perl mixed-control sources

DART-STARTUP-READING.2.9.3.3 retains ordered original33 identities, all32 supported values and the original function-statement source/value with deterministic MVP metadata. The expanded integration repeats73 positives natively/fresh twice. Three focused files pass183 checks, including two guard/error/recovery sources and all eight exact book fences. Native inner-eval and emitted structured error boundaries retain their contracts; an initial116/117 result reflected six incorrect instrument assertions, not product RED. Production/fixture bytes are unchanged; direct1754 stays dated2f0e16c639 proof.

Current task/pointer/status wording corrects earlier repeat shorthand: the smaller22/34-source producers run once natively and twice fresh. Exact closed1.29 narratives route verbatim under unchanged contracts/limits with27 preservation controls. Canonical2.9.2/formal ancestor closeout and secondary work stay deferred; next product contract is2.11.1. Generated output remains ignored.
