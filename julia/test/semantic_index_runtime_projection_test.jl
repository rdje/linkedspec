# FUTURE-PARITY-BACKLOG.10.6.6.2 — immutable observed runtime projection.

const JULIA_RUNTIME_PROJECTION_RESPONSE_DIGEST =
    "36897041c6f71b95b577ce7b38f42d3649c6adffc6c37c069944a90f6eb65887"

function _julia_runtime_projection_source()
    return read(
        joinpath(
            REPO_ROOT,
            "capability_conformance",
            "semantic_introspection",
            "runtime.spec",
        ),
        String,
    )
end

function _julia_runtime_projection_base()
    return semantic_index(
        _julia_runtime_projection_source();
        logical_name = "runtime.spec",
        source_detail_ceiling = SemanticSourceTextDetail,
    )
end

function _julia_runtime_projection_capture()
    compiled = _julia_runtime_observation_compile(
        _julia_runtime_projection_source(),
    )
    return last(_julia_runtime_observation_capture() do sink
        runtime_parse(
            LinkedSpecRuntimeEngine(compiled),
            JULIA_RUNTIME_OBSERVATION_INPUT;
            semantic_observation_sink = sink,
        )
    end)
end

function _julia_runtime_projection_slot(;
    contract_id = RUNTIME_SEMANTIC_OBSERVATION_CONTRACT,
    rule_label = "Top",
    target_rule = "Top",
    regex_index = 0,
    position = 1,
    input_identity = nothing,
    status = nothing,
)
    return RuntimeSemanticObservationEvent(
        contract_id = contract_id,
        event_kind = RuntimeSemanticRegexSlotSelected,
        rule_label = rule_label,
        target_rule = target_rule,
        regex_index = regex_index,
        position = position,
        input_identity = input_identity,
        status = status,
    )
end

function _julia_runtime_projection_result(;
    contract_id = RUNTIME_SEMANTIC_OBSERVATION_CONTRACT,
    rule_label = "Top",
    target_rule = nothing,
    regex_index = nothing,
    position = 2,
    input_identity = JULIA_RUNTIME_OBSERVATION_INPUT_IDENTITY,
    status = "succeeded",
)
    return RuntimeSemanticObservationEvent(
        contract_id = contract_id,
        event_kind = RuntimeSemanticRuleResult,
        rule_label = rule_label,
        target_rule = target_rule,
        regex_index = regex_index,
        position = position,
        input_identity = input_identity,
        status = status,
    )
end

function _julia_runtime_projection_events()
    return RuntimeSemanticObservationEvent[
        _julia_runtime_projection_slot(),
        _julia_runtime_projection_slot(regex_index = 1, position = 2),
        _julia_runtime_projection_result(),
    ]
end

function _julia_runtime_projection_error(index, observation)
    return try
        with_execution_observation(index, observation)
        nothing
    catch error
        error
    end
end

@testset "Julia immutable semantic runtime observation projection" begin
    @testset "derived snapshot matches the twentieth typed and neutral digest" begin
        base = _julia_runtime_projection_base()
        events = _julia_runtime_projection_capture()
        query_case = _semantic_query_kernel_case("runtime_events")
        request = _semantic_query_kernel_request(query_case["request"])
        raw_request = deepcopy(query_case["request"])

        @test events == _julia_runtime_projection_events()
        @test !semantic_snapshot(base).has_execution
        @test isempty(semantic_query(base, request).records)
        derived = with_execution_observation(base, events)
        @test semantic_snapshot(derived).has_execution
        @test occursin("has_execution=true", sprint(show, derived))
        typed = semantic_query(derived, request)
        neutral = semantic_query_neutral(derived, raw_request)

        @test typed == neutral
        @test [record.id for record in typed.records] == [
            "execution:0",
            "event:execution:0:0",
            "event:execution:0:1",
            "event:execution:0:2",
        ]
        @test _semantic_query_kernel_digest(typed) ==
              JULIA_RUNTIME_PROJECTION_RESPONSE_DIGEST
        @test _semantic_query_kernel_digest(typed) ==
              query_case["expected"]["response_sha256"]

        relation_request = SemanticQuery(
            SemanticQueryRelationsOperation;
            subjects = ("execution:0",),
            relation_kinds = ("observed_as",),
            source = SemanticQuerySource(detail = SemanticSourceIdentityDetail),
        )
        relations = semantic_query(derived, relation_request)
        @test [relation.id for relation in relations.relations] == [
            "relation:observed_as:execution:0:event:execution:0:0:0",
            "relation:observed_as:execution:0:event:execution:0:1:1",
            "relation:observed_as:execution:0:event:execution:0:2:2",
        ]
        @test [collect(relation.evidence_ids) for relation in relations.relations] == [
            ["regex:rule:Top:0"],
            ["regex:rule:Top:1"],
            ["rule:Top"],
        ]

        events[1] = _julia_runtime_projection_slot(position = 999)
        detached = to_json(typed)
        detached["records"][1]["facts"]["status"] = "mutated"
        @test _semantic_query_kernel_digest(semantic_query(derived, request)) ==
              JULIA_RUNTIME_PROJECTION_RESPONSE_DIGEST
        @test !semantic_snapshot(base).has_execution
        @test isempty(semantic_query(base, request).records)
    end

    @testset "Observed compiled indices resolve to exact mixed structural sources" begin
        self = "Top::\n /a/ -> Child { return(match_text()) }\n" *
               " /b/ -> Top[1] { return(match_text()) }\nChild::\n /a/\n"
        cross = "Top::\n /x/ -> Töp[1] { return(match_text()) }\n" *
                " /y/ -> Töp[2] { return(match_text()) }\n /z/ -> Töp[0] { return(match_text()) }\n" *
                "Töp::\n /a/ -> Child { return(match_text()) }\n first = /é/\n second = /é/\nChild::\n /a/\n"
        request = SemanticQuery(
            SemanticQueryRelationsOperation;
            subjects = ("execution:0",),
            relation_kinds = ("observed_as",),
            source = SemanticQuerySource(detail = SemanticSourceTextDetail),
        )
        for (source, input, target, compiled_slot, public_slot, excerpt) in (
            (self, "b", "Top", 1, "regex:rule:Top:0", "/b/ -> Top[1] { return(match_text()) }"),
            (cross, "x", "Töp", 1, "regex:rule:T%C3%B6p:0", "first = /é/"),
            (cross, "y", "Töp", 2, "regex:rule:T%C3%B6p:1", "second = /é/"),
            (cross, "z", "Töp", 0, nothing, nothing),
        )
            @testset "Input $input, $target slot $compiled_slot" begin
                base = semantic_index(source; logical_name = "observed-mixed.spec",
                                      source_detail_ceiling = SemanticSourceTextDetail)
                compiled = _julia_runtime_observation_compile(source)
                run, events = _julia_runtime_observation_capture() do sink
                    runtime_execute(LinkedSpecRuntimeEngine(compiled), input;
                                    semantic_observation_sink = sink)
                end
                @test run.value == input
                @test length(events) == 2
                @test events[1].event_kind == RuntimeSemanticRegexSlotSelected
                @test (events[1].rule_label, events[1].target_rule, events[1].regex_index) ==
                      ("Top", target, compiled_slot)
                derived = try
                    with_execution_observation(base, events)
                catch error
                    error
                end
                @test !semantic_snapshot(base).has_execution
                if public_slot === nothing
                    @test derived isa SemanticIndexError
                    if derived isa SemanticIndexError
                        @test derived.code == "semantic_index_invalid_observation"
                        @test occursin("Observed regex slot 'Töp[0]' does not exist", derived.message)
                    end
                else
                    @test derived isa SemanticIndex
                    if derived isa SemanticIndex
                        @test semantic_snapshot(derived).has_execution
                        response = semantic_query(derived, request)
                        @test response == semantic_query_neutral(derived, to_json(request))
                        @test length(response.relations) == 2
                        first_event, final_event = response.relations
                        @test first_event.evidence_ids == (public_slot,)
                        @test final_event.evidence_ids == ("rule:Top",)
                        @test first_event.source.excerpt == excerpt
                        authored = findfirst(excerpt, source)
                        @test (first_event.source.span.start_byte, first_event.source.span.end_byte) ==
                              (first(authored) - 1, last(authored))
                    end
                end
            end
        end
    end

    @testset "Observed shapes require agreement between indistinguishable edges" begin
        events_request = SemanticQuery(SemanticQueryListOperation; record_kinds = ("event",))
        relations_request = SemanticQuery(
            SemanticQueryRelationsOperation;
            subjects = ("execution:0",),
            relation_kinds = ("observed_as",),
            source = SemanticQuerySource(detail = SemanticSourceTextDetail),
        )
        for (label, left, right, expected_values, kind, element_kind) in (
            ("string first", "\"one\"", "7", ("one", 7), "unknown", nothing),
            ("number first", "7", "\"one\"", (7, "one"), "unknown", nothing),
            ("both numbers", "7", "9", (7, 9), "number", nothing),
            ("different array elements", "[1]", "[\"one\"]", ([1], ["one"]), "unknown", nothing),
            ("same array elements", "[1]", "[2]", ([1], [2]), "array", "number"),
        )
            @testset "$label" begin
                source = "Top::\n /x/ -> Child[0] { return($left) }\n" *
                         " /y/ -> Child[0] { return($right) }\nChild::\n /c/\n"
                base = semantic_index(source; logical_name = "shared-target.spec",
                                      source_detail_ceiling = SemanticSourceTextDetail)
                compiled = _julia_runtime_observation_compile(source)
                slots = RuntimeSemanticObservationEvent[]
                for (input, expected_value) in zip(("x", "y"), expected_values)
                    run, events = _julia_runtime_observation_capture() do sink
                        runtime_execute(LinkedSpecRuntimeEngine(compiled), input;
                                        semantic_observation_sink = sink)
                    end
                    @test run.value == expected_value
                    @test length(events) == 2
                    push!(slots, events[1])
                    observed = with_execution_observation(base, events)
                    response = to_json(semantic_query(observed, events_request))
                    slot_event = first(response["records"])
                    @test slot_event["facts"]["event_kind"] == "regex_slot_selected"
                    shape = slot_event["facts"]["value_shape"]
                    @test shape["kind"] == kind
                    element = shape["element"]
                    @test (element === nothing ? nothing : element["kind"]) == element_kind
                    evidence = first(semantic_query(observed, relations_request).relations)
                    @test evidence.evidence_ids == ("regex:rule:Child:0",)
                    @test evidence.source.excerpt == "/c/"
                end
                @test slots[1] == slots[2]
                @test !semantic_snapshot(base).has_execution
            end
        end
    end

    @testset "Whole-rule shape reflects all action branches" begin
        rule_request = SemanticQuery(SemanticQueryGetOperation; subjects = ("rule:Top",))
        observed_request = SemanticQuery(
            SemanticQueryListOperation;
            record_kinds = ("execution", "event"),
        )
        function shape_kind(shape)
            element = shape["element"]
            return (shape["kind"], element === nothing ? nothing : element["kind"])
        end
        for (label, mode, expressions, lifecycle, runs, expected_shape) in (
            ("default alternatives", "", ("\"one\"", "7"), "",
             (("x", "one"), ("y", 7)), ("unknown", nothing)),
            ("pipe alternatives", "|", ("7", "\"one\""), "",
             (("x", 7), ("y", "one")), ("unknown", nothing)),
            ("dynamic alternative", "|", ("match_text()", "7"), "",
             (("x", "x"), ("y", 7)), ("unknown", nothing)),
            ("agreeing pipe", "|", ("7", "9"), "",
             (("x", 7), ("y", 9)), ("number", nothing)),
            ("mixed explicit repetition", "OR{2}", ("\"one\"", "7"), "",
             (("xy", ["one", 7]),), ("array", "unknown")),
            ("agreeing explicit repetition", "OR{2}", ("7", "9"), "",
             (("xy", [7, 9]),), ("array", "number")),
            ("exit overrides explicit repetition", "OR{2}", ("\"one\"", "7"),
             " E { return(\"override\") }\n", (("xy", "override"),), ("string", nothing)),
        )
            @testset "$label" begin
                left, right = expressions
                source = "Top::$mode\n /x/ -> Child[0] { return($left) }\n" *
                         " /y/ -> Child[1] { return($right) }\n" * lifecycle * "Child::\n /c/\n /d/\n"
                base = semantic_index(source; logical_name = "action-rule-shape.spec",
                                      source_detail_ceiling = SemanticSourceNoneDetail)
                compiled = _julia_runtime_observation_compile(source)
                rule = only(to_json(semantic_query(base, rule_request))["records"])
                static_shape = rule["facts"]["value_shape"]
                @test shape_kind(static_shape) == expected_shape
                for (input, expected_result) in runs
                    run, events = _julia_runtime_observation_capture() do sink
                        runtime_execute(LinkedSpecRuntimeEngine(compiled), input;
                                        semantic_observation_sink = sink)
                    end
                    @test run.value == expected_result
                    @test last(events).event_kind == RuntimeSemanticRuleResult
                    observed = with_execution_observation(base, events)
                    typed = semantic_query(observed, observed_request)
                    @test typed == semantic_query_neutral(observed, to_json(observed_request))
                    records = to_json(typed)["records"]
                    @test shape_kind(first(records)["facts"]["result_shape"]) == expected_shape
                    @test shape_kind(last(records)["facts"]["value_shape"]) == expected_shape
                    @test !semantic_snapshot(base).has_execution
                end
            end
        end
    end

    @testset "Observed results respect possible whole-rule lifecycle exits" begin
        graph_source = read(joinpath(REPO_ROOT, "capability_conformance",
                                     "semantic_introspection", "graph.spec"), String)
        edges = " /x/ -> Child[0] { return(7) }\n /y/ -> Child[1] { return(9) }\n"
        child = "Child::\n /c/\n /d/\n"
        observed_request = SemanticQuery(
            SemanticQueryListOperation;
            record_kinds = ("execution", "event"),
        )
        rule_request = SemanticQuery(SemanticQueryGetOperation; subjects = ("rule:Top",))
        for (label, source, runs, default_kind) in (
            ("frozen graph", graph_source,
             (("a", "first", "unknown"), ("aa", "first", "unknown")), "array"),
            ("agreeing action and exit",
             "Top::|\n /x/ -> Child[0] { return(\"edge\") }\n E { return(\"exit\") }\n" * child,
             (("x", "edge", "string"),), "string"),
            ("initializer", "Top::|\n I { return(true) }\n" * edges * child,
             (("x", true, "unknown"),), "number"),
            ("loop-end", "Top::OR{2}\n LE { return(true) }\n" * edges * child,
             (("xy", true, "unknown"),), "array"),
            ("blind edge preempts exit", "Top::AND\n => Child { return(7) }\n E { return([7]) }\n" *
             "Child::\n I { return(true) }\n", (("x", 7, "unknown"),), "array"),
            ("exit after ordinary repetition", "Top::OR{2}\n" * edges * " E { return(true) }\n" * child,
             (("xy", true, "boolean"),), "boolean"),
        )
            @testset "$label" begin
                base = semantic_index(source; logical_name = "observed-exit.spec",
                                      source_detail_ceiling = SemanticSourceNoneDetail)
                compiled = _julia_runtime_observation_compile(source)
                static_shape = only(to_json(semantic_query(base, rule_request))["records"])["facts"]["value_shape"]
                @test static_shape["kind"] == default_kind
                for (input, expected_result, expected_kind) in runs
                    run, events = _julia_runtime_observation_capture() do sink
                        runtime_execute(LinkedSpecRuntimeEngine(compiled), input;
                                        semantic_observation_sink = sink)
                    end
                    @test run.value == expected_result
                    @test last(events).event_kind == RuntimeSemanticRuleResult
                    observed = with_execution_observation(base, events)
                    typed = semantic_query(observed, observed_request)
                    @test typed == semantic_query_neutral(observed, to_json(observed_request))
                    records = to_json(typed)["records"]
                    @test first(records)["facts"]["result_shape"]["kind"] == expected_kind
                    @test last(records)["facts"]["value_shape"] == first(records)["facts"]["result_shape"]
                    @test !semantic_snapshot(base).has_execution
                end
            end
        end
    end

    @testset "malformed foreign reordered and duplicate-final events reject" begin
        base = _julia_runtime_projection_base()
        valid = _julia_runtime_projection_events()
        cases = Any[
            ("not a vector", tuple(valid...)),
            ("non-event", Any[valid[1], "host", valid[3]]),
            ("empty", RuntimeSemanticObservationEvent[]),
            ("missing result", valid[1:2]),
            ("duplicate final", [valid..., valid[end]]),
            ("reordered final", [valid[1], valid[3], valid[2]]),
            (
                "foreign contract",
                [
                    _julia_runtime_projection_slot(contract_id = "future-contract"),
                    valid[2],
                    valid[3],
                ],
            ),
            (
                "missing rule label",
                [_julia_runtime_projection_slot(rule_label = ""), valid[2], valid[3]],
            ),
            (
                "missing slot target",
                [_julia_runtime_projection_slot(target_rule = nothing), valid[2], valid[3]],
            ),
            (
                "empty slot target",
                [_julia_runtime_projection_slot(target_rule = ""), valid[2], valid[3]],
            ),
            (
                "missing slot index",
                [_julia_runtime_projection_slot(regex_index = nothing), valid[2], valid[3]],
            ),
            (
                "negative slot index",
                [_julia_runtime_projection_slot(regex_index = -1), valid[2], valid[3]],
            ),
            (
                "negative slot position",
                [_julia_runtime_projection_slot(position = -1), valid[2], valid[3]],
            ),
            (
                "slot carries input identity",
                [
                    _julia_runtime_projection_slot(
                        input_identity = JULIA_RUNTIME_OBSERVATION_INPUT_IDENTITY,
                    ),
                    valid[2],
                    valid[3],
                ],
            ),
            (
                "slot carries result status",
                [_julia_runtime_projection_slot(status = "succeeded"), valid[2], valid[3]],
            ),
            (
                "result carries slot state",
                [
                    valid[1],
                    valid[2],
                    _julia_runtime_projection_result(
                        target_rule = "Top",
                        regex_index = 0,
                    ),
                ],
            ),
            (
                "foreign slot",
                [_julia_runtime_projection_slot(target_rule = "Missing"), valid[2], valid[3]],
            ),
            (
                "foreign result rule",
                [valid[1], valid[2], _julia_runtime_projection_result(rule_label = "Missing")],
            ),
            (
                "failed result",
                [valid[1], valid[2], _julia_runtime_projection_result(status = "failed")],
            ),
            (
                "missing result status",
                [valid[1], valid[2], _julia_runtime_projection_result(status = nothing)],
            ),
            (
                "negative result position",
                [valid[1], valid[2], _julia_runtime_projection_result(position = -1)],
            ),
            (
                "missing input identity",
                [valid[1], valid[2], _julia_runtime_projection_result(input_identity = nothing)],
            ),
            (
                "malformed input identity",
                [
                    valid[1],
                    valid[2],
                    _julia_runtime_projection_result(
                        input_identity = "input:sha256:xyz",
                    ),
                ],
            ),
            (
                "uppercase input identity",
                [
                    valid[1],
                    valid[2],
                    _julia_runtime_projection_result(
                        input_identity = string(
                            "input:sha256:",
                            uppercase(last(split(
                                JULIA_RUNTIME_OBSERVATION_INPUT_IDENTITY,
                                ':',
                            ))),
                        ),
                    ),
                ],
            ),
        ]
        @test length(cases) == 24
        for (label, observation) in cases
            captured = _julia_runtime_projection_error(base, observation)
            @test captured isa SemanticIndexError
            @test captured.stage == "execution_observation"
            @test captured.code == "semantic_index_invalid_observation"
            @test !isempty(captured.message)
            @test !isempty(label)
        end
    end

    @testset "selecting rule must own the selected slot relation" begin
        unrelated = semantic_index(
            """
Top::
 /a/ -> Top[0] { return("top") }

Other::
 /b/ -> Other[0] { return("other") }
""";
            logical_name = "unrelated.spec",
            source_detail_ceiling = SemanticSourceTextDetail,
        )
        events = RuntimeSemanticObservationEvent[
            _julia_runtime_projection_slot(rule_label = "Top", target_rule = "Other"),
            _julia_runtime_projection_result(rule_label = "Top"),
        ]
        captured = _julia_runtime_projection_error(unrelated, events)
        @test captured isa SemanticIndexError
        @test occursin(
            "does not select regex slot 'Other[0]'",
            captured.message,
        )
    end

    @testset "already observed and failed bases cannot derive again" begin
        valid = _julia_runtime_projection_events()
        derived = with_execution_observation(_julia_runtime_projection_base(), valid)
        repeated = _julia_runtime_projection_error(derived, valid)
        @test repeated isa SemanticIndexError
        @test repeated.stage == "execution_observation"
        @test repeated.code == "semantic_index_invalid_observation"

        failed = semantic_index(
            "Top:: Missing\n";
            logical_name = "failed.spec",
            source_detail_ceiling = SemanticSourceSpanDetail,
        )
        @test semantic_snapshot(failed).state == SemanticFailedCompilationSnapshotState
        failed_error = _julia_runtime_projection_error(failed, valid)
        @test failed_error isa SemanticIndexError
        @test failed_error.stage == "execution_observation"
        @test failed_error.code == "semantic_index_invalid_observation"
    end

    @testset "public derivation remains projection-only" begin
        @test :with_execution_observation in names(LinkedSpecJulia)
        implementation = read(
            joinpath(
                REPO_ROOT,
                "julia",
                "src",
                "semantic",
                "SemanticRuntimeProjection.jl",
            ),
            String,
        )
        for forbidden in (
            "parse_spec(",
            "validate_spec(",
            "compile_spec(",
            "runtime_parse(",
            "runtime_execute(",
            "LinkedSpecRuntimeEngine(",
            "LinkedSpecTraceEmitter(",
            "semantic_observation_sink",
            "SHA.sha256(",
            "ENV[",
            "read(",
            "open(",
        )
            @test !occursin(forbidden, implementation)
        end
    end
end
