---
id: perl-comment-newline-lowering-drift
title: "Action comment boundaries across LF, CRLF and CR on the six primary commands"
answers:
  - "why does a newline assignment with an inline comment fail in Perl"
  - "how does Rust skip action comments without losing regex hashes or source spans"
  - "why did Dart accept an unterminated action edge or a commented closing brace"
  - "does Dart keep inline comments in action statement spans"
  - "why did Dart parse a bare child's regex assignment as an invalid slot"
  - "does Julia distinguish line comments from multiline quoted hashes and division"
  - "how do PUC Lua and LuaJIT preserve action comments and reject commented closes"
  - "does universal newline support include CR line comments"
  - "why does Get return a wrapper when a generated handler has a syntax error"
  - "where is a generated newline semicolon placed relative to a comment"
  - "which task owns Perl comment and newline statement loss"
  - "why does a closing delimiter inside an inline comment affect Perl validation"
  - "how does Perl report mismatched closing delimiters across action lines"
  - "which backends reject a tight comment that resembles a named regex"
  - "which backends require an arrow for named child selectors"
  - "how do Dart and Julia preserve named bare selectors and reject malformed unchecked edges"
  - "why does a Perl physical CR pattern return zero against a quoted backslash-r"
date: 2026-12-29
status: confirmed-open
tags: [perl, actionir, statement-split, comments, newline, lowering, SESSION-STARTUP-READING]
evidence: ".86.4.8.2 adds six exact public/lowered/fragment-depth cases: inline pattern/) comments reduce depth to0 and cause a later unexpected brace; no-comment and standalone-comment twins retain1. Existing .34.1 owns validation as well as separator repair. SESSION-STARTUP-READING.3.2.33: twelve distinct public Get/Core/substitution combinations; the three inline-comment cases repeated with dump_parser_source inspection. Source owners: StatementSplit/Mode.pm 21–29, StatementSplit/Core.pm, RewritePipeline.pm 189–203 and 519–527."
reverify: "Run the two repository-managed commands under Reverify; inspect result and context_error, not merely wrapper_returned or process exit."
---

# Comment and newline lowering drift

The authored separator contract remains [[terse-statement-separator-contract]]. Its universal implementation
claim is too broad. On 2026-09-06, public Perl `Get` with rule `Top:: /x/ -> Top { ... }` and input `x`
produces these results. The rule header and outer action boundaries use LF; only the indicated action boundaries
vary. Each case has a fresh runtime context.

| Action shape | LF | CRLF | CR |
| --- | --- | --- | --- |
| `name="ok"<EOL>return(name)` | `"ok"`, no error | `"ok"`, no error | `"ok"`, no error |
| `name="ok" # note<EOL>return(name)` | no result, error | no result, error | no result, no error |
| `name="ok"; # note<EOL>return(name)` | `"ok"`, no error | `"ok"`, no error | no result, no error |
| `name="ok"<EOL># note<EOL>return(name)` | `"ok"`, no error | `"ok"`, no error | no result, no error |

## Mechanisms at the September intake

For inline LF and CRLF, Core returns the assignment/comment and return as separate statements. RewritePipeline
records `rewritten_end` after the complete lowered assignment, including its trailing comment. Its pending
newline terminator insertion uses that endpoint, producing `$name = "ok" # note;` followed by `return $name`.
The semicolon is comment text, so generated handler compilation fails. The dumped parser source confirms this
placement. Explicit authored semicolons before the comment avoid that LF/CRLF failure.

For CR alone, `StatementSplit::Mode::consume_line_comment` clears its state only on LF. The comment and following
return remain in the same split statement. Dumped host source retains the CR and `return $name` in the comment;
invocation has no result and records no context error. Explicit separators before the comment and a standalone
comment line do not rescue that following return. Fixing splitter state alone is insufficient unless emitted
host newlines also end the comment.

`Get` returns a CODE wrapper in all cases, including handler compilation failures. A CODE reference and
process exit zero therefore do not prove successful compilation or execution. The probes check the invocation
result, `runtime_ctx_ref->{last_error}`, splitter output, lowered text, and dumped source.

[[SESSION-STARTUP-READING]] `.34.1` owns lexical separator placement; `.34.2` owns CR comment state and emitted
host newline handling. Both follow required reading and policy review. No runtime repair is included in this
reading checkpoint. Other runtimes and generated-parser execution routes were not measured here. These are
distinct from [[perl-quoted-primitive-rewrite-event-drift]] and the earlier repaired non-comment assignment seam
in [[perl-newline-statement-separator-coverage-gap]].

## CR comments on December 14

`.34.2` reproduced silent return loss for standalone comments and explicit
semicolons. At `9f8851427` the implicit assignment instead failed handler
compilation. The probes below now yield `"ok"` in the Perl reference.
`StatementSplit::Mode` keeps CRLF together and ends a comment on lone CR.
The host pass uses the splitter to replace only those comment boundaries
with LF after lowering. The validation view masks comment text before CR
inside actions so a later nested closing brace is still visible. The
original source and decoded offsets stay intact.

Run `prove -Iperl t/actionir_cr_comments.t t/actionir_statement_source_frames.t t/multiline_helper_pattern_validation.t`
under the managed wrapper for live, emitted, source-frame and payload checks.

`SESSION-STARTUP-READING.34.5` verifies the carriage-return pattern case against
the quoted-value contract from `SUPPORTING-SOURCE-READING.2.4` (`b821596e5`). The
written `\r` in the old test is two characters in the subject. A pattern with a
physical carriage return correctly returns `0` for that subject and `1` for the
physical-CR subject. Native and emitted execution agree with a direct Perl regex
on both sides of the comparison, with and without a trailing comment. The Perl
CR suite now tests both subject spellings and the case-insensitive pattern.

`.34.3` owns the peer difference. Run the primary commands with
`--inline-spec` containing `Top::\n /x/ -> Top {\nname="ok" # note\rreturn(name)\n }\n`
(decode escapes to physical characters) and `--input x`. Perl returns
`"ok"`. At intake Rust and both Lua commands reported compilation failure, Dart and
Julia invocation failure. Replacing CR with LF gives the same peer errors.
Removing ` # note` while keeping CR restores `"ok"` on every peer.
Rust's statement separator scan stopped before the hash. The action
splitters in Dart, Julia and Lua initially retained the comment in the assignment.
Keep the spec-level bare edge boundary distinct from action statements.

### Perl delimiter matching

Before `.34.4`, calling
`LinkedSpec::Validation::validate_dsl_syntax` on `Top:: I {\n return(1))\n`
with decoded LF accepted a parenthesis in place of a brace. Public
`Get` reached `bootstrap_parse` and failed there without the offending
line. With a following brace on line three, validation blamed that line.
The fragment scanner tracked only depth, including after a lone CR comment.

The syntax trial now carries expected closers from the header through
continuation lines. The first wrong closer reports both characters on
the original line at `validate_dsl_syntax`. Metadata and regex discovery
retain their depth-only scans. Raw Perl quotes retain existing balance
checks. The validation view records their opener offsets so characters
inside `q<([)]>` impose no DSL delimiter types. Recognize callable
signature pipes before host quotes, including a final parameter named
`q`. See [[perl-source-membership-callable-signature-precedence]].

Recheck with `bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/action_delimiter_validation.t t/actionir_cr_comments.t t/multiline_helper_pattern_validation.t`.
The CR control closes the block first, then adds a stray parenthesis.
It retains the existing unexpected-closer diagnostic.

### Rust statement comments

`.34.3.1` makes the Rust command above return `"ok"` for LF, CRLF and CR.
The outer brace scanner already skipped comments. The action parser now
uses the same line end at statement and branch boundaries. Lookahead
must stop before apparent writes and mutations in a comment. A slash
call before a hash remains speculative so `/(x)#y/` keeps its pattern.
Nested writes keep the same horizontal padding as a semicolon control.
Run the managed Cargo tests `--test action_comments` in Core and
`--test regex_statement_boundaries` in Core and Runtime.

The Core separator test at `4f79298f9` expected an unflagged payload
for `/x/i`. The later `d42199d00` preserved modes in the existing string.
The test now checks `(?i)x` for `/x/i` and `(?x)x` for `/x/ogx`.
See [[action-regex-operands-and-runtime-kinds]] and Runtime
`string_predicate_result_receivers::regex_literal_flags_follow_the_existing_helper_contract`.

### Dart action boundaries

At `daa99ed57`, the Dart action splitter retained trailing comments.
The outer reader counted a commented brace as a real close. Independently,
`Top::\n /x/ -> Top {\nreturn(7)\n` with input `x` returned `7` despite
the missing close. Edge elements discard the outer wrapper and lifecycle
balance validation cannot recover it. In `Child { rx=/(x)/ # }` the
invalid slot fallback also claimed `Child { rx` before the bare reader.

`.34.3.2` skips comments in the outer and nested scans and excludes them
from individual statement spans. Only the original block owns the whole
text. Direct statement positions retain UTF-16 offsets, and whole-spec
blocks retain their existing normalization. Check a speculative closing
brace with the bounded slash choices, reject unclosed edges and attached
branches before removing the wrapper, and keep a newline before a rebuilt
closer after a comment. A bare member gets first refusal before the invalid
slot fallback. Valid named declarations still take priority.

Run the managed Dart `test -j 1 test/regex_brace_blocks_test.dart` from
`dart` for direct, native, reconstructed, plan, emitted and negative cases.
The CLI pair above returns `"ok"` for all three breaks and compilation
fails for the unclosed edge with and without a commented closing brace.

### Julia action boundaries

At `97f5808f3` the Julia CLI failed at invocation for `# note` and at
compilation for `# ignored }`. An unclosed edge without the comment
executed `return(7)`. As in Dart, the edge had lost its outer wrapper
before lifecycle validation, and an invalid slot name could capture
`Child { rx`. The braced reader also forgot an open quote on the next
line. A literal `# }b"` there could end the block.

`.34.3.3` preserves quote state and indentation, ends comments at CR
or LF and keeps nested statement spans in character units. Actual
closing braces are required before dropping or rebuilding wrappers.
Division with a trailing comment could borrow a later opening slash
from `/x/`. The grouped pattern check now examines what follows the
possible closing slash. See [[julia-outer-regex-brace-collection]].
Run its managed outer collection and grouped action tests. The Julia
command pair now returns `"ok"` on all three newline forms.

### Lua action boundaries

At `6db7bd9a7` both Lua commands failed compilation on every commented
assignment above. The string reader received source after a closing
quote. A commented closing brace exposed `return(name)` as a rule
member. In `.34.3.4`, statement splitting keeps the original character
spans, nested scans ignore commented delimiters and the collector and
validator ignore braces in comments. Rebuilt attached branches retain
a line break when a comment ends the body. See [[lua-actionir-ast-parser]].
The Lua pair now returns `"ok"` on all three breaks. The primary commands
were checked per backend. Public signoff is separate.

## Reverify

The first command compares the three inline cases and exposes their generated source. The second covers
the nine controls. Its descriptive `wrapper_returned` key names the same CODE-reference check that the original
control output called `compiled`; neither label establishes handler compilation.

```sh
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl -MLinkedSpec -MLinkedSpec::ActionIR::StatementSplit::Core -MJSON::PP - <<'PERL'
use strict;use warnings;
my $json=JSON::PP->new->canonical->allow_nonref;
my $trim=sub {my $s=shift;return undef unless defined $s;$s =~ s/^\s+|\s+$//g;return $s};
for my $eol (['LF',"\n"],['CRLF',"\r\n"],['CR',"\r"]){
 my $code='name="ok" # note'.$eol->[1].'return(name)';
 my $parts=LinkedSpec::ActionIR::StatementSplit::Core::split_action_ir_statements($code,$trim);
 my $lowered=LinkedSpec::call_spec_handler_subst('Top',$code);
 my $spec="Top::\n /x/ -> Top {\n$code\n }\n";my %ctx;my $src='';
 my $p=LinkedSpec::Get(\$spec,runtime_ctx_ref=>\%ctx,dump_parser_source=>1,parser_source_ref=>\$src);
 my $input='x';my $got=ref($p) eq 'CODE' ? $p->(\$input):undef;
 print $json->encode({source_comment_lines=>[grep { /# note|return \$name/ } split /\n/,$src],eol=>$eol->[0],parts=>$parts,lowered=>$lowered,wrapper_returned=>ref($p) eq 'CODE'?1:0,result=>$got,context_error=>defined($ctx{last_error})?1:0}),"\n";
}
PERL
```

```sh
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl -MLinkedSpec -MLinkedSpec::ActionIR::StatementSplit::Core -MJSON::PP - <<'PERL'
use strict;use warnings;
my $json=JSON::PP->new->canonical->allow_nonref;
my $trim=sub {my $s=shift;return undef unless defined $s;$s =~ s/^\s+|\s+$//g;return $s};
for my $kind (qw(no_comment explicit_semicolon standalone_comment)){
for my $eol (['LF',"\n"],['CRLF',"\r\n"],['CR',"\r"]){
 my $code=$kind eq 'no_comment' ? 'name="ok"'.$eol->[1].'return(name)' : $kind eq 'explicit_semicolon' ? 'name="ok"; # note'.$eol->[1].'return(name)' : 'name="ok"'.$eol->[1].'# note'.$eol->[1].'return(name)';
 my $parts=LinkedSpec::ActionIR::StatementSplit::Core::split_action_ir_statements($code,$trim);
 my $lowered=LinkedSpec::call_spec_handler_subst('Top',$code);
 my $spec="Top::\n /x/ -> Top {\n$code\n }\n";my %ctx;my $src='';
 my $p=LinkedSpec::Get(\$spec,runtime_ctx_ref=>\%ctx,dump_parser_source=>1,parser_source_ref=>\$src);
 my $input='x';my $got=ref($p) eq 'CODE' ? $p->(\$input):undef;
 print $json->encode({kind=>$kind,eol=>$eol->[0],parts=>$parts,lowered=>$lowered,wrapper_returned=>ref($p) eq 'CODE'?1:0,result=>$got,context_error=>defined($ctx{last_error})?1:0}),"\n";
}
}
PERL
```

## Inline comment text and structural validation (2026-09-24)

The grouped-operand repair's numeric controls expose a distinct validation route
within existing `.34.1` ownership. With an explicit semicolon, the action
`hit = matches("7", /(14,2)); # pattern/)` followed by `return(hit)` still fails
whole-spec validation. The `.floor()` receiver twin fails identically. Independent
lowering compiles and returns1 in both cases, so the existing missing-semicolon
mechanism does not explain this observation.

`Validation::_scan_rule_edges_in_fragment` counts the comment's `)` as a structural
closer: the first line's depth becomes0 instead of1, and the next line's real
`}` is reported as unexpected. Its structural loop has no inline-comment branch.
Both no-comment and standalone-comment controls return1 publicly and retain the
expected1-to0 depth transition. No generic comment repair is included in .86.4.8.2.

Reverify all six fixed cases through LinkedSpec's own probes:

```sh
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl docs/checkpoints/SESSION-STARTUP-READING.86.4.8.2-comments.pl
```

Inspect `first_line_scan`, `final_line_scan`, `direct`, `public` and `last_error`.
At the recorded intake revision, all direct actions returned 1 and the two
inline public cases rejected at `validate_dsl_syntax`.

## Physical-line validation repair

`.34.1.1` replays the inline action and lifecycle examples on LF and CRLF.
The prior validators consumed the commented `)` as a closer. The edge scan
also returned a second dependency for `# -> Missing`. Both validators now
end the physical-line scan at the unquoted comment marker, preserving raw
Perl `$#`, regex and quoted payloads, and real delimiters. The validation
view masks hash characters in recognized raw quote forms without changing
source offsets. The view protects adjacent `q#...#` delimiters
through complete multiline quotes and keeps `#` after a sigiled variable as
a comment marker.
The exact focused suite is `prove -Iperl t/multiline_helper_pattern_validation.t`.
See `.34.1.2` for generated separators and `.34.2` for lone CR.

The adjacent same-line slash test still expected null on a Default rule miss
even though that case authors `E { return("/") }`. The committed parser and
independently emitted source both returned `"/"` after `.27.2.3` restored
Default finalization. The fixture now checks `"/"` for that case on LF and
CRLF. Cases without `E` continue to expect null on a miss.

## Perl scalar assignment separators on 2026-12-11

`.34.1.2` uses the statement splitter's quote and pattern modes to separate a
terminal line comment from assignment input and generated Perl. It keeps
literal hashes, host quote delimiters and the array index sigil. The scalar
assignment lowerer appends the original comment outside the generated binding
presence code. The rewrite pipeline inserts the separator before the comment
without changing the original-source event or its span. Live and independently
emitted LF and CRLF cases are covered by
`t/multiline_helper_pattern_validation.t`.

## Helper statements on 2026-12-14

`set(name, "ok") # note<EOL>return(name)` yields both an enclosing raw
statement and an unmatched `set_value` event. Before `.34.1.7`, the helper
was rewritten after the return, too late to request a separator. Equal
calls could also trip the ambiguous raw statement guard.

`RewritePipeline` now lowers a uniquely identified helper in the statement's
position when its original span exactly covers the executable prefix.
Replacement ends at the call. The separator search starts after the comment,
so a semicolon in the comment cannot suppress insertion. Diagnostic events
retain their original text and order. The commented helper subtest in
`t/multiline_helper_pattern_validation.t` compares implicit and authored
separators for actions and lifecycle blocks on LF and CRLF, including live
and emitted execution. Source-comment classification remains with
SPEC-LANGUAGE-SELF-CONTAINMENT .1.3.3.0.7.3.

The `.34.2` section above covers standalone CR.

## Comments in attached Perl control bodies

Before `.34.1.6`, `ControlFlow` joined branch statements with same-line
separators. The authored comment in
`if(1) { name="ok"; # note<EOL>return(name) }` absorbed the return and closing
brace. The uncommented twin returned `"ok"`. The branch writer now ends the
comment before the next statement or generated brace. It uses the same
lexical boundary to put any needed separator before the comment. Early
default switch reconstruction uses that writer before lowering the recorded
branch. The attached-control subtest in `t/multiline_helper_pattern_validation.t`
covers LF and CRLF, standalone comments, comment-free and explicit separators,
nested conditionals, a while tail, and case and default branches.

## Comments after complete bare members

`.34.1.3` repaired the bootstrap and comparison grammar together. The
bootstrap's plain, block, and fluent forms now accept either the newline
boundary or the start of a comment at the end of the member. Validation
admits plain commented members at a body-line start or as the first member
after the header. The grammar leaves the comment to its own token. Slot
name scans cannot claim `Child#=/z/` as a declaration. Indented lifecycle
blocks keep priority in the comparison grammar.

Use the two LF and CRLF subtests in `t/rule_local_cursor_perl_execution.t`
to check native and emitted values, bootstrap target/line/selector fields,
and the self-hosted AST. The peer diagnostic uses `Top::|`, a body member
of `Child#=/z/`, `E { return(cat("parent-", retv)) }`, and the child below.
Run each primary command against input `bb` to select slot zero.

```spec
Child:OR
 /b/
 needed=/x/
 E { return("exit") }
```

Before `.34.1.4`, Rust, Dart, Julia, Lua 5.4 and LuaJIT all rejected
`Child#=/z/`. Spacing before the hash helped only Rust. The declaration
scanners reached the equals sign inside the comment and claimed the member
before bare-edge recognition. Exclude a hash only in the candidate name.
Keep pattern scanning and ordinary invalid-name validation intact.

Run `tools/run_cli_conformance.pl` as in `cli_conformance/README.md` with
`--manifest tests/lifecycle/bare-member-comments.json` on each primary
command. The standalone comment supplies the expected result for tight LF
and spaced CRLF. The named pattern uses `x#b` because a hash at the start
of the input line would exercise leading trivia. See
[[rust-leading-input-trivia-boundary]].

Before `.34.1.5`, Dart and Julia read only numeric bare indices and treated
`Child[needed]` as raw syntax. Use `Child[needed]#=/z/` with the same child.
The primary commands now return `"parent-exit"` on `xx` and null on `bb`.
Bare targets carry the selector kind and spelling through JSON, named
resolution and semantic projection. The numeric and plain wire forms stay
unchanged. A bare AND call rejects selectors before blind lowering.

Skipping general validation also used to let `-> Child[!]` reach index
zero. The shared action resolver checks selector kind before resolving
either spelling. Recheck with the Dart and Julia
`named_selector_identity_validation_test` files, Dart's `bare named`
semantic source case and the independently executed emitted source stage
of `dart/test/inter_match_gap_capture_contract_test.dart`. The Julia
identity test includes fresh emitted execution. See
[[dart-null-named-selector-validation-gap]] and
[[julia-null-selector-and-identifier-validation-gaps]].
