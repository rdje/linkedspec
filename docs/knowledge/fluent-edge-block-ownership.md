---
id: fluent-edge-block-ownership
title: "Attached blocks on fluent rule edges"
answers:
  - "why does Perl reject with on a fluent edge"
  - "how can a fluent edge pass matched text to with"
  - "why do Rust and Dart run attached explicit fluent blocks before a match"
  - "why does standalone with fall back to raw Perl"
date: 2026-12-06
status: edge diagnostics and Perl standalone with calls repaired, with Rust and Dart edge proof complete
tags: [perl, rust, dart, fluent, edge, codeblock, SUPPORTING-SOURCE-READING]
evidence: "SUPPORTING-SOURCE-READING.2.8 records the repaired diagnostic; .2.11 and .2.12 own the separate defects below."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -q -Iperl t/rule_local_cursor_perl_execution.t t/deferred_with_contract.t"
---

# Attached blocks on fluent rule edges

## Primary Perl attached `with` diagnosis — 2026-12-05

`.2.8` repairs a compiler failure found during `.2.2` verification. For `Top::`
followed by `Child[1].with() { return("marked") }` and `Child:` with `/a/`
and `second=/b/`, the preimage `LinkedSpec::Get` records `rule_handler_compile`
near `) {`. The explicit `-> Child[1].with()` twin and both blind forms
produce the same failure.
`BootstrapSpec::Core::_render_method_call_chain` puts the rule label into the
helper call and attaches the block. The following lowering probe retains
`with(Child) { return "marked" }`, which the Perl host compiler rejects.

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl -MLinkedSpec -e '
 print scalar LinkedSpec::call_spec_handler_subst("Top",
   q{with(Child) { return("marked") }}), "\n";'
```

Substituting `.if(1)` in either edge returns `"marked"` on input `b`.
`Child[1] { return(with(match_text()) { return("marked") }) }` also returns
`"marked"`. The bootstrap captures the terminal method from the existing
parsed chain. Edge normalization reports `unsupported_contextual_edge_helper`
with rule, target and source line when `with` owns the attached block.
`t/rule_local_cursor_perl_execution.t` covers both edge kinds, both spellings,
named and numeric selectors, header rest, and valid block controls. The
self-hosted inspection tree continues to retain the authored source fields.

An edge head names a rule and optional regex slot. For input `b`, the
structured body `return([Child, retv, match_text(), with(Child) { return(value) }])`
in the fixture above returns `[null,null,"b",null]`. The implicit scope
label supplied by the fluent renderer does not supply a contextual value.
The portable callable contract admits helper or value receiver `with`.
The structured edge can supply `match_text()` explicitly.

## Standalone Perl contextual calls — 2026-12-05

Supporting `.2.11` repairs standalone contextual `with` in structured
actions. The preimage codegen inspector produced `RAW_PERL` for the
attached and parenthesized forms. The value-drop scanner now recognizes
the typed contextual block in a standalone helper call or receiver
chain. The existing lowerer runs the block within its normal scoped
binding and drops the result. The following returns
`["beforeliteral","outer"]` through the same ordinary helper semantics
as the Rust and Dart controls.

```spec
Top::
 I {
  value = "outer";
  kept = "before";
  with("literal") { kept = cat(kept, value); return("inner") };
  return([kept, value])
 }
```

`t/deferred_with_contract.t` checks both spellings and both call surfaces,
including an operand effect, a local return, the optional empty value and
the caller's restored binding. The exact standalone book example also
runs from freshly emitted Perl. Excess arguments retain the existing
unsupported-helper diagnostic without host fallback.

The computed-read exclusion test previously exited on an uncaught emission
error in the bound callback case. On the committed scanner, both exclusions
reject native, descriptor and emitted compilation. The corrected test
captures these errors and inspects the raw expression and unresolved names
through the direct rewrite owner, which runs before handler compilation.

Explicit and bound callback values originally produced `RAW_PERL` in a
standalone `with`. `with("literal", {|item|return(item)})` and
`callback = {|item|return(item)}; with("literal", callback)` isolate the
preimage. Receiver forms show the same gap. Supporting `.2.13` selects
these typed calls for value discard. Its helper precheck validates the
ordinary operands at this statement boundary. The existing callable
lowerer evaluates and invokes the callback and restores the scoped slot.
The contextual restriction on computed result reads is unchanged.

The focused test invokes inline and bound forms on both call surfaces.
It observes operand effects before the callback and calls the restored
binding again after the standalone calls. Codegen probes preserve the
unknown-operand and missing-callback diagnostics. The handbook example
executes in native and freshly emitted Perl.

## Detached explicit fluent blocks in Rust and Dart — 2026-12-05

Supporting `.2.12` owns a separate source-ownership defect. The typed
AST from each native parser contains an `action_edge` with the fluent
method and a null block, followed by an initial lifecycle node for the
same-line remainder. The explicit `-> Child[1].with()` and
`-> Child[1].does_not_exist()` forms both run that block before a match.
With `I { value = "outer" }` before the edge and
`{ return([value, match_text()]) }` following the method, both engines
return `["outer",null]` on input `b`. The original explicit-edge branches
recognize dedicated attached control chains and blocks immediately after
the target. A remaining block after a generic chain returns to the
paragraph scanner as an independent item. The Rust bare twin retains its
edge and reports the unsupported `with` invocation. The Dart bare twin
is retained as raw source and fails validation.

Rust `.2.12.1` checks for the same-line braced remainder at both body
collection entry points. It identifies the last parsed fluent call and
the physical edge line before returning a source error. The lookahead
that finds a preceding block's closing brace still recognizes the edge
as a boundary. This preserves a targeted diagnostic when a preceding
initializer and the edge share the header line. Explicit blind edges
use the same check. Dedicated `.when` blocks and independently authored
initialization continue through the existing parser paths.

`rust/linkedspec-core/src/parser.rs` contains focused regressions for the
explicit action, header-rest, adjacent-initializer and blind cases. The
primary CLI rejects both original detached bodies during compilation.
The structured `with` example and `.when` and separate initializer
controls still execute.

Dart `.2.12.2` applies the block-remainder check in the two body readers.
It also recognizes a standalone fluent-chain node, which is the fallback
after a dotted continuation's leftover block makes the edge continuation
collector decline it. This covers multiline arguments and an explicit
edge written as `-> Child[1]` followed by `.with() { return(value) }`.
`dart/test/spec_parser_test.dart` checks the physical edge or continued
method line. The primary command rejects all three detached-body layouts
during compilation. The same source-level controls as the Rust slice
continue to execute.

At `4544895ad`, Rust still detached a block placed after a dotted edge
continuation and executed it as initialization. With `value = "outer"`
set before the edge and `return([value, match_text()])` inside the block,
the native command returned `["outer",null]`. The continuation collector
declines a chain with a brace remainder. The body parser used to see a
standalone fluent chain followed by a lifecycle block.

Rust `.2.12.3` recognizes that standalone chain in the existing
remainder check. It reports the continued method's line from either
edge layout. Indexed and plain multiline chains without a block retain
the existing collection and dispatch path. The earlier same-line
diagnostic and independent initialization still pass the focused checks.

`.2.12.4` verifies the same-line and continued diagnostics at the authored
line in Rust and Dart. Both primary CLIs also execute structured edges,
plain continuations and a separate initializer. With input `b`, the book's
separate initializer example returns `["outer","b"]`.
