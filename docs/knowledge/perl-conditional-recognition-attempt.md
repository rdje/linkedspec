---
id: perl-conditional-recognition-attempt
title: Perl lowers conditional recognition and nested terminals through the dedicated transaction emitter
answers:
  - why did direct conditional recognize_once report no attempt on Perl
  - why did a recognition commit inside an attached branch lose its payload
  - can recognize_once be used as an if condition or switch selector on Perl
  - how are nested recognition operations retained in Perl ActionIR
  - how does nested recognition scanning preserve selected callbacks and source origins
  - why did a Unicode recognition target produce a terminal reuse error
date: 2026-11-21
status: focused repair4.5 passing; per-regex4.6 and broad3.2/51.1 remain open
tags: [perl, recognition, control, scanner, source-origins, unicode]
evidence: "DART-STARTUP-READING.2.4.4.5: corrected initial20-group consumer has12 RED groups. Final22 plus147 direct-dependent groups pass169 across seven files; neutral58, syntax/book/examples and seven-module/ten-control825588e recipe pass. Two fresh modules repeat match/miss. No full Phase0/CI or other-backend source-form proof is claimed."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/conditional_recognition_attempt.t t/recognition_transaction_perl_contract.t t/recognition_owner_effects.t t/recognition_nested_effects.t t/actionir_nested_block_source_spans.t t/actionir_raw_dependency_provenance.t t/unicode_recognition_operands.t"
---

## Cause and implementation

ADR0056's direct `if(recognize_once(tx,call(Child)))` form returned no parser with
recognition_attempt_count/count0. The native scanner and private typed token view
both required an assigned result. FlowExpr also left the condition as an authored
call instead of emitting the special transaction operation. No rejected child was
invoked in the baseline.

A bound-attempt twin exposed a second blocker: attached branch rewriting prefers
the ordinary scalar writer and creates a fresh candidate context without a native
event. Nested commit/rollback therefore became unsupported-helper sentinels. Get
admitted the source, but a successful payload0 became null. A plain bound commit
using the same header-I child returned [1,0]; the branch twin returned [1,null].
Get's actual source dump confirmed both sentinels. An exploratory self-edge child
was not used as the falsey acceptance oracle; the existing carrier's header-I form
provides that independent control.

Contracts now shares the existing begin/attempt_static/finish_commit/finish_rollback
emitter with typed value and statement lowering. ControlFlow selects that owner
before ordinary branch writers. FlowExpr delegates recognition conditions to it;
the private token view admits an attempt without inventing a result binding.
Checkpoint and commit still require their bare result slots, rollback remains a
statement, and static call operands remain unevaluated. Ordinary helper inventory,
runtime transaction machinery, snapshots and generated format version are unchanged.

Nested scanning adds the existing four dedicated operations from evaluated AST
positions. The complete book example reports language-agnostic readiness1, zero
raw dependencies and zero unresolved helpers through the public descriptor. Bound source retains its exact old args; an expression attempt omits
matched because no authored slot exists. The collector follows the selected
split callback's actual statement list, not a second scan of the original input.
Empty/changed callback controls initially failed, then passed after that repair.
Only matching frames from the actual native splitter authorize nested source
coordinates; equal text from a custom callback is insufficient. Callable bodies
and metadata-approved deferred arguments remain inert.

A Unicode control found a separate integration gap in the same path. The scanner
already used the pinned rule-name class, but RecognitionEffects::_static_target
accepted only working-variable AST nodes. Unicode label arguments are represented
differently, so typed policy lost the target and an older terminal-count diagnostic
masked the failure. The resolver and typed lowerer now validate the exact authored
label with UnicodeXIDContinue. Quoted/dynamic/extra-argument forms remain invalid;
normalization is not introduced. Existing typed variable identity remains authoritative
when source text is absent or stale; two distinguishing controls caught and repaired
that compatibility issue during the extension. Greek, precomposed and decomposed label controls
check exact identity. Source strings are explicitly Unicode character strings;
an initially unupgraded Latin-1 test string was a fixture encoding error.

## Verification boundary

The corrected initial20-group regression observed12 failing groups. A draft case
builder had passed out-of-range array elements as aliased arguments, extending
cases and changing its default expected payload; cases were normalized before the
counted RED run. A token-escape fixture used retired array(tx) syntax; [tx] reaches
the intended policy check. Neither fixture correction is product repair credit.
The final consumer additionally checks scanner selection/provenance, typed variable identity and Unicode
callee identity. Final22 plus147 directly affected groups pass169 across seven
files, including the strengthened exact diagnostic assertions. Neutral58, syntax, both exact book examples/rendering and the retained
seven-module/ten-control source recipe pass. The source-origin positive uses the actual native split array.

Normal parser reuse checks match/miss, payload and cursor channels. Marker,
attached, negated/composed and switch conditions, nested transaction statements,
invalid signatures/targets/linearity, descriptor operations, file CLI and two
fresh emitted modules reused with match/miss inputs are covered. Existing
boolean payload kind drift remains [[perl-recognition-commit-boolean-kind-drift]]
under runtime39: both plain bound and conditional commit currently yield scalar0
for false. This slice does not claim typed boolean payload preservation or close
token21/runtime38/39/unwind40, per-regex4.6 or broad3.2/51.1.

The directly affected owner consumer had three stale expectations after4.4's
immediate handler admission repair. The Unicode consumer similarly had five
stale malformed-observation expectations. Malformed bare checkpoint/commit/observation assignments
already fail as compiler_pipeline/rule_handler_compile before policy validation.
The updated assertions retain rejection, exact stage and original compiler detail.
An unbound checkpoint/commit still receives its existing unknown-effect rejection.
Final diagnostic review strengthened the negative oracle and observed three wrong
codes after functional GREEN: flat legacy events masked bad arity, a nonstatic
operand and a missing terminal. The private typed walk now marks expression/nested
transaction profiles; their actual basic/path diagnostic wins over the flat view.
Established root statement profiles keep legacy precedence. Seven exact negative
profiles then pass. The profile marker stays in the private sidecar, not public
metadata or a generated format.

The original bounded source control verified six825588e module paths before and
after facade load, a healthy [1,0] control and the malformed failures. An initial
overlay with wrong preload precedence failed its path assertion and is excluded.
The recipe below includes the subsequently changed policy module as well. It
replays selected sources in the current environment, not a complete historical
checkout or host environment. Copies and output are ignored repository-local data.

## Bounded source control recipe

Run this Python block through tools/project_data_run.sh from the repository root.
It asserts the exact seven source paths before and after facade load and checks
the healthy and malformed results; it deletes its own temporary source copies.

```python
# bounded-conditional-source-control
from pathlib import Path
import os, subprocess, tempfile

root = Path.cwd()
scratch = root / '.linkedspec-data' / 'scratch'
scratch.mkdir(exist_ok=True)
names = [
    'LinkedSpec/ActionIR/Contracts.pm',
    'LinkedSpec/ActionIR/MethodLowering.pm',
    'LinkedSpec/ActionIR/FlowExpr.pm',
    'LinkedSpec/ActionIR/ControlFlow.pm',
    'LinkedSpec/ActionIR/Scanner/RecognitionTransactionRules.pm',
    'LinkedSpec/RecognitionEffects.pm',
    'LinkedSpec/RecognitionTransactionPolicy.pm',
]
with tempfile.TemporaryDirectory(prefix='conditional-before-', dir=scratch) as work:
    overlay = Path(work)
    for name in names:
        path = overlay / 'perl' / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(subprocess.check_output([
            'git', 'show', '825588e8571196b59d97dceb13f5824a938946ed:perl/' + name]))
    env = os.environ.copy()
    env['LINKEDSPEC_BASELINE_OVERLAY'] = str(overlay)
    env['LINKEDSPEC_BASELINE_MODULES'] = ' '.join(names)
    program = r'''
use strict;use warnings;use JSON::PP ();
my @names=split / /,$ENV{LINKEDSPEC_BASELINE_MODULES};
for my $name(@names){unshift @INC,"$ENV{LINKEDSPEC_BASELINE_OVERLAY}/perl";require $name;die "wrong preload $name" unless $INC{$name} eq "$ENV{LINKEDSPEC_BASELINE_OVERLAY}/perl/$name"}
require LinkedSpec;
for my $name(@names){die "replaced preload $name" unless $INC{$name} eq "$ENV{LINKEDSPEC_BASELINE_OVERLAY}/perl/$name"}
my @cases=(
 ['tx=recognition_checkpoint();matched=recognize_once(tx,call(Child));payload=recognition_commit(tx);return(array(matched,payload))','healthy'],
 ['tx=recognition_checkpoint(1);matched=recognize_once(tx,call(Child));recognition_rollback(tx);return(0)','compile'],
 ['tx=recognition_checkpoint();matched=recognize_once(tx,call(Child));result=recognition_commit(tx,1);return(0)','compile'],
 ['recognition_checkpoint();recognize_once(tx,call(Child));recognition_commit(tx);return(0)','policy'],
 ['tx=recognition_checkpoint(1);matched=recognize_once(tx,call(Child),1);recognition_rollback(tx,1);return(0)','compile'],
 ['value = observe_recognition(observation, Child); return(array(value, observation["rule_label"]))','compile'],
 ['value = observe_recognition(observation, call("Child")); return(array(value, observation["rule_label"]))','compile'],
 ['value = observe_recognition(observation, call(cat("Ch","ild"))); return(array(value, observation["rule_label"]))','compile'],
 ['value = observe_recognition(observation, call(Child,0)); return(array(value, observation["rule_label"]))','compile'],
 ['value = observe_recognition(observation, call(Child).copy()); return(array(value, observation["rule_label"]))','compile'],
);
for my $case(@cases){
 my$s="Top:: I {$case->[0]}\nChild:AND\n I{return(0)}\n /x/\n";
 my%ctx;my$p=LinkedSpec::Get(\$s,runtime_ctx_ref=>\%ctx,trace_level=>-1);
 if($case->[1]eq'healthy'){die 'healthy admission' unless ref($p)eq'CODE'&&!$ctx{last_error};my$i='x';my$v=$p->(\$i);die 'healthy value' unless JSON::PP->new->encode($v)eq'[1,0]'}
 else{die 'invalid admission' if defined$p;my$e=$ctx{last_error};die 'missing error' unless ref($e)eq'HASH';
  if($case->[1]eq'compile'){die 'compile owner' unless $e->{stage}eq'rule_handler_compile'&&$e->{type}eq'compiler_pipeline';die 'compile detail' unless $e->{detail}=~/Can't modify constant item in scalar assignment/}
  else{die 'policy owner' unless $e->{stage}eq'recognition_transaction_policy'&&$e->{code}eq'recognition_unknown_effect'}
 }
}
print "Seven verified825588e module sources; ten bounded source controls PASS\n";
'''
    subprocess.run(['perl', '-I' + str(overlay / 'perl'), '-Iperl', '-'],
                   input=program, text=True, env=env, check=True)
```

Related: [[perl-recognition-executable-operand-effects]],
[[perl-literal-predicate-admission]], [[cursor-transaction-authored-contract]].
