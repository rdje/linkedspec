---
id: unicode-rule-label-contract
title: Rule labels use pinned Unicode 17 XID_Continue with exact scalar identity
answers:
  - "which Rust Unicode label tests execute parsers and which inspect emitted source"
  - "what Unicode characters are allowed in a LinkedSpec rule label"
  - "can a LinkedSpec rule label start with a digit or underscore"
  - "does LinkedSpec normalize Unicode rule labels"
  - "are Töp and decomposed Töp the same rule label"
  - "are rule labels case sensitive"
  - "where is the Rust Unicode rule label classifier generated"
  - "where is the Dart Unicode rule label classifier generated"
  - "does the Dart Unicode label scanner split supplementary UTF-16 pairs"
  - "where is the portable self-hosted rule label regex class generated"
  - "is the self-hosted rule label class derived from host Unicode tables"
  - "does specs/spec.spec consume the pinned Unicode rule label class"
  - "how many self-hosted grammar sites consume the Unicode rule label class"
  - "which Rust parser routes consume the Unicode rule label contract"
  - "which Dart downstream routes preserve exact Unicode rule label identity"
  - "does Dart Unicode rule label expansion broaden other identifier grammars"
  - "is Dart native Unicode rule-label alignment closed"
  - "where is the Lua Unicode rule label classifier generated"
  - "which Lua downstream routes preserve exact Unicode rule label identity"
  - "is Lua positive Unicode rule-label identity aligned on PUC Lua and LuaJIT"
  - "which backends still need Unicode rule label alignment"
  - "where is the Perl named-slot Unicode classifier generated"
  - "does the Perl XID classifier enforce the named-slot digit reservation"
  - "why does standalone generated Perl source declare UTF-8 for Unicode labels"
  - "how does Perl compile digit-leading or combining-mark-leading rule labels"
  - "why does the single underscore rule label use private Perl storage"
  - "how do Perl blind-call handlers preserve host-incompatible parent labels"
  - "how does a Perl blind edge or call helper resolve 010 as an exact child rule name"
  - "how do Perl headers preserve middle dots and supplementary Unicode rule labels"
  - "how does Perl lower a symbolic call to a pinned Unicode rule label"
  - "how does Perl validate pinned Unicode explicit and bare edge targets"
date: 2026-09-08
status: current
tags: [grammar, unicode, rule-labels, rust, dart, julia, lua, generated-data, validation, portability]
evidence: docs/tasks/FUTURE-PARITY-BACKLOG.md leaves .10.5.0.2.0-.4, .10.6.1.0-.4, and .10.7.0-.1.3; docs/decisions/0051-unicode-17-xid-continue-rule-labels.md; capability_conformance/unicode_rule_label_contract.json; unicode_case/generate_unicode_rule_label_contract.py; unicode_case/unicode_rule_label_regex_class.txt; specs/spec.spec; tools/check_unicode_rule_label_contract.py; rust/linkedspec-core/src/unicode_rule_label.rs; dart/lib/src/parser/unicode_rule_label.dart; julia/src/spec/UnicodeRuleLabel.jl; lua/src/linkedspec/unicode_rule_label.lua; lua/test/unicode_rule_label_identity_routes_test.lua; lua/test/unicode_rule_label_negative_isolation_test.lua; docs/knowledge/lua-unicode-rule-label-implementation-plan.md
reverify: "bash tools/run_python_project_data.sh tools/check_unicode_rule_label_contract.py; bash tools/run_lua_local.sh; cd dart && bash ../tools/run_dart_project_data.sh test test/unicode_rule_label_classifier_test[.]dart test/unicode_rule_label_routes_test[.]dart test/unicode_rule_label_identity_routes_test[.]dart test/unicode_rule_label_negative_isolation_test[.]dart test/self_hosted_unicode_rule_label_test[.]dart test/runtime_matching_test.dart && cd ..; bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-core --test unicode_rule_label_contract; bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --test unicode_rule_label_routes"
---

ADR `0051` defines a rule label as one or more Unicode 17.0.0 `XID_Continue` scalar values, with the same class at
every position. This preserves all historical `[A-Za-z0-9_]+` labels, including digit and underscore starts. The
normative repository-pinned `DerivedCoreProperties.txt` produces 806 maximally merged ranges; host `\w`, locale,
PCRE tables, and toolchain Unicode versions are not authorities.

Identity is the exact decoded scalar sequence and remains case-sensitive and normalization-sensitive. LinkedSpec
does no normalization, case mapping, or folding. Precomposed `Töp`, decomposed `To\u{0308}p`, and lowercase `töp`
are valid but distinct declarations, references, selectors, compiled keys, descriptor entries, generated-plan
labels, diagnostics, and trace identities. Strict UTF-8 decoding remains the boundary before scanning.

## Perl declarative edge targets

`SESSION-STARTUP-READING.14.2.3.11` routes explicit action, explicit blind and
bare targets through `LinkedSpec::PerlRuleLabel`. The lexical search retains
each complete candidate and the pinned predicate decides membership. The
bootstrap shares grouped-target parsing for explicit and bare action blocks.
Selectors keep their own fields, and a bare member's ownership still follows
its rule family. Empty action edges use the exact handler-key renderer and
retain the entry-only call flag. Method names, mark names and function
identifiers each use their grammar-specific scanners.
`t/and_per_regex_lifecycle.t` exercises these paths through native descriptors
and fresh generated Perl. Dot BUG-004's minimized native cases distinguish
this repair from the earlier header and symbolic-call fixes.

## Perl generated-source boundaries

`SESSION-STARTUP-READING.14.2.2` makes emitted modules declare UTF-8 when
the generated source contains non-ASCII text. A `Töp` AND rule and a Unicode
source identity retain their exact decoded values when a fresh Perl process
loads the UTF-8 bytes. `LinkedSpec::Get` captures the same source.

`SESSION-STARTUP-READING.14.2.3` owns a separate compiler defect. Earlier Perl
sources failed to compile `9Top`, `9`, and labels beginning with U+0308 because
`SpecEntry` placed the label directly in a Perl `my @...` declaration. The
matched `Top9` control compiled in Default and AND. `.14.2.3.1` gives regex-only
Default and single structural AND compiler-selected storage names when the
label cannot name a Perl lexical. The name avoids authored storage and
collection spellings. Runtime, descriptor and standalone metadata keys
preserve the exact label; selectors `009` and `9` remain distinct.
`.14.2.3.2` applies the same private name to ordered structural AND
collection declaration, slot pushes and returned array. Native and standalone
execution retain slot order and authored collection names. A second-slot
miss returns null at the same cursor as the ASCII control, after the first
slot. `.14.2.3.3` uses the exact key renderer for explicit AND dependency
lookup in native references and standalone slot maps. The `9Top` control
matches a `009` target and misses an input accepted by the distinct `9`
rule. `.14.2.3.4` applies the exact matcher key and compiler-selected storage
name to repeated-choice Perl handlers. Native and standalone regex-only
and repeated-action controls preserve both label and cursor.
`.14.2.3.5` selects private storage for `_` even though underscore is a
valid Perl identifier character. Perl reserves the complete variables `$_`
and `@_`. Native and standalone Default, AND, and repeated-choice cases
preserve `_` as the exact rule label; the neighboring label `__` also works.
`.14.2.3.6` uses the private storage name in repeated AND action collection
and forwards it to the inner AND coderef. The exact rule label still owns the
match slots. `.14.2.3.7` chooses that name after lowering the authored blocks,
then binds the compiler-owned blind child assignment and its `retv` copy to
the same storage used by AND, single choice and repeated blind handlers.
The emitted bridge prefix defines the rewrite boundary before authored
post-call code. The exact parent label stays in descriptor and trace keys.
`.14.2.3.8` uses the exact key renderer for child calls. A name such as `010`
previously became an octal Perl token and selected rule `8`. Quoted keys use
the same lookup in native rule records and generated descriptor coderefs.
The shared call renderer is used by blind edges, normalized bare edges and
authored `call(...)` lowering. The parent leaf owns the remaining reference forms.

`SESSION-STARTUP-READING.14.2.3.9` shares a header token between validation and
the native bootstrap. The token keeps the ASCII identifier boundaries and
collects the complete non-ASCII candidate. The pinned classifier decides
membership before the header is admitted. Previously, a native header containing
U+00B7 could be rejected or, with validation bypassed, read from its ASCII suffix.
The host lexical check separately determines whether emitted Perl can declare a
variable using the label. The first and explicitly selected rule routes preserve
`·Top`, `Mid·Dot`, and the tested U+1E6C0 prefix in native and standalone metadata,
results and cursors. A U+1F600 nonmember still produces a typed diagnostic in the
first and subsequent header positions.

`SESSION-STARTUP-READING.14.2.3.10` applies pinned membership to the symbolic
operand of ordinary Perl `call(...)`. The ActionIR method-value path and the
compatibility scanner and lowering contracts preserve the complete label
for native and standalone handler lookup. Computed value access checks the
written operand before treating a child call as the receiver of a bracket read.
Standalone calls, returns, assignments, indexed values and array pushes
preserve the callee and cursor for the tested middle-dot and supplementary
labels. Quoted text containing `call(...)` retains its authored value.
Reverify with
`bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/and_per_regex_lifecycle.t`.

`unicode_case/generate_unicode_rule_label_contract.py` verifies the pinned upstream hashes and deterministically
writes the neutral JSON, `linkedspec-core`'s range-table classifier, and one portable UTF-8 literal-range class in
`unicode_case/unicode_rule_label_regex_class.txt`. That self-hosted artifact encodes the same 806 merged range
endpoints directly, not a host Unicode property escape. Its checker independently reconstructs and byte-compares
the class, rejects regex/delimiter membership that would need engine-specific escaping, compiles it, and exercises
every positive, negative, and distinct fixture. Leaf `.10.5.0.1.0` adds only this generated authority;
`.10.5.0.1.1` consumes it exactly 12 times in canonical `specs/spec.spec`: one declaration site and all action,
blind-call, and bare-edge block/fluent/plain target sites. The checker rejects a missing, extra, or substituted
site while function/helper/lifecycle/fluent-method/mark identifiers retain their separate grammars.

The same generator now writes `dart/lib/src/parser/unicode_rule_label.dart`: one internal table with exact
binary-search scalar membership, complete-label validation, and longest-prefix scanning. Dart iterates runes but
must slice UTF-16 strings, so the generated scanner advances two code units for a supplementary scalar and one for
all other accepted scalars. The checker regenerates the file, independently compares all 806 endpoints, and locks
the algorithm topology; focused tests exercise every range boundary and neutral fixture. Dart's native parser now
uses this scanner for header discovery plus action, blind, and bare targets. Its validator applies the complete
predicate to every declaration and target, including JSON-reconstructed and programmatic ASTs. Invalid suffixes
remain whole failures instead of becoming valid prefixes; unrelated identifier grammars keep their own policies.

Dart's bounded self-hosted regex bridge derives that exact label atom from each canonical structural pattern
rather than owning another label table. It enables Unicode regex mode whenever a pattern contains supplementary
literal scalars, recognizes the canonical explicit lifecycle alternation and bare-edge structural families, and
directly executes current `specs/spec.spec` across all label edge forms. This shared grammar bridge and the native
Dart scanner deliberately consume the same generated scalar authority. The exact-identity suite now drives all
nine positive labels and both distinct pairs through compiled maps/order, JSON and descriptors, generated plans,
AST and emitted-payload reconstruction, an isolated emitted caller package, native/generated selectors,
diagnostics, traces, strict loading, and primary inline/file commands. Exact scalar sequence, case, and
normalization form survive every route.

All eight negative fixtures fail every programmatic and JSON-reconstructed Dart declaration/action/blind/bare
role with the same portable diagnostic. Source proof locks header/action/blind/bare token boundaries, `$Top`
no-prefix rejection, primary compilation failure, and the deliberate structural cases: `Top:` may introduce rule
`Top`, while `Top\nRule` is two tokens. Function names/parameters, ActionIR helper and fluent names, lifecycle
markers, and named-mark variables retain their existing narrower spellings; label membership never broadens them.

The Rust parser consumes its generated classifier
for headers and action, blind, and bare references; validation rechecks declarations and all edge targets so a
deserialized or programmatically constructed AST cannot bypass the policy. Focused proof covers positive/negative
membership, all syntax routes, exact compiled/descriptor/generated/emitted identities, explicit selectors, strict
loading, and traces.

The same neutral generator writes `lua/src/linkedspec/unicode_rule_label.lua` as a private Lua-5.1-compatible
classifier. Strict UTF-8 decoding, binary-search membership, complete labels, and one-based byte-prefix scanning
run unchanged on PUC Lua and LuaJIT. Exactly five header/action/blind/bare parser roles consume it, and the first
AST validator pass rechecks declarations plus all three target kinds. The identity suite derives ten unique labels
from all positive/distinct fixtures and compares exact bytes through parsed/reconstructed AST, compiled JSON and
maps/order, descriptors, generated plans, loaded/reconstructed/direct-generated runtimes, emitted modules in
process and under a fresh selected-ABI host, strict loaders, selectors, diagnostics, traces, and inline/file
primary commands. Normalization-sensitive labels remain different rules; portable artifacts deny paths and Lua
table/userdata identity. All 359 assertions pass unchanged on both ABIs.

This prerequisite removes the semantic privacy fixture's former `Töp` blocker without independently advancing
semantic rollout. Perl accepts the strict-decoded fixture route. Rust, Dart, and Julia native parsing/validation,
positive/distinct downstream identity, negative/identifier isolation, and composed signoff are aligned and closed.
PUC Lua and LuaJIT now align the generated classifier, parser/validator trust boundary, exact positive/distinct
downstream identity, and exhaustive negative/isolation proof. The `.10.7.1.3.0` audit found a pre-existing body-
fluent adapter that discarded a same-line suffix after an ASCII method prefix; `.3.1` propagates that existing
remainder and proves exact rejection plus control/valid-route preservation at 166 assertions per ABI. `.3.2`
derives all eight neutral negatives and proves source, four-role/two-trust-path, artifact, loaded/generated/emitted/
fresh runtime, selector, diagnostic, trace, loader, primary, host-denial, and adjacent-grammar boundaries at 1,542
assertions per ABI. Parent `.3` is closed; `.10.7.1.4` recomposes every committed owner unchanged and closes the
Lua prerequisite. Source/outcome planning `.10.7.2.0` follows. See
[[rust-semantic-introspection-authority-map]], [[unicode-17-case-contract-data]],
[[julia-unicode-rule-label-preflight]], [[lua-unicode-rule-label-preflight]],
[[lua-body-fluent-suffix-loss]], [[lua-unicode-rule-label-negative-isolation]],
[[primary-cli-strict-utf8-text-contract]], and
[[rust-native-spec-resolution]].

## September 6 Perl classifier checkpoint

`SESSION-STARTUP-READING.3.2.52` reconciles the complete .31 reading of
`perl/LinkedSpec/UnicodeXIDContinue.pm`: 855 lines / 17,340 bytes; baseline SHA-256
`db2185e0a2366849c126d76b27ad5591eee9463ea5e825e815e9feabe97b8947`.
ADR 0051's August 13 addition makes this generated Perl table a shared identifier authority for named
regex-slot declarations and selectors. Validation and RuleIR call the complete-string predicate, then
separately reject ASCII digit-only slot names. The classifier itself admits digit-only labels under
the rule-label policy. Its production string path unpacks scalar codepoints before binary search;
this is not a claim about accepting arbitrary caller-supplied numeric strings at the internal point API.

Current managed regeneration passes at 806 ranges, nine positive/eight negative fixtures, and two
distinct pairs. A direct in-memory Perl control independently invokes every range start/end and both
adjacent gaps (3,224 checks), all 17 fixtures, and both identity pairs. It passes without warnings.
This is direct classifier proof; public parser/generated/CLI routes retain their existing owners.
The current checker byte-compares JSON, five backend classifiers, and the portable regex class;
its Perl topology/range checks alone do not execute the Perl classifier.

Exact direct control:

```sh
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'STARTUP56_XID_CONTROL'
use strict;
use warnings;
use JSON::PP ();
use LinkedSpec::UnicodeXIDContinue ();
open my $fh, '<:raw', 'capability_conformance/unicode_rule_label_contract.json' or die $!;
my $contract = JSON::PP->new->utf8(1)->decode(do { local $/; <$fh> });
close $fh or die $!;
my $boundary_checks = 0;
for my $range (@{$contract->{xid_continue_ranges}}) {
 my ($start, $end) = map { hex($_) } @$range;
 for my $check ([$start, 1], [$end, 1], [$start - 1, 0], [$end + 1, 0]) {
  my ($point, $expected) = @$check;
  my $actual = LinkedSpec::UnicodeXIDContinue::is_xid_continue_codepoint($point);
  die "boundary $point differs" unless $actual == $expected;
  ++$boundary_checks;
 }
}
my $fixture_checks = 0;
for my $group (['positive_fixtures', 1], ['negative_fixtures', 0]) {
 for my $fixture (@{$contract->{$group->[0]}}) {
  my $actual = LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($fixture->{label});
  die "fixture $fixture->{id} differs" unless $actual == $group->[1];
  ++$fixture_checks;
 }
}
for my $pair (@{$contract->{distinct_fixtures}}) {
 die 'identity collision' unless $pair->{left} ne $pair->{right};
 for my $side (qw(left right)) {
  die 'distinct label rejected' unless LinkedSpec::UnicodeXIDContinue::is_xid_continue_string($pair->{$side});
 }
}
print JSON::PP->new->canonical(1)->encode({ranges=>scalar(@{$contract->{xid_continue_ranges}}),boundary_checks=>$boundary_checks,fixture_checks=>$fixture_checks,distinct_pairs=>scalar(@{$contract->{distinct_fixtures}}),result=>'PASS'}),"\n";
STARTUP56_XID_CONTROL
```

## September 7 Rust classifier checkpoint

`SESSION-STARTUP-READING.3.3.11` reads every line of the 850-line / 20,086-byte Rust
classifier, including all 806 range rows. Its baseline SHA-256 is
`28f1a8ffefd324a9191e8cd1bc26dad85ffa7eb6d97edf58106156311d3d114c`.
Membership binary-searches the pinned inclusive intervals. Complete labels reject
empty strings; prefix scanning walks `char_indices`, advances by `len_utf8`, and
splits only after an accepted complete scalar. It neither normalizes nor folds.

The validator prefix rechecks the complete declaration and action/blind/bare
target labels, preserving exact spelling and the declaration/edge-target role in
portable diagnostics. Fresh managed regeneration passes all 806 ranges, nine
positive/eight negative fixtures and two distinct pairs. This is source and neutral
generated-artifact proof, not a fresh Rust parser/runtime route suite.

## September 7 selected core integration coverage

Checkpoint `SESSION-STARTUP-READING.3.3.13` reads the complete 155-line core
`unicode_rule_label_contract` integration target. Its assertions pin contract
identity, version and digest; exercise the nine positive, eight negative and
prefix fixtures; preserve exact header/action/blind/bare labels; and compile
distinct scalar identities without normalization. The grouped action selector
example is parse-only.

Its malformed-source assertion allows a parse when no declaration equals the
entire invalid fixture label. It therefore does not prove blanket rejection of
malformed sources. Programmatic invalid-label tests cover declaration and action
roles; they do not independently rerun every other role or runtime carrier.
Existing `SESSION-STARTUP-READING.53` owns invalid-header suffix acceptance.

The managed locked/offline target freshly passes all five tests, with no ignored
or filtered cases, in 0.20 test seconds.
Fresh neutral regeneration again passes 806 ranges, nine positive/eight negative
fixtures and two distinct pairs. Runtime, generated and emitted identity-route
suites were not selected by this core-only checkpoint.

## September 8 Rust runtime-label consumer reading

`SESSION-STARTUP-READING.3.3.65/.66` reconciles the complete 196-line
`rust/linkedspec-runtime/tests/unicode_rule_label_routes.rs` target. Its three
current tests preserve the distinct precomposed, decomposed and lowercase labels
in compiled order and descriptors, execute native selectors, and inspect the
exact decomposed label in an enabled file trace. The generated route executes
serialized compiled state through the public plan helper for all three selectors.
Emitted proof checks exact source substrings; it does not independently compile
an emitted module. The strict file-loader control checks compiled labels and the
invalid-UTF-8 decode-stage/code pair, without executing the loaded parser.

Fresh managed neutral regeneration passes 806 ranges, nine positive/eight negative
fixtures and two distinct pairs. These are source/neutral observations, not a new
native, generated, emitted-child or cross-backend runtime test result.

## September 9 Dart classifier and selected identity checkpoint

`DART-STARTUP-READING.1.13` reads all 882 lines of the Dart classifier, including every
one of the 806 generated range rows. Inclusive binary search owns membership; complete
labels reject empty strings; prefix scanning advances one or two UTF-16 units per accepted
scalar and preserves original text without normalization or folding.

Fresh neutral verification passes 806 ranges, nine positive/eight negative fixtures and
two distinct pairs. The selected Dart registry/classifier/identity/isolation/function
parser/shell tests pass 25/25, including emitted Unicode-label execution. This is the named
selection, not a fresh complete backend or all-runtime Unicode gate.

Reconciliation with the earlier Lua body-fluent repair led to seven fresh Dart controls:
standalone .Töp(), .Top-Rule() and .Top() @unexpected lose their suffixes and compile.
Own-line/no-ASCII-prefix controls retain Raw and reject. The cause is the body-fluent
adapter's discarded remainder, not generated XID membership. [[dart-body-fluent-suffix-loss]]
owns exact replay under existing Dart .2.6 and qualifies broad adjacent-grammar isolation
claims for this additional route; the label classifier and prior identity evidence remain intact.

## September 11 Dart classifier, identity and isolation consumer completion

Dart .1.53 reads classifier1-84, identity1-416 and negative-isolation1-443 through
EOF, then routes1-70. The classifier checks both endpoints of all806 ranges plus
three invalid scalar sentinels, all neutral fixtures and exact prefix boundaries;
it does not enumerate every adjacent gap. Identity proof retains artifacts,
reconstruction, generated plans, selectors, traces and strict loading. A fresh
empty-cache package resolves offline, analyzes with fatal warnings/infos and
executes emitted source for all labels. Inline primary CLI covers every label;
the file CLI selects the supplementary fixture.

Eight negatives exercise four roles through programmatic and reconstructed ASTs
with exact diagnostics. Source tests deliberately separate colon-as-header and
newline-as-token-boundary behavior; adjacent identifier fixtures do not resolve
the previously measured standalone body-fluent suffix omission under Dart .2.6.
All 29 selected tests pass, and fresh neutral governance remains806 ranges,
9 positives,8 negatives and2 distinct pairs. Whole routes-test execution adds no
reading credit past70. No classifier, source parser or other-backend runtime change.

## September 11 Dart native-route consumer tail complete

Dart .1.54 reads unicode_rule_label_routes_test.dart 71-259 through EOF. Whole
invalid declaration/edge tokens retain rejection, and programmatic declaration/
action/blind/bare plus reconstructed header/action routes preserve exact diagnostics.
All 43 selected tests pass; neutral label governance remains806/9/8/2.
No label policy, source repair or other-backend runtime change follows.

## Verbatim closed1.53 narrative routing

  Comprehension: Trace tail registers teardown for managed temporary directories. Typed-source tests exercise three source entries, seven coordinate rows, six direct spans, three ordered-derived cases, detached values, four exact privacy-filtered errors and 92 projection rows plus seven aliases. Three mark/cursor/alias fixtures execute through native/reconstructed/generated-plan routes without an independent emitted module. Casing consumes all twelve neutral fixtures through direct/helper/receiver/array paths. Classifier checks metadata, both endpoints of806 ranges, sentinel denials, fixture membership/distinctness and UTF-16-safe prefix splits. Unicode identity checks artifacts, loaders, in-process CLI, selector diagnostics/traces and a fresh offline package with fatal emitted analysis/exit0 execution; the file CLI covers the supplementary label, while inline CLI covers all labels. Eight negative fixtures reject four roles on two AST trust paths with exact diagnostics; source colon/newline exceptions and adjacent identifier grammars stay explicit. Existing body-fluent suffix loss .2.6 remains outside those passing isolation fixtures. Unicode routes1-70 begins declaration/edge identity and the invalid suffix list.
  Verification: Physically read trace261-269 EOF, typed-source1-210/211-420 EOF, casing1-58 EOF, classifier1-84 EOF, identity1-208/209-416 EOF, negative isolation1-222/223-443 EOF and routes1-70 in untruncated output. Exact1500 fragments/44020 bytes and pinned digest pass; all115 baseline paths remain identical. All29 tests in seven selected files pass, including fresh-cache emitted Unicode execution; whole routes-test execution adds no unread suffix credit. Neutral typed-source14/0/231, Unicode labels806/9/8/2 and casing1563/1581 mappings,158/464 ranges,12 fixtures pass. Coverage/preservation, Knowledge/book/memory/histories, diff hygiene and all doctrines govern the focused commit. Prior .2.3/.2.6/.2.13 defects remain open; no source or other-backend runtime change.
