---
id: scalar-to-text-coercion-cross-backend-gap
title: Plain-decimal scalar text rollout has focused coverage, with shared verification pending
answers:
  - does cat convert booleans identically on all LinkedSpec backends
  - does cat accept null arrays hashes identically on all variants
  - how does cat stringify 1.0 across backends
  - what task closed scalar string coercion parity
  - is concat still an alias for cat
  - how do runtimes spell large numbers and small fractions through cat
  - how does Perl retain shortest plain decimal digits in cat
  - why are quoted negative-zero fragments preserved in cat
  - why did long decimal literals fail to compile in Perl actions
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
The original two-argument `cat(100000000000000000000, "")` probe exposed the
separately owned Rust/full-decimal versus Perl/exponent spelling gap (`.55.2`).
Commands and limits:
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

The director selected plain decimal in `cat` on December 10.
[ADR0145](../decisions/0145-plain-decimal-cat-numeric-fragments.md) records
the rule alongside ADR0028's scalar kind contract. Before the Perl repair,
`cat(1.0000000000000002, "")` returned `"1"` and
`cat("-0", "", "-0.0", "1e+20")` returned `"001e+20"`.

Perl now delegates generated actions and deferred calls to
`LinkedSpec::ScalarText::concatenate`. The helper checks scalar flags before
formatting, preserves authored text and exact native integers, and expands
finite floating values after finding a shortest round-trip candidate.
`num_div(1, 16777216)` exercises the alternate decimal at an asymmetric
rounding interval. The fixed Perl cases also cover the minimum subnormal and
maximum finite binary64 values. `.55.2.3` aligns Lua 5.4 and LuaJIT through
ordinary, receiver, deferred and emitted calls. The old Lua routes rounded
`1.0000000000000002` to `1.0` and printed the full binary integer for a large
integral float. Its `cat` dispatcher now uses `linkedspec.scalar_text` for
Number fragments, choosing round-trip digits before expanding the exponent.
`.55.2.4` aligns native, restored and plan Dart execution. Its original `cat`
path reused `_jsonNumber`, producing `1000000000000000128` for
`1000000000000000100.0`. The Dart helper now expands the shortest value text
directly. `.55.2.5` aligns native Julia, the generated plan and freshly emitted
source. The prior Julia `cat` borrowed generic scalar formatting, printing
`1.0e-7` for a small fraction and `1000000000000000128` for
`1000000000000000100.0`. Julia now expands the shortest floating spelling in
`cat`. Native integer and quoted fragments keep their exact characters.
Numeric value transport has separate owners, and `.55.3` retains shared
text verification.

## Perl long decimal literals

`LinkedSpec::Get` failed at `compiler_pipeline:rule_handler_compile` for
the smallest positive binary64 decimal and the largest finite binary64
decimal with a fractional part. `call_spec_handler_subst` showed the
original digits in a bare Perl token. On the host, a 250-character
fractional token compiled and the 251-character control gave
`Number too long`. The same long sequences compiled as quoted strings.

The Perl value lowerer now emits long ASCII decimal literals as quoted
digits multiplied by numeric one. Perl performs numeric conversion while
compiling the generated expression, including preserving the sign of a
floating zero. The DSL source spelling and spans remain available to the
AST and deferred action runtime. Run the Perl scalar-text contract test
from the reverify command above to exercise native and fresh standalone
results with the positive and negative smallest values, maximum, lexer
boundary pair, quoted strings, and receiver and deferred calls.

The [shared CLI fixture](../../tests/scalar-text/plain-decimal.json) runs
`examples/cat-finite-decimal.spec` on input `xx`. It checks all eleven output
strings byte for byte, including the final JSON newline, and expects empty
stderr and exit zero. The [CLI conformance guide](../../cli_conformance/README.md)
gives the matrix and LuaJIT replays. The fixture establishes primary CLI
behavior for those values. The shared carrier closeout remains open in
`SESSION-STARTUP-READING.55.3`.

## December 10 carrier replay

The same spec, input, and JSON string array passed on these routes.

| Runtime | Roles replayed |
| --- | --- |
| Perl | `LinkedSpec::Get` and an emitted file loaded in a fresh Perl process |
| Rust | Native Engine, JSON-restored `SpecFile`, JSON-restored `CompiledSpec`, generated plan v2, and independently compiled emitted source |
| Dart | Native engine, JSON-restored `SpecFile`, generated plan v2, and emitted source launched in a fresh Dart process |
| Julia | Native engine, JSON-restored `SpecFile`, generated plan v2, and emitted source loaded into a fresh Julia module |
| Lua 5.4 | Native engine, JSON-restored spec AST, generated plan v2, and loaded emitted source |
| LuaJIT | Native engine, JSON-restored spec AST, generated plan v2, and loaded emitted source |

Use the spec and expected JSON in the shared fixture above to replay these
roles. The native and restored checks call the compiler, with the restored
source model first passing through the runtime's JSON codec. The plan
checks use the compiled spec and its generated plan. The emitted checks
invoke the emitted parser's direct `execute` or `Execute` entry. The Rust
plan runner reads JSON-serialized compiled state.

This focused result belongs to `SESSION-STARTUP-READING.55.3.4`.
`.55.3` retains the canonical gate.
