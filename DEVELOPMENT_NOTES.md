# DEVELOPMENT NOTES

This stable path is the bounded current engineering-notes hot shard. Exact prior notes through atomic 178/300 are
immutable and repository-local; new dated records are prepended here and remain complete rollover units.

- Current limit: 512 lines / 65,536 bytes; warn at 80%, roll at 90%, and retain at most 50% after rollover.
- History manifest: [`docs/history/development-notes/manifest.jsonl`](docs/history/development-notes/manifest.jsonl)
- Read all archived notes: `perl tools/read_document_history.pl --surface engineering_notes --all`
- Search archived notes: `perl tools/read_document_history.pl --surface engineering_notes --grep '<literal>'`
- Check rollover pressure: `perl tools/roll_document_history.pl --surface engineering_notes --check`
- Apply required rollover: `perl tools/roll_document_history.pl --surface engineering_notes --apply`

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

## 2026-12-10 — share plain-decimal conversion between Perl `cat` routes

ADR0145 records the director's plain-decimal choice. Emitted actions and
deferred calls use one typed converter. A power-of-two fixture distinguishes
the nearest decimal from an adjacent candidate at the shortest precision.
Exact integer, signed zero, quoted text and binary64 extremes pass. Lua,
Dart and Julia rollout and composed verification have separate owners.

## 2026-12-10 — keep Lua child context separate from the single-choice result

The match attempt records whether the selected action had a body.
The selected empty `Pipe` action completes with null when no parent `E` runs.
Both ABIs check native and emitted values, cursor and slot evidence, child
misses, explicit return and an `E` that reads `retv`.

## 2026-12-10 — keep the parent result after single-choice child entry

The director selected null for an empty single-choice action when the
parent has no explicit return or `E`. ADR0144 records the decision. Perl
uses the existing entry-only ordinals so the child expression cannot
become the parent result during normal fallthrough. Native and emitted
fixtures distinguish cursor and slot evidence from the returned value.
Julia startup .2.16.11.3.4 owns the Lua repair.

## 2026-12-10 — validate Perl helper reservations before execution

The Perl registry delegates to the existing ActionIR name owners for
ordinary calls, diagnostic output and contextual helper contracts. Fixed,
final-codeblock and variadic declarations reject across runtime,
descriptor and emitted-source entry points. The existing diagnostic event
and contextual result are checked alongside helper-named parameters.

## 2026-12-10 — identify reserved user-function names

The fixed public declarations distinguish Perl reference reservations from
cached Rust validation. The Perl registry rejects the listed names with
exact collision detail. Controls preserve custom names, helper-named
parameters, and numeric alias rejection. Perl accepts `with` and
`print_each` declarations whose calls select built-ins. Startup .56.2 owns
the Rust repair, .56.4 the Perl repair, and .56.3 the shared closeout.

## 2026-12-10 — verify finite-number text at two magnitudes

Six public CLIs complete the same fixture. Perl renders the large positive
and negative control in scientific notation. A small fraction also differs
among Rust, Dart, Julia and both Lua ABIs. Rust uses the cached CLI.
The Perl scalar fixture passes 13 checks and the chapter renders the exact
comparison. Startup .55.2.2 awaits the director's notation choice.

## 2026-12-10 — bound Perl staged marker identity to object lifetime

Weak processed-marker references expire when their objects retire. The
scheduler carries only the just-settled depth's lineage into discovery.
The recorded public address-reuse model completes all 24 callbacks and
releases every unretained output marker. Five fixture assertions fail on
the old scheduler. All 184 focused groups pass after the change, with
same-live-marker, retained and diagnostic controls. .44.2 retains composed proof.

## 2026-12-10 — separate lifecycle spans from Perl edge matching

Edge matching gets a source view with parsed lifecycle ranges blanked
in place. Rule, regex and lifecycle source views keep their existing
coordinates. The edge and nested call excerpts come from original text.
Twenty-two assertions fail before the change. All 63 adjacent edge
assertions and all 25 static, query and call groups pass afterward.
The book example returns the edge excerpt and its `cat` call source.

## 2026-12-10 — use parsed positions for all Perl lifecycle members

The bootstrap's lifecycle tag selects braced, fluent, and marker-only
members for the existing optional source capture. The parser supplies
the full consumed span through attached branches. The projector preserves
markers, source order, and expected shapes. Twenty-one assertions fail
before the change. All 170 lifecycle assertions and 25 focused groups
pass afterward. The book example returns `I` and `I.return(7)` in order.

## 2026-12-10 — take lifecycle provenance from Perl bootstrap tokens

The bootstrap parser already separates explicit and bare lifecycle
blocks and retains each exact source. Its optional range output follows
the existing regex-token path through compilation to the semantic index.
Eight exact source assertions fail before the change. All 105 lifecycle
assertions and all 25 focused groups across three files pass afterward.
The rendered example returns both documented record excerpts.

## 2026-12-10 — scan explicit lifecycle header tails as rule members

The Perl static projector sends explicit lifecycle tails into the existing
member scanner and retains the original rule header span. Seven inline
markers and the multiline UTF-8 case give eight RED before the change.
All 40 new assertions pass, and the static and query suites pass 18
groups. The book renders the explicit forms. Startup .43.2 owns the
bare-block difference found in the five peer checks.

## 2026-12-10 — verify the public and direct Perl input examples

The four input controls retain their original results. The worked example
returns `8 0` for public and direct invocation. The bootstrap check's
predicate compares compiled rule and self-hosted paragraph counts. A
two-rule specimen gives two on each path. The rendered book matches these
boundaries, and .42 retains the compiler mode proof.

## 2026-12-10 — validate the result shape for the active Perl compile mode

Runtime and ParserFactory now check mode-only stops before descriptor
shape. The factory checks the existing structured error before tracing
a mode-only `undef` as success. The two public option matrices and
isolated controls give 16 RED then 74 PASS. Selected direct-dependent
groups bring the total to 205 assertions. The rendered book and its
source-capture example pass.

## 2026-12-10 — include the two timing utility suites in Phase 0

The focused selector rejects the absent utility group in the previous
tree. The new group invokes the existing suites through the Phase 0
subprocess helper. All four selected assertions, both standalone suites,
Phase 0 syntax and the rendered book pass. Startup .26.5 owns full CI.

## 2026-12-09 — reserve output names before installing staged files

A fixture subprocess simulates `EOPNOTSUPP` for hard links. The former
installer fails four assertions. Exclusive creation now resolves absent
filename aliases. Installation uses the reserved file's permission bits
and removes only new paths with the matching recorded identity on error.
`prove -Iperl t/ptchange.t` passes 74 assertions, including exact output
bytes under the simulated error. The updated book renders.

## 2026-12-09 — derive the ptchange default from the script checkout

The executable selects Perl through `PATH`. The existing checked scratch
directory also holds the default constraint file. An isolated script copy
and a separate caller directory reproduce the interpreter error and
caller-file overwrite. `prove -Iperl t/ptchange.t` passes 70 assertions
after six RED, and the updated book renders.

## 2026-12-09 — stage ptchange output files before installation

`ptchange` validates destinations and checks raw writes and closes in
repository-local scratch. Existing files are compared by device and
inode. Exclusive creation detects aliases for previously absent names,
including case variants. With no clock references, only the constraint
output is used. `prove -Iperl t/ptchange.t` passes 62 assertions after
22 RED. The rendered book describes valid paths and replacement behavior.

## 2026-12-09 — preserve literal ptchange input paths

`ptchange` replaces its shell read with a raw regular-file open and
checked read and close. The fixture retains both transformed constraint
text and its clock script across four input filename forms. Missing,
directory and empty inputs fail before writing either output.
`prove -Iperl t/ptchange.t` passes 25 assertions after 11 RED.

## 2026-12-09 — use array cardinality for gdcheck DEFAULT

`length(@EVAL)` counted digits in the scalar count. Numeric comparison
now requires one parsed pattern. Separate Perl processes verify the
existing exit status and diagnostic for zero, two and ten patterns, and
check valid DEFAULT and named sections. Four assertions fail on the
original code. `prove -Iperl t/gdcheck.t` passes all 66 assertions.

## 2026-12-09 — retain every unmatched row occurrence in gdcheck

Pair each key's rows in occurrence order. The surplus reference indices
receive removal masks, and surplus incoming indices are sorted before
copying those rows to the reference. Numeric comparisons continue to
require unique key pairs. Six assertions fail on the original code.
`prove -Iperl t/gdcheck.t` passes 56 assertions, including the signed
tolerance controls and exact masks in both directions.

## 2026-12-09 — compare against the magnitude of the reference value

The legacy numeric checker used a signed reference to compute the
percentage margin. Using its magnitude gives an inclusive interval
for either sign and keeps existing outside-range and exact masks.
`prove -Iperl t/gdcheck.t` passes 44 assertions after six RED. This covers
decimal and zero references, boundary pairs, both comparison modes, and
the existing invalid-column diagnostic. The one-line edit preserves
the original bytes elsewhere in `perl/gdcheck.pl`.

## 2026-12-09 — localize exception state in the Perl trace callback

The direct branch helper catches lazy details in a localized `$@` scope.
Eight assertions failed before the repair, including two nested-caller
identity checks. The direct/OwnerDispatch matrix now preserves all 20
incoming values while retaining callback counts, branch results and error
text. The rendered tracing chapter describes the same behavior.
The branch helper, generated non-repetition and CLI test files pass 16 groups.

## 2026-12-09 — use structured compiler failure evidence in Perl

The static projector now matches the compiler's `rule_label` or policy
`rule` to an authored rule. The dependency explanation requires the
specific missing-bare-target diagnostic and its rule and target. The
indexed ownership error retains its `Child[second]` span. An empty input
keeps its diagnostic without an invented rule or warning.
Four failure classes expose 13 RED assertions before the repair.
The static and public query files pass 17 groups afterward. The neutral
20 query digests, 22 entry responses and 128 mutations remain exact.
The book example passes 17 Get, generated emission and MCP assertions.
At source detail `none` the diagnostic still names `Child`. The text
request returns the compiler's exact summary.

## 2026-12-09 — correct the documented source of generated provenance

The Dart paragraph entered at `72398d697`. Its projector and the current
staging test use `spec:0`. For `Top` and `Child` in `graph.spec`, compare
outgoing `generated_as` from the selected rule and from `spec:0`.
The latter yields one handler plan, whose family is available through
`list` with `record_kinds` set to `["generated_artifact"]`. Register each
index and replay both requests through Perl MCP `tools/call` at source
detail `none`. The decoded and stdio responses match the native replies.
One book assertion failed before the edit. All 29 assertions, the exact Dart
staging test and the HTML render pass afterward.
