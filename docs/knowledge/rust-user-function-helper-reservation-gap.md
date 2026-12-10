---
id: rust-user-function-helper-reservation-gap
title: User-function reservations follow the Perl reference helper catalogues
answers:
  - "can a Rust user function be named gap_text"
  - "can a Rust user function replace entry_slot"
  - "why does Perl reject a gap_text function that Rust accepts"
  - "is the Rust built-in function reservation list complete"
  - "which helper names does Perl reserve that Rust allows as functions"
  - "are helper names reserved as user function parameters"
  - "why does Perl reserve with and print_each as user function names"
  - "which task owns current helper name reservation drift"
  - "which reference helper names were missing from Dart Julia and Lua registration"
date: 2026-12-10
status: focused declaration repairs verified on six runtimes; compiled-carrier and canonical closeout remain open
tags: [rust, perl, user-functions, registry, helpers, gap-capture, defect]
evidence: "SESSION-STARTUP-READING.56.1 at activation 7eaded6062a3da56e62562ac4107d7fee53cf7a5; public Perl Get and cached Rust CLI before repair; rust/linkedspec-core/src/validation.rs check_function_registry/is_known_actionir_call_name; perl/LinkedSpec/UserFunctionRegistry.pm _validate_function_name/_known_actionir_call_name and perl/LinkedSpec/ActionIR/MethodLowering.pm _actionir_ast_known_value_call_method."
reverify: "Run the managed public comparison and the fixed declaration controls below. Build the exact candidate with bash tools/run_cargo_local.sh build --manifest-path rust/Cargo.toml --locked --offline -p linkedspec-runtime --bin linkedspec-rust."
---

Four same-shape definitions return `"sentinel"` through an ordinary user-function
call in a real explicit-edge spec. The custom name and an established forbidden
name control for definition syntax and reservation behavior.

| Function name | Rust primary CLI | Perl public Get |
| --- | --- | --- |
| `custom_value` | Compiles and returns `"sentinel"` | Compiles and returns `"sentinel"` |
| `trim` | Compilation failure, exit 1 | Registry rejects built-in helper/control collision |
| `gap_text` | Compiles and returns `"sentinel"` | Registry rejects built-in helper/control collision |
| `entry_slot` | Compiles and returns `"sentinel"` | Registry rejects built-in helper/control collision |

Accepted Rust runs exit zero with `compile:ok`/`invoke:ok` and empty stderr.
Perl subprocesses exit zero; the invalid definitions return no parser and retain
`type=compiler_pipeline`, `stage=function_registry` and
`owner_stage=compiler_pipeline:function_registry` in `last_error`. Each detail
names the exact colliding helper. None of the eight subprocesses times out.

Rust's `check_function_registry` consulted a manually copied helper/control-name
list that omitted these two helpers. `Engine::eval_expr` checks registered
functions before ordinary eager-helper fallback, so the admitted definition
actually replaces the helper at the observed call. Earlier special dispatch and
arity checks still exist. At the observation boundary Perl delegated reservation
to MethodLowering's known-value-call resolver through
`UserFunctionRegistry::_known_actionir_call_name`.

## Declaration controls before repair

At activation `7eaded606`, the Perl resolver's literal name set and numeric word
aliases were compared with both Rust validation match tables. The ordinary
definition grammar accepts identifiers, so `=` is outside this comparison. The
following fixed names are accepted by the available cached Rust CLI and rejected
by Perl at `function_registry` when declared as `fn NAME() { return("sentinel") }`.
Use the program below with `return(42)` in the `I` block to observe registration
independently of invocation or arity.

```text
CAPTURE CAPTURE_IF _trace_runtime_mark_event
__array_value_filter_match __array_value_filter_nonempty
__array_value_lowercase_each __array_value_split_each __array_value_trim_each
__array_value_uniq __array_value_uppercase_each
capture capture_from_rule_start capture_if capture_len_from_rule_start
capture_rest_length capture_slice_here capture_slice_length capture_take_slice
capture_take_slice_len
entry_start_col entry_end_line entry_end_col entry_slot
exit gap_kind gap_span gap_text
match_start_line match_start_col match_end_line match_end_col
pop_back pop_front push_back push_front split_tagged_records
```

For each fixed name Perl reports `User function 'NAME' collides with built-in
helper/control name 'NAME' at line 1. Choose a function name outside the built-in
helper surface` followed by a newline in `last_error.detail`. Rust's repair should
use its existing validation message `user function 'NAME' collides with built-in
helper/control name 'NAME'`, as for `trim`. The Rust CLI runs here used a cached
binary and provide pre-repair behavior. The exact candidate build and reconstructed
validation belong to `.56.2`.

The Perl resolver includes private lowering names and compatibility spellings.
Their declaration rejection does not grant source-level helper support or establish
invocation precedence. In the fixed public controls, `custom_value` and retired
helper spelling `concat` remain available for user functions. `fn custom_value(trim)
{ return(trim) }` returns its argument on both runtimes. `return` as a parameter is
rejected on both. `trim` and numeric alias `add` still reject as function names.

## Perl `with` and `print_each` reservations

Rust already rejects both definitions. Perl's known-name resolver omitted them
from reservation before `.56.4`.
Perl lowers contextual `with` through its callable contract and handles
`print_each` in `_lower_ast_diagnostic_output_call`. These built-in dispatches
can win even though the same-name declaration compiled successfully.

For `xhello`, replace the name in this spec with `with` or `print_each`.

```spec
fn with() { return("sentinel") }
Top::
 I { return(with()) }
 /x/ -> Done
Done:
 /[a-z]+/
```

Before `.56.4`, Perl Get returned a parser in both cases. `with()` produced null without
`last_error`; `print_each()` raised
`LINKEDSPEC_RUNTIME_DIAGNOSTIC_OUTPUT_ERROR:helper_arity_mismatch`. The valid
`with("base") { return(value) }` and
`print_each(["base"], "<", ">"); return("stable")` controls return `"base"`
and `"stable"`, respectively. Those results also hold beside declarations
`fn with(input, callback: codeblock)` and `fn print_each(input, prefix, suffix)`
whose bodies return `"sentinel"`.

`.56.4` routes Perl registry validation through
`LinkedSpec::ActionIR::MethodLowering::reserves_user_function_name`. The
predicate checks ordinary known value calls, the diagnostic-output dispatcher’s
name check, and helper-form contextual callable contracts. The registry keeps
ordinary parameter validation and its existing collision diagnostic. The same
declarations now fail in `Get` runtime and descriptor modes and through
`emit_generated_source`. Focused recurrence lives in
`t/variadic_user_function_contract.t`; the positive specimen calls both built-ins
and reads parameters named `with` and `print_each`.

```bash
bash tools/project_data_run.sh prove -Iperl t/variadic_user_function_contract.t t/diagnostic_output_perl_contract.t
```

## Rust validation and compilation

`.56.2` adds the audited missing names to Rust's declaration check. Normal
and traced compilation call the same check as validation before lowering the
function body. The regression reads the Perl ordinary, numeric alias,
diagnostic and contextual helper catalogues and reports omitted reservations.
Core tests assert the name-specific error on assembled and restored specs, even
when the staged body is malformed. The rebuilt CLI rejects the same named
declarations at compilation, including traced `gap_text` and `entry_slot`.
Valid custom functions, a `trim` parameter and the selected variadic runtime
case pass. `.56.3` owns shared runtime and generated-carrier verification,
including already compiled inputs.

## Reference reservations on Dart, Julia and Lua

The December 10 follow-up checked the same Perl catalogues against each
backend's name predicate. Dart, Julia and Lua reserve `gap_text`, `entry_slot`,
`capture_from_rule_start`, `with`, `print_each` and `trim`. Their catalogues
all omitted these reference names:

```text
CAPTURE CAPTURE_IF __array_value_filter_match __array_value_filter_nonempty
__array_value_lowercase_each __array_value_split_each __array_value_trim_each
__array_value_uniq __array_value_uppercase_each _trace_runtime_mark_event
capture capture_if capture_take_slice capture_take_slice_len exit
```

The pre-repair Dart CLI compiled all these declarations in a spec whose normal
entry returns `42`. `.56.3.1` adds the reservations to Dart's declaration validator.
Native and restored `SpecFile` cases reject the exact names. The action-call
catalogue still governs helper availability, and a parameter may use a helper
spelling. `.56.3.2` applies the same rule to Julia. The old CLI compiled
`fn capture_take_slice() { return(1) }` and returned the entry's `42`.
Parsed and restored Julia specs now reject the fifteen names with the same
name-specific diagnostic. The public CLI rejects the example and accepts
`capture` as an ordinary parameter. `.56.3.3` applies the same declaration
check to Lua 5.4 and LuaJIT. The same CLI example reproduced on both hosts.
Parsed and restored specs now report the collision, and the callable suite
and CLI parameter control pass on both. `.56.3.4` owns the Rust compiled-state
replay, and `.56.3` retains the canonical shared gate.

The compiled-state probe first produced the exact gaps `""`, `", "`, and
`"!"` with a valid custom function in the registry. Renaming that compiled
function to `gap_text` replaced the gaps with three `"sentinel"` strings
through `Engine::execute_value`. The source emitter also accepted the
modified registry. These paths bypassed the check used for source
declarations.

`.56.3.4` applies the same reserved-helper check to the compiled registry
before native or generated-plan execution, emission, and generated state
loading. The `compiled_registries_cannot_replace_built_in_helpers` test in
`rust/linkedspec-runtime/tests/variadic_user_function_contract.rs` exercises
those entry points and the valid gap result.

Exact managed comparison:

```bash
bash tools/project_data_run.sh env PYTHONDONTWRITEBYTECODE=1 python3 - <<'SLICE71_FUNCTION_NAMES'
import subprocess,json
perl_program=r'''use JSON::PP;my $s=$ARGV[0];my %ctx;my $p=eval{LinkedSpec::Get(\$s,runtime_ctx_ref=>\%ctx)};my $ce="$@";my $in="xhello";my $v;my $ie="";if(ref($p)eq"CODE"){$v=eval{$p->(\$in)};$ie="$@"}print JSON::PP->new->canonical->allow_nonref->encode({compiled=>ref($p)eq"CODE"?1:0,value=>$v,compile_exception=>$ce,invoke_exception=>$ie,last_error=>$ctx{last_error}}),"\n";'''
for name in ['custom_value','trim','gap_text','entry_slot']:
 source='fn '+name+'() { return("sentinel") }\nTop::\n I { return('+name+'()) }\n /x/ -> Done\nDone:\n /[a-z]+/\n'
 row={'function':name,'source':source}
 for route,args in [('rust',['rust/target/debug/linkedspec-rust','--inline-spec',source,'--input','xhello','--trace','low']),('perl',['perl','-Iperl','-MLinkedSpec','-e',perl_program,source])]:
  try:
   p=subprocess.run(args,capture_output=True,text=True,timeout=30)
   row[route]={'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr}
  except subprocess.TimeoutExpired:row[route]={'timeout_seconds':30}
 print(json.dumps(row),flush=True)
SLICE71_FUNCTION_NAMES
```

Related: [[rust-user-function-registry-parity]], [[rust-user-function-runtime-parity]],
[[terse-user-function-registry-seam]], [[inter-match-gap-rust-implementation-plan]].
