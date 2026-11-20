---
id: perl-switch-callable-literal-gap
title: Perl attached branches can leave callable-literal assignments as host text
answers:
  - "does a Perl attached case compile callable literal assignments"
  - "why does Perl switch fail near a codeblock literal constructor"
  - "which task owns Perl callable literal construction inside a switch branch"
date: 2026-11-20
status: confirmed defect; P1 next under DART-STARTUP-READING.2.1.4
tags: [perl, switch, callable, lowering, defect]
evidence: "2.1.3 public lowering/Get and a read-only HEAD74a parser-module replay leave cb = {|| ... } in emitted handler text. Handler compilation fails near{||; the same assignment outside a branch lowers to an inert JSON record. No healthy generated literal-branch execution is claimed."
reverify: "Run the public API recipe below from the repository root; compare outside and inside lowering, then normal Get and its last_error."
---

The malformed-branch repair2.1.3 exposed a separate valid-body failure. The expected
result is7, with `missing()` retained as an inert callable body dependency:

```perl
use LinkedSpec;
my $action = 'switch(1) { case(1) { cb = {|| return(missing()) }; result = 7 } default { result = 9 } }';
print LinkedSpec::call_spec_handler_subst('Top', $action), "\n";
my $source = "Top::\n /x/ -> Top { result = 0; $action; return(result) }\n";
my %context;
my $parser = LinkedSpec::Get(\$source, runtime_ctx_ref => \%context);
my $input = 'x';
my $value = $parser->(\$input);
# Inspect $value and $context{last_error}; value is undef, not7.
```

The public substitution retains `cb = {|| return ... }` without a scalar target
or inert record producer. It also rewrites the retained body's missing helper.
`SpecEntry` reports `runtime_handler` / `rule_handler_compile` with a syntax error
near `{||`. By comparison, substituting just
`cb = {|| return(missing()) }; result = 7` produces `$cb` assigned an inert JSON
record. This isolates the failure to the attached-branch lowering route, rather
than the literal syntax or dependency itself.

`ActionIR::ControlFlow::_lower_flow_branch_single_statement` uses direct control
dispatch and the branch rewrite-rule list; this route does not produce the
ordinary literal-aware result in the observed case. `MethodLowering` has the literal value
handler. Repair2.1.4 must join actual typed statement/value authority here, preserve
source/provenance contracts, and avoid reparsing or evaluating the deferred body.

Before declaring this pre-existing,2.1.3 extracted
`74a963db33edae47fa2e94fe89c453036ecd8071:perl/LinkedSpec/ActionIR/AST/Parser.pm`
with `git show` into one ignored repository-local scratch module tree. A fresh
process required that exact module before loading LinkedSpec, then substituted
the source above and tried compiling the result as a subroutine. The same raw
literal and syntax error remained. The loaded module path was checked explicitly;
the owned temporary tree was removed afterward. This is a bounded parser-module
comparison, not a complete historical working-tree replay. No generated payload
or source snapshot is tracked.

The bounded comparison producer is retained here; its outputs and module copy
stay local. Run from the repository root:

```python
from pathlib import Path
import os, subprocess, tempfile, shutil, json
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

P1 owner2.1.4 follows2.1.3 before unrelated work. Its acceptance includes selected,
unselected and nested carriers, inert construction, invocation/scope/dependency
behavior, normal execution and fresh independently loaded emitted reuse. Keep
the strict malformed-branch checks and do not classify this source as healthy
until those assertions pass.
