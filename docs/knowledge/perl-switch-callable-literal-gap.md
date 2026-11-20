---
id: perl-switch-callable-literal-gap
title: Perl attached branches lower callable assignments through typed statement contracts
answers:
  - "does a Perl attached case compile callable literal assignments"
  - "why does Perl switch fail near a codeblock literal constructor"
  - "which task owns Perl callable literal construction inside a switch branch"
date: 2026-11-20
status: repair2.1.4 implemented with focused checks passing
tags: [perl, switch, callable, lowering, defect]
evidence: "2.1.4 reproduces eight branch cases RED, then repairs typed writer ownership and attached-control binding discovery. Initial construction GREEN exposed invocation undef; typed rule-frame traversal repairs that second cause. Final79 focused groups pass, including CLI and fresh emitted reuse. Historical2.1.3 parser-module comparison remains bounded to its original compiler epoch."
reverify: "bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/attached_switch_validation.t t/actionir_ast_parser.t t/trace_actionir_compact_lowerers.t t/callable_codeblock_literal_contract.t"
---

The malformed-branch repair2.1.3 exposed a separate valid-body failure. Current
repair2.1.4 makes this result7, with `missing()` retained as an inert dependency:

```perl
use LinkedSpec;
my $action = 'switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 } default { result = 9 } }';
print LinkedSpec::call_spec_handler_subst('Top', $action), "\n";
my $source = "Top::\n /x/ -> Top { result = 0; $action; return(result) }\n";
my %context;
my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
my $input = 'x';
my $value = $parser->(\$input);
# Current repair: $value is7 and $context{last_error} is absent.
# Before2.1.4: undef and a runtime handler compilation failure.
```

Before2.1.4, the public substitution retained `cb = {|| return ... }` without a scalar target
or inert record producer. It also rewrites the retained body's missing helper.
`SpecEntry` reports `runtime_handler` / `rule_handler_compile` with a syntax error
near `{||`. By comparison, substituting just
`cb = {|| return(missing()) }; result = 7` produces `$cb` assigned an inert JSON
record. This isolates the failure to the attached-branch lowering route, rather
than the literal syntax or dependency itself.

The debug trace identifies `return_general` as the winning branch rewrite for
`cb = {|| return(missing()) }`. Branches tried the broad helper list in order,
whereas ordinary canonical actions selected their assignment contract. The return
substitution entered the inert body and stopped the branch before its writer.
`ControlFlow::_lower_flow_branch_single_statement` now selects the existing typed
scalar/append/indexed/nested writer or `set` contract before broad substitutions.
The existing candidate-context clone/commit behavior remains in place.

A second normal Get control returned8 outside the branch but undef inside it,
with the same intact record and no handler compilation error. The rule-frame
collector in `RuleIR::EmitContext::_collect_bare_identifier_type_memory` omitted
control bodies. It now walks typed action blocks, control conditions/selectors
and attached bodies (legacy projections only when no body exists). This discovers
the callback writer and its dynamic caller names without executing the body or
reading fake AST source. Invocation sees post-construction caller changes and
restores copied parameters. No public AST/generated-record fields change.

Before declaring this pre-existing,2.1.3 extracted
`74a963db33edae47fa2e94fe89c453036ecd8071:perl/LinkedSpec/ActionIR/AST/Parser.pm`
with `git show` into one ignored repository-local scratch module tree. A fresh
process required that exact module before loading LinkedSpec, then substituted
the source above and tried compiling the result as a subroutine. The same raw
literal and syntax error remained. The loaded module path was checked explicitly;
the owned temporary tree was removed afterward. This is a bounded parser-module
comparison, not a complete historical working-tree replay. No generated payload
or source snapshot is tracked.

The original bounded comparison producer is retained below. It applies only at
pre-repair8a50b63f3: replacing the parser alone cannot reconstruct the old compiler
after ControlFlow/EmitContext change. No complete historical replay is claimed.
Outputs/module copies stay local. Run only from that original repository epoch:

```python
from pathlib import Path
import os, subprocess, tempfile, shutil, json
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == \
    '8a50b63f32c6f6a98d26a36e149e5fa482b04220', 'original compiler epoch required'
parent = Path('.linkedspec-data/scratch')
parent.mkdir(parents=True, exist_ok=True)
snapshot = Path(tempfile.mkdtemp(prefix='perl-switch-head-', dir=parent)).resolve().relative_to(Path.cwd())
target = snapshot / 'LinkedSpec/ActionIR/AST/Parser.pm'
target.parent.mkdir(parents=True)
try:
    target.write_bytes(subprocess.check_output(['git', 'show',
        '74a963db33edae47fa2e94fe89c453036ecd8071:perl/LinkedSpec/ActionIR/AST/Parser.pm']))
    probe = snapshot / 'probe.pl'
    probe.write_text('''BEGIN { unshift @INC, $ENV{LS_SWITCH_HEAD_ROOT}; require LinkedSpec::ActionIR::AST::Parser; }
use strict;
use warnings;
use JSON::PP;
use LinkedSpec;
my $action='switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 } default { result = 9 } }';
my $lower=LinkedSpec::call_spec_handler_subst('Top',$action);
my $run=eval 'sub { my $result=0; '.$lower.'; return $result }';
print JSON::PP->new->canonical->encode({parser_file=>$INC{'LinkedSpec/ActionIR/AST/Parser.pm'},lowered=>$lower,compile_error=>"$@"});
''')
    result = subprocess.run(['perl', '-Iperl', str(probe)],
        env=dict(os.environ, LS_SWITCH_HEAD_ROOT=str(snapshot)),
        capture_output=True, text=True, check=True)
    row = json.loads(result.stdout)
    assert row['parser_file'] == str(target)
    assert 'cb = {||' in row['lowered'] and row['compile_error']
    print('HEAD module retains the raw literal and a compilation error')
finally:
    shutil.rmtree(snapshot)
```

Final focused proof passes79 top-level groups across four files. The branch group
contains eleven authored forms; its initial eight were RED, then writer-only
invocation still failed three assertions before the second fix. It retains selected,
unselected, nested/default/if/while, set/append/indexed/nested writes, exact inert
record identity, invocation scope and normal/CLI/fresh independently emitted reuse.
The malformed-branch rejection remains in the same target. Broad recurrence and
full CI stay deferred under startup51.1; this repair grants no cross-backend claim.
