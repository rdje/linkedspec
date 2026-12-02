# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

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

## 2026-12-01 — validate Lua native function payload versions

The native registry validates a supplied payload before parsing the
body. Existing omitted payloads still dispatch. The hand-built registry
fixture now uses the same payload version as the function grammar.
Both Lua hosts preserve the caller's payload and body on rejection.

## 2026-12-01 — validate Lua function-body parse-job versions

Projection checks job versions before codeblock normalization writes
to supplied nodes. The native registry checks reconstructed function-body
jobs before resolving the body parser. Both hosts exercise four routes,
three declaration forms and preserved caller values.

## 2026-12-01 — validate Lua staged function payload versions

All three bundled function declaration shapes emit staged payload
version one. The shell checks it before codeblock normalization can
modify the supplied payload. Separate reproduced gaps in job version
validation and direct native payload dispatch are owned by .2.31.4/.5.

## 2026-12-01 — preserve JSON null in Lua staged markers

The marker walk recognizes the established JSON null sentinel before
classifying tables. The copier keeps the same sentinel while detaching
containers. Both Lua hosts pass direct and nested null, cycles, live
data, one-node accounting and the existing staged consumer.

## 2026-12-01 — reject Lua staged marker cycles

Marker live-key validation tracks active tables before visiting members.
Leaving a completed table allows a later acyclic reference to the same
table. The guarded regression records the two old instruction-limit
failures and the repeated paths on both hosts.

## 2026-12-01 — reject malformed Lua staged arrays

The shared staged classifier checks all tagged array keys. Registry
freezing and seed construction validate the original shape before any
copy can affect the outcome. The standalone source-image test had
compared the pre-seed Lua sources to working files. The check now
compares the two archived inputs to their exact committed revisions
and retains the separate current-source and mutation checks.

## 2026-12-01 — reject non-finite Lua edge selector metadata

Both edge target types share one selector check at construction and
projection. The JSON reader normalizes null and reuses construction.
This keeps serializability checks close to the source of the invalid
field. The regression exercises all three routes on both hosts.

## 2026-12-01 — clean completed mdBook renders

Five same-volume ignored renders had known producers and tracked source.
`bash tools/run_mdbook_local.sh` regenerates the book. The current render
remains available. The Rust census found incremental build data and no stray
logs in the inspected target directories.

## 2026-12-01 — reject non-finite Lua AST payload numbers

The typed copier now checks numeric finiteness before retaining a scalar.
Both Lua hosts reproduce 36 silent acceptances before the fix across native,
reconstructed and projected function fields. Finite fractions, exact available
integers, false and null pass. A separate authored-selector path bypasses the
copier and reaches encoding with non-finite values. It has repair owner .2.23.4.

## 2026-12-01 — reject malformed Lua typed AST arrays

Both Lua hosts reproduce twelve silent acceptances across function payload and
body AST construction and reconstruction, plus reconstructed params and rules.
The existing dense-list check now runs before any member copy. Tests retain
caller data, dense false/null order, detached shared values and cycle errors.
Finite payload validation remains under .2.23.2.

## 2026-12-01 — validate supplied Lua AST fields

The two selector constructors and four optional list fields now default only
nil. Supplied values go through the existing string and dense-node-list
validators. The focused matrix reproduces six Boolean omissions before the
repair on each host and compares valid native and reconstructed fields,
caller list copying, and retained type errors.

## 2026-12-01 — keep non-finite Lua offsets out of diagnostics

Lua's integer predicate now excludes both infinities before range checks.
The adapter preserves its nil result for those offsets and still validates
its ordinary context. The same focused checks exercise Unicode end positions
and serialize finite scalar and byte errors. The adjacent book status now also
reflects the committed generated-plan contract repair.

## 2026-12-01 — reject false Lua generated-plan contract values

Lua passes the fourth plan-validator argument to the existing contract checker
after defaulting nil. Generated execution and emitted plan checks omit this
argument. Fresh modules validate the embedded contract before rebuilding their
payload. The historical source check admits this narrow emitter revision after
the committed AND family repair. Independent execution proof remains .2.20.2.

## 2026-11-30 — gate shared entry selection explanations

One authored fixture drives the public cases on all native runtimes. The
neutral checker derives each selected header and response independently.
Exact text responses bind the registered source digest. None responses preserve
the decision facts and redact source data. Unknown selection remains failed
at both ceilings. The six-runtime matrix runs the extension beside the original
twenty cases. The historical source-image gate pins the canonical driver, so
canonical verification enables its existing `LINKEDSPEC_RUN_SEMANTIC_MATRIX=1`
switch. Independent Lua and Julia carrier proofs retain their owners.

The historical replay controls also reproduced drift at the clean activation.
The exact successor views cover the artifact guard, its test, and the Dart
matcher from 7186055aa, two Lua interpreter and compiled-spec fixes from
4f309638d and 00cac4c3b, and the Perl compiler fix from 487f2c868. The earlier
proof inputs come from Git. Source controls reject unreviewed successor bytes.

Canonical Lua also reproduced a generated family regression after child matcher
resolution. Classify AND by authored slots plus a separate cross-rule action.
An inline action already owns a slot. The exact emitter image preserves earlier
audit inputs, and the active Lua family matrix covers both shapes. The main Lua
suite exercises the written target for corpus endpoints, compiled edges, cursor
traces, and active child reuse. Local marker traces use a selected self slot.

## 2026-11-30 — explain every successful Julia entry selection

Julia entry evidence now comes from the compiled selection regardless of rule or function count. The new list and explain matrix confirms seven omitted success shapes at text and none before the change. After the repair, the complete grouped suites pass 1,643 focused assertions, including all twenty frozen responses. Shared query admission and independent carrier proof retain their owners.

## 2026-11-30 — explain every successful Dart entry selection

The Dart static projector now uses the selected entry without checking rule or function counts. The full fixture expectations adapt the authored graph entry rows. The isolation test validates exact entry fact pointers under `output_fact.path` and still rejects host path keys. Public typed and neutral queries explain all ten successful shapes at both ceilings while preserving failure and all twenty digests.

## 2026-11-30 — explain every successful Rust entry selection

The Rust static projector now uses the compiled selection and header regardless of rule or function count. The public matrix reproduces fourteen omissions before the fix. Complete static comparisons retain the neutral order with exactly the authored entry rows added. Seven query tests, nine static tests and the composed admission pass with the twenty existing digests intact.

## 2026-11-30 — explain every successful Perl entry selection

Perl semantic projection uses the resolver result already captured during descriptor construction. It maps the three native bases to the neutral facts and gives each selected rule its decision and two steps. The regression fails on seven shapes at both source ceilings before the repair. Tests adapt the authored graph example to each selected rule and compare the full fixture. All twenty frozen responses remain exact.

## 2026-11-30 — report unknown Perl semantic selectors

The Perl compiler determines entry selection before returning a descriptor. Ordinary Get reports an unknown selector at invocation. A private result slot lets SemanticIndex capture the same outcome during descriptor construction and project the failure at `select_entry_rule`, with declared headers preserved and the diagnostic message redacted at `none`. The public regression detects the old success snapshot at both ceilings. General dependency-failure diagnostics stay under startup .23.

## 2026-11-30 — explain every successful Lua entry selection

The Lua projector now uses the compiled selection and its authored header without additional rule or function counts. The new public check fails on seven shapes before the change at both text and none. Full call, runtime and privacy fixtures combine the existing authored graph entry rows with each selected header and canonical order. Both Lua hosts pass the direct suites, the twenty frozen response digests and the rendered book example. Counterpart implementation stays .2.19.4-owned and independent Lua carrier proof stays .2.19.3-owned.

## 2026-11-30 — bound Lua entry explanation coverage

Both Lua hosts retain successful selectors while omitting explanation for seven of ten compiled shapes under text and none. Four full fixture projections would add precisely three records and two relations. The neutral evaluator preserves all twenty frozen outputs and hashes with those records present. The native repair can retain complete fixtures with explicit added expectations and no fixture reblessing. .2.19.2 owns implementation and .2.19.4 coordinates the peer gates.

## 2026-11-30 — retain bare edges in the self-hosted grammar

The authored regexes distinguish line-start and inline matches. The paragraph guard limits inline ownership to the first member and names the emitted fields to avoid optional capture shifts. The portable comparison keeps readiness at 1.0000. Dart fixes four cursor-escape failures through its existing bounded structural matcher. All six runtime legs pass the four comparison fixtures. The generator writes ignored data and four Git links retain the inputs. The staged artifact guard rejects restored copies or a different link target.

## 2026-11-30 — preserve Perl bare edges after rule headers

Normal Get still consumes the hardcoded bootstrap result, so reusing its existing bare member handlers is required to restore production dispatch. A narrow consume match runs at the post-header cursor with lifecycle precedence. The fixed control keeps native line and selector provenance without changing source bytes. The clean preimage fails 19 checks. Current Perl execution passes 87, descriptor/lifecycle pass 38, and the mdBook examples agree across Perl and both Lua hosts. Direct spec.spec diagnostics still omit header-rest bare members and have repair owner .57.6.2.

## 2026-11-30 — admit Perl indexed bare action bodies

Perl paragraph validation now recognizes the compact indexed prefix on a physical body line. RuleIR rejects any retained bare blind selector before lowering and reports its authored name or numeric index. The separate preimages fail 20 and six assertions, and the focused execution and descriptor/lifecycle suites pass. Bootstrap gives header-rest twins no edge, so .57.6 owns that remaining parser defect. The book now states both outcomes.

## 2026-11-30 — honor explicit Lua action target slots

Lua resolves matchers from authored target slots and retains a separate parent ordinal for source correlation. Cross-rule, reversed and repeated AND dependencies execute in written order, while increasing local actions retain the structural sequence. The 48-input Perl comparison distinguishes 35 preimage value failures. Both hosts pass direct-dependent tests and the book. Independent carrier proof stays with .2.18.2. Perl compact indexed bare actions fail early validation and have repair owner SESSION-STARTUP-READING.57.5.

## 2026-11-30 — preserve authored Lua call and binding source

The projector skips parsed matcher byte ranges and uses the action parser's regex decision. Both hosts reproduce 22 exact source failures before the fix and pass grouped, spaced, nested and literal controls after it. The nested fixture uses a supported trailing spec comment. Focused call, staged/generated, graph and book checks pass. The four retained self-edge runtime cases return x before and after the fix. Independent carrier proof remains under .2.17.2.

## 2026-11-30 — resolve Lua indexed regex relations

The projector maps compiled selectors to retained slot IDs before emitting relations. Both hosts reproduce ten preimage failures covering the wrong duplicate, missing target and unprojected parent. Both hosts pass focused static and public query checks, runtime projection and the book example. Exact compiled and native runtime observations match the preimage.

## 2026-11-30 — retain same-line Lua regex slots

The parser records private token ranges and the projector uses compiled parent ownership for same-line occurrences. The token ends at the consumed slash, including when a named sibling starts immediately afterward. Both Lua hosts pass exact excerpts, named Unicode, inline, staged and action-decoy controls, plus the book example. Parsed rows, compiled rows and runtime values match the six-case baseline. Public queries reproduce a wrong indexed relation target both before and after this slice. .2.16.4 owns that repair.

## 2026-11-30 — correlate mixed Lua regex slots

The projector checks each retained slot against its compiled ordinal, line, name and pattern. Both Lua hosts pass the static graph, query and book checks and reject an altered slot name. The observed parsed rows, compiler rows and runtime values match the baseline. Same-line omission is confirmed and queued under .2.16.3.

## 2026-11-30 — keep false in rejected Lua query evidence

The protected evidence copy now branches on success before returning its value. Two focused assertions reproduce the old false loss on each host. The query kernel passes on both hosts with cyclic and nonportable fallback controls. The book example verifies both serialized false fields and zero cost. Independent transport proof remains under .2.15.2.

## 2026-11-30 — clean consumed test copies

The six `book*.spec` copies match fenced examples in the mdBook's values, containers and flow helpers chapter. Recover the seventh file with `git show 9efaa358f:perl/LinkedSpec/Numeric.pm`. All seven local copies were ignored, single-link files on the repository volume with no tracked references. The residue check passed. Rust release is absent, debug dependencies have no matching logs or binaries, and all 279 incremental cache files were retained.

## 2026-11-30 — preserve typed null in Lua diagnostics

Both Lua semantic diagnostic copiers now recognize the null sentinel before copying tables. Each preimage fails four assertions in the isolated outcome and index checks. The focused compilation and source foundation suites, detached field checks and book example pass on both hosts. Independent projection and producer proof remains under .2.14.2.

## 2026-11-30 — clip wide Lua input slices

PUC Lua 5.4.8 returned null for a maximum integer width at positions 1, 3, 4 and 7 because the typed adapter added the width before clipping. Limit the width to the remaining scalar length before adding it. Both Lua hosts pass selected native, plan and fresh-source input-cursor checks, the typed-location suite and the book example. Independent carrier proof stays under .2.13.4.

## 2026-11-30 — preserve wide Perl remainders

The floor of a floating quotient lost low bits for wide whole inputs. Perl now uses native divisor-signed modulo when both operands fit and core Math::BigInt on the exact represented operands otherwise. Local rounding settings keep the operation exact. The isolated preimage fails seven assertions. The selected scalar and receiver controls, neutral contract, independent 19-case integer oracle and book example pass.

## 2026-11-30 — preserve Perl rounding at half boundaries

Perl now separates the whole part and fraction before testing the half threshold. The final authored Get example reproduces the old near-half and large-integer failures with the exact original module preloaded in an isolated process. The first example used a direct default E block and reproduced the existing omission owned by SESSION-STARTUP-READING.27. The corrected example uses an explicit action edge and passes, along with the direct and receiver regressions.

## 2026-11-30 — preserve Lua quotients and divisor-signed remainders

The prior floor-of-floating-quotient formula could lose low bits or wrap before the remainder was derived. Native signed integer modulo, exact decimal-chunk division for lossy mixed cases, and sign-adjusted fmod preserve both Lua hosts' represented operands. Large exact PUC quotients use the same decimal division. Independent exact controls and both book runs pass. Lua carrier proof is separate. The confirmed Perl rounding and remainder defects are next.

## 2026-11-30 — preserve Lua products across signed boundaries

Products near the signed limit use the existing decimal chunks with one final projection for all-integer inputs. The minimum signed integer remains exact when a later sign brings the result into range. Both hosts preserve a validated zero even after factors whose product would exceed binary64. Public regressions, the independent exact-integer cases, neutral contract and book example pass. Quotient and remainder remain separately owned.

## 2026-11-30 — preserve Lua sums and means across signed boundaries

Native additions that fit stay on the existing path. All-integer overflow falls back to exact decimal chunks and a single projection. Mean and even median divide the exact sum before conversion, preserving cancellation, maximum integer and nearby fractional decisions. Both hosts pass the public RED/GREEN and book examples. Independently derived exact integer and rational boundary cases pass on PUC Lua. Product and quotient/remainder implementation remain separately owned.

## 2026-11-30 — preserve Lua absolute value and rounding

The PUC absolute-value helper now promotes only the minimum integer when its positive magnitude needs a float. `math.modf` preserves held integers and prevents a fraction just below half from crossing the tie before rounding. Both hosts reproduce the old output and pass with the fix. Separate Lua leaves own sums, products and quotient/remainder. Fresh Perl Get reproduces the near-half and wide remainder defects now scheduled under .2.13.5.

## 2026-11-30 — reject non-finite Lua recognition positions

Lua's integer check accepted infinities through `math.floor`. The fixture progress adapter also defaulted `NaN` to zero. The repair rejects non-finite numbers before frame construction, mark writes and either progress path. Both hosts pass the private transaction tests, live repetition and the neutral contract. The current adapter census and focused scope are in the recognition Knowledge card. Independent carrier proof remains .2.12.2-owned.

## 2026-11-30 — preserve represented Lua integers in JSON

The PUC Lua 5.4.8 encoder rounded four exact signed values in the nested regression through floating formatting. Integer formatting now preserves all five decimals and their represented identity through a JSON round trip and direct MCP clone. LuaJIT passes before and after. Existing float, Unicode, null and strict failures pass, along with the extracted book example. Prior canonical group counts are dated to f39cdfbc4. Independent tool response and stored-carrier replay remains .2.11.2-owned.

## 2026-11-29 — preserve false child push values

The Lua child push path used `and/or` to select whole or indexed values. False reached scalar indexing and became null. Both supported hosts reproduce `[[null],[null],false]` and now return `[[false],[false],false]`. Five directly related groups and 26 unchanged replay controls also pass per host. Independent carrier and effect replay remains .2.10.2-owned.

## 2026-11-29 — validate invocation active names

The Lua registry default previously consumed false before checking list shape. Both hosts reproduce that acceptance and now pass four selected frame and interpreter groups plus the exact book example. Omitted or empty lists, detached ordered paths and recursion diagnostics remain supported. Independent replay stays .2.8.28-owned.

## 2026-11-29 — validate Lua prefix positions and regenerate the classifier

Offline regeneration reproduced the tracked classifier byte for byte at activation. The repaired Lua module differs only in the nil-only default. Both hosts pass the classifier and native route tests after build regeneration from an absent path. The index guards the output and its atomic publication scratch. The retry fixes register the retirement probe, preserve the diagnostic source images and copy the matching generator into the relocated fixture. The full Lua gate also exposed the quoted receiver regression for unsupported method prefixes. The fix preserves the fluent fallback and the typed literal errors. Other generated Unicode outputs remain under the deferred artifact audit.

## 2026-11-29 — validate the optional Lua function parser

The automatic node parser selects the bundled parser only for nil. Both routes return the existing typed API error for wrong types. Cold probes show zero lookup after rejection and one miss followed by a hit on omitted arguments. Both Lua hosts pass four selected groups and the book example. Independent verification remains .2.8.24-owned.

## 2026-11-29 — validate Lua function frontend option tables

Six nil-only defaults cover nine parser, projection, shell, registry and invocation APIs. The previous false acceptance is reproduced on both hosts. The fix preserves exact typed errors for all four invalid input kinds, omitted and empty controls, the bundled parser cache and caller trace and source ID. Six selected package groups and the book example pass per host. Independent proof remains .2.8.22-owned.

## 2026-11-29 — validate Lua trace options and fields

Trace constructors now forward explicit false values to the existing validators. Both hosts reproduce the old file reset caused by an invalid options value and now preserve its bytes. Eight exact typed errors, intentional quiet reset, the selected controls/sinks/native trace groups and the book example pass per host. Independent proof remains .2.8.20-owned.

## 2026-11-29 — validate Lua staged registry option tables

The registry's shared trace-options reader now defaults only nil. Both Lua hosts reproduce the previous acceptance and pass the exact error and unchanged option controls, the three selected package groups, staged931 and the book example. Independent alias verification remains .2.8.18-owned.

## 2026-11-29 — validate Lua staged initial call counts

The authority constructor now defaults only nil. False reaches the existing `staged_registry_snapshot_invalid` preparation diagnostic for `total_calls`. Exact cumulative counts for omitted, zero and positive seeds and the exhausted callback check pass in the 931-assertion staged suite on each host. Independent seed carriers remain .2.8.16-owned.

## 2026-11-29 — validate Lua spec validator option tables

The validator now sends a supplied false option argument through its existing table check. The focused package groups reproduce the old acceptance and now verify the exact typed error. Omitted and empty options, explicit non-strict behavior, field errors, caller trace and native loading pass per host. Independent proof remains .2.8.14-owned.

## 2026-11-29 — validate Lua parser and loaded engine options

The parser and loaded engine owners default only nil. The native pipeline test sees three false acceptances before the change and the established parser or loader error afterward. Named and exact-path fixture paths, source IDs, wrapped failures and the shared caller-owned trace emitter pass on both supported hosts. Independent caller proof remains .2.8.12-owned.

## 2026-11-29 — validate Lua generated execution options

The generated options copy and execution-failure constructor substitute `{}` only for nil. Emitted source already forwards options through the public execution APIs. Both hosts reproduce the five old false acceptances and now return the exact table errors. The generated module group, diagnostics119 and generated cursor222 pass per host. Independent route proof remains .2.8.10-owned.

## 2026-11-29 — validate Lua MCP constructor option tables

Both Lua constructors now default only a nil table. Four preimage acceptances across the module and facade become their exact table diagnostics. The 289-assertion decoded suite also checks valid protected values, false fields and existing registry and stdio argument validation. Independent caller proof remains .2.8.8-owned. The scoped census assigns the two private fixture bounds to .2.8.29 after product fixes.

## 2026-11-29 — reject false Lua matching defaults

Matching and register cursor defaults now apply only to nil. Register construction also rejects a false options table. Six old false acceptances reproduce per host and become exact typed errors. Choice and required-slot behavior, Unicode, zero-width presence, clamping, capture clearing and child register identity pass. The package matching groups and duplicate-slot112 pass per host. Independent proof remains .2.8.6-owned.

## 2026-11-29 — clean consumed Lua test extracts

The five `.linkedspec-data/lua-*-package-selection.lua` files each match a selection of `lua/test/run.lua` from the owning commit. Reconstruct the common first 44 lines, selected groups and final four lines using `git show <commit>:lua/test/run.lua`. `2c7420785` and `1bd00a100` select the ten ActionIR groups up to registered-function resolution. `f6b86aa1c` adds the uniform-binding helpers and the inline value and statement switch groups. `bd6438db2` selects those helpers and the attached while group. `51da43ac9` uses the full prelude before the first test and the two trace groups. Each file is ignored, single-link and on the repository volume. The files have no tracked references and all five are verified absent. The Rust release directory is absent, debug dependency files contain no `.bin` or `.log`, and the existing 279 incremental cache files are preserved.

## 2026-11-28 — reject false Lua runtime option tables

Engine construction, parse and traced parse substitute defaults only for nil. Execute aliases inherit the same checks. Both runtimes reproduce the five old false acceptances and now return their exact typed table errors. Removed cursor diagnostics, caller option identity, enabled and disabled trace, and the 119 diagnostic sink assertions pass per host. Independent adapter proof remains .2.8.4-owned.

## 2026-11-28 — reject false Lua iteration limits

The constructor now defaults only a nil limit. The complete existing while group reaches the new regression and fails solely on false with the old source. Both hosts now reject the eight supplied invalid controls, retain 10,000 on omission and preserve positive counts, loop cutoffs and all 108 focused cursor assertions. Independent option forwarding stays .2.8.2-owned.

## 2026-11-28 — retain Lua attached switch body diagnostics

Static traversal now prefers the retained body after resolving the switch arguments. The source-ordered traversal reports unknown calls outside branches and in earlier default bodies. Projections remain the fallback for bodyless caller nodes. PUC 5.4.8 and LuaJIT pass the exact Unicode spans, twelve selected package groups and malformed runtime cases with an `exit_now` subject sentinel. Runtime execution retains its existing structural validation. Independent carriers remain .2.7.2-owned.

## 2026-11-28 — reject incomplete Lua harray members

The brace classifier retains the first pairless member during classification. When the other members form pairs it reports `harray_member_missing_separator` at the authored span. The historical four omissions and three nested and Unicode rows fail correctly on each host. The native compiler rejects the incomplete source. The valid twin quotes its fixed field names and returns the complete nested value. The package literal group, Hash510, and scoped `with` checks pass on each host. Independent carriers remain .2.6.2-owned.

## 2026-11-28 — enforce complete Lua ActionIR string literals

String recognition stops at the first unescaped matching delimiter and reports the exact trailing source. The action scanner retains the opening quote to identify nested unterminated values. Eight old malformed acceptances and two generic raw outcomes become exact typed errors per host. The native compiler rejects adjacent arguments and evaluates explicit `cat("é", "b")` as `"éb"`. Existing package, fluent, multiline and receiver mutation groups pass per host. Independent carriers and the exact historical parser transition remain under .2.5.2.

## 2026-11-28 — fix the executable Lua diagnostic sink example

The old example reused a return-only rule and saw zero events on both supported hosts. The example now constructs a child that calls `say("diagnostic")` before returning `"child"`. Both parses return that value. The sink receives one `RuntimeDiagnosticOutputEvent` with the exact rule label, helper name and newline-terminated message. The exact snippet and the 119-assertion diagnostic contract pass on each host. Independent committed-example verification remains under .2.4.2.

## 2026-11-27 — verify declared Lua runtime conformance

The controlled PUC 5.4.8 and LuaJIT 2.1.1788460057 pairs pass the native and generated observations and all 269 package groups. PUC 5.5.1 nil-error observations retain their earlier scope. The historical audit follows the exact parent, commit and digest of `2614029b` before recovering its original parser image. Both corruption controls still reject. Carrier and shared parity retain separate verification owners.

## 2026-11-27 — clean duplicate local Lua logs

Compare ignored same-volume regular single-link `lua-minimum-guard`, `lua-native-regex-book` and `lua-tree-reduce` stdout pairs in `.linkedspec-data`. Remove the three `-luajit.log` copies after byte and SHA-256 checks, verify absence and retain the identical `-puc.log` bytes. Both supported-host results and their regeneration routes remain recorded in the task and fact cards. The Rust census finds 279 incremental `.bin` cache files, no matching entries in `debug/deps` and no `release` directory. Keep those caches. The cleanup changes no user-visible behavior.

## 2026-11-27 — assert Lua joined String continuations

Join returns a String that can feed `.uppercase()` or cross back to an Array through `.split()`. Both hosts return `A` in the original group and `["A:B","B"]` for the book example. Every initially reached package repair now passes its focused checks. Complete component admission follows separately.

## 2026-11-27 — assert Lua Hash Number continuations

The two Hash Number assertions now expect 4 after counting three keys and 2 after testing presence of a null-valued key. Both hosts pass the original group and the count and presence guards. The book also validates numeric zero for a missing key before addition with `[4,2,1]`.

## 2026-11-27 — distinguish copied missing and empty values

The package copy test expected zero from `missing.copy().count_keys()`. ADR0138 preserves null across copy and dispatches on the result kind. Both Lua hosts and Perl Get return `[null,0]` for missing and empty Hash copies, respectively. The full group retains copied values, source evaluation and callable guards. The copy value and arity tests pass per host.

## 2026-11-27 — assert Lua aggregate Number continuations

The aggregate suite still expected null from a Number continuation. Both hosts return 13 in accordance with the targeted reducer contract. The repaired group preserves copied source arrays, invalid arity and empty policies. Number86 passes and the book cases yield `[13,1,null,["12","4"]]` through both CLIs.

## 2026-11-27 — assert Lua tree reduction continuations

The two package groups still expected reductions to stop a String chain. Their corrected assertions distinguish the trimmed result from its padded accumulator. Both groups and the retained reduction result suite pass per host. The two book descriptions now explain compatible result methods and the String example returns `["kept","kept"]` on both hosts.

## 2026-11-27 — give the Lua rewind fixture an incoming match

The previous blind entry chooses `ab🙂`, the only action-owned candidate. Both rewind starts are byte 3. A caller-owned `é` match gives the child entry at character 0, while the same local match begins at character 2. The full cursor group and rewind183 pass per supported host. The exact book example returns `[["é",2,0]]` and restores character 5, byte 9.

## 2026-11-27 — select the keep edge in the Lua next fixture

The original trace reaches `skip` at byte 4 and reports no eligible second match. The explicit keep edge lets the action choice continue to 8. Both hosts distinguish the assignment skipped by `next` and `next()` from the twin with the statement removed. The whole control/local-store group, candidate92 and exact shared book example pass on both hosts.

## 2026-11-27 — anchor the Lua boundary trace fixture

The detached `-> Child` selects the child pattern as its authored dependency. The original test misses at slot 1 and never executes its action. An attached parent regex consumes `BEGIN CHILD ` and the existing action captures bytes 12 to 16 before resetting its cursor. The original trace assertions, boundary81 and structural205 pass on both hosts. The interpreter and detached-edge expectations remain intact.

## 2026-11-27 — assert Lua minimum-miss results

Both original inputs return null under the ordinary repetition contract. The native regular-expression fixture consumes one byte, then returns `matched=false` at cursor 1. The generated repeated blind fixture returns null. Update the stale exception assertions, retain the other plan and runtime guard checks, and run the complete two affected groups and 289 minimum assertions on each host.

## 2026-11-27 — enforce final-only Lua method aliases

The complete component retry passes the cursor fault and reaches all 269 PUC package groups. Twelve first differences have scheduled owners under .2.2.4. The alias failure comes from reparsing a receiver prefix and granting its terminal bare name call status. Require an indexed segment for the fallback and suppress bare methods when an index follows. Four focused cases move from RED to green on both hosts, and the neutral group and computed-selection routes pass. The complete component and canonical admission remain pending.

## 2026-11-27 — correct zero-minimum Lua cursor expectations

The complete Lua component run passed both host-sensitive PUC 5.4.8 observation groups and stopped at the cursor execution consumer. Its blanket consume expectation conflicts with `AND{,3}` permitting zero iterations. Direct Lua and Perl Get produce `[]` on `prefix x` and null for `{1,3}`. The focused correction gives 108 execution and 119 cursor contract assertions per ABI and retains the neutral fixture. The complete gate retries under .2.2.2.

## 2026-11-27 — verify supported Lua regex diagnostics

The `pcre2test` oracle and both built modules identify PCRE2 10.48. The committed binding and typed matcher match provider offsets and text for the original failure inputs and a UTF-8 case. Named captures recover in the same process. The primary CLI reports status 1 without a value for the invalid source and returns the expected JSON for a valid control. The component admission is separately owned by .2.2.2.

## 2026-11-26 — preserve Lua regex compile diagnostics

Lua's error formatter receives supported string and integer conversions after C99 `snprintf` formats the full PCRE2 offset. The raw and public tests distinguish six incomplete messages on the LuaJIT preimage and pass all eight checks per supported host after the fix. Eight selected package groups preserve successful matches, captures, matching errors and helper outcomes. The worked integration example exercises a multibyte input. The declared-runtime complete gate follows separately. The committed deployment verifier also passed all 24 checks per host at `7513b04aa`.

## 2026-11-26 — verify the PUC Lua native build pair

The native builder verifies the primary executable, package version and actual `lua.h` macros before writing output. Header checks and module compilation share the Lua flags, including paths containing spaces. Both prepared word consumers pass. The CI chapter links to Lua integration and stays at its line cap. The dated signed-selector claim binds every original input at publication `329cee31c566cfb054557b8a2ebab62bac015db1`. Exact .1.35 verification moves to its card. The optional complete Lua gate follows the native diagnostic repair.

The historical objective audit checks two committed Lua action-parser transitions and the exact staged storage oracle before exposing earlier source views. The isolated producer restores all 134 original inputs, rejects both source mutations, and leaves the original logs and tracked paths untouched.

The process-locality test prepares its selected PUC interpreter and four headers inside the relocated checkout, compares copied bytes and uses a relative `lua.pc`. Both the sandboxed CLI probe and the separate outside-cwd check use the supported pair. This resolves the clean environment's previous independent `lua` lookup.

## 2026-11-26 — remove consumed Lua parser preimages

Each removed copy can be recovered with `git show <commit>:lua/src/linkedspec/<module>`. The division scanner uses `943a07ebe:lua/src/linkedspec/action_parser.lua`. Block dispatch, braced literals and compact literals use `spec_parser.lua` from `bfa9e1280`, `191ca63c2` and `632cabfc6`. All four were ignored same-volume regular single-link files. The Rust build cache census leaves active toolchain artifacts in place.

## 2026-11-26 — enforce Lua rule-body fluent ownership

The edge and lifecycle readers share physical continuation collection for header and paragraph members. A following sibling retains the continuation line as its origin. Source validation reports exact raw syntax before an ownerless fluent. Exact preimage12 RED and23 controls become35 PASS per host. The executed book and direct dependent suites pass. Exact .1.34 verification moves to its existing card. Supported-carrier proof remains .2.24.6-owned.

## 2026-11-26 — preserve compact Lua multiline literal whitespace

The compact collector appends authored continuation lines before parsing. The final scan normalizes around physical line breaks outside quoted and regex operands, preserving numeric argument formatting and literal bytes. Frozen14 RED/2 controls become16 PASS per host with direct and book checks. Exact .1.33 verification moves to its MCP card. Unattached fluent admission is next.

## 2026-11-26 — preserve Lua quoted state and closing-line members

Block capture carries quote state and restores first-line literal whitespace. One member loop tracks physical origin separately from the next unread line for inline and paragraph bodies. Frozen14 RED/2 controls become16 PASS per host, with direct and executed book checks. Exact .1.31/.1.32 verification moves to its cards. Compact indentation loss is independently owned by .2.24.5.2.

## 2026-11-26 — preserve Lua fluent argument boundaries

The fluent fallback no longer publishes an empty call when parenthesis extraction fails. Argument collection shares the action regex decision and retains compact division ahead of a rule regex. Frozen13 RED/9 controls become22 PASS per host. Direct checks and the executed book pass. Exact closed .1.29/.1.30 proof routes to its cards. .2.24.10 owns unattached fluent disposition, and .2.24.5 owns multiline quotes.

## 2026-11-26 — reject Lua edge and attached-handler EOF

The regex-aware collector now requires closure before edges drop brace source or attached handlers synthesize a close. Parser errors carry the opening line. The explicit lifecycle validation path stays active. Frozen13 RED/9 controls become22 PASS per host, with direct checks and the executed book. Exact .1.28 verification moves to its Unicode card. Independent route admission stays open.

## 2026-11-26 — preserve same-line Lua blocks before named slots

The first equals sign could make a block look like a named slot. A proposed slot with a block opener now yields to real member parsing and retains legacy validation if no member claims it. Frozen6 RED/11 controls become17 PASS on both Lua hosts. Gap392, slot112, the directly affected suites and the executed book pass. Exact .1.27 evidence moves to its Unicode card. The next lexical repair owns unclosed edge braces.

## 2026-11-26 — separate division from later Lua regex operands

The grouped-slash lookahead checks whether its candidate closer starts a complete operand. It resolves consecutive candidates from their unambiguous end and honors both physical line separators. Frozen8 RED/11 controls become19 PASS on PUC5.4.8 and LuaJIT, with direct and book proof. Exact .1.26 verification moves to its Unicode card. Same-line assignments independently enter named-slot dispatch under .2.24.9.

## 2026-11-26 — preserve Lua inline header source

The default-mode fallback had rebuilt the inline body with an invented space. It now uses the original substring. Recognized modes consume the same token as before. Header14 passes after preimage6 RED/8 controls on PUC5.4.8 and LuaJIT. Validator21, outer25, direct374 and the executed and rendered book pass. Exact closed .1.25 verification moves to its declaration/trace card with byte reconstruction. Next .2.24.8 owns semicolon-separated division and regex operands.

## 2026-11-26 — validate each Lua lifecycle block with regex-aware scanning

The validator shares closed action regex recognition and selects the existing authored or compact code carrier. It counts prefix closes and open depth per element. The prior rule-wide sum could cancel structural errors across elements, and a close could cancel a later open within one element. The exact controls turn16 RED/5 healthy into21 PASS per host. Outer25, direct374 and the executed book pass on PUC5.4.8 and LuaJIT. Exact closed Lua .1.24 verification routes to its Knowledge card. Next .2.24.7 owns inline quoted-slash source.
