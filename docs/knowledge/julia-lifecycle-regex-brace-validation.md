---
id: julia-lifecycle-regex-brace-validation
title: Julia lifecycle validation excludes braces in closed regex operands
answers:
  - how does Julia validate lifecycle braces in regex operands
  - can Julia validate an incomplete lifecycle block because a regex contains a closing brace
  - how does Julia lifecycle validation distinguish grouped regex from division
  - why does a slash gain a space in a Julia compact quoted argument on a rule header
date: 2026-11-26
status: Validation repair and selected Julia route recurrence verified. Shared backend admission remains .54.3-owned.
tags: [julia, lifecycle, regex, validation, source-preservation]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/lifecycle_regex_brace_validation_test.jl"
---

`JULIA-STARTUP-READING.2.21.3` changes `Validator._brace_depth_delta`.
The validated text may come from compact action code or from the authored
braced source on a reconstructed AST. Lifecycle balance skips quoted text and
closed regex operands. It uses the action parser's operand context and the
spec parser's escaped slash delimiter scan. Grouped patterns can begin with
`/(`, which also starts a division helper call. The group and its continuation
are checked before skipping the literal. An unfinished regex scan leaves the
brace scan in control.

The regression checks all seven compact lifecycle markers through public
`parse_spec` and `validate_spec`. It checks compiled values for ordinary,
escaped, class and grouped patterns and confirms that division and quoted
braces still behave. Reconstructed AST twins distinguish unbalanced source
from a regex which previously canceled its brace count. Quiet and traced
calls report the same unmatched side. Ordinary explicit and shorthand EOF
failures still reject. `JULIA-STARTUP-READING.2.21.1` subsequently corrected
native outer parsing and shares grouped operand recognition with the validator.
See `docs/knowledge/julia-outer-regex-brace-collection.md` for that repair,
the later action delimiter correction and `.2.21.2` supported-route outcomes.

Against the exact preimage of `_brace_depth_delta`, the frozen test reports 42
failures and 49 healthy assertions. It passes all 91 against the repaired
validator. The standalone lifecycle suite passes another 103 assertions.
The test uses the public parser, validator and compiler plus public AST
reconstruction for already-authored braced source. To replay the old decision
while preserving the worktree:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia - <<'JL'
using LinkedSpecJulia
base = "f1d5dadc9a776d9eb4419988cfdd1790ad99cc14"
old = read(`git show $base:julia/src/spec/Validator.jl`, String)
old_balance = only(node for node in Meta.parseall(old).args if node isa Expr &&
                   node.head == :function && node.args[1] isa Expr &&
                   node.args[1].args[1] == :_brace_depth_delta)
Core.eval(LinkedSpecJulia, old_balance)
include(joinpath(pwd(), "julia/test/lifecycle_regex_brace_validation_test.jl"))
JL
```

The directly affected `Action AST parser` and `Spec validation` testsets pass
74 and 23 assertions. Use the managed root-relative selector in
`docs/knowledge/julia-function-projection-metadata-gaps.md` under
`JULIA_GROUP32_EXISTING`, selecting only those two testsets. Both `REPO_ROOT`
and `CORPUS_ROOT` are required by the reused tests. The first exploratory
selectors omitted those constants and the final selector ran both groups.

## Compact rule-header source preservation

`Top:: I.return(matches("{/", /\{\//))` produces the action code
`return(matches("{ /", /\{\//))`. The equivalent lifecycle action on its own
line preserves `"{/"`. In `Parser._parse_rule_header_fields`, the mode-token
scan stops on the slash in the string. `_parse_rule_header` recognizes the
unknown mode and formerly rejoined that part and the rest with a new space.
The public AST and independent header fields exposed the rewrite before
validation. `JULIA-STARTUP-READING.2.20.1.1` restores the original body rest.
See `docs/knowledge/julia-compact-argument-source.md` for the executed repair.
