---
id: perl-single-numeric-array-constructor
title: Perl array(3) emits one numeric element
answers:
  - "why does array(3) return an empty array on Perl"
  - "why does sum(array(3)) return zero while sum([3]) returns three"
  - "which task repairs single numeric array constructor literals"
  - "does Perl array(08) interpret leading zeroes as decimal"
  - "why did Perl first or count on a bare number read a host Array"
  - "what do Perl Array helpers return for numeric and string scalar sources"
date: 2026-09-26
status: constructor .94 and scalar Array helpers .98 pass focused native and emitted checks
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

# Scalar inputs to Array helpers

At `07683fe36`, localize `@main::3` to two distinct strings and execute
`first(3)`, `count(3)`, `contains(3, ...)`, `index_of(3, ...)`,
`join_values(",",3)`, or a constructor containing `flat_array(3)` through
public `Get`. Each can see the host elements. `last(3)` fails during
handler compilation. The quoted value `"3"` also reads the slot through
`last`, `contains`, and `join_values`. Those three computed fallbacks
dereference scalar text without a reference check.

`.98` owns the shared symbol classification, the three computed fallbacks,
and preservation of each helper's actual Array and empty-value behavior.

The extractor now rejects digit-only bare names as well as wrapped numeric
arguments. The computed `last`, `contains`, and `join_values` paths gate
dereferencing on an actual reference. `last` yields null and `contains`
yields zero for numeric or string scalars. A defined scalar join source
contributes an empty list. A null join source returns null. Join delimiter
and membership needle evaluation keep their original ordering.

`t/constructor_result_composition.t` locks native and emitted results,
actual Arrays, empty and null values, and the unchanged localized slot.
The adjacent deferred selection and scalar receiver suites retain their
current behavior. Execute the free-helper example from the Array helpers
section of the book through both Perl routes.
