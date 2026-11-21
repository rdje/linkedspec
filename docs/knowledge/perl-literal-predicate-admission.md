---
id: perl-literal-predicate-admission
title: Perl predicate statements and controls lower literal values before handler admission
answers:
  - why did is_defined with an inline codeblock fail as a Perl statement or condition
  - can a Perl predicate inspect a codeblock without executing its body
  - why did is_defined true return false in a Perl control condition
  - when does Get reject an invalid generated rule handler
  - does an invalid unused Perl rule prevent parser admission
  - how are handler variant and source labels retained on compilation failure
date: 2026-11-21
status: focused repair4.4; conditional-attempt4.5/per-regex4.6 and broad verification remain open
tags: [perl, predicates, callable, literal, compiler, diagnostics]
evidence: "DART-STARTUP-READING.2.4.4.4: initial20-group consumer has16 RED groups. Final20 plus AST24/callable40 pass84; four selected Phase0 groups plus bootstrap pass. Syntax and normal/file-CLI/four fresh emitted contexts pass."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/literal_predicate_admission.t t/actionir_ast_parser.t t/callable_codeblock_literal_contract.t"
---

## Cause and accepted value behavior

Get/substitution probes confirmed that a dropped is_defined literal stayed raw
and a control condition became defined(raw brace-pipe text). Residual rewriting
even entered the inert body's print. Both generated invalid handler Perl;
returning the same predicate and inspecting a bound literal were healthy.

Contracts and PrimitivePipelineRules omitted is_defined/is_undefined/is_empty/
is_nonempty from the standalone value-drop profiles. Both profiles now include
these existing helpers, using the existing VALUE_DROP and value constructor.
FlowExpr::_lower_defined_target_expr previously lowered only calls and direct
access, leaving literal/block values raw. It now delegates those arguments to
the same value lowerer used by return expressions, retaining bare-variable and
legacy fallback paths. true/false/undef are literal values, not variable names:
the public control is_defined(true) had returned0, and now returns true as it
does in value position. A defined false value remains defined.

No callable body executes during construction/inspection. Attached/marker
conditions, nested logical controls, switch selectors and a false while guard
preserve the same data boundary. A two-operand eager-block control counts each
evaluated operand once while leaving the nested callback inert. Returned and
bound predicates remain healthy, including pure inspection in an active
recognition interval. No lexical captures, helper names, signatures, transaction
journal or serialized format are added.

## Failed handlers are compilation failures

The original constructor caught eval failure and returned a CODE wrapper that
reported the error only when invoked. Public Get returned CODE with no initial
error for invalid entry code and for an invalid unused child. Invoking the bad
entry then returned undef with rule_handler_compile; the unused child could
remain entirely hidden. This was not successful parser admission.

SpecEntry::_build_runtime_handler now throws a structured construction failure
when eval produces no CODE. The compiler coordinator catches it and Get returns
undef for parser and descriptor requests, with or without a caller context.
All compiled rules must be valid, including unused children. Nonfatal compiler
warnings remain accepted; successful code still compiles once and is reused.

The public diagnostic is compiler_pipeline/rule_handler_compile. It preserves
the failing rule, original syntax/warning detail, actual handler_variant and
synthetic handler_source_label. Both compiled-table reporting layers must copy
those existing fields. The first working rerun passed predicate behavior but
exposed the outer layer replacing the precise label and dropping the variant;
that propagation is also repaired. Direct internal constructor callers receive
the structured exception; Get retains its non-throwing rejection interface.

File CLI rejects with exit1/no stdout and its existing generic compilation
failure line. Emission throws generated_source_emit_failed with the compiler
detail and returns no module for either invalid-entry or invalid-unused-child
source. Existing source-flush behavior is sufficient; GeneratedSource itself
needed no change. Runtime failures in valid compiled code retain their runtime
diagnostics. Regenerate outputs from authored sources to obtain compiler fixes.

## Focused scope and selected Phase0 recipe

The initial20-group consumer observed16 failing groups before repair. The final
consumer additionally checks default Get without an explicit context; its
twenty source/route groups and the two direct-dependent files pass84 groups.
Four freshly loaded modules execute twice; file CLI tests valid and invalid
inputs. Full Phase0/CI/backend admission is not claimed.

The changed constructor regression now expects immediate failure. A selected
outer-runtime-die fixture had supplied an entirely synthetic compile result,
omitting the private source/shape capture required by the earlier owner repair.
It now delegates actual compilation before injecting its runtime fault; the
original runtime assertions pass without weakening policy. Remaining broad
fixture compatibility stays with2.4.3.2/51.1.

Run the four relevant groups from the actual current Phase0 source, without a
copied test snapshot. The file's bootstrap assertion also runs. The selector
requires each named group exactly once and makes no full-suite claim:

```bash
LINKEDSPEC_TEST_ROOT="$PWD" bash tools/project_data_run.sh perl -Iperl -MTest::More -MLinkedSpec -MFindBin - <<'PL'
use strict; use warnings; no warnings 'redefine';
require LinkedSpec::SpecEntry;
my %wanted=map {$_=>1} qw(spec_entry_runtime_handler_compiles_generated_source_once_per_rule spec_entry_runtime_handler_records_compile_failure_context compiler_pipeline_records_structured_runtime_parser_failure_for_outer_die linkedspec_get_runtime_ctx_ref_records_runtime_handler_failure_and_clears_on_success);
my %seen; my $real=\&Test::More::subtest;
local *Test::More::subtest=sub {my($name,@rest)=@_; return 1 unless $wanted{$name}; ++$seen{$name}; return $real->($name,@rest)};
local *main::subtest=\&Test::More::subtest;
$FindBin::Bin="$ENV{LINKEDSPEC_TEST_ROOT}/t";
my $result=do './t/phase0_regression.t'; die $@ if $@; die $! unless defined $result;
die 'selected scope mismatch' unless keys(%seen)==keys(%wanted) && !grep {$seen{$_}!=1} keys %wanted;
PL
```

Related: [[perl-recognition-executable-operand-effects]],
[[perl-recognition-effect-carriers]], [[callable-codeblock-literal-contract]].
