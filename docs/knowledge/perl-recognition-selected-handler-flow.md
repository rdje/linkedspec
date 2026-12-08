---
id: perl-recognition-selected-handler-flow
title: Perl recognition owners follow the selected HandlerIR control flow
answers:
  - how does Perl check recognition effects across selected lifecycle phases
  - can an unused Perl E hook finish an active recognition transaction
  - can Perl Default E close an active recognition transaction after LX
  - can Perl AND E close its transaction separately from LX
  - why were alternative Perl LX and E terminals reported as reused
  - how is the actual selected HandlerIR captured without public metadata
  - are Perl REP owner lifecycle paths fully repaired
  - why does an AND per-regex-only I body disappear
  - which spelling selects a single Perl OR handler in the focused consumer
date: 2026-11-20
status: selected-handler/carrier focused repairs; broader verification pending
tags: [perl, recognition, HandlerIR, lifecycle, effects, compiler]
evidence: "DART-STARTUP-READING.2.4.4.2.2.1: final handler22/planning5/direct-dependent106 PASS; raw-metadata69, syntax and two fresh emitted controls PASS. Original49cc85 module replay has15 failing groups/22. Final bridge-classification hardening proof is recorded below."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/recognition_handler_effects.t t/recognition_owner_effects.t t/recognition_nested_effects.t t/recognition_transaction_perl_contract.t t/recursive_observation_perl_contract.t t/trace_ruleir_planning.t"
  - "bash tools/project_data_run.sh perl -Iperl -c perl/LinkedSpec/RecognitionHandlerFlow.pm"
---

Carrier4.3 now passes9 composed Get/file-CLI/emission groups, with14 generated-source
contract groups, syntax and exact book-source agreement. Three fresh modules are
reused twice; [[perl-recognition-effect-carriers]] owns the recipe and limits.

## Actual selected structure, not a lifecycle-name guess

SpecEntry's existing builder now records the actual HandlerIR under the exact
variant tag at the same call that emits that variant. After selection it hands
only that IR to a Compiler-local sidecar. A real absent body is represented as
kind none; a missing declared snapshot is unknown, not a default permission.
The dynamic local restores on return/error. Bridge classification travels through
a separate private rewrite-wrapper argument, not the public diagnostic source-unit
hash. No snapshot, control-flow graph,
AST payload or permission field is added to descriptors or emitted source.

RecognitionHandlerFlow builds a private graph for none, default, or_acode,
or_bcode, and_single_acode, and_acode_seq, and_bcode. Initial chunks run first.
Only the selected template's active payloads can supply terminal authority.
Dense choices and ordered/sparse required slots retain their actual dispatch;
AND per-regex I uses its emitted return-to-assignment behavior. The optional
AND_BCODE match extension follows fields actually present in its IR. The
separately owned unbound-input defect is not repaired or bypassed here.

Blind edges run their real compiler bridge before authored payloads. EmitContext
records whether it separated that bridge; the owner guard closes its target's
recursive effects. BCALL order and the final body for duplicate target names
match the emitted dispatch. The dispatcher keeps first-match index semantics and explicit sparse slot placement.
Source input and effect classification remain with
RecognitionEffects; no generated Perl string is parsed to infer authority.

The OwnerEffects worklist propagates finite unallocated/checkpoint/attempted/
terminal state sets until stable. Payload function returns exit the handler;
local value-block returns remain local. Early exits cannot become incoming
states of a later phase. Default scan loops revisit their real body. Match and
child outcomes are not pruned using the fixture input. Every analyzed exit must
be unallocated or terminal; effects are guarded before and after operands.

Basic authored single-token/static-target/raw-use checks remain. Actual flow
replaces flat terminal ordering for these shapes. Existing invalid-program
codes retain precedence when both old and new checks reject; valid alternative
terminals can now pass the old false reused-terminal error. DART-STARTUP-READING.2.4.4.2.2.2 subsequently adds all four REP families and
repairs dedicated binding scope; see [[perl-recognition-repetition-owner-flow]]. This is
compiler admission, not a new runtime authority or a journal for user writes.
Token21/runtime38/39/unwind40 and broad3.2/51.1 remain separately owned.

`SESSION-STARTUP-READING.27.2.3` adds the restored Default action-handler end
block to the graph after exhaustion and `LX` fallthrough. The normal compiler
accepts a rollback that completes the transaction in `E`, including for emitted
source. It checks effects before that rollback and still rejects programs
whose earlier `LX` return leaves the token active. The original omitted edge
rejected the valid program with `recognition_terminal_required`.

`SESSION-STARTUP-READING.27.2.4` starts the non-repeating AND success
continuation at `E`, after every required slot and its local phases finish.
Required-slot misses still go to `LX`, and an explicit action return bypasses
`E`. The old graph ignored the emitted finalizer and rejected valid rules
with `recognition_terminal_required` or `recognition_token_reused`. The
authored tests now admit separate success and miss rollbacks and reject output
before the finalizer's terminal. Native and freshly emitted cases exercise
both single-slot and ordered success.

`SESSION-STARTUP-READING.27.2.5` uses the selected lifecycle phases for
Default rules with zero regexes and edges. A rollback in `E` can
finish work begun in `I`. Earlier phases retain their own return paths, and
the graph inspects effects before the terminal.

`SESSION-STARTUP-READING.27.2.6` models each local Default attempt through
`LS`, the match branch, and successful `LE` and `IT`. The scanner can finish
on a miss or on a matched iteration with no cursor advance. Both paths enter
`EX`, `LX`, and `E`, so the same terminal and effect checks apply.

`SESSION-STARTUP-READING.27.2.10.1` checks a single-choice rule with `E`
through its actual action and `LE` on the match path, or `LX` on the miss
path. Both continuations enter `E`. Earlier explicit returns keep their
own transaction terminal requirements.

## Focused behavioral evidence

The authored consumer covers unused E authority, missing failure terminals,
default/ordered action effects, blind E work, successful OR LX work, implicit
unsafe callees, output, and custom LX fallthrough into a reused terminal.
Positive controls confirm all six non-REP selected families, separate initial
early exits, per-regex return assignment, and normal OR LX fallthrough. The
strengthened default control counts two actual iterations and writes only after
rollback. Two independently loaded emitted modules preserve AND-blind/OR-action
values; forbidden selected work emits no source and retains the existing
structured generated_source_emit_failed wrapper.

Normal Get controls remove the declared shape capture or bridge classification
without changing emitted bodies. Missing or malformed authority must fail closed. The shape
control passes; the bridge control was observed RED in the working graph and
then closed by explicit validation of that classification.
A malformed declared collection also rejects instead of taking the legacy
fallback. These are producer-fault tests, not a new public metadata contract.

Late interface review caught a working integration error: adding implicit_call
to the diagnostic source-unit hash also exposed it in public raw-expression
metadata. A normal Get descriptor showed the extra field. The first commit hook
run was canceled before landing. Separating the private fifth argument preserves
the exact old kind/index/source/target record, now asserted by the consumer and
the four directly affected raw-provenance suites (69 groups PASS). No public schema
change is retained.

The initial six-file selection passes131 outer groups. After exact-tag, cycle,
sparse and classification hardening, final handler22/planning5 plus106 direct
dependents pass133 groups. These are finite focused proofs,
not full Phase0, portable admission or complete historical replay.

## Reproduce the original-module comparison

The final consumer has22 groups. Six original production modules from clean
49cc85b1c are preloaded and their canonical INC paths verified before that
consumer runs;15 groups fail. Remaining source/runtime dependencies are shared
with the current checkout. This is not a whole historical checkout/environment.
The old modules come from Git, not committed source snapshots. Required old Git
objects must still be available; disclose missing replay rather than recreating
an observation record. Regenerate the ignored overlay on the repository volume:

```bash
bash tools/project_data_run.sh python3 - <<'PY'
from pathlib import Path
import subprocess
root=Path('.linkedspec-data/recognition-handler-reference/perl')
for name in ('Compiler.pm','SpecEntry.pm','RuleIR/EmitContext.pm','RecognitionEffects.pm','RecognitionOwnerEffects.pm','RecognitionTransactionPolicy.pm'):
    target=root/'LinkedSpec'/name
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_bytes(subprocess.check_output(['git','show','49cc85b1c:perl/LinkedSpec/'+name]))
PY
LINKEDSPEC_TEST_ROOT="$PWD" bash tools/project_data_run.sh perl -Iperl -MLinkedSpec - <<'PERL'
use strict;
use warnings;
no warnings 'once';
my $root=$ENV{LINKEDSPEC_TEST_ROOT};
my $base="$root/.linkedspec-data/recognition-handler-reference/perl";
my @files=qw(RecognitionEffects.pm RecognitionOwnerEffects.pm RecognitionTransactionPolicy.pm RuleIR/EmitContext.pm SpecEntry.pm Compiler.pm);
for my $file (@files) {
    my $name="LinkedSpec/$file";
    die "already loaded: $name\n" if exists $INC{$name};
    my $path="$base/$name";
    require $path;
    $INC{$name}=$path;
}
for my $file (@files) {
    die "wrong source: $file\n" unless $INC{"LinkedSpec/$file"} eq "$base/LinkedSpec/$file";
}
require FindBin;
$FindBin::Bin="$root/t";
my $result=do './t/recognition_handler_effects.t';
die $@ if $@;
die $! unless defined $result;
PERL
```

The first unverified overlay loaded current modules because facade bootstrap
prepended its own library root; that output is excluded. An early fixture used
word OR, which selects a REP family; the corrected single OR controls use | and
assert the descriptor tag before execution. Per-regex I follows the regex.
One early control instead put I in the header and correctly hit the initial
return-before-terminal rejection. These fixture failures are not product repairs.
The corrected public LX example also passes exact match/miss value checks.

## Per-regex-only dispatch — repaired by task4.6

The original diagnosis below is historical. Repair4.6 now selects and emits sole
AND lifecycle payloads, retains multi-regex slot/source identities and validates
their actual recognition paths. See [[perl-and-per-regex-lifecycle-dispatch]] for
focused normal/CLI/fresh emitted proof and the remaining literal/state limits.

Before4.6, this normal source returned0 for input x without a handler error:

```text
Top:: I { return(call(Child)) }
Child:AND
 /x/ I { return(7) }
```

Get's Child descriptor planned _default and selected <none>; its and_icode was never
emitted. SpecEntry's outer build condition tested action/blind counts and
LX/LS/LE, omitting and_icode, while the planner also omits this sole-body case.
An action-present twin selected AND_SINGLE_ACODE and executed the per-regex
payload. The earlier selected-flow slice correctly modeled that real none body;
it did not invent a handler to hide this separately owned defect.

Related: [[perl-recognition-executable-operand-effects]], [[handler-ir-design]],
[[specentry-and-bcode-unbound-inputs]].
