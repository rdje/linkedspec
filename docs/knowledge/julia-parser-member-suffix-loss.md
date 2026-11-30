---
id: julia-parser-member-suffix-loss
title: Julia retains unsupported member suffixes before default and strict validation
answers:
  - "does Julia silently discard trailing garbage after a rule member"
  - "can malformed Julia member syntax pass strict validation"
  - "why does Julia reject an I suffix but accept an E suffix"
  - "where do Julia inline and body parsers lose unparsed remainders"
  - "which task repairs Julia complete member consumption"
date: 2026-09-11
status: supported Julia route verification completed on admission candidate
tags: [julia, parser, syntax, validation, source-retention, startup-reading]
evidence: "JULIA-STARTUP-READING.1.30 at clean d8956a25e912ca998218a66e4c4567f78493a65f reads spec/Ast102-909 and spec/Parser1-692. Julia .2.19.1/.2 owns both parser loops and supported-route/public repair. Exact managed controls and original frontend test selection follow."
reverify:
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/member_suffix_retention_test.jl"
  - "JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 bash tools/run_julia_project_data.sh --project=julia julia/test/member_suffix_route_admission_test.jl"
---

## November 25 focused native repair

`JULIA-STARTUP-READING.2.19.1` retains an unrecognized non-comment remainder
as a raw body element in both inline and normal body parsing. Default
validation, strict validation and compilation report the exact same source
and line. The body-fluent adapter passes its remainder back to the body
loop. Method scanning accepts an existing ASCII identifier only at a valid
boundary, so an unsupported name such as `.Töp()` or `.Top-Rule()`
remains whole for the error. Recognized following elements, comments and
continuations keep their ordinary behavior.

The frozen test observes 86 failures and 51 controls on the preimage and
passes all 137 after the repair. Selected Action AST, spec parser and
validation, AST JSON, compact arguments, grouped/outer regex and lifecycle
suites contribute 894 direct assertions. `.2.19.2` owns staged, loader,
CLI, semantic and generated-carrier admission.

Replay the old decisions without modifying the worktree:

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --startup-file=no - <<'JL'
using LinkedSpecJulia
base = "c34591c35cd43eada8cec7296fa9bb5d403acc17"
old = read(`git show $base:julia/src/spec/Parser.jl`, String)
nodes = Meta.parseall(old).args
for name in (:_parse_inline_body, :_parse_body_elements, :_is_unsupported_lifecycle_remainder,
             :_parse_single_element, :_parse_fluent_chain_with_remainder)
    declaration = only(node for node in nodes if node isa Expr && node.head == :function &&
                       node.args[1] isa Expr && node.args[1].args[1] == name)
    Core.eval(LinkedSpecJulia, declaration)
end
include(joinpath(pwd(), "julia/test/member_suffix_retention_test.jl"))
JL
```

## Supported Julia route verification

`.2.19.2` checks header, lifecycle and malformed compact-method twins
through ordinary and staged source parsing, SpecFile JSON reconstruction,
default and strict validation, compilation, loader, CLI and semantic
construction from both text and bytes. The CLI keeps the established
generic failure message and emits no success output. The loader and
semantic diagnostic retain the exact suffix message. Invalid source
fails before generated-plan preparation or source emission. Valid
comments and clean twins execute via the plan and separately loaded Julia
modules. The 180 assertions run through normal test discovery.

The older recursive-observation contract contains two actions with
intrinsic syntax errors followed by a header-shaped tail. The first source
repair retained that tail but masked the earlier action errors. In
`Validator._check_malformed_raw_body_lines`, validation now checks the
immediately preceding initial action when the retained tail resembles a
rule header. An intrinsic action error retains its original message and
kind. The raw tail remains visible, and a valid initial action followed
by the same tail still yields the exact ordinary raw diagnostic. The
original recursive-observation consumer passed all 30 assertions after
the two diagnostic failures, and the focused member source suite retained
all 137. The exact staged canonical receipt governs this admission.

The first canonical run stopped in the historical objective replay. Its
ActionParser image predated the committed lifecycle and grouped-regex
repairs. A source census found only `julia/src/action/ActionParser.jl`
among the changed Julia paths in that historical population. The replay
now verifies each committed transition at `afa6fbc5d`, `3da1e2aab` and
`887051d54`, verifies the current bytes, and supplies its original
preimage. The historical evidence and its generated-artifact boundaries
remain intact.

### Counterpart census

The normal Perl CLI rejects `Top:: /x/ @unexpected` with status 1 and
returns `"ok"` for `Top:: /x/ I.return("ok") # comment`. Dart's
`test/body_suffix_retention_test.dart` passes all 28 focused cases.
Lua's `lua/test/body_fluent_whole_token_test.lua` passes 166 assertions
on each of PUC Lua and LuaJIT. Run the tests with the respective
`tools/run_dart_project_data.sh` and `tools/run_lua_project_data.sh`
wrappers.

The Rust primary CLI accepts the malformed Perl input and its body-line
twin with status 0 and `null`. The tail after an explicit lifecycle I
already fails. `SESSION-STARTUP-READING.97` owns that broader repair.
See `docs/knowledge/rust-body-parser-lexical-boundary-defects.md`.

## Original unsupported source loss before validation

`julia/src/spec/Parser.jl`555–560 and650–655 handle a failed next-element parse.
They preserve its remainder as `RawBodyElementKind` only when no element has
yet parsed, the remainder begins with an arrow token, or the last element is an
unsupported `I` lifecycle remainder. Otherwise they break and discard the text.
The lifecycle exception is explicitly restricted to `I` at675–684.

A valid `/x/ -> Top { return("ok") }` member followed by `garbage` therefore
has the same parsed body as its clean counterpart. Both normal body and inline
header routes accept it; default and strict validation pass, compilation succeeds,
and runtime returns `"ok"`. A trailing `garbage` after an `E` block is also lost,
and execution returns that block's `"exit"` value. These are successful parses of
incomplete authored syntax, not a runtime mismatch between two valid programs.

The self-target controls intentionally satisfy strict unused-rule policy so
that an unrelated unused-rule error cannot hide this source loss. In an initial
single-rule regex-only control, strict validation reported unused Top after the
suffix had already disappeared; that rejection does not repair member consumption.

An `I` suffix, malformed arrow suffix and separate unsupported line retain exact
raw text and fail both validation modes and compilation. A valid comment remains
accepted. The initial exploratory probe incorrectly tried to serialize
`validate_spec`'s successful `nothing` return with `to_json`; that harness-only
MethodError is excluded from the corrected, asserted controls below.

Julia `.2.19.1` owns both remainder loops and exact RED/GREEN coverage while
preserving deliberate lifecycle/header compatibility. `.2.19.2` owns public,
staged/generated/reconstructed and counterpart recurrence plus designated
canonical closure. This mechanism is separate from attached-switch body omission
under Julia `.2.2` and the previously repaired Lua fluent adapter.

## Historical managed controls

This replay records the original intake behavior at
`d8956a25e912ca998218a66e4c4567f78493a65f` and expects the defects that were
present at that checkpoint. Use the maintained test above on current code.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JL'
using LinkedSpecJulia, JSON3, Test
member="/x/ -> Top { return(\"ok\") }"
body="Top::\n "*member*"\n"
cases=[
 ("plain",body,nothing,"ok"),
 ("body_suffix","Top::\n "*member*" garbage\n",nothing,"ok"),
 ("inline_suffix","Top:: "*member*" garbage\n",nothing,"ok"),
 ("comment","Top::\n "*member*" # garbage\n",nothing,"ok"),
 ("exit_suffix",replace(body,"return(\"ok\")"=>"set(out,\"ok\")")*" E { return(\"exit\") } garbage\n",nothing,"exit"),
 ("init_suffix",body*" I { return(\"init\") } garbage\n","garbage",nothing),
 ("arrow_suffix","Top::\n "*member*" -> ???\n","-> ???",nothing),
 ("separate_raw",body*" garbage text\n","garbage text",nothing),
]
attempt(f)=try f() catch e;e end
@testset "Julia .1.30 complete member consumption controls" begin
 accepted=String[]; rejected=String[]
 plain_body=to_json(parse_spec(body).rules[1])["body"]
 for (name,source,raw_text,value) in cases
  ast=parse_spec(source)
  raw=[e.kind.text for e in ast.rules[1].body if e.kind isa RawBodyElementKind]
  @test raw==(raw_text===nothing ? String[] : [raw_text])
  regular=attempt(()->validate_spec(ast));strict=attempt(()->validate_spec(ast;strict_syntax=true))
  compiled=attempt(()->compile_spec(ast))
  if raw_text===nothing
   @test regular===nothing
   @test strict===nothing
   @test compiled isa CompiledSpec
   @test runtime_parse(LinkedSpecRuntimeEngine(compiled),"x").value==value
   @test all(!occursin("garbage",e.source) for e in ast.rules[1].body)
   if name in ("plain","body_suffix","comment")
    @test to_json(ast.rules[1])["body"]==plain_body
   end
   push!(accepted,name)
  else
   @test regular isa SpecValidationException
   @test strict isa SpecValidationException
   @test compiled isa SpecValidationException
   @test all(occursin("unrecognized body syntax",sprint(showerror,e)) && occursin(raw_text,sprint(showerror,e)) for e in (regular,strict,compiled))
   push!(rejected,name)
  end
  println(name,": raw=",repr(raw)," default/strict=",raw_text===nothing ? "accepted" : "rejected"," runtime=",repr(value))
 end
 @test accepted==["plain","body_suffix","inline_suffix","comment","exit_suffix"]
 @test rejected==["init_suffix","arrow_suffix","separate_raw"]
 for suffix in (""," garbage")
  returning=body*" E { return(\"exit\") }"*suffix*"\n"
  nonreturning=replace(body,"return(\"ok\")"=>"set(out,\"ok\")")*" E { return(\"exit\") }"*suffix*"\n"
  @test runtime_parse(LinkedSpecRuntimeEngine(compile_spec(parse_spec(returning))),"x").value=="ok"
  @test runtime_parse(LinkedSpecRuntimeEngine(compile_spec(parse_spec(nonreturning))),"x").value=="exit"
 end
end
JL
```

The initial exit control incorrectly expected the E value after an explicit
edge return. Four clean/suffixed comparisons prove explicit return yields ok,
while an edge assignment permits E to yield exit. Interpreter1968 catches the
rule return before later lifecycle execution; the action-block adapter at2872
preserves that return channel. The corrected exit-suffix control uses assignment
so it actually exercises E. This is a corrected probe expectation, not a runtime
repair or a changed parser expectation. The full replay checks both variants.

Eight suffix controls and four explicit-return comparisons pass54 assertions.
Three suffix cases lose source; three rejection controls preserve it; plain and
comment controls remain valid. No production source change is part of intake.

## Original frontend tests without unrelated package execution

The following selection evaluates five unchanged helper definitions and the
three original parser, validator and AST JSON testsets from `runtests.jl`.
It does not replace their assertions or grant unread-test-source credit.
Parser185, validation23 and AST16 pass224 existing assertions; one additional
selection assertion verifies all requested original nodes were evaluated.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JL'
using LinkedSpecJulia, JSON3, Test
const REPO_ROOT=pwd()
const CORPUS_ROOT=joinpath(REPO_ROOT,"rust","linkedspec-runtime","tests","corpus")
helpers=Set([:_regex_patterns_of,:_starts_with_top_level_function,:_spec_with_functions,:_function_definition,:_throws_validation_message])
tests=Set(["Spec parser","Spec validation","Spec AST JSON contract"])
seen_helpers=Set{Symbol}();seen_tests=Set{String}()
for expr in Meta.parseall(read("julia/test/runtests.jl",String)).args
 expr isa Expr || continue
 if expr.head==:function && expr.args[1] isa Expr && expr.args[1].head==:call && expr.args[1].args[1] in helpers
  push!(seen_helpers,expr.args[1].args[1]);Core.eval(Main,expr)
 elseif expr.head==:macrocall && expr.args[1]==Symbol("@testset") && length(expr.args)>=3 && expr.args[3] in tests
  push!(seen_tests,expr.args[3]);Core.eval(Main,expr)
 end
end
@test seen_helpers==helpers && seen_tests==tests
println("Exact selection: five original helpers and three original top-level testsets")
JL
```

## Adjacent lifecycle compatibility

The existing standalone lifecycle suite passes103 assertions, bringing existing
frontend/lifecycle proof to327 plus the separate selection assertion. Its neutral
checker passes9 placements/4 duplicates/6 ownership cases/3 malformed twins,
6 runtime routes/15 public documents/7 stale-claim denials/14 mutations. These
finite controls preserve legitimate lifecycle compatibility without closing .2.19.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT=pwd(); include("julia/test/standalone_lifecycle_block_contract_test.jl")'
bash tools/run_python_project_data.sh tools/check_standalone_lifecycle_block_contract.py
```

## 2026-09-11 — earlier body-fluent adapter loss

Julia .1.31 completes parser reading and finds Parser871-878 discards the fluent
helper remainder before either outer loop can retain it. Unicode, hyphen and
unknown-tail controls compile with partial methods; .öp() produces an empty method.
Existing .2.19/.2.19.1 now explicitly own both boundaries and empty/partial identity
rejection. The prior54 assertions remain unchanged. Fresh18-case116-assertion
proof, separate compact/regex owners and correct EOF rejection are preserved in
[[julia-spec-lexical-boundary-defects]].

# Exact closed .2.19 evidence field

```text
  Evidence: Parser555-560 and650-655 retain an unparsed remainder only for an empty member, arrow token or unsupported I-lifecycle remainder. A valid self edge followed by garbage loses that suffix and passes strict validation; I suffixes remain raw and fail. Both inline and body loops require repair.
```
