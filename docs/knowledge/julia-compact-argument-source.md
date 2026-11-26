---
id: julia-compact-argument-source
title: Julia compact calls preserve literal arguments and inline header source
answers:
  - how does Julia find the closing parenthesis of a single-line compact fluent call
  - why did Julia add a space before a slash in an inline lifecycle argument
  - which Julia compact callers preserve quoted parentheses and grouped regexes
  - where is the Julia compact malformed argument recovery tracked
  - how does Julia preserve multiline compact arguments and following rule boundaries
  - which Julia routes retain compact argument source and validation errors
date: 2026-11-26
status: Native, staged, restored, generated, file, CLI and semantic routes verified for the selected Julia examples
tags: [julia, spec-parser, compact-fluent, regex, lifecycle]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/compact_argument_source_test.jl"
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/compact_multiline_recovery_test.jl"
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/compact_argument_route_admission_test.jl"
---

`JULIA-STARTUP-READING.2.20.1.1` unified the action delimiter scan for
compact completeness and argument extraction. The previous completeness
pass could accept an intact quoted literal while the extractor counted each
parenthesis inside it. It could also mistake a division slash for a regex
opener when a later operand contained regex. The shared scan includes
the grouped-pattern support from `.2.21.4`. Extraction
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

## Physical lines and unfinished calls

`JULIA-STARTUP-READING.2.20.1.2` makes the extracted argument result
the authority for continuing on another line. The old lifecycle collector
trimmed each line and advanced the rule cursor while looking for a close.
Edge and body callers could substitute an empty call for unfinished input.
All compact callers now preserve physical lines, including the trailing
whitespace of the opening line. They advance only after finding a complete
call. Attached conditions begin their brace collection on the actual closing
line. Following siblings retain their physical source lines.

The recovery leaves unfinished calls at their opening line for ordinary
validation. A misleading parenthesis from a quoted argument on a following
rule can appear to close the unfinished call. If the probe crosses a header
and leaves the next argument's quote immediately after that apparent close,
it leaves both rules available. Valid multiline literal text that looks
like a rule header remains inside the argument.

The frozen multiline regression has 61 failures and 26 healthy assertions
on the pinned predecessor. All 87 pass after the fix. Selected Action AST,
spec parser, spec validation, single-line compact, grouped regex and
lifecycle tests contribute 791 direct assertions. The old single-line
regression also retains its 62 failures and 39 controls on its predecessor.

The command below restores the moved parser decisions in process. The
default replay selects the multiline regression. Set
`JULIA_COMPACT_REPLAY=single_line` to replay the original single-line repair.

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --startup-file=no - <<'JL'
using LinkedSpecJulia
function restore_parser(revision, names)
    source = read(`git show $revision:julia/src/spec/Parser.jl`, String)
    declarations = Meta.parseall(source).args
    for name in names
        function_node = only(node for node in declarations
                             if node isa Expr && node.head == :function &&
                             node.args[1] isa Expr && node.args[1].args[1] == name)
        Core.eval(LinkedSpecJulia, function_node)
    end
    return declarations
end
previous = restore_parser("6905d6a35d49af723a3b9739c090f74ed8905836", (
    :_parse_inline_body, :_collect_action_edge_fluent_continuation_lines, :_parse_body_elements,
    :_parse_single_element, :_parse_bare_edge, :_parse_attached_fluent_when_chain,
    :_parse_lifecycle_fluent_chain_statement_code, :_compact_fluent_chain_parentheses_are_complete,
    :_parse_fluent_chain_with_remainder,
))
lifecycle = only(node for node in previous if node isa Expr && node.head == :struct &&
                 node.args[2] == :_LifecycleFluentCode)
Core.eval(LinkedSpecJulia, lifecycle)
Core.eval(LinkedSpecJulia, :(_FluentParse(calls, remainder) = _FluentParse(calls, remainder, false)))
scope = get(ENV, "JULIA_COMPACT_REPLAY", "multiline")
if scope == "single_line"
    restore_parser("887051d542410580ac2efb02bbdbacc74d1dee34", (
        :_parse_rule_header_fields, :_parse_rule_header, :_extract_paren_content_with_end,
        :_compact_fluent_chain_parentheses_are_complete,
    ))
    include(joinpath(pwd(), "julia/test/compact_argument_source_test.jl"))
else
    include(joinpath(pwd(), "julia/test/compact_multiline_recovery_test.jl"))
end
JL
```

## Supported Julia routes

`JULIA-STARTUP-READING.2.20.2` adds the compact cases to the Julia runner.
The supported fixtures cover inline slash, quoted parentheses and division,
CRLF inside a quoted operand, action/blind/bare edges, a continued action,
a body call and a multiline attached condition. Native, staged and JSON-restored
ASTs yield the same values. The file API and both CLI source options agree.
A generated rule plan and emitted code loaded into a separate module execute
the accepted inputs. Semantic byte inputs retain compiled authority and a plan.

Two unfinished forms retain their opening source and line and preserve the next
rule even when it contains a quoted closing parenthesis. Default and strict
validation report the same malformed-body diagnostic. The file API supplies its
structured validation stage and exact detail. Both CLI source options exit 1
with empty stdout. Semantic text and byte routes record the validation error
and stop before creating a plan or execution. Positive checks use default
validation because the strict unused-rule check separately requires inbound edges.

The 220 route assertions, compact source101, multiline recovery87 and member
suffix admission180 pass. The rendered public examples use the checked-in
source verbatim. `.2.19.1` owns ordinary fluent suffix retention. The exact
canonical receipt governs closing `.2.20.2` and its parents.
