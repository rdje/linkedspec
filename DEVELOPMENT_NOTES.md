# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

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

## 2026-11-26 — preserve Lua regex source without changing the EOF boundary

Lua outer collection shares the action operand predicate and skips complete regex ranges, including physical continuation lines. It still reads a block on the final closing line after a multiline member. A failed structural close keeps the existing malformed-source path. The quote-only validator falsely accepts a constructed initial block where a regex brace cancels the missing close. .2.24.4 owns that repair. Inline quoted-slash rewriting and the semicolon division scanner have separate .2.24.7 and .2.24.8 owners. Exact preimage15 RED/10 healthy become25 PASS per host. The direct374 and exact book example pass on the controlled PUC5.4.8 pair and LuaJIT. Exact closed .1.22/.1.23 fields are recoverable through their Knowledge cards.

## 2026-11-26 — recur Julia regex-brace outcomes across source carriers

Ten accepted and four malformed fixtures cover the three scanner repairs. Native, staged and JSON-restored ASTs preserve source and physical lines, including the CRLF operand. Runtime, generated plan, fresh emitted module and both CLI source options agree. The malformed cases stop at validation with exact diagnostics. Route329, direct524 and all executed/rendered book examples pass. Perl, Rust and Dart match the shared file. Exact closed Julia .1.27 detail routes to its budget-contract card after byte reconstruction. Lua .2.24.3 starts the remaining outer-parser repair for shared .54.3.

## 2026-11-26 — recur Julia compact argument outcomes across source carriers

Eight accepted fixtures pass with identical ASTs and values through their supported routes. Two unfinished calls preserve the next rule, keep the opening text and line, and fail before generated plans or execution. Invalid source reaches the same diagnostic through semantic text and bytes and the structured file loader. Valid cases use default validation because strict unused-rule checks require inbound edges independently of argument parsing. Route220, direct368 and the executed book pass. Exact staged canonical verification governs landing.

## 2026-11-26 — reject Rust source suffixes without changing Raw validation

SESSION-STARTUP-READING.97 shares the source boundary after a recognized member in both parser loops. The existing I-specific Raw and compact error branches remain. The standalone fluent member returns the unused suffix, and a dot without a method name stays in it. The typed error uses the real source or closing line. Five new groups were RED on the preimage. Selected integration40 and parser32 pass, with two exact CLI book examples and the rendered page. Two exact closed Julia .1.26 fields moved to its semantic call-source card after full-node byte reconstruction.

## 2026-11-25 — preserve earlier action errors during suffix validation

Two recursive-observation fixtures previously reported invalid action target and operand errors. Retaining their header-shaped raw suffix made validation report the later source error first. Checking the preceding initial action on that shape restores the intrinsic diagnostic while leaving the raw node visible and invalid. Julia route180, original observation30 and source137 pass. Perl CLI, Dart28 and Lua166 per ABI are finite counterpart results. Rust exits0 on ordinary regex tails because both loops route through an I-only retainer. Startup .97 owns the next repair. Exact closed .1.22/.1.23/.1.24 detail routes to existing staged and Unicode cards.

The first canonical run stopped at the historical ActionParser image. The source census isolated that one tracked Julia dependency. The historical reader verifies the three exact committed lexical successors and passes its previous input unchanged to the old replay. Current canonical proof remains required for landing.

## 2026-11-25 — retain Julia member remainders at their parser boundary

Both rule-body loops retain a failed next-element parse as raw source. Standalone fluent chains forward their suffix, and the compact method scanner requires a valid boundary before accepting the existing ASCII name. Frozen 137 passes after 86 RED and 51 healthy checks. Direct 894 and the book pass. Exact closed .1.22 comprehension routes to its staged diagnostic card.

## 2026-11-25 — keep the rule cursor at unfinished Julia compact arguments

All compact callers use the extracted argument status to decide whether to collect another physical line. A probe preserves literal whitespace and advances only after closure. Following siblings and attached conditions derive their position from the actual closing line. Recovery prevents a following rule's quoted parenthesis from completing an unfinished operand. Frozen 87 passes after 61 RED and 26 healthy. The retained replay also reproduces single-line RED62/39. Exact closed .1.21 comprehension routes to its registry card.

## 2026-11-25 — make compact argument scanning consistent

Compact completeness and extraction call the shared action delimiter matcher. Extraction converts scalar positions to Julia string indices before slicing. When header mode parsing falls back to a body, it keeps the exact original substring. This avoids inserting a space before a slash in a quoted subject. The frozen 101 checks pass after 62 RED and 39 healthy on the preimage. Exact closed .1.19 and .1.20 narrative routes to their existing Knowledge cards.

## 2026-11-25 — share grouped operand recognition with Julia action scans

Delimiter matching and statement splitting now use the shared closed-regex check for an operand starting with slash and opening parenthesis. POSIX class names keep their internal closing brackets inside the containing character class. Grouped regex cases pass typed AST and native runtime assertions while true division, escaped slash, quoted pattern text and incomplete operands retain their boundaries. Frozen 69 passes after 29 RED and 40 healthy checks. Compact extraction .2.20.1 is next.

## 2026-11-25 — preserve closed regex operands during outer brace collection

Outer collection records where a closed slash operand ends and skips its braces while keeping the original lines. It trims indentation outside a continued regex. Grouped-operand recognition also serves lifecycle validation and treats a class parenthesis as a regex character. Multiline recovery keeps an unfinished operand from taking the slash of a following regex-bearing rule after a possible structural close. Frozen 144 checks pass after 76 RED and 68 healthy checks on the pinned preimage. The separate action splitter still treats an unpaired parenthesis inside a grouped pattern as action syntax. Exact closed .1.17 and .1.18 narrative moves to its respective numeric and input-slice cards.

## 2026-11-25 — preserve lifecycle brace authority

A quote-only depth scan could reject a valid regex or let a regex brace cancel a structural error. The validator uses the action operand context and slash escape scanner, preserving the division helper boundary for grouped literals. Public native and reconstructed controls distinguish false rejection from false acceptance. The compact quoted-slash rewrite occurs during the header mode split/rejoin and belongs to .2.20.1. Exact closed1.16 comprehension routes verbatim to its runtime card.

## 2026-11-25 — distinguish AST integer range from decoded type

The typed AST decoder validates required and optional integer kinds before range checks and applies the same range check to numeric authored selectors. Existing string and null handling remains; JSON3 can decode a large token as a float, so that value reaches the existing integer type diagnostic. The regression uses a grammar-produced staged SpecFile and compares public results at the typed boundary. The .2.29 source-admission migration unblocked landing; broader carrier admission retains its separate owners.

## 2026-11-25 — preserve reference admission metadata when retiring the index

The tracked scope pages mixed unique approval inputs with computed retrieval metadata. Retain the former in bounded per-surface TSV sources and derive candidate membership, fingerprints and size bounds at check time. The migration reconciles every predecessor approval and only reassigns paths whose bytes changed for this leaf. The proposal command is read-only. The initial canonical run exposed its obsolete temporary-owner declaration. The live inventory now omits that tool, and the source-image reader verifies exact successor bytes before exposing the historical inventory, scope checker, ignore rules and artifact controls. Focused checks cover predecessor corruption, missing or changed inputs, cross-owner admission and reassignment, unowned growth, bounds and forced additions. Canonical CI also reached stale compiler images for the committed Dart and Julia named-selector fixes. The historical reader verifies the exact 6ee2dc735 and 8033691ac successor bytes and restores the immediate predecessors for replay. Broader selector admission stays with JULIA-STARTUP-READING.2.23.2. The migration closes through canonical CI and regular hooks.

## 2026-11-25 — bind function sidecars to source-derived coordinates

Mutual equality of copied line metadata did not establish source authority. Julia now validates definition and body lines independently using original scalar offsets; payload/job and singleton body provenance then compare to the validated span. LF alone advances lines; CR is a scalar, and empty/exclusive endpoints retain the existing convention. A lazy per-projection scalar/LF index is shared with stripping; no performance measurement or v2 authority change is claimed. The frozen public projection/staging/runtime oracle observes267 RED/425 healthy before692 GREEN; direct3131 and neutral contracts pass. Closed1.36 narrative routes verbatim without changing prior scope/credit/contracts;3 corruptions falsify its preservation check. Executing the full retained Python fence exposed a bare closing label; comment it and rerun the complete fence after superseding the first commit143 with unchanged HEAD/no residue. Canonical home: docs/knowledge/julia-function-projection-source-coordinates.md. Generic AST native overflow remains next2.28, broader carriers2.22.3 deferred.

## 2026-11-25 — validate decoded numeric domains before host conversion

Julia Bool is Integer, so projection must exclude it before Int conversion and bound values before narrowing. Payload/job versions are checked at that same boundary; generic AST decoding remains separate. JSON3 coerces integral1.0 to Int and oversizedUInt64 tokens to Float64, so the oracle must inspect decoded types and preserve valid integer controls. Correcting formatter/final-union assumptions required replaying the frozen1918 against actual c026b source;599 RED/1319 controls becomes GREEN1918, with restoration verified. Direct1213 and neutral/preservation4 pass. The first direct runner reached129+selection1 then failed on relative includes; only its unreached1083 were rerun from derived root paths. Ast.jl is byte-identical; native UInt64 conversion still escapes as InexactError under new2.28. Source coordinates/provenance remain immediate-next2.22.2. The retained replay producer now persists its backup and atomic recovery record before replacing source; normal/injected-failure fixture and process-residue census pass after superseding the first commit143 with unchanged HEAD. Canonical home: docs/knowledge/julia-function-projection-metadata-gaps.md.

## 2026-11-25 — use strict identifier anchors before namespace comparison

PCRE dollar matching accepts a final LF, so exact reserved-name lookup saw a different stored spelling. Changing only Julia's shared _is_identifier to absolute start/end anchors repairs all nine callers without trimming, widening ASCII names or altering namespace/diagnostic behavior. The frozen regression exercises actual JSON/native registry objects and coherent neutral sidecars, quiet/traced errors and normal compile validation; valid source controls execute before/after JSON. New546/direct537 pass; broader serialized/emitted recurrence remains2.24.2, coordinated with metadata2.22 and runner/source views2.23.2. Closed1.34 narrative routing preserves its original full node, prior card bodies and contracts with3 rejected corruptions. Canonical home: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.

## 2026-11-25 — keep Julia named resolution independent of optional validation

Julia's typed AST already rejects boolean/container authored values at its keyword/JSON boundaries, but stores nothing/int/string. Nullable slot equality let a missing named identity select an anonymous declaration, and unchecked compilation fell back to slot0 for unresolved names. A private resolver now enforces the existing complete Unicode name domain and exact declaration identity through both callers. Compiled structural checks and exports are unchanged. New643/direct1162 pass; source-preservation falsification caught substring-based suffix acceptance and exact line checks now reject3 corruptions. Normal discovery evolves one runner include, so the former live diagnostic proof becomes explicitly historical at its actual78091187 producer, with all69 identities and other record fields preserved. New runner/source-view admission remains2.23.2-owned; no historical runtime or broad gate replay is claimed. Canonical home: docs/knowledge/julia-null-selector-and-identifier-validation-gaps.md.

## 2026-11-25 — make name resolution independent of optional source validation

The validator's nullable slot-ID equality accepted named/null as anonymous. The compiler repeated that lookup and also returned slot0 for unresolved names when validateSource:false skipped the validator. One internal resolver now validates the existing Unicode name domain and returns typed index/name identity or the existing portable error. Both callers share exact source context; public exports and compiled structural checks are unchanged. Authored50 covers typed/actual-JSON routes, original10 configurations, malformed identities, Unicode distinctions and compatible omitted/stale provenance;24 RED/26 controls become GREEN, selected88 and both neutral contracts pass. Other carrier/backend admission remains separately owned. Parent intake fields route verbatim to the existing canonical card solely to fit the unchanged task collection cap.

## 2026-11-25 — use retained target provenance instead of rediscovering selector syntax

The grammar parser already puts a shared numeric selector on every EdgeTarget. Semantic projection discarded that authority and searched whole-member text, selecting regex arrows or the first unbracketed group label. Using selectorKind/index removes that search and preserves explicit0 versus unindexed source forms. The compiled identity guard remains byte-identical; source ranges and the separate call-source scanner are unchanged. The authored21 regression includes original8, delimiter/class/string/repeated/prefix decoys, Unicode and CRLF;14 RED/7 controls become GREEN, with49 direct dependents passing. Full supported-route/other-backend admission remains deferred under22. See docs/knowledge/dart-semantic-indexed-edge-correlation-gaps.md.

## 2026-11-24 — measure native records and actual carrier envelopes separately

Dart returns the AST and exposes successful complete outcomes through its existing seed outcomeSink. Its normal runtime wraps staged errors; generated routes add a source-attributed wrapper. Rust Engine errors are fixed messages, with generated wrappers retaining the message as detail. The shared oracle observes these actual interfaces and never manufactures native JSON from a string or applies the native128-byte bound to an entire wrapper. Native tests separately prove the exact61-byte terminal. Thirteen common cases through four routes and repeated seeds yield624 observations. A disposable actual Lua clamp mutant reproduces eight over-cap tiny outcomes through all four routes; the unchanged oracle rejects it. Twelve additional capture corruptions are reason-checked. Historical byte-oracle code remains exact under an explicit mode, while current producers write a separate ignored directory. Only38/134 inventory migration, including the Rust terminal-code vector, is allowed in the five previous whole consumers; all their inputs and the five native implementations remain unchanged. Two closed1.54 narrative fields route verbatim for capacity without changing contracts or limits. Canonical storage review exposed one omitted existing Perl allocator and the two new Python scratch-test owners. The minimum registration repair preserves exact source matching and all prior memberships; allocator code is unchanged. Both standalone collectors also enter the existing managed-run contract before bare Perl calls; only initialization changes, with cases and oracles retained. Historical objective guards admit only exact CI/allocator wiring, committed interpreter/matching/native transitions and fourteen staged source views, then expose unchanged predecessors. Original constructor/runtime validators remain byte-exact; every earlier population and81 new source/support denials pass. Historical replay and exact canonical acceptance remain separate.

## 2026-11-24 — share Lua diagnostic allowance while preserving resource-check returns

Lua uses one diagnostic-only budget per invocation through both entrypoints, prepared reservations/cache/stitch, fatal preflight and entry/post resource-probe validation. Central settlement charges once before policy; complete fallback recheck precedes exact debit or the fixed terminal error. Exception boundaries preserve nil-leading/multiple returns with an explicit packed count on5.4 and LuaJIT; already-charged policy throws stay outside. Invalid prepared probes formerly emitted103/99 bytes under64 and now share the cap. Frozen57/410 and existing native339 pass per host; original11 retain fitting189/1671 bytes. Original64 inputs/full-consumer preservation and three corruption controls pass. A verified official5.4.8 source archive supplies ignored local runtime/headers through existing environment overrides, with matching header504/release8; no global install or wrapper change. Default selection guards/full conformance and shared carrier/canonical adoption stay separate. The new native selector blanks non-native spans and closes the original recursive scope at its carrier boundary without changing retained test bodies.

## 2026-11-24 — budget prepared Julia probe errors without changing dispatch authority

Julia uses a synchronous diagnostic-only counter through both scheduler entrypoints, while recursive step/call/node authority stays separate. Central settlement charges once before policy; typed prepared target/cache/stitch errors and entry/post resource-probe validation use uncharged-operation boundaries. The latter could emit a103-byte prepare-labelled record under64 after a valid plan. Eight native controls now enforce the selected terminal contract while fitting4096 errors preserve their records and callback counts. Exact subtraction follows full fallback recheck. Frozen53/390 and existing native9/255 pass, plus original11 and original four call controls/13 assertions; maximum-call admission remains guarded. The original64 consumer input stays unchanged; an exact full-consumer oracle permits only its pre-RED expectation migration. The focused selector validates nine native groups and five deferred frontend setup expressions; full carriers/runner registration/canonical proof remain2.14.3/shared2.17.3-owned.

## 2026-11-24 — keep Rust diagnostic settlement synchronous and independent of callback authority

Rust now passes one private mutable DiagnosticBudget through both schedulers, while callback Arc/Mutex state retains steps, calls and result nodes. Public recursive resources read the new counter without schema movement. Central failure settlement charges once before policy; prepared target/result-stitch and fatal preflight paths share that allowance. Complete fallback bytes must fit before exact debit; otherwise the existing error type carries only the fixed terminal code/phase record. New39 and existing native2 move26 RED/15 healthy to41 GREEN. Native helper entrypoints reuse the original matrix without executing the full emitted-carrier consumer; the original64 grant/callback/AST remain exact. A full-file source oracle plus three corruptions protects this migration. Original11, normal crate checking and format pass; full carrier/shared adoption follows remaining ports.

## 2026-11-24 — keep Perl diagnostic allowance separate from recursive authority

The native one-depth scheduler now owns a diagnostic-only counter, while recursion supplies its existing invocation counter to the same preparation/settlement helpers. Fatal preflight no longer passes undef. A guarded pure-operation boundary charges prepared target/cache/stitch errors; charged failure-policy throws remain outside it. Full fallback bytes are rechecked before subtraction, and the fixed terminal Error has no caller-derived context. Native opaque marker provenance and one-depth callback/returned-marker behavior remain unchanged. Frozen39 pass after25 RED/14 healthy; unchanged legacy143 passes before and after. The original preflight2/one-depth3 target oracle now passes without changing its inputs or checker. Original11 fitting diagnostic sizes remain189/1674. Full shared vocabulary/carrier/canonical adoption follows the remaining ports.

## 2026-11-24 — share diagnostic authority without making one-depth execution recursive

Dart uses a private diagnostic counter shared by both scheduler entrypoints. Failure settlement charges once before selecting policy; fatal prepared-plan/cache/stitch and static preflight errors use the same allowance. Complete fallback bytes are rechecked before exact subtraction, so exhausted authority cannot produce an oversized sentinel. Pure operations are caught separately from already-charged settlement to prevent a second debit. The fixed code/phase terminal error carries no child context and aborts before publication. The original64-byte consumer input stays64; only its pre-RED expectation changes to the selected terminal contract. Frozen58 plus direct19 pass, including exact189/short188, success after zero, siblings, entry narrowing, lineage, prepared collision, cycle/preflight and inert returned markers. Shared machine vocabulary/carriers and other ports remain later owners.

## 2026-11-24 — keep terminal byte exhaustion separate from child failure policy

The selected target charges logical diagnostics once and rechecks the complete fallback against effective/cumulative allowance. If neither fits, a fixed two-key terminal error aborts without policy stitching or partial publication; its61-byte canonical record and90-byte largest standard native message fit a separate128-byte record ceiling. This is target design, not runtime adoption. Source review and admitted Perl controls isolate undef invocation bypasses in fatal static-cycle preflight and one-depth enrichment. Original fixture rows remain unchanged; source-based adaptation and the independent checker are retained while outputs stay ignored. Four violations/one fit are explicit; target default remains RED until Perl2.17.4. Per-port checks must cover both entrypoints while preserving one-depth inert markers. Closed1.53 narrative routing retains exact92-field preservation with unchanged contracts/caps.

## 2026-11-24 — preserve parsed matcher ownership during semantic call lookup

Static edge source evidence includes an attached matcher. The call cursor previously searched that whole range by name and could consume matcher text. Repair2.20.1 uses the exact parsed slash literal on the same authored line, validates it after any header/slot prefix, and advances only the private action lookup range. First normal22023 was safely stopped143 with no residue and unchanged HEAD. Source refs still use the original physical string and existing code-unit-to-byte/scalar map; normalized ActionIR spans are not substituted for physical positions. Original17 move12 RED/5 controls to GREEN. Inline4 RED/17 controls expose an overstrict first guard before landing; corrected unchanged21/selected31 and original9 exact-field comparison isolate the two corrected refs. Necessary capacity routing preserves closed1.52 comprehension/verification verbatim, with90 field corruption controls; no limits or original contracts change.

## 2026-11-24 — separate provenance values from diagnostic labels

Provenance2.19.1 captures each raw field once and requires original strings before source lookup/typed spans. Fallback labels remain diagnostic data, while explicit literal labels still authorize their caller-owned sources. Original17 inputs match exactly; neutral mismatches6→0 and unchanged26/selected64 pass. The canonical provenance card retains the source recipe, scope and RED/GREEN controls. This note requires the normal clean-suffix history rollover; source preservation retains88 verbatim fields without changing contracts/caps.

## 2026-11-24 — staged calls

2.18.1 guards exhausted calls before incrementing. Proof: docs/knowledge/dart-staged-resource-boundary-gaps.md.

## 2026-11-24 — separate diagnostic records from their retained copies

Audit2.17.1.1 finds188 bytes under a64-byte grant,375 across siblings, and373 with one ancestor (Perl376). keep_text/node retain2/3 copies; fail throws188. Independent66-case accounting rejects42 byte-cap controls despite saturated counters. Canonical docs/knowledge/staged-diagnostic-byte-accounting.md retains recipes, scopes and two explicit policy options; neither is adopted. Dart marker charging27 versus peer1 is isolated and deferred2.30. Only closed1.47/1.48/1.49 narrative routes verbatim;84 preservation controls retain contracts/caps.

## 2026-11-24 — share inline modifier lexical boundaries

The inline pass now recognizes [ims]+ with a colon/closing-parenthesis terminator through _replaceRegexTokensOutsideClasses. Its replacement accumulates the same option booleans and preserves whole-regex scoped lifting. The shared walk already protects escapes, outer classes and recognized inner POSIX tokens; removing the separate scanner prevents its premature inner-close decision. Named/lower passes and option merging retain their contracts.

All44 authored tests pass after26 RED/18 controls, with prior153 and fatal analysis/format. Perl13 preserves12 shared outcomes plus the intentional AB scoped-flag contrast; no parity is inferred for that difference. Public5 now agree and original3 remain identical. The canonical regex card retains exact inputs, replay commands and book identity. Only closed1.46 narrative fields move verbatim to the interpreter card to fit the verification record;78 preservation controls retain original contracts/limits. Wider carrier/CI proof remains deferred.

## 2026-11-24 — share regex lexical boundaries without changing token grammars

The named-capture pass previously matched (?P<name> anywhere. The private _replaceRegexTokensOutsideClasses copies escaped pairs, tracks class boundaries and tries each pass-specific prefix grammar at its opening code unit. Named captures retain ASCII [A-Za-z_][A-Za-z0-9_]*; lower bounds retain {,digits}. The recognized nested POSIX token is copied unchanged using the existing _posixCharacterClassAt end boundary, so its inner ] cannot end the outer class. POSIX replacement remains in its existing later pass. Original56 and compound3x3 controls yield65 named tests; unchanged lower80/direct8 produce153 selected.

Review caught compound-class corruption before landing and stopped only the verified owned hook group4502; native50234 returned1 with HEAD43854712beb2 unchanged. Three new cases retain literal P, a digit control and a real capture after the class; they move7 RED/58 controls to65 GREEN. The retained five-row public probe also confirms the inline pass's separate inner-close defect, now next2.29.1-owned. Its real flag control remains healthy. Scoped-flag lifting is unchanged. Perl19/Get/source pass with the independent host regex wrapper observer, whose original Unicode (?^u:) correction is disclosed canonically. Exact original16/four-error fixture and book identities, plus closed1.44/.45 fields under75 preservation controls, retain original contracts and limits.
