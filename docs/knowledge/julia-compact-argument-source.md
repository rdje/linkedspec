---
id: julia-compact-argument-source
title: Julia compact calls preserve single-line literal arguments and inline header source
answers:
  - how does Julia find the closing parenthesis of a single-line compact fluent call
  - why did Julia add a space before a slash in an inline lifecycle argument
  - which Julia compact callers preserve quoted parentheses and grouped regexes
  - where is the Julia compact malformed argument recovery tracked
date: 2026-11-25
status: single-line source focused-verified; multiline, malformed and broader routes pending
tags: [julia, spec-parser, compact-fluent, regex, lifecycle]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/compact_argument_source_test.jl"
---

`JULIA-STARTUP-READING.2.20.1.1` uses the action delimiter scanner for
compact completeness and argument extraction. The previous completeness
pass could accept an intact quoted literal while the extractor counted each
parenthesis inside it. It could also mistake a division slash for a regex
opener when a later operand contained regex. Both checks now use the action
scanner, including the grouped-pattern support from `.2.21.4`. Extraction
converts the scanner's scalar offset to a Julia string index before slicing.

Rule-header scanning still recognizes the supported mode tokens. If the
mode candidate belongs to the rule body, the parser uses the original body
substring. `Top:: I.return(matches("{/", /\{\//))` keeps its subject. The
older fallback joined the two sides of the mode scan with a new space,
changing the subject to `"{ /"`.

The focused public cases cover inline and separate lifecycle placement,
action, blind and bare edges, body and continued calls, attached
`.when(...)` conditions, Unicode, escaped quotes, grouped regexes and
division. A draft fixture lost its escape in the Julia host literal. The
frozen regression spells that backslash explicitly and replays unchanged
across both implementations. The pinned preimage has 62 failures and 39
healthy assertions. The repair passes all 101, plus 690 direct parser,
validator, grouped regex and lifecycle checks.

To restore only the four old decisions in process while replaying the
unchanged regression:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --startup-file=no - <<'JL'
using LinkedSpecJulia
base = "887051d542410580ac2efb02bbdbacc74d1dee34"
old = read(`git show $base:julia/src/spec/Parser.jl`, String)
for name in (:_parse_rule_header_fields, :_parse_rule_header, :_extract_paren_content_with_end,
             :_compact_fluent_chain_parentheses_are_complete)
    declaration = only(node for node in Meta.parseall(old).args
                       if node isa Expr && node.head == :function &&
                       node.args[1] isa Expr && node.args[1].args[1] == name)
    Core.eval(LinkedSpecJulia, declaration)
end
include(joinpath(pwd(), "julia/test/compact_argument_source_test.jl"))
JL
```

`.2.20.1.2` owns multiline buffers, closing-line ownership and malformed
recovery. `.2.19` still owns the ordinary body-fluent suffix and lowering
gaps. `.2.20.2` owns supported-route admission.
