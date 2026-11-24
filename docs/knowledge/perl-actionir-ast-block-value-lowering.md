---
id: perl-actionir-ast-block-value-lowering
title: Perl block values consume ActionIR AST block/statement nodes
answers:
  - "which task registers Perl eager diagnostic operand regressions with canonical CI"
  - "why does Perl print inside an input_slice eager operand fail compilation"
  - "which task owns diagnostic rewriting inside Perl eager block operands"
  - "which original mixed control cases pass on Perl after repair"
  - "how many native and fresh repetitions do Perl mixed control producers cover"
  - "are Perl expression-valued block statements lowered from AST"
  - "does block-local return lowering consume AST"
  - "does _lower_block_value_expr still split source text first"
  - "which leaf moved block-value statements to AST"
  - "do Perl mixed if and while value blocks preserve local returns"
  - "does mixed value repair add function statement bodies or closures"
  - "do Perl switches inside eager value blocks return locally"
  - "how does a typed Perl value switch retain default before cases"
  - "why did scoped returns in mixed value controls fail"
  - "which task registers the Perl mixed value control tests with canonical CI"
  - "how are block-value side effects lowered in Perl ActionIR"
date: 2026-11-24
status: mixed controls/original33 and diagnostic eager operands focused-repaired; broader canonical2.9.2/2.15.2 separate
tags: [actionir, ast, perl-reference, method-lowering, block-values]
evidence: "PERL-ACTIONIR-AST-MIGRATION.4.3 changed MethodLowering so parsed block_value nodes route through the AST value path before the legacy block splitter. Inside AST block values, non-final side-effect statements lower from action_stmt.expr nodes, block-local return payloads lower from typed return call arguments, and final block expressions lower from typed statement expressions. The existing guarded $__ls_block_done / $__ls_block_value early-return shape and legacy fallback remain stable. Focused t/actionir_ast_parser.t coverage poisons original block text and every AST source field to prove the output comes from typed block/statement fields."
evidence_update_2026_11_24: "DART-STARTUP-READING.2.15.4 adds a typed diagnostic-call bridge. Corrected original18 moves14 RED/4 controls to18 GREEN; expanded21 and direct82 pass, including native values, actual fresh modules called twice and nonvacuous source poisoning. No broad canonical admission is claimed."
reverify: "bash tools/project_data_run.sh prove -Iperl t/eager_diagnostic_operands_perl.t t/diagnostic_output_perl_contract.t t/input_slice_arity.t t/mixed_value_if_while_perl.t"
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

## Typed-switch successor and optional-scope dependency — November23

DART-STARTUP-READING.2.9.3.2.1 activates from cleana60b86107. Public Get on
`result={return(Top,"local");"bad"};return(["continued",result])` returns the
literal continued/local pair. Wrapping that return in attached if fails handler
compilation at raw if text. The typed control helper's fixed argument count
rejects the existing optional scope, whereas the direct-block path invokes the
canonical method-argument normalizer. This remaining gap is owned by the active
switch leaf and must be repaired with the same normalizer, retaining typed payload
authority. The matched public source pair is retained as authored test controls;
no scope syntax or function/callback capability is added.

The initial switch producer exits1:23/24 top-level failures, comprising22 native
sources and the poisoned-source/full-body sentinel. Nine are unchanged original
shared fixtures. Additional scoped-return controls are separately reproduced
before implementation; they are not counted in that initial24 population.

## Current typed value-control compiler — November23

Successor3.2.1 renames the helper to `_lower_ast_control_block_value` and adds
`_group_ast_switch_value_statements`. The complete retained attached body, or a
bounded marker range through its matching endswitch, owns grouping. A stale
cases/default projection cannot replace it. Same-depth headers form attached or
plain branches; nested marker switch/if ranges retain their own boundaries.
Ordinary outside statements keep Perl's existing order; portable specs must
continue to follow the separately owned FUTURE5 placement rule.

Each switch has lexical selector/hit variables. The selector runs once; case
comparisons short-circuit after the first match. A single default waits until
the last candidate case has been considered, then runs before any later ordinary
tail. Bodies are compiled in authored order and execute only when selected.
Attached and plain bodies share the containing value block's done/value flags;
a nested eager value creates its own flags. Fallthrough switches contribute no
implicit value. Bare variable labels use the existing literal-tag normalizer;
regex labels reconstruct typed pattern/flags, and computed matches use the
ordinary typed value lowerer.

The optional-scope dependency uses the existing method-argument normalizer with
typed bare tokens and authored payload precedence. Its result selects original
argument AST nodes; no poisoned source is reparsed. Direct scoped return, mixed
if/switch return and null return controls pass. Existing function-statement
rejection, pure-function stores, dynamic callable binding and parser authority
remain unchanged. A pure function may return a supported value block; this does
not admit direct statement function bodies or lexical closures.

The first native switch producer exits1 with23/24 failures. The first repair
passes28. The expanded99-check attempt exposes a newly proposed healthy ordinary
marker source that actually leaves endcase after an attached branch unlowered;
that native row and the fresh batch stopping at it fail. All63 existing direct
checks pass, and every other new native row passes. The original failing source
and literal expectations remain in t/fixtures/mixed_marker_control_perl.json
under immediate-next owner3.2.2; a healthy plain-case counterpart independently
checks current outside-branch policy. Final producer exits0 with38 checks:
34 native sources and34 actual fresh modules executed twice, empty fresh stderr,
exact book2 and typed full-body/regex/scoped-return source poisoning. Compiler
bytes did not change between the63 direct successes and final38 run.

PerlFacade, MethodLowering and Phase0 syntax checks pass; mdBook renders. The
selected producer is t/mixed_value_switch_perl.t with the unchanged9 shared
fixtures, authored distinguishing controls and exact book inputs. Outputs stay
in ignored repository-volume scratch and emitted modules clean up automatically.
Use the front-matter focused command to regenerate. Ordinary rule fallback/eager
operands/endcase are3.2.2-owned; original33 full focused reconciliation is3.3;
canonical/public2.9.2 remains deferred. No full Phase0/CI or other-backend proof
is implied by this slice.

The corrected final focused command over all four selected files exits0 with101
top-level checks. Both syntax checks and complete task metadata/histories pass.
The earlier99-check failure stays historical; final101 is a distinct actual run.
CI registration of t/mixed_value_if_while_perl.t and t/mixed_value_switch_perl.t
is explicitly owned by deferred canonical2.9.2: the current local CI script uses
named test selections and does not yet invoke these new files. Implemented with
focused proof is therefore distinct from permanent canonical/public admission.


## Full original-source reconciliation activation — November23

DART-STARTUP-READING.2.9.3.3 activates from clean2f0e16c639 after actual normal92408 exit0/all11/post-pointer/brief0/clean. The original33 cohort remains unchanged: seven healthy controls, twenty-five supported gaps repaired by the bounded children, and the function-statement source outside the existing Perl MVP. Preserve its original source/value and choose-unresolved/raw0/unready metadata beside a distinct supported value-function control. The separately owned marker nonbranch-policy and no-edge E lifecycle source stay excluded from this control-semantics admission. Full native/fresh reuse, guard failure/recovery, all eight exact chapter examples and direct-dependent proof are pending. Parent canonical2.9.2 remains separate. Only exact closed1.29 narrative fields route to their existing semantic card for required capacity; the preservation fence now retains nine complete records/twenty-seven fields/corruptions and all original contracts/limits.


## Reconciliation instruments and repeat-coverage clarification

The first3.3 producer passes all32 supported original sources and73 positive native/fresh sources, plus the original function-MVP descriptor. Its sole failing top-level test (116/117 pass) has six incorrect assertions expecting native inner-eval behavior from emitted Execute. A separate public emission/fresh-load probe returns the existing generated_source_error/generated_execution_failed/execute_generated envelope with the guard detail and source/rule/family attribution. The actual emitted wrapper and Compiler.pm429-437 explain it. Correct the instrument, preserve each entrypoint boundary and verify later healthy reuse; no product RED or runtime policy change is claimed. The canonical error-boundary home is [[perl-generated-source-contract-v2]].

Carrier review also corrects earlier native/fresh22x2 and native/fresh34x2 shorthand: the original if/while and typed-switch producers invoke each positive source once natively and twice in a fresh emitted module. Their authored loops establish that scope; they do not prove two native calls. This leaf owns correcting current task/pointer/status wording and explicitly separating it from the expanded integration producer, which calls each positive source twice on both routes. Historical commits remain available; no missing native repeat is manufactured.


## Completed focused original33 reconciliation — November23

Final3.3 selection passes183 top-level checks across t/mixed_marker_control_perl.t (117), t/mixed_value_if_while_perl.t (28) and t/mixed_value_switch_perl.t (38). The expanded integration retains exact ordered original33 IDs: all32 supported originals match their unchanged literal values and the original function-statement source/value retains choose-unresolved/raw0/unready metadata. A separate supported pure value-function counterpart passes. Seven original healthy controls remain; the twenty-five supported gaps are repaired by the preceding implementation children. No new function/closure or no-edge E/nonbranch policy is adopted.

All73 integration positives execute twice natively and twice through actual emitted modules in a fresh process. Two additional guard sources (mixed value and ordinary action) preserve their distinct native/fresh error boundaries and recover twice per parser; all44 nested guard assertions pass. The separate smaller producers retain22 and34 positive sources, each once natively and twice fresh. Across the selection all eight exact chapter fences pass. Earlier native/fresh22x2 and34x2 shorthand is corrected to this scope. Original source/value snapshots remain unchanged. Production bytes are unchanged from2f0e16c639; its direct1754 result remains dated evidence, not a new run.

The first integration run's116/117 result was the six erroneous fresh-boundary assertions described above; the corrected instrument passes. Regenerate current focused proof with:

```sh
prove -Iperl t/mixed_marker_control_perl.t t/mixed_value_if_while_perl.t t/mixed_value_switch_perl.t
```

Formal ancestor closeout, canonical CI registration/admission2.9.2 and broader51.1 remain deferred. Independent product work continues at2.11.1; closure design and secondary cleanup remain deferred.


Reference admission64807 rejected the intake card per-file bound before writing scope metadata. Only this new3.3 narrative moved to the existing Perl canonical home; old intake/history/preservation fields and all limits are unchanged.

## Output/operand composition intake — November24, before repair

Owned/scheduled product repair DART-STARTUP-READING.2.15.4 is the P1 successor to free arity2.15.1; P2 receiver2.15.3 follows. Public Get with Top:: -> Done { return(expression) },
Done: /x/, inputxabc fails handler compilation for both
input_slice({print("S");1},{print("W");2}) and
substr({print("S");"xabc"},1,2). Actual call_spec_handler_subst output places
RuntimeDiagnosticOutput::emit do-statements inside the original bare braces
assigned to helper temporaries; the required outer do is absent.

The distinguishing public lowering controls input_slice({1},{2}) and
input_slice({a=1;1},{b=2;2}) produce proper outer do blocks. Manually introducing
`do { require LinkedSpec::RuntimeDiagnosticOutput; 1 };1` into the first operand
reproduces raw-brace fallback. Diagnostic-output rewriting therefore exposes an
unsupported composed host-do statement to subsequent eager-block lowering.
The original typed AST classifies print operands as block_value, whereas the
composed source no longer reaches a successful typed block materialization.
The repair must preserve typed block authority before/through diagnostic rewriting;
it is separate from malformed input_slice arity. MethodLowering::_lower_block_value_expr
and the composed helper substitution sequence own the mechanism.

Regenerate the distinguishing lowering with the public tool, replacing the
expression with each literal control above; use Get/dump_parser_source for the
handler compilation observation. All outputs remain ignored/local.

```sh
bash tools/project_data_run.sh perl -Iperl -MLinkedSpec -e 'print LinkedSpec::call_spec_handler_subst("Top", q{return(input_slice({print("S");1},{print("W");2}))}), "\n"'
```

Initial arity regression30568 reaches6/17 Perl controls with11 failures: ten
malformed calls plus this valid-operand defect. Its Dart18 has8 controls/10 RED.
That mixed intake is not the final arity population. The arity fixture now uses
separately named child rules for admitted print effects; its new baseline is
required before any runtime changes. No eager-output repair is claimed.

Post-arity public probe82171 still fails both printed eager operands at handler compilation. Numeric/assignment/do contrasts remain relevant. Current arity proof instead observes child-rule effects through invocation diagnostic_sink; the first call-based observer assumed host stdout and literal descriptor-slot source, and is uncredited until corrected. Final source projection is narrowly verified for the four fixture rule labels. No eager-output fix is implied by the passing arity tests.

## Implemented typed diagnostic operands — November24

`DART-STARTUP-READING.2.15.4` activates from clean `97f213473` after the requested deferred
service/AST intake. Public Get/lowering first reproduces printed input_slice/substr failures,
with healthy numeric/assignment blocks. The actual failure is `rule_handler_compile`: a bare
brace value receives a generated diagnostic `do` expression that the legacy block path cannot lower.

MethodLowering::_lower_ast_diagnostic_output_call now validates existing print/say/print_each
arity before lowering operands. It passes each original typed argument to the existing value
lowerer, retains print_each's bare-array versus scalar/function-binding treatment, and reuses
ControlFlow's runtime diagnostic error/emission constructors. Typed block statements and value
calls both use that bridge. Their surrounding local-return channel remains unchanged. This
preserves the outer eager block before compatibility source rewriting can lose its shape.
Function-name validation remains at UserFunctionRegistry::_validate_function_name: built-in
helper-name collisions are rejected. No function declaration, AST kind or generated format changes.

Authored `t/eager_diagnostic_operands_perl.t` retains numeric/assignment/substr controls and the
original printed sources, local returns with skipped tails, result chains, attached control,
say/print_each, binding kinds, Unicode, maximal width, cursor stability and nested/outer arity
preflight. Its nonvacuous source-poisoning check requires actual consumption of the typed node.
Sixteen positive sources run once natively and twice each through independently loaded modules
in one fresh process; observed values/events are compared with literal authored expectations.

The first18 attempt fails15/18, including one observer-only failure: it incorrectly requires
standalone source to equal native assignment source. Public source probe73376 exits0 and shows
native binding-presence bookkeeping absent from the standalone compatibility probe, while both
return ab. Remove that cross-context assertion; missing modules are matched by id, not shifted
positions. Corrected18 then has14 failures/4 controls before any runtime edit and18 GREEN after
the bridge. The expanded21 and direct diagnostic16/arity17/value-if-while28 pass82 collectively.
The tracked producer is the final expanded21; byte-exact replay of the earlier transient18
test-file epoch is unavailable. Those18 counts are dated observations, not a retained capsule.

Post-repair public probe10870 confirms values/effects and proper outer do materialization for
printed operands. The manually authored raw-host-do contrast still fails compilation: this repair
does not admit arbitrary host statements. Outer malformed slicing still rejects before effects.
All probe outputs/modules remain ignored and repository-volume local. Regenerate older affected
emitted Perl modules. Receiver2.15.3 is next; broader2.15.2 and canonical2.9.2 remain deferred.
The existing deferred2.15.2 also owns explicit canonical CI registration of t/input_slice_arity.t
and t/eager_diagnostic_operands_perl.t; the current proof invokes both directly.

### Exact public example recipe

Run this retained producer with the repository project-data Perl runner; it compares the exact book fence with the authored regression before invoking Get.

```perl
# EAGER_DIAGNOSTIC_BOOK_EXAMPLE
use strict; use warnings; use LinkedSpec ();
open my $file, '<:encoding(UTF-8)',
 'docs/linkedspec-book/src/dsl/source-boundary-helper-reference.md' or die $!;
my $book = do {local $/; <$file>}; close $file or die $!;
my ($source) = $book =~ /Perl eager operands now.*?\x60{3}text\n(.*?)\x60{3}/s;
my $expected = "Top::\n -> Done { return(input_slice({print(\"S\");1},{print(\"W\");2})) }\n\nDone:\n /x/\n";
die "book source differs from the authored regression" unless defined($source) && $source eq $expected;
my (%context, @events);
my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref=>\%context);
die "book parser did not compile" unless ref($parser) eq 'CODE';
my $input = 'xabc';
my $value = $parser->(\$input, {diagnostic_sink=>sub {push @events,$_[0]{message}}});
die "book value differs" unless defined($value) && !ref($value) && $value eq 'ab';
die "book effects differ" unless @events == 2 && $events[0] eq 'S' && $events[1] eq 'W';
die "book parser has an error" if defined($context{last_error});
print "PASS exact public book source, value and ordered events\n";
```
