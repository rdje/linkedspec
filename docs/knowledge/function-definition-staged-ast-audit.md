---
id: function-definition-staged-ast-audit
title: Function-definition staged AST tests need a wrapper harness, named captures, and exact provenance
answers:
  - "what is the expected staged function_definition AST shape"
  - "why should function_definition tests use a wrapper top rule"
  - "why does direct top function_definition return null captures"
  - "why are numbered captures wrong for zero-arg functions"
  - "how should zero-arg function definitions parse"
  - "how should regex braces in function bodies be tested"
  - "why can a division call before a regex truncate a function body"
  - "how does Perl preserve a literal brace after a grouped regex comma"
  - "what function definition variation matrix is required"
  - "what did STAGED-LINKED-PARSING.5.2 audit"
date: 2026-07-02
status: current
tags: [architecture, staged-parsing, user-functions, ast, source-provenance, language-neutral]
evidence: "The July STAGED-LINKED-PARSING.5.2 audit and ADR 0017 record the function node shape, exact provenance, and wrapper harness. Supporting .2.3.2 and .2.3.3 repair optional fields. Supporting .2.7 preserves regex braces and recovery after an unclosed declaration. Supporting .2.14 preserves division before a later pattern in the definition shell. Supporting .2.15 keeps literal closing braces within complete grouped regex operands in Perl helper calls."
reverify: "PERL5LIB= bash tools/project_data_run.sh prove -Iperl t/variadic_user_function_contract.t t/multiline_helper_pattern_validation.t"
---

The focused function-definition AST harness should not make `function_definition` itself
the top regex rule. A top rule has no entering match, so `entry_group(...)` is null
there. Use a small wrapper top rule that dispatches to a normal
`function_definition:` rule, collects child values, and returns them from `LX`.

The July 2 `specs/spec.spec` function rule used numbered captures around an optional
parameter list. Numbered capture helpers compact participating captures, so zero-argument
functions shifted the body into `params` and left `body` null. Supporting `.2.3.2`
retains the independent `params` and `blkFN` values.

The target staged node is a source-ordered function-definition object with `type`,
`name`, parsed `params`, `arity`, exact `source_text`, neutral `source_span`, exact inner
`body_source`, `body_span`, a `body_parse_job`, and a stitched `body_ast` after dispatch.

The variation matrix must include zero/one/many params, whitespace and newline variants,
functions before and between rules, nested bodies, quoted braces, escaped quotes, regex
literals containing braces, adjacency to comments/rules, malformed definitions,
duplicates, collisions, and reserved names.

## September 13 historical finding reconciliation

The July audit above already identified zero-argument capture drift and regex-brace
body loss in `spec.spec`; neither is first discovered in this startup session.
STAGED `.5.3.1/.5.3.2` implemented the dedicated grammar and its consumers, which
retain exact body text. Supporting `.1.18` reconfirmed the self-hosted zero-argument
case; `.1.19` links that existing evidence to repair `.2.3.2` and gives the
self-hosted regex-body gap its own repair `.2.7`.

Four current comparisons use fixed and fixed-prefix variadic definitions, each
with a quoted-brace control and a `/}/` regex body. Self-hosted regex cases return
only `{ return(matches(value, /}` as body, truncating at the regex brace; quoted
controls and all four dedicated inner body strings remain exact. The responsible
self-hosted body regex protects quotes and nested braces but has no regex-token
boundary. The dedicated `regex_literal` child consumes the entire regex before
an outer close can be selected. The source still differs; the earlier dedicated
parser implementation must not be misreported as repair of the canonical
self-description. No primary function-body execution outcome is inferred here.

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl - <<'SELF_HOSTED_REGEX_BODY_RECONCILIATION'
use strict;
use warnings;
use LinkedSpec;
use JSON::PP;
my $json=JSON::PP->new->canonical;
my $self=LinkedSpec::get_parser('spec');
my $dedicated=LinkedSpec::get_parser('user_function_definition');
my @rows;
for my $params('value','value, ...rest') {
 for my $regex(0,1) {
  my $body=$regex?' return(matches(value, /}/)) ':' return("}") ';
  my $definition="fn probe($params) {$body}";
  my $source="Root::\n$definition\n";
  my $ast=$self->(\$source);
  my @functions=map {grep {$_->{type} eq 'function_definition'} @$_} @$ast;
  die 'self function count' unless @functions==1;
  my $want=$regex?'{ return(matches(value, /}':"{$body}";
  die 'self exact body changed' unless $functions[0]{body} eq $want;
  my $definitions=$dedicated->(\$definition);
  die 'dedicated full body changed' unless @$definitions==1 && $definitions->[0]{body_source} eq $body;
  push @rows,{parameters=>$params,regex=>$regex,self_body=>$functions[0]{body},dedicated_body=>$definitions->[0]{body_source}};
 }
}
print $json->encode(\@rows),"\n";
SELF_HOSTED_REGEX_BODY_RECONCILIATION
```

Related current evidence: [[spec-defined-user-function-definition-parser]] and
[[self-hosted-grammar-ast-drift]]. All prior dated audit evidence remains intact.

## December 5 — require the closing brace after lexical tokens

The fixed and variadic named body captures consume slash-delimited regexes and
line comments before considering brace delimiters. A slash without a complete
regex can still be consumed as ordinary body text. Dart recognizes the authored
token alternatives when matching these captures and preserves older patterns.
The two-anchor prototype reused `function_body_token` and `function_body_brace`
and preserved valid bodies. With `fn probe(value) { return(matches(value, /}/))`
before `Next: /x/`, it consumed through EOF and omitted `Next`. The complete
body match keeps `Next` in this malformed case. The nested variadic declaration
is missing in Rust on both the activation and the candidate, under `.2.9`.
Reverify with
`PERL5LIB= bash tools/project_data_run.sh prove -Iperl t/variadic_user_function_contract.t`
and the Dart `regex_pattern_views_test.dart` through the project-data wrapper.

## December 5 — ambiguous slash before a pattern operand

At `6c707affb`, `fn probe(value) { return([/(8, 2), matches(value, /}/)]) }`
revealed a defect in the dedicated shell. Its `regex_literal` started at
the division slash and ended at the actual pattern's opener. The brace after
that false match closed the function, so `body_source` ended at `matches(value, /`.
Reproduce with that commit's `user_function_definitions` in `specs/user_function_definition.spec`.
Add `Root::` and `I { return(probe("}")) }` before the declaration and `Next: /x/`
after it. The primary Perl command with `--top-rule Root --input x` failed
compilation. `LinkedSpec::Get` reported trailing unsupported paragraph content
on line 3 starting at `/)]) }`.

The repair checks the source after a candidate closing slash when the first
slash is followed by an open parenthesis. A real grouped pattern can be
followed by action punctuation, a complete statement continuation, or the end
of its line. In `/word}/` and `/]}/`, the opening slash leaves pattern text
where an action boundary would have to be. That rejects the earlier candidate
and leaves the regex literal for the body scanner. Dart compiles the authored
body tokens from the canonical pattern. Reverify with the Perl contract above
and `test/regex_pattern_views_test.dart` through the Dart project-data wrapper.

Both public RGX builds `4c2c7a87b5229686` and `555fd1fe6fdc87d7` allow the
first slash through a negative lookahead whose continuation branches contain
an alternation. Independent inverse assertions fix the isolated lexical token.
With the token first in the brace alternation, the isolated body also matches.
The full function prefix with its ASCII identifier classes still produces the
short match. Replacing those classes with `\w+` makes the probe pass and
also broadens the accepted first character. `.2.9` preserves the authored
signature and body separately through the public RGX interface. `.2.16`
retains the direct dependency reproduction.

## December 5 — grouped comma-pattern execution

At `c0044168d`, the dedicated and comparison grammars preserved the complete body of
`fn comma(value) { return(matches(value, /(a,b),c}/)) }`. With the activation
definition grammar, a root returning `[comma("a,b,c}"), quantifier("}")]`
returns `[null,1]`, where `quantifier` uses `/(?:}){1}/`. A root containing
`I { return(matches("a,b,c}", /(a,b),c}/)) }` fails Perl validation at the
closing brace. These sites are outside the definition-shell correction.

`MethodExpr::_pattern_stays_in_operand` located the complete regex but rejected
its lone `}` while checking whether the token crossed a helper argument boundary.
Both `/(a,b),c}/` and `/(a,b),(c})/` therefore produced an empty helper-pattern
range. `.2.15` treats that brace as pattern text in a recognized helper operand.
A brace matching a scanned opener still closes its pair, and an unmatched
parenthesis or bracket still rejects the candidate. The earlier division and
false-terminator controls remain in `t/multiline_helper_pattern_validation.t`.
