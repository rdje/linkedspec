---
id: julia-progressive-authority-boundary-gaps
title: Julia progressive host and authored identities require complete matching
answers:
  - does Julia nested progressive dispatch preserve parent effective authority
  - can a Julia progressive child dispatch after its local remaining budget reaches zero
  - can Julia nested progressive requests widen capabilities and ceilings
  - does Julia progressive parser identity validation reject a terminal newline
  - do Julia progressive top rule and fingerprint patterns use complete matching
  - which repair owns Julia progressive nested authority and pattern validation
  - does Julia enforce direct progressive result and diagnostic limits
date: 2026-12-07
status: verified-focused host and authored identities; nested authority remains open
tags: [julia, progressive, authority, budgets, patterns, startup]
evidence: "JULIA-STARTUP-READING.2.5.1/.2.5.3; five host RED at da0452d4c and four authored RED at 05127590e; 107 progressive and 531 staged Julia assertions pass. Startup .37 retains nested authority."
reverify: "bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no julia/test/progressive_span_dispatch_contract_test.jl"
---

# Progressive host identity validation

Julia `.2.5.1` matches complete parser IDs, top names and `sha256:` fingerprints
against the existing neutral shapes. Registry construction reports the original
configuration errors for malformed values. Direct dispatch rejects a malformed
ID or top before lookup, callbacks or budget use. Exact valid values, including
`expr:2-v1` and `_Expr2`, still select the registered callback. The checked
suffixes are LF, CRLF, embedded LF, extra punctuation and Unicode. Broader
carrier verification stays in `.2.5.2`.

## Authored options

Julia `.2.5.3` makes `_action_progressive_dispatch_assignment` use the host's
complete identifier predicates. Both fields now reject LF and CRLF during
compilation with their existing specific diagnostics. The valid `expr:2-v1`
and `_Expr2` operands still appear verbatim in the typed ActionIR declaration.

At `05127590e`, the compiler accepted both `dispatch_span("expr-v1<LF>", "Expr", span)`
and `dispatch_span("expr-v1", "Expr<LF>", span)`, where `<LF>` represents an actual
line break inside the quote. The invalid cases should raise during the ordinary
`parse_spec` / `validate_spec` / `compile_spec` sequence. Reverify with the
authored-literal testset in `julia/test/progressive_span_dispatch_contract_test.jl`.
The positive control now uses its own compiled fixture so the later fixed-ID
registry cases use their original source. On clean activation, those controls
pass alongside exactly four authored failures.

## Historical observed boundaries

Startup `.37` retains nested authority and source-detail work. The native and
neutral transcript below records the `.1.12` baseline, including the 20 native
and 12 neutral pattern assertions before the host fix. The 210 authority and
62 carrier controls were the prior checkpoint.

Group `.1.12` completed the function-parser suffix and bounded child authority
and read Interpreter through line 115. The checkpoint was 12/52 groups,
16,425 fragments, 647,482 bytes and 22 complete files. Native64/neutral12 and
progressive116/public60 passed. The intake preserved source, existing repairs,
earlier evidence and ADR0115 controls. `.1.13` followed without a component or
canonical gate or dependency build. Exact task history is held at `05127590e`.

Activation: `f9d5b78553cb3e9b5441ede8e0cf2bdec89fc033`.
`julia/src/runtime/BoundedChildParseAuthority.jl:410` checks request lifetime;
the callback at897 forwards new nested arguments directly to the shared invocation.
Safe-point930 and effective-authority1018 consult invocation-wide steps and those
new caller grants, without inheriting the active child's narrower remaining budget
or grants. ADR0080 requires narrowing without extension. Existing startup `.37.1`
already owns this cross-runtime repair; Julia evidence extends the Dart/Perl census.

| Nested case | Observed Julia result |
| --- | --- |
| Outer cost1 consumes its single effective step | Nested cost1 still runs; two calls and8 invocation steps remain |
| Outer has one effective step left | Nested cost1 runs, providing the positive control |
| Outer grants test, steps2, result_nodes1; nested supplies extra and100 ceilings | Inner receives extra/test, both100 ceilings and remaining_steps8 versus outer1 |
| Nested requires extra without widening caller inputs | Capability denial before the inner callback; outer returns typed child failure |

Six direct controls separately show scalar0 accepted, a three-element result under
one node rejected, cost2 under one step rejected and cost11 under ten invocation
steps rejected. The callback can read its supplied source at detail none. Throwing
that source string plus a suffix is rendered by Julia with an opening quote; its
eight-byte retained diagnostic is exactly `"owned-p`. This cap works. Input
visibility alone is not an exposure claim; startup `.37.2` retains the independently
justified outward source-detail review. The first probe expected Dart's unquoted
prefix; inspecting Julia's actual showerror output corrected that expectation.

At1334-1339, parser ID, top-rule and fingerprint validators use dollar-anchored
`occursin`. All accept an otherwise valid string plus LF; CRLF and extra `!` reject.
Four registry/dispatch controls (valid and each malformed field separately) reach
the callback and preserve the exact strings. The neutral checker uses `re.fullmatch`
at `tools/check_progressive_span_dispatch_contract.py:841-845` and rejects every
nonempty suffix. Julia `.2.5.1/.2.5.2` own full matching and supported-carrier proof;
MCP `.2.4` owns its distinct validators. No fresh authored/emitted reproduction,
registry-loading access or repair closure is claimed here.

Existing authority210 and carrier62 tests pass. Neutral governance remains116
mutations/public60. These finite green rows do not cover the combined nested or
terminal-LF controls above. All source bytes remain unchanged.

# Native reproduction

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JULIA_PROGRESSIVE_BOUNDARY_PROBE'
using LinkedSpecJulia, JSON3, Test
const P=LinkedSpecJulia.BoundedChildParseAuthority
const source="owned-probe-text"
limits(steps;nodes=1)=P.ProgressiveCeilings(source_detail=P.ProgressiveNone,policy_modes=["fail-only"],max_steps=steps,max_result_nodes=nodes,max_diagnostic_bytes=8)
entry(id,callback,ceiling;caps=["test"],top="Top",fingerprint="sha256:"*repeat("0",64))=P.ProgressiveRegistryEntry(parser_id=id,compiled_authority=callback,fingerprint=fingerprint,allowed_top_rules=[top],capabilities=caps,ceilings=ceiling)
state(registry,token)=P.start_invocation(registry,P.ProgressiveInvocationConfig(sources=Dict("source"=>source),source_id="source",cancellation_token=token,clock=P.ProgressiveClock(()->0),deadline_tick=10,remaining_steps=10,max_depth=3,max_calls=3))
args(id,token,ceiling,cost;caps=["test"],required=String[],top="Top")=P.ProgressiveDispatchArguments(origin="reading-probe",parser_id=id,top_rule=top,span=Dict("source_id"=>"source","start"=>0,"end"=>length(source),"provenance"=>"test"),caller_capabilities=caps,required_capabilities=required,caller_ceilings=ceiling,child_token=token,cost=cost)
@testset "Nested progressive authority diagnostic" begin
 for (name,steps,widen,required,accepted) in [("zero",1,false,false,true),("positive",2,false,false,true),("widen",2,true,true,true),("narrow_control",2,false,true,false)]
  token=P.ProgressiveCancellationToken();outer=limits(steps);wide=limits(100;nodes=100);seen=Dict{String,Any}()
  registry=P.ProgressiveRegistry(entries=[
   entry("outer-v1",request->begin
    seen["outer_remaining"]=request.remaining_steps
    seen["outer_effective"]=P.to_json(request.effective)
    try
     P.dispatch_nested(request,args("inner-v1",token,widen ? wide : outer,1;caps=widen ? ["test","extra"] : ["test"],required=required ? ["extra"] : String[]))
    catch error
     seen["nested_code"]=P.diagnostic_code(error);rethrow()
    end
   end,outer),
   entry("inner-v1",request->begin
    seen["inner_remaining"]=request.remaining_steps
    seen["inner_effective"]=P.to_json(request.effective);0
   end,wide;caps=["test","extra"])
  ])
  invocation=state(registry,token)
  result=try P.dispatch(invocation,args("outer-v1",token,outer,1)) catch error;P.diagnostic_code(error) end
  @test result==(accepted ? 0 : "progressive_child_failed")
  @test seen["outer_remaining"]==steps-1
  @test P.total_calls(invocation)==(accepted ? 2 : 1)
  @test P.remaining_steps(invocation)==(accepted ? 8 : 9)
  if accepted
   @test seen["inner_remaining"]==(widen ? 8 : steps-1)
   @test seen["inner_effective"]["capabilities"]==(widen ? ["extra","test"] : ["test"])
   @test seen["inner_effective"]["max_steps"]==(widen ? 100 : steps)
   @test seen["inner_effective"]["max_result_nodes"]==(widen ? 100 : 1)
  else
   @test seen["nested_code"]=="progressive_capability_denied"
   @test !haskey(seen,"inner_effective")
  end
  println(JSON3.write(Dict("case"=>name,"result"=>result,"remaining"=>P.remaining_steps(invocation),"calls"=>P.total_calls(invocation),"seen"=>seen)))
 end
end
@testset "Direct progressive limits diagnostic" begin
 for (name,callback,cost,expected,remaining) in [("scalar",r->0,1,0,9),("nodes",r->[1,2,3],1,"progressive_result_not_detached",9),("cost",r->0,2,"progressive_budget_exhausted",10),("remaining",r->0,11,"progressive_budget_exhausted",10),("source_view",r->P.view_text(r.source_view),1,source,9),("diagnostic",r->throw(P.view_text(r.source_view)*":"*repeat("x",40)),1,"progressive_child_failed",9)]
  token=P.ProgressiveCancellationToken();ceiling=limits(1)
  invocation=state(P.ProgressiveRegistry(entries=[entry("probe-v1",callback,ceiling)]),token)
  diagnostic=Ref{Any}(nothing)
  result=try P.dispatch(invocation,args("probe-v1",token,ceiling,cost)) catch error;diagnostic[]=P.to_json(error);P.diagnostic_code(error) end
  @test result==expected
  @test P.remaining_steps(invocation)==remaining
  if name=="diagnostic"
   @test diagnostic[]["child_diagnostic"]==string(Char(34),"owned-p")
   @test ncodeunits(diagnostic[]["child_diagnostic"])==8
  end
  println(JSON3.write(Dict("case"=>name,"result"=>result,"remaining"=>remaining,"diagnostic"=>diagnostic[])))
 end
end
@testset "Progressive terminal LF pattern diagnostic" begin
 for (validator,base) in [(P._valid_parser_id,"probe-v1"),(P._valid_top_rule,"Top"),(P._valid_fingerprint,"sha256:"*repeat("0",64))]
  for (suffix,expected) in [("",true),("\n",true),("\r\n",false),("!",false)]
   @test validator(base*suffix)==expected
  end
 end
 for which in ["valid","id","top","fingerprint"]
  id="probe-v1"*(which=="id" ? "\n" : "")
  top="Top"*(which=="top" ? "\n" : "")
  fingerprint="sha256:"*repeat("0",64)*(which=="fingerprint" ? "\n" : "")
  token=P.ProgressiveCancellationToken();seen=Ref{Any}(nothing);ceiling=limits(1)
  callback=request->begin seen[]=Dict("id"=>request.parser_id,"top"=>request.top_rule,"fingerprint"=>request.fingerprint);0 end
  registry=P.ProgressiveRegistry(entries=[entry(id,callback,ceiling;top=top,fingerprint=fingerprint)])
  @test P.dispatch(state(registry,token),args(id,token,ceiling,1;top=top))==0
  @test seen[]==Dict("id"=>id,"top"=>top,"fingerprint"=>fingerprint)
  println(JSON3.write(Dict("pattern_case"=>which,"seen"=>seen[])))
 end
end
JULIA_PROGRESSIVE_BOUNDARY_PROBE
```

# Independent neutral pattern comparison

```bash
bash tools/project_data_run.sh python3 - <<'PY_NEUTRAL12'
import sys,re
sys.path.insert(0,'tools')
from check_progressive_span_dispatch_contract import PARSER_ID_PATTERN,TOP_RULE_PATTERN,REGISTRY_SCHEMA
for key,pattern,base in [('id',PARSER_ID_PATTERN,'probe-v1'),('top',TOP_RULE_PATTERN,'Top'),('fingerprint',REGISTRY_SCHEMA['fingerprint_pattern'],'sha256:'+'0'*64)]:
 for suffix in ['', '\n', '\r\n', '!']:
  actual=re.fullmatch(pattern,base+suffix) is not None
  assert actual==(not suffix),(key,repr(suffix),actual)
print('PASS twelve exact progressive neutral pattern outcomes')
PY_NEUTRAL12
bash tools/run_python_project_data.sh tools/check_progressive_span_dispatch_contract.py
```
