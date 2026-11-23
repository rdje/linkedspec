---
id: perl-actionir-ast-block-value-lowering
title: Perl block values consume ActionIR AST block/statement nodes
answers:
  - "are Perl expression-valued block statements lowered from AST"
  - "does block-local return lowering consume AST"
  - "does _lower_block_value_expr still split source text first"
  - "which leaf moved block-value statements to AST"
  - "do Perl mixed if and while value blocks preserve local returns"
  - "does mixed value repair add function statement bodies or closures"
  - "how are block-value side effects lowered in Perl ActionIR"
date: 2026-11-23
status: current; focused if/while extension, switch closeout separate
tags: [actionir, ast, perl-reference, method-lowering, block-values]
evidence: "PERL-ACTIONIR-AST-MIGRATION.4.3 changed MethodLowering so parsed block_value nodes route through the AST value path before the legacy block splitter. Inside AST block values, non-final side-effect statements lower from action_stmt.expr nodes, block-local return payloads lower from typed return call arguments, and final block expressions lower from typed statement expressions. The existing guarded $__ls_block_done / $__ls_block_value early-return shape and legacy fallback remain stable. Focused t/actionir_ast_parser.t coverage poisons original block text and every AST source field to prove the output comes from typed block/statement fields."
reverify: "prove -Iperl t/actionir_ast_parser.t && prove -q -Iperl t/phase0_regression.t"
---

# Perl ActionIR Block-Value AST Lowering

`PERL-ACTIONIR-AST-MIGRATION.4.3` moves expression-valued block internals from source-text splitting toward
typed AST traversal.

The relevant nodes are:

- `block_value`
- `action_block`
- `action_stmt`

For a block such as:

```text
{ set(x, "a"); return(value); set(y, "b"); y }
```

the Perl lowering path now consumes the parsed statement expressions:

- `set(x, "a")` from the first statement's typed call node;
- `return(value)` as a block-local return payload from the typed return call argument;
- `set(y, "b")` as a guarded post-return side-effect statement;
- `y` as the final block expression.

The generated Perl shape is intentionally unchanged for non-final block-local returns:
it still uses the `__ls_block_done` / `__ls_block_value` guard wrapper so later block
statements are skipped at runtime after a block-local return. Legacy source splitting is
still retained as fallback for compatibility surfaces that the typed AST path cannot
materialize yet.

## Mixed if/while value statements — November23

DART-STARTUP-READING.2.9.3.1 adds a bounded typed compiler for eager value-block
if/while statements. Previously the block dispatcher recognized direct return
calls but sent control nodes to ordinary expression/side-effect fallback. Public
call_spec_handler_subst retained raw if text inside brace expressions; public Get
failed generated-handler compilation. A poisoned-source control AST also failed.

MethodLowering::_lower_ast_if_while_block_value groups complete attached sibling
branches and nested marker if/elseif/else/endif ranges. Their bodies suppress
implicit values. Explicit return/return_undef sets the enclosing value block's
lexical done/value channel; later statements are guarded. Nested eager values
re-enter normal value lowering and declare their own channel. Conditions use the
existing RuntimeLogical truthiness and run only when reached. While checks the
local completion flag before another condition and retains the existing10000
iteration guard/message. Non-control blocks retain their previous lowering.

This path is entered from the ordinary block_value dispatcher. It does not add
statement bodies to the pure-function MVP or change CodeblockRuntime, dynamic
callable bindings, parser authority, AST/schema or generated-source versions.
The original mixed-control function source remains choose-unresolved, raw0 and
unready; its value-oriented counterpart is a distinct healthy control. Switches
and marker fallback remain2.9.3.2-owned. Full focused reconciliation is2.9.3.3;
canonical/public2.9.2 is deferred.

Retained authored producer: t/mixed_value_if_while_perl.t. It selects15 unchanged
shared fixtures, adds local null/final-control/nested-value/loop-condition and
pure-function controls, executes both exact new public book fences, and checks
a fresh emitted process twice per positive source. Negative guard proof compares
the existing action boundary and later healthy reuse; source poisoning proves
typed fields own lowering. Regenerate ignored results with:

```sh
prove -Iperl t/mixed_value_if_while_perl.t t/actionir_ast_parser.t t/deferred_with_contract.t
perl -c perl/LinkedSpec.pm
perl -c -Iperl t/phase0_regression.t
```

The first native producer exits1 with16/20 failing checks before production
changes, including13 original mixed fixture failures and the typed AST sentinel.
The initial implementation passes20/20. A later negative instrument mistakenly
used entry_text in an explicit self-edge; public lowering/Get show that operand
is undef there, so it never reaches the guard. Its24/25 result is not a product
failure. The corrected producer uses input_text and captures the facade's actual
inner eval error before the surrounding eval clears it. Final producer exits0:28 new top-level checks plus direct AST/with consumers
make63 successful checks. All22 positive sources execute natively and twice in
a fresh emitted process with empty stderr. Both exact book examples, guard
failure/later reuse and unchanged function diagnostics pass. Perl/module and
Phase0 syntax checks pass; mdBook render exits0 (its existing large-search-index
warning remains deferred maintenance). Full Phase0/CI and remaining switch
acceptance are not claimed. No performance/resource claim is made.

Final review gives the temporary recursive sequence compiler one strong owner
and a weak recursive link, so ordinary completion and thrown errors release it.
The exact current producer rerun exits0 with28/28; the earlier direct63 result
remains valid focused compatibility proof. Updated status capsule and both book
examples receive a final render before landing.
