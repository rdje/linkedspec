---
id: perl-single-numeric-array-constructor
title: Perl array(3) emits one numeric element
answers:
  - "why does array(3) return an empty array on Perl"
  - "why does sum(array(3)) return zero while sum([3]) returns three"
  - "which task repairs single numeric array constructor literals"
  - "does Perl array(08) interpret leading zeroes as decimal"
date: 2026-09-26
status: constructor repair .94 passes focused native and emitted checks; bare-number helper repair .98 remains
tags: [perl, arrays, constructor, numeric, lowering]
evidence: "Explicit clean49678 MethodLowering and91 candidate both return [] for array(3), [3] for [3],0 for sum(array(3)) and3 for sum([3]); public substitution emits return [@3]. Exact source and values: docs/checkpoints/SESSION-STARTUP-READING.94-numeric-constructor.json."
reverify: "Replay the checkpoint sources through LinkedSpec::Get/runtime_ctx_ref and call_spec_handler_subst under tools/project_data_run.sh; inspect values and numeric aggregate-name residue."
---

The prior single-argument array constructor compatibility arm at the end of
`perl/LinkedSpec/ActionIR/MethodLowering.pm::_lower_method_value_expr` extracts
an aggregate name before lowering its argument. Its legacy word regex accepts
numeric literals as names, yielding `[@3]` for `array(3)`. This is distinct from
`.91`'s numeric reducer source acceptance and fast-path repairs: changing a
reducer cannot repair an already incorrect array value produced by a constructor.

Startup `.94` owns the bounded constructor repair, including primitive and
function-scope twins, current one-identifier retirement, fresh emitted proof,
public book updates and a public-interface audit of neighboring name consumers.
The failing constructor control is retained as intake, not blessed as a reducer
expectation. `[3]` and multi-argument `array(3,1,2)` remain usable controls.

At `16d0a894c`, running public `Get` with a localized `@main::3` element
makes `array(3)` read that host value. `first(array(3))` lowers to `$3[0]`.
The shared wrapped-symbol classifier now declines digit-only constructor
arguments, so the constructor and its consumers use the value path.
Typed number emission strips zero padding before a following digit. This
preserves decimal semantics for inputs such as `08` and `-010`. Source spans
retain the original spelling. Before the fix, direct `[08]` failed to compile
and `[010]` returned `[8]`.

The `single_numeric_array_constructor` and `decimal_array_constructor_values`
cases in `t/constructor_result_composition.t` reproduce the old failures
and verify native and newly emitted rules, exact JSON kinds, function scope,
copy, count, first, and sum. Run `bash tools/project_data_run.sh prove -Iperl t/constructor_result_composition.t`.

The same localized slot affects bare `first(3)` and `count(3)` at
`16d0a894c`; `last(3)` fails rule-handler compilation. `.98` owns the
separate bare-input routing and the public empty or rejection policies.
