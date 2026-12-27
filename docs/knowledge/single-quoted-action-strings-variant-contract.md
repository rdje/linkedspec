---
id: single-quoted-action-strings-variant-contract
title: Single-quoted and double-quoted action strings are a variant-agnostic LinkedSpec contract
answers:
  - are single quoted strings supported by all LinkedSpec variants
  - can substr regex mutation use a single quoted pattern
  - is single quote syntax Julia specific
  - which quote style should be used around a pattern containing double quotes
  - why does Perl newline escape decoding depend on the helper or assignment route
  - how does Perl preserve backslash escapes and sigils in generated DSL string literals
  - which quoted escape pairs does the Rust action parser decode
date: 2026-09-23
status: current
tags: [dsl, strings, quotes, perl, rust, dart, julia, variants]
evidence: "The mdBook formal grammar defines both \"text\" and 'text' as string literals. Perl ActionIR ValueExpr recognizes single_quoted_literal and double_quoted_literal. JULIA-BACKEND-PARITY.6.2.4.5.2 locks the exact single-quoted pattern containing an embedded double quote and \\s in Perl actionir_ast_parser.t, Rust parse_string_literal_single_quotes, Dart action_ast_parser_test.dart, and Julia's executable statement-mutation test. All four preserve the same pattern value. This is a language contract for every backend, including future variants, not Julia-specific syntax."
reverify: "prove -Iperl t/actionir_ast_parser.t && cargo test --manifest-path rust/linkedspec-core/Cargo.toml parse_string_literal_single_quotes && (cd dart && bash ../tools/run_dart_project_data.sh test test/action_ast_parser_test.dart)"
---

Both quote delimiters denote scalar string literals in `.spec` action code. Every backend must accept them with the
same value meaning; a backend may not treat single quotes as a variant extension or compatibility-only spelling.

Prefer the delimiter that minimizes escaping. A regex-substitution pattern containing a double quote is clearer as
`substr(value, '"|\s', "", go)` than as a double-quoted string with an escaped embedded quote. The equivalent
double-quoted form remains valid.

Backslash content still belongs to the string/pattern. In a single-quoted pattern, `\s` remains the regex whitespace
escape across the current Perl, Rust, Dart, and Julia parsers.

## September 13 implementation qualification

The shared scalar-string contract remains. Exact primary Perl probes now show
`"@capture_gaps"` becoming empty through generated host interpolation while its
single-quoted twin preserves the literal. [[self-hosted-grammar-ast-drift]] records
the source/generated mechanism and `SUPPORTING-SOURCE-READING.2.4` repair ownership.
The earlier pattern fixture does not cover this sigil-bearing case.

## September 23 escape-route qualification

Startup `.86.4.6` records a separate context mismatch in the same repair owner's
scope. The side-effect-free diagnostic
`docs/checkpoints/SESSION-STARTUP-READING.86.4.6.pl` shows `return("x\ny")`,
assignment of that literal, and assignment of `cat("x", "\n", "y")` returning
literal backslash-plus-`n`. Inline `matches(cat("x", "\n", "y"), /x` + LF +
`y/)` instead matches the LF pattern and returns1. Generated lowering contains
`"\\n"` for the former paths and `"\n"` for the latter. Public and independent
lowered execution agree within each route. Run the diagnostic through
`bash tools/project_data_run.sh env PERL5LIB= perl -Iperl`.

`SUPPORTING-SOURCE-READING.2.4` already owns sigils, backslashes and supported
escapes across literal/aggregate/generated routes. Reconcile that contract in
its repair; neither route is silently promoted into a new portable rule here.
Physical multiline quoted-subject validation is repaired separately by
`.86.4.7`; its public/generated proof and unchanged escape boundary are recorded
in [[perl-multiline-helper-pattern-validation]].

## December 26 repair

`SUPPORTING-SOURCE-READING.2.4` gives parsed strings an explicit Perl emission
boundary. Source reconstruction keeps DSL spellings for callers that parse
them again. The emitted expression preserves the parsed value, including
backslashes, quotes, and sigils. `"a\r\nb"` keeps the backslash characters in
Perl as in the other runtimes. `"@capture_gaps"` retains the directive text.
The generated-source contract exercises native and independently loaded
execution. The multiline regex controls supply physical LF or CRLF when a
physical line ending is part of the subject.

## December 27 Rust escape repair

`SUPPORTING-SOURCE-READING.2.21` repairs BUG-002 reproduced in Dot's
`8c40557` audit and the normal file and fluent Rust CLI routes. The Rust
expression scanner already found the closing delimiter, but stored the
original bytes inside the quotes. `parse_string` now decodes exactly `\\`,
`\"`, and `\'` under either quote delimiter. Unknown pairs such as `\r`,
`\n`, `\s`, and a backslash followed by a Unicode scalar keep their written
characters. S-expression document parsing retains its raw lexemes. The
runtime fluent and emitted-source suites check the action value through the
public and reconstructed carriers.
