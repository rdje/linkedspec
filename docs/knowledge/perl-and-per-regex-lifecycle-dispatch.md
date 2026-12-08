---
id: perl-and-per-regex-lifecycle-dispatch
title: Perl AND per-regex lifecycle blocks retain structural slot identity without invented edges
answers:
  - why did an AND per-regex-only I block select no handler
  - can Perl AND rules run per-regex I blocks without action edges
  - how are multiple AND per-regex lifecycle blocks dispatched
  - why did emitted lifecycle-only AND source lack structural regex rows
  - how does recognition admission validate per-regex lifecycle slot authority
date: 2026-11-21
status: repair4.6 focused checks passing; feature-completion3.2/51.1 remains open
tags: [perl, lifecycle, and, HandlerIR, recognition, generated-source]
evidence: "DART-STARTUP-READING.2.4.4.6: Get/source confirms absent sole-body dispatch. The corrected15-group consumer isolates a missing-authority RED after functional repairs. Final15 plus56 dependents PASS71 across six files. Six-module baseline controls observe4 RED/5 with the healthy twin passing. Full3.2/51.1 remains separate."
reverify:
  - "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/and_per_regex_lifecycle.t t/recognition_handler_effects.t t/trace_ruleir_planning.t t/sparse_and_action_slots_perl_regression.t t/generated_source_contract.t t/duplicate_regex_slot_identity_perl_contract.t"
---

## Actual failure and repair

The clean305ff3085 production source accepts `Child:AND /x/ I { return(7) }`,
but Get plans `_default`, selects `<none>` and returns0 on both x and y. The
captured Child handler contains only its preamble: neither matching nor I-code.
An action-present twin activates the existing single-regex handler and returns
[7]. RuleIR selection did not consider `and_icode_entries`; SpecEntry's outer
build gate also omitted the resulting `and_icode`.

Multi-regex source exposes an additional loss in the same path. RuleIR discarded
the block's regex index; EmitContext rewrote every block but retained only the
first string. Sequence HandlerIR had no per-regex payload placement. A sparse
action twin selected a real sequence but returned an empty collection.

The planner now considers lifecycle presence separately from authored action and
blind counts. Sole-body handlers use existing AND_SINGLE_ACODE/AND_ACODE families
over their local structural slots. RuleIR retains each regex index. EmitContext
preserves a private list of regex index, source-unit index and lowered code;
sequence emission runs each block after its own match and before LS/actions/LE.
Unannotated structural slots still match, including repeated identical regexes.
Per-regex return retains the existing assignment/collection convention, rather
than exiting the rule like an explicit action return. Sequence result storage
is local to that payload execution.

Generated source initially failed with regex_slot_identity_invalid: the compiler
emitted structural rows only for labels in the edge-derived dependency regex map.
It now visits the complete compiled rule catalog and includes local rows for the
selected sole-body AND families. Authored dependency_refs, action/blind counts,
action_mode and resolved edge records remain exact; no synthetic edge is added.
The ten-family generated-source-v2 contract and public payload formats remain.

`SESSION-STARTUP-READING.27.2.8` also selects these structural families for
non-repeating AND rules with a rule end block. `E` follows completed required
slots, including when written beside a regex. Per-regex `I` still executes
at its own slot.

RecognitionHandlerFlow uses the same private slot/source-unit list. A safe
transaction in a sole-body block admits and restores the post-match cursor on
attempt match/miss. An unsafe later block rejects before execution. A producer
fault deleting the slot list was observed RED: the first implementation silently
ignored its authored units. Sequence admission now requires complete, unique,
in-range slot/source identities and rejects missing/malformed authority with
recognition_unknown_effect. Public raw-expression source units keep their fields;
the private list is not added to descriptors or serialized as an authority.

## Focused verification and limits

The initial13-group draft had12 failing groups. Its capture fixtures incorrectly
expected entry_group(0) from a regex with no capture, and an empty I-block expected
[] instead of the existing [null] collection. Healthy action-present controls
established both corrections. Those fixture failures are not product repair
credit. Corrected sources use explicit captures. The strengthened15-group consumer
then had one failing group, specifically the missing private-authority control;
the out-of-range authority control already rejected.

Final focused verification passes71 groups across six files: the15-group new
consumer plus56 directly affected handler/planning/sparse/generated/slot groups.
Syntax and mdBook rendering pass. Both complete book examples exactly equal the
fixtures exercised through normal Get, CLI and fresh emitted modules.
The final consumer covers entry/child invocation, sparse and distinct payloads,
duplicate regex identities, null/empty payloads, authored sparse actions, safe and
unsafe recognition, two authority mutations, file CLI and three independently
loaded emitted modules, each reused with match/miss inputs. Final results belong
to the owning leaf; no full historical checkout, Phase0, canonical CI or other
backend admission is inferred from these focused checks.

Known literal-safe return rewriting and existing single/repeated result-slot
scope defects remain SESSION-STARTUP-READING.14.1/.14.2, including the same return
convention now used by sequence payloads; see
[[perl-and-icode-literal-and-state-corruption]]. The AND_BCODE unbound-input handoff
remains [[specentry-and-bcode-unbound-inputs]]. This repair does not close those
owners or token21/runtime38/39/unwind40.

## Bounded baseline controls

The recipe below observes four desired-result failures and one healthy pass.
All six module paths are verified before/after facade loading and execution. An
initial overlay failed its source-path assertion and is excluded; resetting INC
before each require prevents an imported module's library-root setup from selecting
the current EmitContext. No result from the rejected overlay is credited.

The following recipe reloads only the six changed production modules from
305ff30854bc8a6bd1eb01bdab0e0f103e55970b and verifies their actual INC paths before
and after facade loading and execution. Runtime dependencies and host environment
remain current. Four corrected sole/multi/empty controls should be RED against
their desired results; the action-present [7] control should pass. This is a
bounded source comparison, not full historical CLI/carrier replay. Old Git objects
must remain available; disclose their absence rather than manufacture evidence.

```bash
# bounded-and-lifecycle-source-control
bash tools/project_data_run.sh perl -Iperl - <<'PERL'
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Temp qw(tempdir);
use File::Path qw(make_path);
use File::Basename qw(dirname);
use Test::More;
my $root=abs_path('.');
make_path('.linkedspec-data/scratch');
my $base=tempdir('and-lifecycle-source-XXXXXX',DIR=>"$root/.linkedspec-data/scratch",CLEANUP=>1);
my @files=qw(RuleIR.pm RuleIR/EmitContext.pm HandlerVariantEmitter.pm SpecEntry.pm RecognitionHandlerFlow.pm Compiler.pm);
for my $file(@files) {
 my $key="LinkedSpec/$file";my $path="$base/$key";make_path(dirname($path));
 open my $old,'-|','git','show',"305ff30854bc8a6bd1eb01bdab0e0f103e55970b:perl/$key" or die $!;
 my $bytes=do{local $/;<$old>};close $old or die "old source unavailable: $key";
 open my $out,'>:raw',$path or die $!;print {$out}$bytes;close $out or die $!;
}
for my $file(@files) {
 local @INC=($base,@INC);
 require "LinkedSpec/$file";
 die "wrong preload: $file" unless abs_path($INC{"LinkedSpec/$file"}) eq "$base/LinkedSpec/$file";
}
sub verify_sources {
 for my $file(@files){die "wrong source: $file" unless abs_path($INC{"LinkedSpec/$file"}) eq "$base/LinkedSpec/$file"}
}
verify_sources();require LinkedSpec;verify_sources();
my @controls=(
 ["Top:: I { return(call(Child)) }\nChild:AND\n /x/ I { return(7) }\n",'x',[7]],
 ["Top::AND\n /a/\n /(b)/ I { return(entry_group(0)) }\n /c/\n",'abc',['b']],
 ["Top::AND\n /(a)/ I { return(array(1,entry_group(0))) }\n /(b)/ I { return(array(2,entry_group(0))) }\n",'ab',[[1,'a'],[2,'b']]],
 ["Top::AND\n /x/ I { }\n",'x',[undef]],
 ["Top::AND\n /x/ I { return(7) }\n -> Top[0] { length(input_text()) }\n",'x',[7]],
);
for my $index(0..$#controls) {
 my ($source,$text,$expected)=@{$controls[$index]};my %ctx;
 my $parser=LinkedSpec::Get(\$source,runtime_ctx_ref=>\%ctx,trace_level=>-1);
 die "no baseline parser" unless ref($parser) eq 'CODE' && !defined($ctx{last_error});
 my $value=$parser->(\$text);
 is_deeply($value,$expected,"baseline desired result $index");
}
verify_sources();done_testing;
PERL
```
