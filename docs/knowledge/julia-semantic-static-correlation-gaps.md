---
id: julia-semantic-static-correlation-gaps
title: Julia static semantic projection rejects mixed slot order and conditionally omits entry explanations
answers:
  - why does Julia semantic_index reject a valid rule with mixed regex slots
  - can a Julia parent matcher shift semantic structural slot correlation
  - why does an unused function remove Julia entry explanation records
  - does a single-rule Julia semantic index explain entry selection
  - does Julia preserve out-of-range regex slot diagnostics in semantic queries
  - which tasks fix Julia mixed semantic slots and conditional entry explanations
  - how do Julia semantic selectors resolve compiled slots to public IDs
  - why does Julia semantic introspection omit regexes that share a line
  - why does Julia observation reject a real mixed regex slot event
  - why can Julia report the first edge's return shape for another edge
  - why can Julia report a string rule result after a numeric action returned
  - why does the frozen semantic graph report an exit lifecycle array for a matching action
  - why do Perl and Julia disagree on E after an AND action rule misses
  - why does Dart finish an AND action miss at LX
  - why does Rust finish a single-slot AND action miss at LX
  - why does a Julia regex-only AND miss finish at LX
  - why does a Dart regex-only AND miss finish at LX
  - why do Lua and LuaJIT finish regex-only AND misses at LX
  - why does Rust finish a single regex-only AND miss at LX
  - can a Perl regex-adjacent lifecycle leak another parser's result
  - why does Perl LX fallthrough report a missing required-slot identity
  - why does Perl repeated AND omit an authored LX
  - how does Julia preserve the incoming slot in a repeated choice
date: 2026-12-07
status: Julia slot and observed shape and Rust/Dart/Julia/Lua regex-only and action AND misses pass focused checks
tags: [julia, semantic-introspection, regex-slots, entry-selection, source-correlation, startup-reading]
evidence: "JULIA-STARTUP-READING.1.28 at clean 76a5299483e47b6494e8353c9b040b504be03760 reads SemanticQuery1371-1587, SemanticRuntimeProjection1-329 and SemanticStaticProjection1-954. Seven typed/runtime/public controls pass67 assertions. Julia .2.16.1/.2 owns mixed-slot correlation and .2.17.1/.2 owns entry explanation contract/implementation; startup .23 retains failure-class census."
reverify: "Run the December 7 static and observation commands below. The original managed controls describe their historical checkout."
---

## Mixed structural slot and parent matcher order

A Top rule with `/a/ -> Child { return(match_text()) }` followed by standalone
`/b/`, plus Child's `/a/`, compiles and independently executes input `a` to `"a"`.
Its compiled Top patterns are `["a","b"]`. Public `semantic_index` nevertheless
throws `semantic_static_correlation_failed` at `project_static_semantics`, with
identity Top and slot0. Reversing Top's members preserves execution and permits
semantic construction; its Top structural record is `regex:rule:Top:0`, pattern b,
with exact `/b/` source.

`julia/src/semantic/SemanticStaticProjection.jl`748–769 first filters cross-rule
parent matchers from authored slots. At762 it compares retained slots against the
unfiltered `compiled.regex_patterns` prefix. The parent-first case therefore
compares retained b against compiled a. Existing graph fixtures contain parent
matchers and structural slots in different rules and do not cover this mixed order.
Repair `.2.16.1` must reconcile actual typed ownership/index semantics, not delete
compiler evidence or change expected ordering to bless the current rejection.
`.2.16.2` owns supported carriers, transport, counterpart census and public proof.

### December 7 static repair

The compiled regex-slot metadata records the authored line, optional name and
zero-based compiled position. Julia checks the scanned matcher against that
metadata and the corresponding pattern. Public IDs still count retained
structural slots. After registering every rule, the projector maps numeric
selectors through their verified compiled positions to those public IDs.
An indexed cross-rule edge targeting an unreported parent exposes its rule
dispatch. Duplicate pattern text cannot redirect a relation to a sibling.

The focused graph suite observes ten failures and 50 controls at
`ba668591e`. All 106 new assertions pass after repair, including exact
Unicode byte ranges and the authored lines of duplicate slots selected by
forward and backward references. The directly affected Julia suites pass
1,633 existing assertions and retain all twenty frozen semantic-query
responses. The neutral oracle and the runnable book example agree. Verify the
focused graph through the ordinary source-driven API:

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT=pwd(); include("julia/test/semantic_index_static_graph_test.jl")'
bash tools/run_python_project_data.sh tools/check_semantic_introspection_contract.py
```

### December 7 same-line source repair

.2.16.3 owns same-line regexes. At `532f17811`, with `Top::` followed by
` /b/ /c/`, the compiler retained both patterns and the public index
reported only b with excerpt `/b/ /c/`. Replacing the line with
` /b/ /a/ -> Child { return(match_text()) }` and declaring Child's `/a/`
yielded two compiled patterns and zero public Top slots. The static scanner
kept one regex for the line and applied every edge on it to that occurrence.

Semantic construction now collects parser token columns by physical line in
the normal staged parse. The shell's masking preserves scalar columns. The
projector converts those positions to exact original UTF-8 token ranges,
checks the authored token bytes, and matches each occurrence against its
compiled slot. Typed action edges identify which matcher they own. Same-line
neighbors stay visible, self-indexed matchers retain their slot, and a member
with one regex keeps its full source reference. The public AST and query
schemas retain their existing fields.

The static replay above exposes 22 failures and 30 controls across the seven
initial cases. The repair passes 113 new assertions including CRLF and
regexes after a multiline action, plus 2,104 existing focused parser,
projection, query and observation assertions. The book example runs.

### December 7 observed slot repair

With Top's `/a/ -> Child { return(match_text()) }` followed by
`/b/ -> Top[1] { return(match_text()) }`, b succeeds and emits a Top[1]
event. The public slot ID is `regex:rule:Top:0`. At `d9e2218d9`
observation derivation looked up that compiled index using the public
record order. It rejected the self event and a second duplicate, credited
one duplicate to its sibling and accepted a hidden parent as public slot0.
The focused suite distinguishes each result using genuine native events,
including exact Unicode source byte ranges and the parent rejection.

.2.16.4 retains the same immutable association used by static selector
relations. The observed selection now uses the right public slot and verifies
the selecting edge. At the baseline six assertions fail and 25 controls pass.
The repair passes 47 new and 699 existing focused assertions, including the
frozen twentieth response. The neutral oracle and the book example pass.
Generated/emitted and broader route proof stays under .2.16.2.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no -e 'using LinkedSpecJulia, JSON3, Test; const REPO_ROOT=pwd(); for test in ("semantic_index_static_graph_test", "semantic_index_query_kernel_test", "semantic_index_runtime_observation_test", "semantic_index_runtime_projection_test"); include("julia/test/$test.jl"); end'
```

### December 7 observed slot shape repair

.2.16.5 owns a value-shape error for two edges from the same rule into the
same slot. Run `Top::` with `/x/ -> Child[0] { return("one") }` and
`/y/ -> Child[0] { return(7) }`, and use `/c/` in Child. Native execution
on x returns a string and on y returns 7. Both slot events are equal.
Both observed slot records report string. Swapping the actions makes
both reported number at `84f4f5343`. A control with numeric returns 7 and 9
reports number in both cases. The event identifies the executing rule, target
rule and compiled slot. The projector previously kept the first edge with
that identity. It now applies the existing common-shape helper to every
compatible edge. Identical full descriptors retain their shape. Conflicting
descriptors yield unknown. Evidence keeps the exact structural slot and source.

The observation replay above reports eight failures and 72 controls at
`84f4f5343`. The repaired path passes all 80 new assertions and 746 directly
related assertions. It exercises scalar and nested array shapes, source
preservation and the frozen twentieth response. No broader carrier admission
is implied.

### December 7 whole-rule action shape repair

.2.16.6 owns action-derived rule shapes. Run Top with `/x/ -> Child[0] { return("one") }`
and `/y/ -> Child[1] { return(7) }`; put `/c/` and `/d/` on separate lines
in Child. Input y returns 7 and its selected slot event reports number.
At `d428b3d73`, the static rule, execution result shape and final rule event
said string, as on x. Distinct slots rule out the shared-target cause.
`_semantic_static_rule_value_shape` now applies the common-shape helper
to all action branches. Static and observed shapes agree. Conflicting or
unknown branches give unknown. For explicit OR repetition, the array remains
and its element shape becomes unknown when branches differ.

The observation replay above reports 18 failures and 55 controls at
`d428b3d73`. The repaired path passes 73 new and 2,120 existing focused
assertions. It preserves homogeneous alternatives, the frozen responses,
and an E block overriding the result of explicit OR repetition. The
neutral oracle and book example pass.

### December 7 observed lifecycle shape repair

.2.16.7 owns the observed lifecycle error. The canonical
`capability_conformance/semantic_introspection/graph.spec` returns the scalar
`"first"` on native inputs a and aa. Before the repair, its final event reported
the default array-of-string from the static rule. ADR 0049 distinguishes the
rule's default shape from an execution's result shape. The static graph
validly describes the declared E default. Matching non-repeating actions can
return earlier. Their possible shapes now participate in the observed result.

`I { return(true) }` can exit before a selection and
`LE { return(true) }` before repetition collection. Blind actions may also
preempt E without producing a slot event. The observation projector checks
possible early actions and lifecycle shapes against the rule's default.
Disagreement yields unknown in the execution and final event. The v1 event
does not identify the terminal statement. An agreeing shape remains visible,
including an E override after successful explicit repetition.

The independent four baseline failures cover matching graph events and early
I/LE exits. The 48 new assertions and 1,953 existing focused Julia assertions
pass. The static fixture and twenty neutral query digests stay exact. The book
example runs with a numeric action and an array-shaped default.

### Remaining counterpart projection and native AND miss defects

.2.16.8 owns counterpart projection. On the exact graph and input a, reference
Perl, PUC Lua 5.4.8 and LuaJIT all return `"first"` and publish an observed
array. With `Top::|`, action edges `/x/ -> Child[0] { return("one") }` and
`/y/ -> Child[1] { return(7) }`, and Child's separate `/x/` and `/y/` slots,
Perl and PUC Lua return 7 on y and publish string. Their active projections
copy the static default or first known action shape. Rust/Dart source uses
the equivalent static inference. Their normal-route recurrence remains part
of .2.16.8, with both Lua hosts covered by the final proof.

.2.16.9 owns the native miss. On the graph and input z, Perl returns null,
and Julia at `a5ec72a8c` and both Lua hosts at `14f1a9de7` return
`["done"]`. Perl's
`_emit_and_acode_seq_handler` exits through LX or `return undef` when a required
match fails. Julia's `_execute_runtime_regex_rule!` and Lua's interpreter
run E after the unsuccessful LX path falls through. Audit the direct AND
family and other admitted hosts before changing native results. The mdBook's
lifecycle section identifies LX as the local failure hook. The static default
fixture is independent of this runtime repair.

### December 7 Julia AND action miss repair

.2.16.9.1 ends a non-repeating AND action miss after the native LX path.
An explicit hook return still wins. A first required-slot miss keeps cursor0.
With `/x/ -> Top[0] { set(flag, true) }` before
`/y/ -> Top[1] { return("action") }`, input x leaves cursor1 and returns
null, as in Perl. The baseline returned E's value and marked both cases
as matched. Generated-v2 shares the corrected runtime path. The graph on
z now returns null through native Julia. The ordinary action and explicit
OR repetition E controls still pass.

The focused rule-local execution suite observes 12 failures and 18 controls,
then passes all 30 new and 129 existing cursor/slot assertions. Its
same-volume driver runs the mdBook example.

The neutral cursor checker initially rejected the unowned test
`julia/test/selected_slot_mode_test.jl`, already tracked at `0464344d4`
with direct `parse_mode` cases. This leaf restores the existing Julia
migration inventory so the cursor checker can verify the repair.

### December 7 Lua AND action miss repair and peer census

.2.16.9.2 ports the same required-slot miss to the shared Lua interpreter.
It checks the failed attempt before folding in earlier accepted state,
runs LX and returns null if the hook falls through. Each ABI observes
12 failures at `14f1a9de7` and then passes 138 focused assertions with
native and generated execution. Both also return null on the graph miss.

### December 7 Dart AND action miss repair

.2.16.9.5 replays the ordinary primary command at `e9fadb8db`. It returns
`["done"]` on the graph miss and `"exit"` for input z in `Top::AND` with
`/x/ -> Top[0] { return("action") }` and `E { return("exit") }`.
`LinkedSpecRuntimeEngine._executeRegexRule` ran E after falling through LX.
It now ends the miss after LX for a non-repeating AND action rule. An
explicit LX return keeps its value. A first miss stays at cursor 0, and a
later miss retains the consumed prefix with cursor 1. Generated-v2 invokes
the same corrected branch. The primary CLI returns null on both specimens.

The focused suite observes six failures and eleven checks passing at the
preimage. After repair, fifty tests pass, including twelve new cases and
the existing repetition and minimum-miss suites. The book example returns
null on x and `"action"` on xy through the primary command.

```bash
cd dart
bash ../tools/run_dart_project_data.sh test test/rule_local_cursor_execution_test.dart test/minimum_miss_routes_test.dart test/repeated_and_group_results_test.dart
```

### December 7 Rust AND action miss repair

.2.16.9.6 confirms the primary Rust command at `cfc9855dc` returns null for
the ordered graph miss and `"exit"` for the single-slot specimen above.
The guard after LX in both Rust action executors previously covered
incomplete ordered steps. The ordinary local single-slot action uses one
catalog step without an action index, so the sequence guard did not apply.
The same guard now treats that action match as required. The native and
generated traces retain LX at cursor 0 on the single miss and cursor 1 on
the ordered miss. Explicit LX and action returns and repetition E retain
their results. The freshly built primary command returns null on both
misses and runs the book example.

Both single-slot cases return `"exit"` on all three checked routes at the
preimage. The required-slot suite has two failures and seven passing tests
after reconciling its zero-minimum oracle. `Top:AND{,3}` and `Top::AND{,3}`
on `prefix x` return `[]` because zero groups satisfy the bound. The older
cursor suite expected null for every anchored miss. The book's rule-modes
example and the Dart, Julia and Lua peer suites already record the correct
zero-minimum result. The ordinary minimum-miss tests check that unsatisfied
positive bounds still fail independently.

```bash
bash tools/run_cargo_local.sh test --locked --offline --jobs 2 --manifest-path rust/Cargo.toml -p linkedspec-runtime --test rule_local_cursor_execution --test minimum_miss_routes
```

### Separate AND completion and Perl LX findings

.2.16.9.3 repairs Julia's regex-only AND miss. At `078e77022`, `Top::AND`
with `/x/` and `E { return("exit") }` returns `"exit"` on z. Add `/y/`
after `/x/` and input x consumes the first slot and returns `"exit"`.
Perl returns null at respectively 0 and 1. Julia's structural matcher
already reports the failed attempt. Its native/generated caller now
returns from LX before E on an incomplete regex-only rule. The tests
retain a whole-rule LX return before the regexes,
the completed match's E value, and E on a coordinator with no required slots.
The focused suite observes 12 failures and 152 passing assertions at the
preimage and passes all 164 assertions after repair.

.2.16.9.7 confirms the same two misses in Dart at `efa61521f`. Six focused
tests fail in native and generated execution. The Dart interpreter now
keeps the existing local exit for AND rules with required structural
regexes. A failed second slot retains cursor 1. Explicit LX, E after
completion, coordinator E and minimum misses pass. All 41 focused tests
pass, and the primary command runs both outcomes of the book example.

.2.16.9.8 confirms the two Lua regex-only misses at `9d6a307a4`.
PUC Lua and LuaJIT each return `"exit"` at the preimage. After LX the
shared interpreter now returns the local miss on a failed required regex.
Both hosts record 12 failures and 156 passing assertions at the preimage,
then pass all 168 through native and generated execution. They run the
book example with null on x and `"exit"` on xy.

.2.16.9.9 confirms the Rust single regex-only miss at `d7d68b988`.
The ordered miss already returns null, but the single slot reaches E.
Both native and generated executors now compare against the compiled AND
step count. A single required slot is incomplete at zero matches, and a
coordinator with no required steps still reaches E. Two tests reproduce
the failure across three routes at the preimage. Ordered, explicit LX,
completed and coordinator controls pass before and after the repair.

For completed paths, `Top::AND` with `/x/ -> Top[0] { set(flag, true) }`
and `E { return("exit") }` returns `[]` in Perl and `"exit"` in Rust, Dart,
Julia and both Lua hosts on x. The emitted Perl action handler omits E and
returns its empty collection. With only `/x/` and `E` after it, Perl emits
the hook inside the per-regex collection body and returns `["exit"]` on x.
Move E before the regex and the same Perl shape yields 0 without consuming.
ADR 0020 and `SESSION-STARTUP-READING.27.1` govern reconciliation of
placement and completed values.

The same Perl placement exposes the result-slot fault already scheduled in
`SESSION-STARTUP-READING.14.2`. Build `Top::AND` with `/x/`, then
`LX { return("local-miss") }` and `E { return("exit") }`. Input z returns
null, and input x assigns `"local-miss"` to `$Top` inside the generated
post-match I body. Build a second parser in the same process, replacing
the LX body with `set(flag, true)`. Its generated post-match body still
pushes `$Top` into `@Top_collect` without declaring or initializing the
scalar. The second parser returns `["local-miss"]` on x. Moving LX before
the regexes runs the actual failure hook, as the ordered specimen with
`LX { return("local-miss") }` before `/x/` and `/y/` proves on input x.
See [[perl-and-icode-literal-and-state-corruption]] and
[[perl-lifecycle-final-value-e-drift]].

`SESSION-STARTUP-READING.27.2.8` routes non-repeating Perl AND `E` to rule
finalization. The stale-value reproduction above remains relevant to the
per-regex `I` storage repair under `.14.2`.

.2.16.9.4 repairs the Perl diagnostic. At `04846e7e6`, the single action
miss on z and the ordered second-slot miss on x each run a non-returning
LX. The live parser returns null and records `ordered_regex_slot_identity_lost`.
The independently loaded emitted parser rejects the same input. A
`print("miss-hook")` in LX emits its event once before the erroneous
check. Both AND action emitters now append the default miss return after
the hook. Required-slot validation still applies to recognized matches.
The control with an explicit LX return retains its value, and ordered
matches, minimum failures and completed repetition groups retain theirs.

.2.16.10 repairs a separate Perl omission. With `Top::AND{1,2}`,
`LX { print("miss-hook") }` before `/x/ -> Top[0] { set(flag, true) }` and
`/y/ -> Top[1] { return("action") }`, x returns null at cursor 1 and xyx
returns `["action"]` at cursor 3. Both previously omitted the message.
`_build_rep_and_acode_variant` now passes `lxcode` to the outer repetition.
The ordered worker reports a miss to that repetition. Below minimum, `LX`
can return the rule's value or fall through to a null result. On satisfied
exhaustion, `EX` can return early. Otherwise `LX` runs before `E`, matching
the tested Dart and Julia phase order. Maximum and zero-maximum completion
both reach `E` directly. Native and emitted executions keep the cursor and
completed-group values when `LX` falls through.

```bash
bash tools/project_data_run.sh env PERL5LIB= prove -Iperl t/sparse_and_action_slots_perl_regression.t t/trace_generated_nonrep_dispatch.t t/duplicate_regex_slot_identity_perl_contract.t t/repeated_and_falsey_group.t
```

## December 9 indexed repeated child entry

`JULIA-STARTUP-READING.2.16.11.3.1` repairs the first Julia repeated child
match. On `bb`, an explicit `return(call(Child))` previously returned null
after only the caller's slot event at cursor 1. The repeated matcher omitted
the incoming index, including when it selected a gap candidate. It now
uses the positive index for the first attempt and resumes normal choices.
The immutable semantic projection derives structural slot eligibility from
compiled entry targets and local choice catalogues, and rejects slot events
at a zero maximum. Reverify with the Julia runtime observation, projection and
gap contract consumers.

## Conditional entry explanations at the reading checkpoint

All three entry controls retain selected entry Top and compile/execute normally.
A two-rule source with no functions exposes an entry decision and two explanation
steps; `explain(spec:0)` returns three records and two relations. A single-rule
source or the same two-rule source prefixed by an unused function has no entry
decision and returns `semantic_query_invalid`, reason `not_explainable`.

The explicit condition at StaticProjection399 requires an empty function list
and more than one compiled rule before calling the entry-explanation builder.
This is separate from the opposite function-empty call-projection guard under
startup `.22`. Repair `.2.17.1` owns a frozen-model/hash impact audit and exact
supported-entry expectations before implementation; `.2.17.2` owns carrier/public
proof. Intake does not silently expand the neutral model or change fixture hashes.

### November 30 repair

Julia `.2.17.1` projects the existing entry decision and steps for every chosen
entry. The new public regression observes seven omitted success shapes at both
source ceilings before the fix. The list query retains the selected label and
basis in every case. After the fix, the typed and neutral explain requests
agree on the decision, ordered steps, header span and redactions. Unknown
selectors retain their failed outcome.

The full call, runtime-static and both privacy fixture comparisons adapt the
authored graph entry example and use neutral kind ranks. All twenty frozen
responses stay exact. Independent transport and carrier proof remains
`.2.17.2`-owned, and Lua `.2.19.4.5` owns shared admission.

## Positive failure controls and proof limits

The bare missing-rule source preserves native `bare_edge_target_undefined` and
projects the intentional `unknown_rule_reference`, exact Missing source and a
truthful dependency explanation. An existing Child referenced at slot9 preserves
`regex_slot_index_out_of_range` / `resolve_selector` in both native and projected
diagnostics, with exact `/x/ -> Child[9]` source and no fabricated decision or
explanation. Selector validation catches this case before the static normalization
branch; it does not reproduce the distinct Perl failure evidence under startup `.23`.

The seven cases contain three limitation cases and four comparison controls.
Fresh eleven-suite semantic composition passes1,286 assertions, including runtime
capture66 and immutable observation projection157; the prior nine suites contribute
1,063. Neutral semantic validation stays six fixture groups, twenty queries and128
mutations at rollout9/0/admission6/0. At that checkpoint both repairs, shared
budget `.82`, source correlation `.2.15` and prior owners remained open. No new emitted,
reconstructed, MCP or other-backend result is claimed.

## Exact managed controls at the September checkpoint

The assertions below are the original reading evidence. Replay them against
the checkpoint library identified above. The repaired behavior uses the
December 7 focused command.

```bash
bash tools/run_julia_project_data.sh --project=julia --startup-file=no --history-file=no - <<'JL'
using LinkedSpecJulia, JSON3, Test
request=Dict{String,Any}("contract"=>"linkedspec-semantic-query-v1","operation"=>"list","subjects"=>Any[],"record_kinds"=>Any[],"relation_kinds"=>Any[],"direction"=>"outgoing","page"=>Dict("after_id"=>nothing,"limit"=>100),"budget"=>Dict("max_records"=>1000,"max_relations"=>2000,"max_depth"=>4),"source"=>Dict("detail"=>"text","include_content_digest"=>false))
cases=[("mixed_parent_first","Top::\n /a/ -> Child { return(match_text()) }\n /b/\nChild::\n /a/\n"),("mixed_slot_first","Top::\n /b/\n /a/ -> Child { return(match_text()) }\nChild::\n /a/\n"),("missing","Top:\n Missing\n"),("slot_range","Top::\n /x/ -> Child[9]\nChild::\n /y/\n"),("single_entry","Top::\n /x/\n"),("multi_entry","Top::\n /x/\nOther::\n /y/\n"),("function_entry","fn unused(value) { return(value) }\n\nTop::\n /x/\nOther::\n /y/\n")]
attempt(f)=try f() catch e;e end
@testset "Julia .1.28 static projection controls" begin
 for (name,source) in cases
  compiled=attempt(()->compile_spec(parse_spec_with_staged_user_function_definitions(source)))
  index=attempt(()->semantic_index(source;logical_name="julia128.spec",source_detail_ceiling=SemanticSourceTextDetail))
  if name in ("missing","slot_range")
   @test compiled isa SpecValidationException
   @test index isa SemanticIndex
   native=to_json(compilation_diagnostic(index))
   response=to_json(semantic_query_neutral(index,request))
   @test response["ok"] && response["snapshot"]["state"]=="failed_compilation"
   diagnostic=only(r for r in response["records"] if r["kind"]=="diagnostic")
   if name=="missing"
    @test native["code"]=="bare_edge_target_undefined"
    @test diagnostic["facts"]["code"]=="unknown_rule_reference"
    @test diagnostic["source"]["excerpt"]=="Missing"
    @test only(r for r in response["records"] if r["kind"]=="explanation_step")["facts"]["rule_code"]=="dependency_target_missing"
   else
    @test native["code"]==diagnostic["facts"]["code"]=="regex_slot_index_out_of_range"
    @test native["stage"]==diagnostic["facts"]["stage"]=="resolve_selector"
    @test diagnostic["source"]["excerpt"]=="/x/ -> Child[9]"
    @test !any(r["kind"] in ["decision","explanation_step"] for r in response["records"])
   end
   println(name,": distinct native/projected diagnostic and exact authored source")
   continue
  end
  @test compiled isa CompiledSpec
  @test runtime_execute(LinkedSpecRuntimeEngine(compiled),startswith(name,"mixed_") ? "a" : "x").value==(startswith(name,"mixed_") ? "a" : nothing)
  if startswith(name,"mixed_")
   @test compiled.rules_by_label["Top"].regex_patterns==(name=="mixed_parent_first" ? ["a","b"] : ["b","a"])
  end
  if name=="mixed_parent_first"
   @test index isa SemanticIndexError
   @test index.code=="semantic_static_correlation_failed"
   @test index.message=="Authored and compiled regex-slot identities differ"
   @test to_json(index)["fields"]==Dict("identity"=>"Top","slot"=>0)
   println(name,": compiled regexes [a,b], runtime a; semantic construction rejects filtered slot b against a")
   continue
  end
  @test index isa SemanticIndex
  @test entry_selection(index).label=="Top"
  @test compilation_diagnostic(index)===nothing
  response=to_json(semantic_query_neutral(index,request))
  @test response["ok"] && response["snapshot"]["state"]=="compiled" && !response["snapshot"]["has_execution"]
  @test isempty(response["diagnostics"])
  decision=[r for r in response["records"] if r["kind"]=="decision" && r["facts"]["decision_kind"]=="entry_selection"]
  expected=name in ("mixed_slot_first","multi_entry")
  @test length(decision)==(expected ? 1 : 0)
  explain=deepcopy(request);explain["operation"]="explain";explain["subjects"]=Any["spec:0"]
  explanation=to_json(semantic_query_neutral(index,explain))
  @test explanation["ok"]==expected
  if expected
   @test length(explanation["records"])==3 && length(explanation["relations"])==2
   @test isempty(explanation["diagnostics"])
  else
   @test isempty(explanation["records"]) && isempty(explanation["relations"])
   @test explanation["diagnostics"][1]["fields"]["reason"]=="not_explainable"
  end
  if name=="mixed_slot_first"
   slot=only(r for r in response["records"] if r["id"]=="regex:rule:Top:0")
   @test slot["facts"]["pattern"]=="b" && slot["source"]["excerpt"]=="/b/"
  end
  println(name,": entry Top retained; entry explanation ",expected ? "available" : "absent/not_explainable")
 end
end
JL
```

The full September companion test commands remain in `git show d3b25da504ee:docs/knowledge/julia-semantic-static-correlation-gaps.md`
under this heading, following the original reading controls.
