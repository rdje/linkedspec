---
id: julia-outer-regex-brace-collection
title: Julia braced source collection skips closed regex operands
answers:
  - why did a regex closing brace prematurely end a Julia lifecycle block
  - how does the Julia spec parser preserve multiline regex whitespace
  - can an unfinished action regex consume a following rule
  - why does a grouped regex with a class parenthesis become Julia raw action code
date: 2026-11-25
status: focused parser and validation repair; action delimiter and carrier admission pending
tags: [julia, spec-parser, action, regex, lifecycle]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/outer_regex_brace_collection_test.jl"
---

`JULIA-STARTUP-READING.2.21.1` corrects
`Parser._scan_line_for_braces`. A regex close brace previously ended the
outer block prematurely, keeping partial ActionIR code and exposing the
remaining bytes as rule body syntax. A regex open brace could keep the
collector open through the next rule. The collector now counts structural
braces around closed regex operands and quoted text. The same closed grouped
operand check serves the validator. It distinguishes division from regex
using the group continuation, handles class parentheses as literal group
contents, and leaves newline-separated action operands visible.

The collector retains exact block source, remaining same-line elements and
the following rule's line. It preserves the normal indentation trimming for
action code and keeps whitespace across a physical line break inside a regex.
An unfinished regex keeps the former malformed body diagnostic, including
when the next rule has an independent regex. Missing explicit or shorthand
structural closes still produce the typed unmatched-open error.

The frozen test reports 76 failures and 68 healthy assertions against the
pinned preimage, then 144 passing assertions on the repair. The directly
affected Action AST parser, spec parser, spec validation, lifecycle regex
validation and standalone lifecycle suites contribute 74, 186, 23, 91 and
103 passing assertions. To replay only the old collection and validation
decisions without replacing source:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --startup-file=no - <<'JL'
using LinkedSpecJulia
base = "afa6fbc5de0e052ddd72f3d3901bdceac2b9f164"
Core.eval(LinkedSpecJulia, :(_ScanResult(text, depth) = _ScanResult(text, depth, nothing)))
for (path, names) in (
    ("julia/src/spec/Parser.jl", (:_consume_block_from_rest, :_scan_line_for_braces)),
    ("julia/src/spec/Validator.jl", (:_brace_depth_delta, :_lifecycle_regex_end)),
)
    old = read(`git show $base:$path`, String)
    for name in names
        declaration = only(node for node in Meta.parseall(old).args
                           if node isa Expr && node.head == :function &&
                           node.args[1] isa Expr && node.args[1].args[1] == name)
        Core.eval(LinkedSpecJulia, declaration)
    end
end
include(joinpath(pwd(), "julia/test/outer_regex_brace_collection_test.jl"))
JL
```

For the direct testsets, use the managed selector in
`docs/knowledge/julia-function-projection-metadata-gaps.md` under
`JULIA_GROUP32_EXISTING`, selecting only `Action AST parser`, `Spec parser`
and `Spec validation`, and including the two lifecycle files named above.

## Remaining action delimiter failure

`parse_action_block(raw"""return(matches("}", /([})])/))""")` returns an
`ActionRawExpr` where a typed call is expected. The public outer source parser
retains the full block and the lifecycle validator accepts it. The
`ActionParser._action_looks_like_regex_start` check rules out any slash
followed by `(`, so the action delimiter scan sees the class member `)`
as an action delimiter. `JULIA-STARTUP-READING.2.21.4` owns this downstream
repair. Shared native and carrier admission remains with `.2.21.2`.
