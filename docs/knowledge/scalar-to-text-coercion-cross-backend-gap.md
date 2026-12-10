---
id: scalar-to-text-coercion-cross-backend-gap
title: Scalar-to-text fixture parity has bounded coverage and an open large-number spelling gap
answers:
  - does cat convert booleans identically on all LinkedSpec backends
  - does cat accept null arrays hashes identically on all variants
  - how does cat stringify 1.0 across backends
  - what task closed scalar string coercion parity
  - is concat still an alias for cat
  - how do runtimes spell large numbers and small fractions through cat
date: 2026-11-20
status: current
tags: [scalar, string, coercion, cat, perl, rust, dart, julia, lua, parity]
evidence: "Historical July 12 LUA-BACKEND-PARITY.4.3.2.1.3 fixture proof covers Perl, Rust, Dart, Julia, PUC Lua, and LuaJIT. SESSION-STARTUP-READING.3.3.10 reads the complete authority and proves cat(1e20-as-full-decimal-literal, empty-string) returns different native Rust/Perl text; .55.2 owns resolution. .3.3.7 separately proves unary cat arity divergence under .51. Existing numeric fixture samples -0.0, 1.0 and 1.25 do not establish arbitrary magnitude parity."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/scalar_text_contract.t && bash tools/run_cargo_local.sh test --manifest-path rust/Cargo.toml -p linkedspec-runtime lua_backend_parity_4_3_2_1_3_scalar_text_contract && (cd dart && bash ../tools/run_dart_project_data.sh test test/scalar_text_contract_test.dart) && bash tools/run_lua_local.sh"
---

## Fact

The portable scalar-to-text authority specifies:

- strings are unchanged;
- booleans become `1` and `0`;
- finite numbers use stable decimal text, including `-0.0` as `0`, integral-looking `1.0` as `1`, and `1.25`
  as `1.25`;
- null, array, harray, and codeblock values are not scalar text, so any such argument makes the whole result null.

The July executable fixture established its selected cases on Perl, Rust, Dart,
Julia, PUC Lua and LuaJIT. It did not cover every portable source value or numeric
magnitude. Its codeblock row fixes the semantic value-kind rule; the original
construction-only rollout note is historical. Rust bound-variable invocation and
generic final blocks subsequently landed under `.11.4.2` and `.11.4.3`, as recorded
in [[rust-callable-codeblock-literal-state]].

September native controls exposed unary cat and large-number spelling boundaries.
SESSION-STARTUP-READING.51 now repairs the former with focused ordinary-entrypoint
checks: zero/unary cat returns null without operand effects, and Perl preserves
helper precedence over a same-named variable. Normal CLI/native/reconstructed/
generated/emitted tests share examples/cat-arity.spec; full admission is separate.
Two-argument `cat(100000000000000000000, "")` still has the separately owned
Rust/full-decimal versus Perl/exponent spelling gap (`.55.2`). That requires
reference-policy reconciliation before changing the frozen authority. Neither
bounded fixture parity nor the cat arity repair closes it. Commands and limits:
[[rust-hash-separator-and-cat-arity-defects]], [[rust-large-number-conversion-defect]].

`cat` is the current helper name. The old `concat` spelling remains retired and is not an alias.

## December 10 public CLI controls

All six routes compile and run this source on input `x`.

```spec
Top::
 /x/ -> Done {
   return([
     cat(42.0, ""),
     cat(-0.0, ""),
     cat(1.25, ""),
     cat(100000000000000000000.0, ""),
     cat(-100000000000000000000.0, ""),
     cat(0.0000001, ""),
     cat(1000.0, ""),
     cat("100000000000000000000", "")
   ])
 }

Done::
 /x/
```

All routes agree on `42`, `0`, `1.25`, `1000`, and the authored string.
Perl spells the large positive and negative numbers `1e+20` and `-1e+20`.
The other five spell those magnitudes in full decimal. The small fraction
is `0.0000001` in Rust, `1e-7` in Dart, `1.0e-7` in Julia, and `1e-07`
in Perl and both Lua ABIs. Rust used the checkout's existing public CLI
built December 9 at 14:04 CET. Git's most recent changes to the Rust scalar
formatter and dispatch files precede that timestamp.

Pass the same specimen to each standard CLI wrapper with `--spec-file`
and `--input x`. Use the project-managed Perl, Dart, Julia and Lua
wrappers. Use the existing Rust CLI when rechecking this recorded epoch.

ADR 0028 specifies shortest stable decimal text. The fixture fixes
signed zero, ordinary integral text, and `1.25`. Exponent use and spelling
remain open.
Startup .55.2 awaits the director's choice between plain decimal and
shortest round-trip text with normalized exponents. .55.2.2 owns the
resulting contract and implementation. This evidence covers strings
returned by `cat`, with numeric value transport owned separately by .55.1.
