---
id: julia-semantic-authored-selector-gap
title: Julia semantic edge projection mistakes unrelated target text for an authored selector
answers:
  - "can regex or action text make a Julia direct semantic edge indexed"
  - "why does Julia semantic source_form disagree with compiled selector_kind"
  - "does Julia semantic edge projection preserve authored zero versus omitted selector"
  - "can Julia semantic introspection fabricate a selects_regex relation"
  - "which task repairs Julia semantic authored selector identity"
  - "why does a Julia named matcher after a block look like an invalid slot name"
date: 2026-09-11
status: typed projection and Julia carrier recurrence pass focused checks
tags: [julia, semantic-introspection, selectors, source-correlation, startup-reading]
evidence: "JULIA-STARTUP-READING.1.29 at clean 71328d860453dbeaab5c1cc4f4b02bfd15c741d7 completes SemanticStaticProjection and SourceEmitter and reads spec/Ast1-101. Julia .2.18.1/.2 owns typed selector projection and supported-route/public proof. Exact seven-case replay below separates authored selector identity, resolved compiled slot, runtime result and public semantic metadata."
reverify: "Run the current focused Julia command below and the neutral semantic contract check. The original managed controls describe their pre-repair Git baseline."
---

## December 8 grouped named selector carrier proof

For `Child|Peer[second]`, the public relations target `regex:rule:Child:1`
and `regex:rule:Peer:0`. Both cite the same authored edge excerpt and span.
Input `β` selects compiled `Child[2]` and returns `7` across native, loaded,
normalized, generated-plan, and freshly emitted runs. Text and UTF-8 byte
indexes agree. Both relations and the exact observed matcher source recur
through typed and neutral queries, decoded MCP dispatch, and a two-request
stdio stream. The stream shuts down at EOF.

Focused `.2.18.2.1` passes 609 Julia assertions including 92 numeric and
grouped carrier assertions. Use ordinary Julia compilation for the adjacent
zero-event-allocation checks. The canonical `.2.18.2` receipt is still pending.

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --compiled-modules=existing --depwarn=error \
  -e 'using LinkedSpecJulia, JSON3, Test, SHA; const REPO_ROOT = pwd(); include("julia/test/semantic_index_query_kernel_test.jl"); include("julia/test/semantic_index_runtime_observation_test.jl"); include("julia/test/semantic_index_runtime_observation_routes_test.jl")'
```

## December 8 typed authored edge projection

`.2.18.1` correlates the parsed `EdgeTarget` with the compiled target label,
selector kind and authored value. The compiled matcher position supplies the
public selection relation. A grouped selector applies to every target, and
each target resolves a named selector in its own declaration order.

Before the repair, four unrelated-text cases each failed the form, shape,
and relation assertions. A named selector and both grouped cases failed edge
correlation. All 1,205 focused assertions now pass. Malformed, missing-name,
and out-of-range selectors keep their diagnostics and authored excerpts.
The named same-line cases accept native observations directly. The neutral
schema and existing fixtures required no migration. `.2.18.2` owns the
canonical closure of carrier and transport proof.

```bash
JULIA_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 \
  bash tools/run_julia_project_data.sh --project=julia --compile=min --compiled-modules=existing --depwarn=error \
  -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT = pwd(); include("julia/test/semantic_index_static_graph_test.jl"); include("julia/test/semantic_index_static_remaining_test.jl"); include("julia/test/named_selector_identity_validation_test.jl")'
```

## December 8 named matchers after a same-line block

At `3bd54fbb7`, `/a/ /x/ -> Other[0] { return(5) } second = /β/`
is read in Julia and Dart as a declaration with the invalid name
`-> Other[0] { return(5) } second`. An anonymous regex in that position
or the named declaration on its own line runs successfully. Explicit and
bare lifecycle blocks expose the same greediness. Both body parsers tried
their loose slot-name recognizer before checking for an authored block.

`.2.16.2.1` keeps valid names first, including `I`, and lets recognized
body members consume their source before the invalid-name fallback.
Malformed names still produce the typed declaration diagnostic. Native
named selectors resolve to the original slot, and Dart named and Julia
numeric queries cite the exact following matcher.

## December 8 named declaration recurrence

The native parser resolves `Child[I]` when `Child:OR /a/ I = /β/`.
On input `β`, the native action returns `7` and emits `Child[1]`.
Before `.2.18.1`, semantic construction rejected that authored identity at
`project_static_semantics`. The numeric twin produced the exact `I = /β/`
source. `.2.16.2.1` separately covers declaration placement after blocks.

## Historical whole-member search

`julia/src/semantic/SemanticStaticProjection.jl`886 passes complete member text,
target label and resolved index to `_semantic_static_explicit_target_index` at
1046–1053. That helper searches for `Child[0]` anywhere in the member, without
lexical or target-name boundaries. The parsed and compiled edge already retain
`selector_kind` and `authored_selector`, but this projection discards that distinction.

A plain `/x/ -> Child` projects as direct with rule target shape. Adding
`Child[0]` inside the matcher or returned string makes the still-unindexed
compiled edge project as indexed, with regex-slot target shape and a
`selects_regex` relation. Even `OtherChild[0]` inside a string triggers this
substring match. All three cases compile, execute and return a successful,
diagnostic-free public semantic response containing incorrect authored facts.

The guard at736 compares `something(source.target_index,0)` with compiled slot
zero, so it cannot distinguish this false explicit zero from a correctly
omitted selector. Facts at279/284 and relations at380–389 then use the inferred
index. Whole-member source excerpts and byte spans remain exact; truthful
coordinates alone do not establish truthful metadata.

Actual numeric zero and one controls retain their correct indexed form. A
different-index `Child[1]` string on an unindexed edge does not match the helper's
expected zero and remains direct. These controls distinguish authored spelling
from numeric resolution and avoid claiming all target-shaped text has an effect.

Julia `.2.18.1` owns typed selector repair, named/grouped/repeated selector and
lexical-decoy coverage, including model-impact review before any necessary
contract migration. `.2.18.2` owns counterpart census, supported carriers/MCP,
public reconciliation and designated canonical closure. This is separate from
Julia `.2.15` call spans, `.2.16` mixed slots and Dart `.2.22` constructor rejection.
Intake measures native compilation/runtime and raw-neutral public queries only;
it grants no new emitted, reconstructed, observed or transport recurrence.

## Exact managed controls before the repair

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JL'
using LinkedSpecJulia, JSON3, Test
request=Dict{String,Any}("contract"=>"linkedspec-semantic-query-v1","operation"=>"list","subjects"=>Any[],"record_kinds"=>Any[],"relation_kinds"=>Any[],"direction"=>"outgoing","page"=>Dict("after_id"=>nothing,"limit"=>100),"budget"=>Dict("max_records"=>1000,"max_relations"=>2000,"max_depth"=>4),"source"=>Dict("detail"=>"text","include_content_digest"=>false))
cases=[
 ("plain","/x/ -> Child { return(match_text()) }","x","x","unindexed",nothing,"direct"),
 ("explicit_zero","/x/ -> Child[0] { return(match_text()) }","x","x","numeric",0,"indexed"),
 ("explicit_one","/x/ -> Child[1] { return(match_text()) }","x","x","numeric",1,"indexed"),
 ("regex_decoy","/Child[0]/ -> Child { return(match_text()) }","Child0","Child0","unindexed",nothing,"indexed"),
 ("action_decoy","/x/ -> Child { return(\"Child[0]\") }","x","Child[0]","unindexed",nothing,"indexed"),
 ("other_index","/x/ -> Child { return(\"Child[1]\") }","x","Child[1]","unindexed",nothing,"direct"),
 ("label_substring","/x/ -> Child { return(\"OtherChild[0]\") }","x","OtherChild[0]","unindexed",nothing,"indexed"),
]
@testset "Julia .1.29 authored selector controls" begin
 wrong=String[]
 for (name,member,input,value,selector,authored,form) in cases
  source="Top::\n "*member*"\nChild::\n /x/\n /y/\n"
  compiled=compile_spec(parse_spec(source))
  edge=to_json(only(compiled.rules_by_label["Top"].action_edges))
  @test edge["selector_kind"]==selector
  @test edge["authored_selector"]==authored
  @test edge["child_regex_index"]==something(authored,0)
  @test runtime_parse(LinkedSpecRuntimeEngine(compiled),input).value==value
  index=semantic_index(source;logical_name="julia129.spec",source_detail_ceiling=SemanticSourceTextDetail)
  response=to_json(semantic_query_neutral(index,request))
  @test response["ok"] && isempty(response["diagnostics"]) && response["page"]["complete"]
  @test response["snapshot"]["state"]=="compiled" && !response["snapshot"]["has_execution"]
  record=only(r for r in response["records"] if r["kind"]=="edge")
  @test record["id"]=="edge:rule:Top:0"
  @test record["source"]["excerpt"]==member
  span=record["source"]["span"]
  @test String(Vector{UInt8}(codeunits(source)[span["start_byte"]+1:span["end_byte"]]))==member
  @test record["facts"]["source_form"]==form
  @test record["facts"]["target_shape"]["kind"]==(form=="indexed" ? "regex_slot" : "rule")
  relation_request=deepcopy(request);relation_request["operation"]="relations";relation_request["subjects"]=Any[record["id"]]
  relations=to_json(semantic_query_neutral(index,relation_request))
  @test relations["ok"] && isempty(relations["diagnostics"])
  selected=filter(r->r["kind"]=="selects_regex",relations["relations"])
  @test [r["to_id"] for r in selected]==(form=="indexed" ? ["regex:rule:Child:$(something(authored,0))"] : String[])
  @test [r["to_id"] for r in relations["relations"] if r["kind"]=="dispatches_to"]==["rule:Child"]
  selector=="unindexed" && form=="indexed" && push!(wrong,name)
  println(name,": compiled=",selector," authored=",authored," semantic=",form," selects_regex=",length(selected)," runtime=",repr(value))
 end
 @test wrong==["regex_decoy","action_decoy","label_substring"]
end
JL
```

Seven controls pass 99 assertions: three incorrect metadata cases and four
comparisons. All excerpts and independent byte slices remain exact.

## Existing focused composition

This recipe includes the existing emitter's independent generated-host cases,
then the four source/outcome/static semantic suites. Emitter65 plus semantic389
passes454 existing assertions. Neutral semantic6/20/128 stays rollout9/0 and
admission6/0; the generated-source checker retains ten families and census100/0/0.
Their finite success does
not close the new selector defect or any earlier repair.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT=pwd(); include("julia/test/source_emitter_test.jl"); include("julia/test/semantic_index_source_foundation_test.jl"); include("julia/test/semantic_index_compilation_foundation_test.jl"); include("julia/test/semantic_index_static_graph_test.jl"); include("julia/test/semantic_index_static_remaining_test.jl")'
```
