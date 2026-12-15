---
id: terse-statement-separator-contract
title: "SPEC-FORMAT-TERSE.1.5.4 — newlines separate top-level DSL statements; semicolons separate adjacent same-line statements; nested semicolons stay protected."
answers:
  - "how are terse DSL statements separated"
  - "do newline separated helper statements work without semicolons"
  - "are semicolons still required for same-line helper statements"
  - "does the last statement on a line need a semicolon"
  - "does same-line whitespace separate DSL statements"
  - "are semicolons inside return payloads protected"
  - "why does Top.if attached block with elseif still work"
  - "what owns SPEC-FORMAT-TERSE.1.5.4 statement separators"
date: 2026-09-06
status: confirmed
tags: [dsl, actionir, semicolons, statement-split, rust, parity, spec-format-terse, SPEC-FORMAT-TERSE]
evidence: "SPEC-FORMAT-TERSE.1.5.4, 2026-06-29. Perl phase0 subtest `spec_format_terse_1_5_4_statement_separator_contract` proves newline-separated `set(...)\nreturn(...)` splits and lowers to valid generated Perl with an inserted `;`, semicolon-separated same-line statements still lower, same-line whitespace adjacency remains raw, and nested semicolons inside `return(do { my $x = 1; $x })` stay protected. `StatementSplit::Core` now requires a line break for implicit method-boundary splitting; `RewritePipeline` inserts the generated terminator for newline-separated lowered statements. `BootstrapSpec::Core` normalizes captured fluent attached-control tails with newline separators so `Top.if(...) { ... } elseif(...) { ... } else { ... }` remains supported without making arbitrary same-line helper adjacency canonical. Rust parser tests `parse_newline_separated_statements_without_semicolons` and `parse_same_line_statements_require_semicolons`, runtime test `terse_1_5_4_newline_and_semicolon_statement_separators_run`, and oracle fixture `terse_1_5_4_newline_statements` lock parity. STATEMENT-SEPARATOR-EXAMPLE-ALIGNMENT.1, 2026-07-10, removed redundant line-ending semicolons from the Dart hash-helper executable fixture and its focused runtime test passed unchanged."
reverify: "env PERL5LIB= prove -q -Iperl t/phase0_regression.t && cargo test --manifest-path rust/linkedspec-core/Cargo.toml parse_newline_separated_statements_without_semicolons && cargo test --manifest-path rust/linkedspec-core/Cargo.toml parse_same_line_statements_require_semicolons && cargo test --manifest-path rust/linkedspec-runtime/Cargo.toml terse_1_5_4 && (cd dart && bash ../tools/run_dart_project_data.sh test test/runtime_interpreter_test.dart --name 'executes hash helpers receiver chains and mutation boundaries')"
---

# Statement Separator Contract

Top-level helper statements in structured action/lifecycle blocks are separated by either:

- a newline between statements, or
- an explicit semicolon between adjacent statements on the same physical line.

The semicolon is a separator, not a line terminator: `first(); second()` needs the middle semicolon, while the
last statement does not need a trailing semicolon. Plain spaces do not create a statement boundary.

## Perl Lowering Detail

A newline in `.spec` source is not a Perl statement terminator. The Perl reference therefore records when two
canonical statements were newline-separated and inserts the generated `;` after the previous lowered Perl
statement when needed.

Nested semicolons inside expression payloads remain part of that payload. For example, the semicolon inside
`return(do { my $x = 1; $x })` does not split the outer DSL statement; a following newline does.

## Attached-Control Note

Fluent attached-control syntax can still use conventional branch tails such as:

```text
-> Top.if(on) {
  return_undef()
} elseif(alt_on) {
  say("alt")
} else {
  return_undef()
}
```

Bootstrap normalizes the captured `elseif`/`else` tail into newline-separated helper statements before ActionIR
splitting. That keeps attached-control syntax supported without treating arbitrary same-line helper adjacency
as canonical.

## Perl Coverage and Known Comment Gaps

The focused `.1.5.4` lock established the separator contract and the ordinary `set(...)` then `return(...)`
lowering path. A later exhaustive helper audit found and `FUTURE-PARITY-BACKLOG.1.6.1.1` closed a broader
coverage gap for the measured function-call, assignment, cursor/capture, and control-marker sequences.
Parentheses, brackets, blocks, quoted strings, and regex payloads retain their nested/newline protection.
That repair does not establish universal line-comment coverage; see the qualification below.

## 2026-09-06 comment qualification

`SESSION-STARTUP-READING.3.2.33` measures twelve public Perl combinations. An inline comment after an
assignment hides the generated semicolon for LF/CRLF, causing handler compilation failure. CR-only comments
absorb a following return even with an explicit semicolon or standalone comment. No-comment controls pass
for all three newline spellings. [[perl-comment-newline-lowering-drift]] records the exact toolbox probes,
source mechanisms, and repair ownership `.34.1`/`.34.2`; the authored separator contract is unchanged.

On December 11, `.34.1.2` repaired LF/CRLF for Perl scalar assignment comments.
`.34.1.6` preserves comments inside attached bodies and `.34.1.7` supplies
the separator before comments on complete helper calls. `.34.2` preserves
following statements after a CR comment in live and emitted Perl.
`.34.3.1` skips comments at Rust statement boundaries while retaining
literal hashes. `.34.3.2` preserves block text and separates Dart statements
around comments. `.34.3.3` covers Julia comments, including quoted hashes
on continuation lines. `.34.3.4` verifies both Lua variants with the
same commented assignment. Public signoff remains with `.34`.

## Links

- Tree: [[SPEC-FORMAT-TERSE]] leaf `.1.5.4`.
- Example-alignment follow-up: [[STATEMENT-SEPARATOR-EXAMPLE-ALIGNMENT]] leaf `.1`.
- Resolved implementation gap: [[perl-newline-statement-separator-coverage-gap]].
- Supersedes the separator portion of [[terse-literals-calls-separators-access-ground-truth]].
- Call-spacing boundary: [[terse-call-spacing-contract]].
