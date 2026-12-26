---
id: self-hosted-grammar-ast-drift
title: "Self-hosted grammar fidelity repairs and remaining literal interpolation gap"
answers:
  - "is spec.spec still relevant to current LinkedSpec"
  - "does spec.spec cover final codeblock function definitions"
  - "why does the self hosted parser omit typed functions"
  - "why does a bare fluent edge lose its attached block"
  - "why does Child.with put the fluent chain in the index"
  - "why does fn zero lose its body in spec.spec"
  - "why does a rest only function invent a fixed parameter"
  - "why does indentation turn a lifecycle fluent into a bare edge"
  - "why is the capture_gaps directive AST value empty"
  - "does Perl interpolate sigils in double quoted action literals"
  - "what repairs own the current self hosted grammar drift"
  - "how does Rust preserve nested bodies in comparison matches"
date: 2026-09-13
status: typed declarations, attached fluent text, optional captures and Rust comparison bodies repaired
tags: [spec, self-hosting, grammar, ast, captures, lifecycle, functions, perl, literals, SUPPORTING-SOURCE-READING]
evidence: "SUPPORTING-SOURCE-READING.1.18 establishes the dated source and parser comparisons below. SUPPORTING-SOURCE-READING.2.1 adds omission-sensitive staged definition recurrence in t/variadic_user_function_contract.t. The remaining repair owners are listed below."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/variadic_user_function_contract.t t/standalone_lifecycle_block_self_hosted_contract.t"
---

# Retained role and limits

The director agrees on September13 that `spec.spec` remains relevant as a tested,
accurate self-description of today's backend-neutral language. It is a current
comparison-parser dependency with maintained fixtures, distinct from the excluded
historical application specs. That role is a maintenance obligation, not evidence
that every accepted construct is already represented faithfully.

Perl's primary path still uses the bootstrap and dedicated function-definition
grammar. All six historical function controls below register exactly one primary
function. The original typed-final and typed-only specimens each returned a dedicated
definition and were missing from the self-hosted tree.

## Typed final-codeblock repair — 2026-12-05

`spec_file` dispatches the start of a final-codeblock declaration to
`codeblock_function_definition`. Its named captures keep the optional fixed
parameters distinct from the final parameter. The child consumes quoted strings,
comments, regex literals and nested brace islands before its close edge emits
the version-1 staged definition. An assignment from a bare rule name reads a
local binding. `definition = call(codeblock_function_definition)` invokes the
child, and `push(current, definition)` appends its completed result.

The self-hosted typed node has the same `fixed_params`, `codeblock_param`,
`parameter_kinds`, source text and spans, payload and parse intent as the dedicated
definition shell. The primary compiler normalizes that shell to its existing
version-3 outward signature and independently dispatches the body. `spec_file`
returns paragraph nodes for inspection. The dated six-form RED below can still be
replayed against `4d04114fb`. Current recurrence lives in
`t/variadic_user_function_contract.t` and checks exact shapes, source slices,
neighboring parts, four invalid signatures, an unfinished body and primary
invocation of both forms.
The focused CLI comparison feeds that mixed source, including its body islands,
to `--spec-file specs/spec.spec --top-rule spec_file --input-file` in Perl, Rust,
Dart, Julia and Lua. The five JSON results agree byte for byte.

## Fluent edge block ownership — 2026-12-05

[[fluent-edge-block-ownership]] records the Perl diagnostic and owns the
separate standalone-call and detached-block cases.

## Attached blocks on bare fluents — 2026-12-05

At `78b3ec030`, the authored `.spec` captures `blkBEF`. The generated
handler returns the target, selector, chain and source form. The exact
test distinguishes two bodies plus nested, quoted, header-rest and unindexed
spelling. `bare_edge_fluent` now adds `code` when `blkBEF` contains a block.
The test also covers plain and explicit edge records. The current named
selector and chain reads come from `7186055aa`. The directly affected Dart
regex views now assert those names and the optional `inline_bare` and selector
positions observed through the public match API.

The focused short-body fixture returns byte-identical JSON from all five
primary CLIs with `--spec-file specs/spec.spec --top-rule spec_file`. A nested
body is preserved by Perl, Dart, Julia and Lua. Rust drops that entire edge
at `78b3ec030` and with the `.2.2` projection applied. Both legal member starts
show the miss, including nested braces with no quotes or internal newlines.
`.2.9` owns that recognition gap.

The Rust miss occurs before the handler runs. An isolated rule with only the
bare fluent pattern also misses the nested specimen. The published RGX API
alone reproduces a related boundary failure on `Child { if (1) { return(1) } return(2) }`.
`Regex::compile` followed by `find_first` fails to match this pattern:

```regex
\AChild[ ]*(?<block>\{(?:[^{}]++|(?&block))*\})\z
```

Changing `[ ]*` to a literal space or `\s*` matches the entire subject using
the same named recursion. Both existing RGX library builds gave the same
result. Replacing the canonical horizontal repetitions with simple
alternations in an isolated copy still dropped the nested edge. These are
historical comparison failures. `.2.9` repairs LinkedSpec's match composition.
The December 6 standalone report preserves both public API reproductions and
the observed controls in `docs/upstream/rgx/class-before-recursive-body/`.
RGX published `bd49eab4bcedd40c051837fec8d673cc5e49978a`. The exact
revision passes both original cases and all seven controls through the
standalone public API. `.2.16.2` adopts it through Git and retires the
temporary split matcher. The original comparison cases still exercise
full body text, captures, source positions and malformed recovery.

## Rust comparison bodies — 2026-12-05

The Rust matcher compiles the authored prefix and named braced body separately
through the public RGX API for the comparison function and bare-fluent forms.
It combines their captures and absolute UTF-8 byte spans. Earliest start and
authored slot order still select the match. A complete body can replace a
shorter native match at the same start in the same slot.

The exact preimage lost later paragraphs after a shortened mixed-slash body.
The focused fixture now agrees byte for byte across five primary CLIs. It
covers nested function and attached edge bodies, a named selector, a Unicode
target, and the next header after an unclosed declaration. Run
`bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --test variadic_user_function_contract`
and the same package's `--lib helpers::regex_engine` tests for slot and span
controls. Direct RGX probes using the original combined pattern reproduce the
underlying problem tracked in `.2.16`.

## Bare fluent selector participation — 2026-12-05

The named-capture implementation landed in `7186055aa`. A replay on its
parent `0f77d0dc1` put `.if(1).return(match_text()).endif()` in `index` and `()`
in `fluent` for unindexed `Child`. The current node carries `null` in `index`
and the complete chain in `fluent`. The recurrence in
`t/standalone_lifecycle_block_self_hosted_contract.t` checks absent, numeric,
and named selectors at the header boundary and exercises each primary
selection. The focused five-CLI comparison retains the same three shapes
and the neighboring attached body.

## Fixed function parameter participation — 2026-12-05

The pre-repair `fn zero()` node put its body in `params` and carried `null`
in `body`. The handler used positional fields after the optional parameter
capture. Named `params` and `blkFN` now preserve `null` for empty parameters
and the complete braced body. Padded empty signatures follow the dedicated
shell's whitespace convention. The Dart adapter compiles the authored fixed
prefix and forwards its participating names to the complete match.
`t/variadic_user_function_contract.t` verifies empty, padded-empty and
nonempty fixed declarations and their primary registration.

## Rest-only variadic capture participation — 2026-12-05

Before `.2.3.3`, `fn rest(...args) { return(args) }` produced a fixed
parameter `args` and copied `{ return(args) }` into the rest parameter name.
Its minimum arity was 1 and its body was null. The optional fixed list was
absent from the compact numbered captures. `spec_file` now reads the named
parameters, rest name and braced body. It splits the fixed list once and
derives the minimum arity from that list. Spaces inside the signature
parentheses follow the dedicated definition shell.

Dart compiles the authored prefix before the recursive body marker for both
forms and forwards participating names. The positional adapter still
supplies the legacy empty placeholder. The Perl recurrence compares both
variadic shapes with the signature contract and padded declarations with the
dedicated shell. The Dart recurrence covers participating names, an omitted
fixed capture and the contiguous rest marker.

The flat-body rest-only and fixed-prefix specimens produce byte-identical
JSON on all five CLIs. Rust omits a variadic declaration with a nested harray
body on both the clean `2c5acf050` grammar and the repaired grammar. The
other four CLIs include the complete node. Rust's primary command executes
the same declaration and returns the harray. The miss is before handler
projection. The current and original variadic regexes match the flat body
through `rgx_core::Regex::find_first`, but miss the nested input. Passing
only the recursive body pattern matches both bodies.

On public RGX builds `4c2c7a87b5229686` and `555fd1fe6fdc87d7`, this
reduced pattern matches `collect{value}` and misses `collect{{value}}`.

```regex
\A[A-Za-z_]\w*(?<body>\{(?:[^{}]++|(?&body))*+\})\z
```

Replacing `[A-Za-z_]\w*` with `collect` or `\w+` matches both. The reduced
control isolates an interaction between a preceding character class and a
nested body. `.2.9` repairs the comparison matcher by issuing independent
prefix and body matches. `.2.16` retains the direct public reproduction.

## Perl direct function statement boundary — 2026-12-05

During zero-argument verification, `fn nested() { if (1) { return("nested") } }` made the top action
`I { return(["left", nested(), "right"]) }` return `"nested"` as the entire
parser result. Assignment and `cat` callers show the same premature return.
A plain function body `return("plain")` preserves the calling array.

`LinkedSpec::Get` preserves the whole staged body and its nested RETURN in
the descriptor. The emitted caller places the conditional in a Perl `do`
block. Its host `return` exits the surrounding parser handler. With `if (0)`
followed by `return("fallthrough")`, the staged AST includes both statements,
but emitted code uses the unsupported helper fallback and produces a null
element. The existing Perl function MVP rejects direct statement bodies.
Its mixed marker control is retained under `DART-STARTUP-READING.2.9.3.3`.
Supporting `.2.10` routes direct controls through the unsupported-helper
diagnostic before source fallback. The selected caller result retains both
surrounding values and an undefined result for the unsupported call. Returned
conditional value blocks still scope returns within their value. The focused
native and fresh cases live in `t/variadic_user_function_contract.t`.

# Confirmed repair ownership

| Owner | Observed defect | Demonstrated cause and repair boundary |
| --- | --- | --- |
| `.2.1` | The original grammar dropped both final-codeblock declaration forms. | Repaired by the staged definition production above. |
| `.2.2` | The original grammar returned identical nodes for distinct bare fluent bodies. | Repaired by the `code` projection above. |
| `.2.3` | Unindexed fluents, fixed zero-argument functions and rest-only functions shifted fields. | The three repaired grammar consumers read named fields after optional captures. The runtime still compacts nonparticipating numbered captures. |
| `.2.4` | `@capture_gaps` produces an empty directive string; the same double-quoted text also becomes empty in a primary action. | Perl literal lowering passes quoted source through, leaving host interpolation in generated code. Repair general literal fidelity and verify directive metadata, rather than only changing that grammar quote. |
| `.2.5` done | A leading space/tab formerly made `I.return("a")` a bare edge. | The bare fluent production reserves a lifecycle marker followed by a dot, including optional intervening whitespace. |

All ids expand under [[SUPPORTING-SOURCE-READING]]. Scoped startup follows ADR0123.
Implementation and focused verification share each bounded repair leaf;
`.2.3` has one such leaf per affected production. A separate `.2.6` owns the
commit checker/registry capacity drift recorded in [[task-partition-capacity-registry-drift]].
Logging and exact reproduction are not defect closure.

# Mechanisms and matched controls

**Optional captures.** Numbered `entry_group` values are zero-based participating
captures; an absent optional group is omitted, and subsequent values compact.
[[rust-capture-group-helper-indexing]] records that backend-neutral contract.
`LinkedRE::_build_match_info` preserves it, and dumped handlers access the resulting
array directly. The September comparison found these affected outputs:

- `Child.with()` had index `.with()` and fluent `()`. `7186055aa` now uses named
  fields, and the December comparison confirms the null selector and complete chain.
- `fn zero() { return(1) }` had params `{ return(1) }` and null body. `.2.3.2`
  verifies the named fields above.
- `fn rest(...args) { return(1) }` had positional params `["args"]`, rest name
  `{ return(1) }`, minimum arity1 and null body. `.2.3.3` verifies the named fields above.

Fixed-parameter and fixed-prefix variadic controls produce function nodes through
both grammars. Primary descriptors register one function for all six controls,
including zero/rest-only cases. This evidence does not assert all dedicated AST
fields or execute those function bodies.

**Attached text.** `specs/spec.spec`171 captures the optional `blkBEF`;172 returns
only type/target/index/fluent/source_form. The dumped return handler agrees.
Explicit action and blind fluent controls retain full raw text; grouped bare
blocks retain code, and plain indexed edges retain their index. Loss is demonstrated
for the self-hosted bare fluent AST, not inferred as a primary execution failure.

**Historical lifecycle selection.** Before `.2.5`, the generated root called `LinkedRE::or` with its compiled
dependency alternation. For `Root::` followed by unindented `I.return("a")`, both
candidate patterns start at offset7; lifecycle wins the authored-order tie. With
one space or tab, lifecycle starts at8 while bare fluent starts at7, so the latter
wins. Descriptor regex matches and the actual combined matcher agree in all three
cases. Spacing before the call parentheses does not remove the issue. Brace-form
explicit and standalone lifecycle controls are correct. Source owners are
`lifecycle_fluent`187 and `bare_edge_fluent`171; the earlier anchored
`lifecycle_block_line` production already distinguishes brace-form reservation.
[[duplicate-regex-slot-identity-contract]] documents the correct earliest-start,
then authored-order choice policy. Do not change that runtime policy to mask this
grammar defect or merge it with existing Rust whitespace repair owners.

**Lifecycle reservation repair.** Only `bare_edge_fluent` guards the start of its
target capture against `I|LS|LE|LX|E|EX|IT` followed by optional whitespace and
a dot. Dart consumes that guard before reading the authored Unicode label
class and includes it in the compiled prefix. Lifecycle captures keep the
same offsets and `raw` shape. Marker-prefix labels and indexed comparison
edges keep their prior captures. Reverify with
`PERL5LIB= bash tools/project_data_run.sh prove -Iperl t/standalone_lifecycle_block_self_hosted_contract.t`
and `cd dart && bash ../tools/run_dart_project_data.sh test test/regex_pattern_views_test.dart`.
The exact `.2.5` activation also fails that Dart file's two variadic view
assertions. `.2.3.3` added `params` and `rest_param` beside `blkVFN`. Updating
the shared expected map exercises the shipped captures in both API routes.

**Literal fidelity.** `ValueExpr::_lower_primitive_literal_expr` returns the quoted
DSL token unchanged for strings. Dumped primary code contains
`return "@capture_gaps";`, while the directive handler contains the same quoted
value in its returned hash. Perl evaluates it as array interpolation and returns
empty in these probes. The single-quoted control emits `return '@capture_gaps';`
and preserves the literal; ordinary double-quoted `"capture_gaps"` also survives.
Both delimiters are backend-neutral scalar strings under
[[single-quoted-action-strings-variant-contract]]. The demonstrated general defect
belongs to literal lowering and emitted values, not to gap execution semantics.
Other sigils, escapes and affected lowering routes are explicit repair verification
work, not already measured claims.

`SUPPORTING-SOURCE-READING.2.4` repaired this at the Perl string emission
boundary. The explicit `capture_gaps_directive` CLI entry now returns
`{"directive":"@capture_gaps","type":"capture_gaps"}`. The historical probes
below record the earlier defective outputs. See
[[single-quoted-action-strings-variant-contract]].

`SUPPORTING-SOURCE-READING.2.19` updates the current full `spec_file` AST
assertion in `t/inter_match_gap_capture_perl_contract.t` to expect the
same directive text. Canonical CI had found that this assertion still
expected the empty field. The historical audit reads the exact predecessor
test from Git through the source-backed fixture stage.

# Exact dated reproductions

The four blocks intentionally assert the current defective results alongside
positive controls. An exit0 confirms reproduction only. They create no production
source change and require no RGX/PGEN rebuild. Generated parser text is diagnostic
scratch, not an additional physical source-reading credit.

The `SELF_HOSTED_FUNCTION_COMPARISON` block is the historical omission oracle.
Use the pre-repair grammar for that block and the current test for repaired behavior.

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'SELF_HOSTED_FUNCTION_COMPARISON' > .linkedspec-data/scratch/support118/function_grammar_proof.json
use strict;
use warnings;
use LinkedSpec;
use JSON::PP;

my $json = JSON::PP->new->canonical;
my $self = LinkedSpec::get_parser('spec');
my $definitions = LinkedSpec::get_parser('user_function_definition');
my $descriptor = LinkedSpec::get_parser('spec', return_descriptor => 1);
my @function_rules = sort grep { /function_definition/ } keys %{$descriptor->{spec}};
die "unexpected self-hosted function rules\n"
    unless $json->encode(\@function_rules) eq $json->encode(['function_definition', 'variadic_function_definition']);
my @rows;
for my $case (
    ['fixed', 'fn probe(value) { return(value) }'],
    ['variadic', 'fn probe(value, ...rest) { return(value) }'],
    ['zero', 'fn zero() { return(1) }'],
    ['rest_only', 'fn rest(...args) { return(1) }'],
    ['typed_final', 'fn probe(value, body: codeblock) { return(value) }'],
    ['typed_only', 'fn probe(body: codeblock) { return(1) }'],
) {
    my ($name, $definition) = @$case;
    my $self_source = "Root::\n$definition\n";
    my $definition_source = "$definition\n";
    my $self_ast = $self->(\$self_source);
    my $definition_ast = $definitions->(\$definition_source);
    my @self_functions = map { grep { $_->{type} eq 'function_definition' } @$_ } @$self_ast;
    my $typed = $name =~ /^typed_/ ? 1 : 0;
    die "self-hosted comparison changed for $name\n" unless @self_functions == ($typed ? 0 : 1);
    die "definition parser lost $name\n"
        unless ref($definition_ast) eq 'ARRAY' && @$definition_ast == 1
            && $definition_ast->[0]{type} eq 'function_definition';
    my $full_source = "$definition\nRoot::\n I.return(1)\n";
    my $full = LinkedSpec::Get(\$full_source, return_descriptor => 1);
    die "primary registration lost $name\n" unless $full->{meta}{function_count} == 1;
    push @rows, { case => $name, self_hosted => $self_ast,
                  definition_parser => $definition_ast,
                  primary_function_count => 0 + $full->{meta}{function_count} };
}
print $json->encode({ self_hosted_function_rules => \@function_rules, cases => \@rows }), "\n";
SELF_HOSTED_FUNCTION_COMPARISON
```

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'SELF_HOSTED_EDGE_AST' > .linkedspec-data/scratch/support118/edge_grammar_proof.json
use strict;
use warnings;
use LinkedSpec;
use JSON::PP;

my $json = JSON::PP->new->canonical;
my $parser = LinkedSpec::get_parser('spec');
my $body='{ return("a") }';
my $bare={type=>'bare_edge',target=>'Child',index=>'1',fluent=>'.with()',source_form=>'bare'};
my %expected=(
 action_fluent=>{type=>'action_edge',target=>'Child',fluent=>'1',raw=>'-> Child[1].with() '.$body},
 action_bare=>{type=>'action_edge',target=>'Child',index=>'1'},
 blind_block=>{type=>'blind_edge',target=>'Child',code=>$body},
 blind_fluent=>{type=>'blind_edge',target=>'Child',fluent=>'1',raw=>'=> Child.with() '.$body},
 blind_bare=>{type=>'blind_edge',target=>'Child'},
 bare_group=>{type=>'bare_edge',targets=>'Child[1] | Other',code=>$body,source_form=>'bare'},
 bare_fluent_a=>$bare, bare_fluent_b=>$bare,
 bare_plain=>{type=>'bare_edge',target=>'Child',index=>'1',source_form=>'bare'},
 lifecycle_explicit=>{type=>'lifecycle',marker=>'I',code=>$body,source_form=>'explicit'},
 lifecycle_fluent=>{type=>'bare_edge',target=>'I',index=>'.return ("a")',fluent=>' ("a")',source_form=>'bare'},
 lifecycle_bare=>{type=>'lifecycle',marker=>'I',code=>$body,source_form=>'bare'},
 split=>{type=>'split_marker',marker=>'@mark(piece)',name=>'piece'},
 gaps=>{type=>'capture_gaps',directive=>''},
);
my @rows;
for my $case (
    ['action_fluent', '-> Child[1].with() { return("a") }'],
    ['action_bare', '-> Child[1]'],
    ['blind_block', '=> Child { return("a") }'],
    ['blind_fluent', '=> Child.with() { return("a") }'],
    ['blind_bare', '=> Child'],
    ['bare_group', 'Child[1] | Other { return("a") }'],
    ['bare_fluent_a', 'Child[1].with() { return("a") }'],
    ['bare_fluent_b', 'Child[1].with() { return("b") }'],
    ['bare_plain', 'Child[1]'],
    ['lifecycle_explicit', 'I { return("a") }'],
    ['lifecycle_fluent', 'I.return ("a")'],
    ['lifecycle_bare', '{ return("a") }'],
    ['split', '@mark(piece)'],
    ['gaps', '@capture_gaps'],
) {
    my ($name, $item) = @$case;
    my $source = "Root::\n $item\n";
    my $ast = $parser->(\$source);
    my $want=[[{type=>'rule',label=>'Root',mode=>'',top=>1},$expected{$name}]];
    die "exact AST changed for $name\n" unless $json->encode($ast) eq $json->encode($want);
    push @rows, { case => $name, source => $source, ast => $ast };
}
print $json->encode(\@rows), "\n";
SELF_HOSTED_EDGE_AST
```

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'SELF_HOSTED_MECHANISM_AST' > .linkedspec-data/scratch/support118/mechanism_proof.json
use strict;
use warnings;
use LinkedSpec;
use JSON::PP;

my $json = JSON::PP->new->canonical;
my $generated = '';
my $parser = LinkedSpec::get_parser('spec', dump_parser_source => 1,
                                   parser_source_ref => \$generated);
open my $out, '>:raw', '.linkedspec-data/scratch/support118/self_hosted_generated.pl' or die $!;
print {$out} $generated;
close $out or die $!;
die "generated directive changed" unless index($generated,q{return {"type" => "capture_gaps", "directive" => "@capture_gaps"};})>=0;
my @rows;
for my $item (
    'I.return("a")', ' I.return("a")', "\tI.return(\"a\")",
    'I.return ("a")', ' I.return ("a")',
    'Child.with()', 'Child[1].with()',
    'fn zero() { return(1) }', 'fn rest(...args) { return(1) }',
    '@capture_gaps',
) {
    my $source = "Root::\n$item\n";
    my $ast=$parser->(\$source);
    my $expected;
    if ($item eq '@capture_gaps') { $expected={type=>'capture_gaps',directive=>''} }
    elsif ($item =~ /^fn zero/) { $expected={type=>'function_definition',name=>'zero',params=>'{ return(1) }',body=>undef} }
    elsif ($item =~ /^fn rest/) { $expected={type=>'function_definition',version=>2,name=>'rest',signature=>{kind=>'callable_signature',version=>1,positional_params=>['args'],rest_param=>'{ return(1) }',min_arity=>1,max_arity=>undef},body=>undef} }
    elsif ($item eq 'Child.with()') { $expected={type=>'bare_edge',target=>'Child',index=>'.with()',fluent=>'()',source_form=>'bare'} }
    elsif ($item eq 'Child[1].with()') { $expected={type=>'bare_edge',target=>'Child',index=>'1',fluent=>'.with()',source_form=>'bare'} }
    elsif ($item =~ /^I/) { $expected={type=>'lifecycle',marker=>'I',fluent=>'1',raw=>$item} }
    else {
      my $chain=$item;$chain =~ s/^[ \t]*I//;
      my $args=$chain;$args =~ s/^\.return//;
      $expected={type=>'bare_edge',target=>'I',index=>$chain,fluent=>$args,source_form=>'bare'};
    }
    my $want=[[{type=>'rule',label=>'Root',mode=>'',top=>1},$expected]];
    die "exact mechanism AST changed for $item" unless $json->encode($ast) eq $json->encode($want);
    push @rows, { item => $item, ast => $ast };
}
print $json->encode({ generated_characters => length($generated), generated_file_bytes => -s '.linkedspec-data/scratch/support118/self_hosted_generated.pl', cases => \@rows }), "\n";
SELF_HOSTED_MECHANISM_AST
```

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'SELF_HOSTED_SELECTION_LITERAL' > .linkedspec-data/scratch/support118/selection_literal_probe.json
use strict;
use warnings;
use LinkedSpec;
use JSON::PP;
my $json=JSON::PP->new->canonical;
my $d=LinkedSpec::get_parser('spec',return_descriptor=>1);
my @rows;
for my $indent ('', ' ', "\t") {
 my $source="Root::\n${indent}I.return(\"a\")\n";
 my @candidates;
 for my $label ('lifecycle_fluent','bare_edge_fluent') {
  my $re=$d->{spec}{$label}{re}[0];
  pos($source)=7;
  die "candidate missing" unless $source =~ /$re/g;
  push @candidates,{label=>$label,start=>0+$-[0],end=>0+$+[0]};
 }
 pos($source)=7;
 my $match=LinkedRE::or(\$source,$d->{dependency_regex_map}{spec_file});
 my $label=$d->{spec}{spec_file}{dependency_refs}[$match->{index}]{label};
 my $want=length($indent)?'bare_edge_fluent':'lifecycle_fluent';
 die "choice changed" unless $label eq $want;
 die "wrong candidate start" unless $candidates[0]{start}==7+length($indent) && $candidates[1]{start}==7;
 push @rows,{indent=>$indent,candidates=>\@candidates,selected=>$label};
}
my @literal;
for my $case (
 ['double',q{Root::
 I.return("@capture_gaps")
},''],
 ['single',q{Root::
 I.return('@capture_gaps')
},'@capture_gaps'],
 ['ordinary',q{Root::
 I.return("capture_gaps")
},'capture_gaps'],
) {
 my ($name,$source,$want)=@$case;
 my $generated='';
 my $parser=LinkedSpec::Get(\$source,dump_parser_source=>1,parser_source_ref=>\$generated);
 my $input='';my $got=$parser->(\$input);
 die "literal control changed $name" unless defined($got) && $got eq $want;
 my @returns=grep {/^return /} split /\n/,$generated;
 push @literal,{case=>$name,result=>$got,generated_return=>\@returns};
}
print $json->encode({selection=>\@rows,literals=>\@literal}),"\n";
SELF_HOSTED_SELECTION_LITERAL
```

Related: [[spec-spec-self-hosted-grammar]], [[bootstrapspec-vs-spec-spec-dual-path]],
[[spec-defined-user-function-definition-parser]], [[terse-primitive-literal-parity]],
[[supporting-source-reading-coverage]], and [[current-supporting-grammar-dependencies]].

# September 13 suffix-reading reconciliation

`.1.19` finds the existing July [[function-definition-staged-ast-audit]] card:
zero-argument drift was already known and now maps explicitly to `.2.3.2`.
Four current comparisons also confirm its self-hosted regex-brace truncation
finding in both fixed and fixed-prefix variadic definitions. New `.2.7` owns
faithful body extraction and recurrence; the dedicated parser preserves all four
body strings. Exact reproduction and source cause live in that historical audit
card. There are now six grammar/literal repair roots with eight bounded repair
leaves, plus the separately owned checker mismatch `.2.6`; every repair remains
open. The earlier `.1.18` counts are its dated checkpoint, not the current total.
