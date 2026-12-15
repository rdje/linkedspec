---
id: perl-dynamic-codeblock-receiver-guard-gap
title: "Dynamic codeblock assignment bypasses the Perl map_leaves receiver guard"
answers:
  - "can a dynamic Perl codeblock assign the active map_leaves receiver"
  - "why does direct receiver assignment fail while a dynamic callback succeeds"
  - "which task owns the CodeblockRuntime receiver-write guard"
date: 2026-09-06
status: .19.1 and .19.2 repair deferred scalar and push guards. .58.2.5 preserves their definition spans. Canonical verification remains with .58.3.
tags: ["startup-reading","perl","codeblock","mutation"]
evidence: "SESSION-STARTUP-READING.31 preserves the recorded Toolbox/source controls at reading baseline baeb984e36a94a15951cd23d4c52def5064cdaca. The owning task is SESSION-STARTUP-READING.19. No implementation repair or whole-project signoff is claimed."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/map_leaves_mutation_perl_contract.t t/callable_codeblock_literal_contract.t"
historical_reverify:
  - "git diff baeb984e36a94a15951cd23d4c52def5064cdaca -- perl/LinkedSpec/CodeblockRuntime.pm perl/LinkedSpec/BindingRuntime.pm"
  - "sed -n '76,105p' perl/LinkedSpec/BindingRuntime.pm"
  - "sed -n '79,102p' perl/LinkedSpec/CodeblockRuntime.pm"
  - "sed -n '220,242p' perl/LinkedSpec/CodeblockRuntime.pm"
---

# Dynamic codeblock assignment bypasses the Perl map_leaves receiver guard

This is the September 6 intake observation at the stated baseline. Current repair state and acceptance belong to
[SESSION-STARTUP-READING.19](docs/tasks/SESSION-STARTUP-READING.md), rather than a duplicated completion counter.

The public direct-write control hits BindingRuntime::ReceiverMutationError; Get returns null with a runtime_handler error whose detail retains that typed object. A dynamic cb = {|| tree = hash("z","Z"); return("X") } invoked inside tree.map_leaves! succeeds and returns [{"a":"X"},{"a":"X"}] for the result/tree pair, without a runtime error.

CodeblockRuntime::_write_binding writes its resolved scalar reference directly. Its assign_scalar evaluation path does not call BindingRuntime::assert_receiver_writable. The repair must guard nonparameter writes by receiver identity while preserving parameter shadowing, pure-function scope, atomic traversal, and detached results.

JSON::PP allow_blessed/convert_blessed displayed the retained detail object as null; that observation is a serialization artifact, separately indexed by [[perl-typed-error-json-observation-boundary]].

Sources: `perl/LinkedSpec/CodeblockRuntime.pm`, `perl/LinkedSpec/BindingRuntime.pm`.

The following managed control was executed during intake; its output establishes the bounded observation above.

```bash
bash tools/project_data_run.sh env PERL5LIB= perl -Iperl -MLinkedSpec -MJSON::PP - <<'PERL'
use strict;use warnings;$|=1;
for my $case (
 ['direct', 'tree = hash("a","A"); result = tree.map_leaves!() { tree = hash("z","Z"); return("X") }; return([result, tree])'],
 ['dynamic', 'tree = hash("a","A"); cb = {|| tree = hash("z","Z"); return("X") }; result = tree.map_leaves!() { return(cb()) }; return([result, tree])']
) {
 my ($name,$body)=@$case;my $spec="Top::\n /x/ -> Top { $body }\n";my %ctx;
 my $parser=LinkedSpec::Get(\$spec,runtime_ctx_ref=>\%ctx);die "compile failed for $name" unless ref($parser)eq'CODE';
 my $input='x';my $result=eval{$parser->(\$input)};my $failure=$@;
 print JSON::PP->new->canonical->allow_blessed->convert_blessed->encode({
  case=>$name,result=>$result,exception_class=>ref($failure),exception=>"$failure",context_error=>$ctx{last_error}
 }),"\n";
}
PERL
```

## Deferred scalar assignment and push timing

At `1fdc5cc21`, the public scalar probe succeeded, and a captured assignment
with `rhs()` ran that codeblock before overwriting the receiver. `.19.1`
checks the existing slot before evaluating the scalar RHS. It leaves absent
slot allocation after the RHS, so the existing assignment and presence
semantics still apply. The private guard assertions cover the authored span,
the unchanged receiver, skipped RHS, same-spelling parameter and retry. The
public Get and standalone emitted tests retain the typed receiver diagnostic.

At `ee5ceca15`, deferred `push` checked the destination before publication,
after evaluating its operands and any child dispatch. A direct
`LinkedSpec::CodeblockRuntime::invoke` inside `BindingRuntime::map_leaves_mutation`
with `tree` bound to `[1]` and `rhs = {|| audit = 1; return(2) }` rejects
`{|| push(tree, rhs()) }` with `attempt=push` and `audit=1`. For
`{|| push(Child, tree) }`, supply an invocation descriptor whose `spec.Child`
handler increments a counter and returns `2`. It rejects with the same
attempt after the handler has run once.

In .19.2 `CodeblockRuntime::_eval_call` selects the actual destination
from the typed arguments and caller descriptor before evaluating either
operand. It checks an existing slot before item evaluation or child dispatch.
The final publication still resolves and reads the destination after the
item runs, allowing that item to rebind an ordinary destination. The tests
check zero effects on both failing routes, allow a child whose spelling
matches a guarded binding when the actual destination is another slot, and
retain the post-item snapshot. Deferred nested writes already check their
binding before evaluating selectors and the RHS.

At `5dbe07ddb`, both deferred push guards passed an untyped AST span to
BindingRuntime. A codeblock defined in `Make` that was called and copied
by `Top` correctly reported the target offset in `Make` but gave source
ID `action:Top`. A function returning a literal also lost its body prefix
when lowering reparsed the returned operand.

.58.2.5 keeps the typed argument or return value at its original offset.
The emitted record attaches the defining action or function ID through the
existing callback origin table, and the same table preserves that ID through
copies. Literals constructed during deferred execution take the definition
ID of their enclosing record. The public eight-field record carries
the AST and source text. Both push checks use the full call as an authored
Unicode-scalar span. Scalar assignment selects the target.

The map-leaves contract exercises a same-action assignment, ordinary push,
child push, a copied codeblock from `Make` and a codeblock returned by a
function. Eight exact location checks fail on the preimage. Native and
standalone emitted errors now agree for all five. Function offsets are
relative to the authored body and use `function:<name>`. Reverify with
`bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/map_leaves_mutation_perl_contract.t`.

The callable transport test compares every record field to an AST parsed
at the literal's position in the authored action or function body.
Its previous zero-offset expectations described an isolated parse of the
literal text. The new expectations exercise the original containment.
