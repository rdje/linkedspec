---
id: julia-outer-regex-brace-collection
title: Julia braced source collection skips closed regex operands
answers:
  - why did a regex closing brace prematurely end a Julia lifecycle block
  - how does the Julia spec parser preserve multiline regex whitespace
  - can an unfinished action regex consume a following rule
  - why does a grouped regex with a class parenthesis become Julia raw action code
  - how does Julia distinguish grouped regex from division in action delimiters
  - which Julia routes preserve regex braces, values and structural diagnostics
date: 2026-12-15
status: Julia parser, validation, action and supported-route checks verified. Shared backend admission remains .54.3-owned.
tags: [julia, spec-parser, action, regex, lifecycle]
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/outer_regex_brace_collection_test.jl"
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/grouped_action_regex_test.jl"
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/regex_brace_route_admission_test.jl"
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
the following rule's line. With .58.2.7 and .58.2.9, braced edges and plain
lifecycle bodies preserve the text between the first and last non-whitespace
characters. Attached conditional branches still trim indentation outside
literals when building the executable statement. Whitespace across a
physical line break inside a regex is preserved.
An unfinished regex keeps the former malformed body diagnostic, including
when the next rule has an independent regex. Missing explicit or shorthand
structural closes still produce the typed unmatched-open error.

The December 15 statement-comment repair, SESSION-STARTUP-READING.34.3.3,
extends this collector across multiline quoted strings. A brace in a line
comment has no effect on outer or validation depth. The reader rejects
an unfinished edge or attached branch before losing the wrapper. The
grouped slash scan rejects a later `/x/` as the close of `/(14,2) # note`
when the second slash would remain after flags. A literal `/(x)#y`
continued with `  z/` on the next line remains a regex. See
[[perl-comment-newline-lowering-drift]] for the controls.

The original frozen test reports 76 failures and 68 healthy assertions against the
pinned preimage, then 144 passing assertions on the repair. The directly
affected Action AST parser, spec parser, spec validation, lifecycle regex
validation and standalone lifecycle suites contribute 74, 186, 23, 91 and
103 passing assertions. To replay only the old collection and validation
decisions without replacing source, use the historical checkout at
`3da1e2aab`. The snippet predates the new scan result and wrapper
arguments, and the current test file includes additional cases.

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

## Grouped regexes in action delimiter scans

`parse_action_block(raw"""return(matches("}", /([})])/))""")` formerly
produced `ActionRawExpr`. The public outer parser already retained that
source and the lifecycle validator accepted it. The action scanner ruled out
any slash followed by `(`, so it treated the class member `)` as an action
delimiter.

`JULIA-STARTUP-READING.2.21.4` uses the shared closed-regex check when the
action scanner sees `/(` in operand position. The same check skips POSIX
class names so their internal closing brackets cannot end the enclosing
character class. Nested division, escaped slashes, quoted text, the
semicolon and newline statement separators and incomplete operands retain
their respective boundaries. The public braced examples execute through
native compilation. Compact argument extraction remains with `.2.20.1`
and multi-carrier admission with `.2.21.2`.

The frozen grouped-action test reports 29 failures and 40 healthy assertions
on the preimage and passes all 69 on the repair. Selected spec parser,
validator, Action AST and lifecycle suites contribute 621 direct assertions.
To replay the old action scanner and grouped-class decision in process:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --startup-file=no - <<'JL'
using LinkedSpecJulia
base = "3da1e2aabf759adc500996a8628668c91ea726f8"
for (path, names) in (
    ("julia/src/action/ActionParser.jl", (:_action_regex_operand_context, :_action_looks_like_regex_start)),
    ("julia/src/spec/Parser.jl", (:_regex_group_close,)),
)
    old = read(`git show $base:$path`, String)
    for name in names
        declaration = only(node for node in Meta.parseall(old).args
                           if node isa Expr && node.head == :function &&
                           node.args[1] isa Expr && node.args[1].args[1] == name)
        Core.eval(LinkedSpecJulia, declaration)
    end
end
include(joinpath(pwd(), "julia/test/grouped_action_regex_test.jl"))
JL
```

## Supported Julia routes

`JULIA-STARTUP-READING.2.21.2` adds a normal runner suite. Ten accepted
fixtures cover the two checked-in shared files, explicit and standalone entry,
action/blind/bare edges, nested blocks, a CRLF pattern and quoted/ordinary regex
controls. Native, staged and JSON-restored ASTs retain opening and following
member lines. The CRLF test also asserts the exact retained multiline operand.
The native file loader, both CLI source options, generated plan and separately
loaded emitted module return the expected values. The semantic byte route
reaches compiled authority and supplies a generated plan.

Four malformed fixtures preserve exact source and diagnostics through the
three AST carriers. Missing explicit or shorthand closes report one unmatched
open. A malformed regex leaves the next rule available. An extra close after
a complete block reports the remaining brace. Both CLI options exit 1 with
empty stdout. File loading reports a structured validation diagnostic, and the
semantic text and byte routes stop at validation before plan or execution.

Route329 and direct524 pass. The book's Julia commands and both inline forms
were executed verbatim and rendered. The shared regex-brace file still returns
the documented values on Perl, Rust and Dart. The exact canonical receipt
governs Julia admission. Shared `.54.3` still depends on Lua repairs, starting
with `LUA-STARTUP-READING.2.24.3`.

# Exact closed .2.21.4 evidence field

```text
  Evidence: `return(matches("}", /([})])/))` becomes ActionRawExpr in parse_action_block. The native outer AST and validator retain this operand. ActionParser._action_looks_like_regex_start rejects /(; the delimiter and splitting passes then see the class parenthesis as an action token.
```
