---
id: rust-bare-variable-newline-consumption
title: Rust preserves newlines after plain variables and indexed reads
answers:
  - "why does a Rust bare variable assignment lose its newline separator"
  - "why does copied equals tx need a semicolon before recognition rollback"
  - "which task fixes Rust variable lookahead consuming newline"
  - "why does an indexed read or array call result consume the next Rust statement"
date: 2026-12-15
status: focused repair under SESSION-STARTUP-READING.69, token-use enforcement remains separate
tags: [rust, parser, newline, lookahead, assignment, startup-reading]
evidence: "SESSION-STARTUP-READING.69 reproduced the separator loss with ordinary bindings. The core variable_statement_boundaries and runtime regex_statement_boundaries tests cover multiline suffixes, source positions and execution."
reverify:
  - "bash tools/ram_guard.sh -- bash tools/run_cargo_local.sh test -j1 --locked --offline --manifest-path rust/Cargo.toml -p linkedspec-core -p linkedspec-runtime --test variable_statement_boundaries --test regex_statement_boundaries -- --test-threads=1"
  - "rg -n 'skip_whitespace_before_suffix|fn parse_var_or_call|fn parse_access_segments' rust/linkedspec-core/src/expr.rs"
---

## Ordinary values

At `03a9d1456`, set `seed = 7; items = array(7); table = hash("n",7)` in
a Rust initializer. Follow `copied = seed` with LF then `out = copied`.
The primary CLI rejected compilation. Substituting `items[0]`, `table["n"]`
or `array(7)[0]` for the read had the same effect. A semicolon or a
trailing comment before LF let the next statement run. On input `x` the
following `/x/ E { return(out) }` returned `7`.

The plain name and final access segment both consumed the line break
before checking the next character. Keep whitespace only for an actual
suffix. An opening parenthesis can follow a name. An index or fluent
method can follow either form. Otherwise the statement parser needs to
see the separator. Both parser modes cover the character spans of
adjacent writes. The runtime checks source and compiled JSON round trips,
native execution and generated v2 execution. See the StatementSplit
example in `docs/linkedspec-book/src/dsl/actionir-lowering-mental-model.md`.

## September diagnosis

The newline-only assignment `copied = tx` followed by `recognition_rollback(tx)` triggered
`expected ';' or newline between statements at byte 84` in an I block. At the dated baseline, Rust semantic construction reported
compiled and the CLI exited zero with null because compiler::parse_rule_code_block
dropped this error class. Startup .45.1 made rule-code parse errors propagate.
A semicolon after `tx` isolated the forbidden token use under .68.
Perl rejected both sources for that use. The regex suffix flag scanner
is separate under .49.

The historical inputs are described in [[rust-recognition-token-variable-use-gap]].
The warning did not prove that the intended I block executed. Replay the
ordinary examples above independently of those historical scratch files.
