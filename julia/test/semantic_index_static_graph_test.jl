const SEMANTIC_STATIC_MODEL = JSON3.read(
    read(
        joinpath(
            REPO_ROOT,
            "capability_conformance",
            "semantic_introspection_model.json",
        ),
        String,
    ),
    Dict{String,Any},
)

function _semantic_static_graph_index()
    return semantic_index(
        read(
            joinpath(
                REPO_ROOT,
                "capability_conformance",
                "semantic_introspection",
                "graph.spec",
            ),
            String,
        );
        logical_name = "graph.spec",
        source_detail_ceiling = SemanticSourceTextDetail,
    )
end

function _semantic_static_expected(snapshot_id::String)
    snapshot = only(
        candidate for candidate in SEMANTIC_STATIC_MODEL["snapshots"] if
        candidate["id"] == snapshot_id
    )
    result = JSON3.read(JSON3.write(snapshot), Dict{String,Any})
    delete!(result, "id")
    delete!(result, "fixture")
    return result
end

function _semantic_static_materialize_sources(projection::Dict{String,Any})
    result = JSON3.read(JSON3.write(projection), Dict{String,Any})
    source_refs = pop!(result, "source_refs")
    for group in ("records", "relations")
        for item in result[group]
            source = item["source"]
            if source isa AbstractString
                item["source"] = JSON3.read(
                    JSON3.write(source_refs[source]),
                    Dict{String,Any},
                )
            end
        end
    end
    return result
end

function _semantic_static_plain_and_host_free(value)
    forbidden_keys = Set([
        "source_text",
        "source_bytes",
        "ast",
        "action_ir",
        "descriptor",
        "compiled_regex",
        "executor",
        "trace",
        "diagnostic_sink",
        "runtime_observer",
    ])
    if value isa AbstractDict
        return all(key isa AbstractString && !(key in forbidden_keys) for key in keys(value)) &&
               all(_semantic_static_plain_and_host_free, values(value))
    elseif value isa AbstractVector
        return all(_semantic_static_plain_and_host_free, value)
    end
    return value === nothing || value isa AbstractString || value isa Number || value isa Bool
end

@testset "Semantic index private static graph projection" begin
    graph_index = _semantic_static_graph_index()
    projection = LinkedSpecJulia._semantic_static_projection_for_testing(graph_index)
    expected = _semantic_static_expected("graph")

    @test length(projection["records"]) == 16
    @test length(projection["relations"]) == 17
    @test length(projection["source_refs"]) == 9
    @test _semantic_static_materialize_sources(projection) ==
          _semantic_static_materialize_sources(expected)
    @test JSON3.read(JSON3.write(projection), Dict{String,Any}) == projection
    @test _semantic_static_plain_and_host_free(projection)

    snapshot = projection["snapshot"]
    @test snapshot == Dict{String,Any}(
        "id" => "snapshot:0",
        "state" => "compiled",
        "has_execution" => false,
        "source_detail_ceiling" => "text",
        "content_digest_available" => true,
    )

    records = projection["records"]
    @test [record["kind"] for record in records] == [
        "spec",
        "source",
        "rule",
        "rule",
        "regex_slot",
        "regex_slot",
        "edge",
        "edge",
        "lifecycle",
        "helper",
        "call",
        "call",
        "generated_artifact",
        "decision",
        "explanation_step",
        "explanation_step",
    ]
    @test records[1]["facts"]["definition_order"] == ["rule:Top", "rule:Child"]
    @test records[1]["facts"]["compiled_rule_order"] == ["rule:Top", "rule:Child"]
    @test records[1]["facts"]["entry_rule_id"] == "rule:Top"
    @test records[1]["facts"]["entry_selection_basis"] == "first_marker"

    top_rule = only(record for record in records if record["id"] == "rule:Top")
    child_rule = only(record for record in records if record["id"] == "rule:Child")
    @test top_rule["facts"]["family"] == "and"
    @test top_rule["facts"]["cursor_policy"] == "contiguous"
    @test top_rule["facts"]["is_repetition"] === false
    @test top_rule["facts"]["rep_min"] === nothing
    @test top_rule["facts"]["rep_max"] === nothing
    @test top_rule["facts"]["value_shape"]["kind"] == "array"
    @test top_rule["facts"]["value_shape"]["element"]["kind"] == "string"
    @test child_rule["facts"]["family"] == "or"
    @test child_rule["facts"]["cursor_policy"] == "seek"
    @test child_rule["facts"]["is_repetition"] === true
    @test child_rule["facts"]["rep_min"] == 1
    @test child_rule["facts"]["rep_max"] === nothing

    regex_slots = [record for record in records if record["kind"] == "regex_slot"]
    @test [record["id"] for record in regex_slots] == [
        "regex:rule:Child:0",
        "regex:rule:Child:1",
    ]
    @test [record["facts"]["pattern"] for record in regex_slots] == ["a", "a"]
    @test [record["facts"]["authored_index"] for record in regex_slots] == [0, 1]
    @test all(record["facts"]["combined_owner_ids"] == ["rule:Child"] for record in regex_slots)

    outcome = LinkedSpecJulia._semantic_compilation_outcome(graph_index)
    @test outcome.compiled.rules_by_label["Top"].regex_patterns == ["a", "a"]
    @test isempty(record for record in regex_slots if record["owner_id"] == "rule:Top")

    edges = [record for record in records if record["kind"] == "edge"]
    @test [record["id"] for record in edges] == ["edge:rule:Top:0", "edge:rule:Top:1"]
    @test all(record["facts"]["ownership"] == "action" for record in edges)
    @test all(record["facts"]["source_form"] == "indexed" for record in edges)
    @test all(record["facts"]["has_block"] === true for record in edges)
    @test all(record["facts"]["value_shape"]["kind"] == "string" for record in edges)

    sources = projection["source_refs"]
    @test sources["source_ref:edge:rule:Top:0"]["excerpt"] ==
          "/a/ -> Child[0] { return(\"first\") }"
    @test sources["source_ref:edge:rule:Top:0"]["span"] == Dict{String,Any}(
        "start_byte" => 10,
        "end_byte" => 45,
        "start_line" => 2,
        "start_column" => 2,
        "end_line" => 2,
        "end_column" => 37,
    )
    @test all(
        source["logical_name"] == "graph.spec" &&
        source["content_digest"] ==
            "sha256:28505ba8524900f55e11452988acc6b7d35dccbccc1c0cb6194c8cda80a0cbcf" &&
        isempty(source["provenance_ids"])
        for source in values(sources)
    )

    relations = projection["relations"]
    @test count(relation -> relation["kind"] == "declares", relations) == 2
    @test count(relation -> relation["kind"] == "contains", relations) == 6
    @test count(relation -> relation["kind"] == "dispatches_to", relations) == 2
    @test count(relation -> relation["kind"] == "selects_regex", relations) == 2
    @test count(relation -> relation["kind"] == "explained_by", relations) == 2
    @test all(isempty(relation["facts"]) for relation in relations)

    first_copy = LinkedSpecJulia._semantic_static_projection_for_testing(graph_index)
    first_copy["records"][1]["facts"]["definition_order"][1] = "rule:Injected"
    first_copy["source_refs"]["source_ref:rule:Top"]["logical_name"] = "/tmp/private.spec"
    second_copy = LinkedSpecJulia._semantic_static_projection_for_testing(graph_index)
    @test second_copy["records"][1]["facts"]["definition_order"] == [
        "rule:Top",
        "rule:Child",
    ]
    @test second_copy["source_refs"]["source_ref:rule:Top"]["logical_name"] ==
          "graph.spec"
    @test first_copy !== second_copy

    retained = getfield(graph_index, :_static_projection)
    @test retained isa LinkedSpecJulia._SemanticStaticProjection
    @test retained.records.values isa Tuple
    @test retained.source_refs.values isa Tuple
    @test_throws MethodError push!(retained.records.values, nothing)
    @test_throws MethodError push!(retained.source_refs.values, nothing)

    default_index = semantic_index(
        "Top::\n /x/\n";
        logical_name = "default.spec",
        source_detail_ceiling = SemanticSourceTextDetail,
    )
    default_projection = LinkedSpecJulia._semantic_static_projection_for_testing(default_index)
    default_rule = only(
        record for record in default_projection["records"] if record["kind"] == "rule"
    )
    @test default_rule["facts"]["is_repetition"] === false
    @test default_rule["facts"]["rep_min"] === nothing
    @test default_rule["facts"]["rep_max"] === nothing

    @test !isdefined(LinkedSpecJulia, :semantic_static_projection)
    @test !isdefined(LinkedSpecJulia, :semantic_records)
    @test !(:_semantic_static_projection_for_testing in names(LinkedSpecJulia))

    implementation = read(
        joinpath(@__DIR__, "..", "src", "semantic", "SemanticStaticProjection.jl"),
        String,
    )
    for forbidden in (
        "to_json(parsed)",
        "to_json(compiled)",
        "to_descriptor_json",
        "runtime_parse(",
        "runtime_execute(",
        "execute_generated_parser",
        "LinkedSpecTraceEmitter",
        "diagnostic_output_sink",
        "semantic_observation",
        "ENV[",
        "Dates.now",
        "rand(",
    )
        @test !occursin(forbidden, implementation)
    end
end

@testset "Mixed authored and compiled regex slots" begin
    parent = "/a/ -> Child { return(match_text()) }"
    second_parent = "/c/ -> OtherChild { return(match_text()) }"
    self_edge = "/b/ -> Top[1] { return(match_text()) }"
    children = "Child::\n /a/\nOtherChild::\n /c/\n"
    options = (; logical_name = "mixed-regex-slots.spec", source_detail_ceiling = SemanticSourceTextDetail)

    function query(index, operation; subjects = String[], record_kinds = String[], relation_kinds = String[])
        request = Dict{String,Any}(
            "contract" => "linkedspec-semantic-query-v1",
            "operation" => operation,
            "subjects" => subjects,
            "record_kinds" => record_kinds,
            "relation_kinds" => relation_kinds,
            "direction" => "outgoing",
            "page" => Dict("after_id" => nothing, "limit" => 100),
            "budget" => Dict("max_records" => 100, "max_relations" => 200, "max_depth" => 4),
            "source" => Dict("detail" => "text", "include_content_digest" => true),
        )
        return to_json(semantic_query_neutral(index, request))
    end

    function check_source(record, source, line, excerpt)
        lines = split(source, '\n')
        byte_start = sum(ncodeunits(part) + 1 for part in lines[1:(line - 1)]) + 1
        span = record["source"]["span"]
        @test record["source"]["excerpt"] == excerpt
        @test (span["start_byte"], span["end_byte"]) == (byte_start, byte_start + ncodeunits(excerpt))
        @test (span["start_line"], span["start_column"]) == (line, 2)
    end

    for (name, members, patterns, retained, input) in (
        ("parent first", [parent, "/b/"], ["a", "b"], [(1, "b")], "a"),
        ("slot first", ["/b/", parent], ["b", "a"], [(0, "b")], "a"),
        ("interleaved", ["first = /é/", parent, "second = /é/", second_parent, "/b/"],
         ["é", "a", "é", "c", "b"], [(0, "é"), (2, "é"), (4, "b")], "c"),
        ("multiple parents", [parent, second_parent, "/b/"],
         ["a", "c", "b"], [(2, "b")], "c"),
        ("self-indexed", [parent, self_edge], ["a", "b"], [(1, "b")], "b"),
    )
        @testset "$name" begin
            source = "Top::\n " * join(members, "\n ") * "\n" * children
            compiled = compile_spec(parse_spec_with_staged_user_function_definitions(source))
            top = compiled.rules_by_label["Top"]
            @test top.regex_patterns == patterns
            @test [slot.regex_index for slot in top.regex_slots] == collect(0:(length(patterns) - 1))
            @test runtime_execute(LinkedSpecRuntimeEngine(compiled), input).value == input
            index = try
                semantic_index(source; options...)
            catch error
                error
            end
            @test index isa SemanticIndex
            if index isa SemanticIndex
                listed = query(index, "list"; record_kinds = ["regex_slot"])
                @test listed["ok"]
                records = filter(record -> record["owner_id"] == "rule:Top", listed["records"])
                @test length(records) == length(retained)
                for (offset, (record, (compiled_index, pattern))) in enumerate(zip(records, retained))
                    @test record["id"] == "regex:rule:Top:$(offset - 1)"
                    @test record["order"] == record["facts"]["authored_index"] == offset - 1
                    @test record["facts"]["pattern"] == pattern
                    check_source(record, source, compiled_index + 2, members[compiled_index + 1])
                end
                if name == "self-indexed"
                    edge = top.action_edges[2]
                    @test (edge.regex_index, edge.child_regex_index) == (1, 1)
                    selected = query(index, "relations"; subjects = ["edge:rule:Top:1"],
                                     relation_kinds = ["dispatches_to", "selects_regex"])
                    @test [(item["kind"], item["to_id"]) for item in selected["relations"]] ==
                          [("selects_regex", "regex:rule:Top:0")]
                end
            end
        end
    end

    @testset "Same-line regexes retain occurrence-level source" begin
        for (name, source, patterns, expected) in (
            ("standalone", "Top::\n /b/ /c/\n", ["b", "c"],
             [(2, "/b/", 1, "b"), (2, "/c/", 1, "c")]),
            ("cross-rule parent", "Top::\n /b/ " * parent * "\n" * children, ["b", "a"],
             [(2, "/b/", 1, "b")]),
            ("named Unicode duplicates", "Top::\n first = /é/ /é/\n", ["é", "é"],
             [(2, "first = /é/", 1, "é"), (2, "/é/", 2, "é")]),
            ("inline header", "Top:: /b/ /c/\n", ["b", "c"],
             [(1, "/b/", 1, "b"), (1, "/c/", 1, "c")]),
            ("action string decoy", "Top::\n /b/ I { return(\"/c/\") } /c/\n", ["b", "c"],
             [(2, "/b/", 1, "b"), (2, "/c/", 2, "c")]),
            ("after multiline action", "Top::\n I {\n  return(\"/c/\")\n } /b/ /c/\n", ["b", "c"],
             [(4, "/b/", 1, "b"), (4, "/c/", 1, "c")]),
            ("CRLF", "Top::\r\n /b/ /c/\r\n", ["b", "c"],
             [(2, "/b/", 1, "b"), (2, "/c/", 1, "c")]),
            ("staged function", "fn unused(value) { return(\"é\") }\n\nTop:: /b/ /c/\n", ["b", "c"],
             [(3, "/b/", 1, "b"), (3, "/c/", 1, "c")]),
            ("self-indexed second regex", "Top::\n /b/ /b/ -> Top[1] { return(match_text()) }\n", ["b", "b"],
             [(2, "/b/", 1, "b"), (2, "/b/", 2, "b")]),
        )
            @testset "$name" begin
                compiled = compile_spec(parse_spec_with_staged_user_function_definitions(source))
                @test compiled.rules_by_label["Top"].regex_patterns == patterns
                index = semantic_index(source; options...)
                listed = query(index, "list"; record_kinds = ["regex_slot"])
                @test listed["ok"]
                records = filter(record -> record["owner_id"] == "rule:Top", listed["records"])
                @test length(records) == length(expected)
                lines = split(source, '\n')
                for (offset, (record, (line, excerpt, occurrence, pattern))) in enumerate(zip(records, expected))
                    @test record["id"] == "regex:rule:Top:$(offset - 1)"
                    @test record["facts"]["pattern"] == pattern
                    @test record["source"]["excerpt"] == excerpt
                    token = findall(excerpt, lines[line])[occurrence]
                    line_byte = sum((ncodeunits(part) + 1 for part in lines[1:(line - 1)]); init = 0)
                    span = record["source"]["span"]
                    @test (span["start_byte"], span["end_byte"]) ==
                          (line_byte + first(token) - 1, line_byte + last(token))
                    @test (span["start_line"], span["start_column"]) ==
                          (line, length(SubString(lines[line], 1, prevind(lines[line], first(token)))) + 1)
                end
                if name == "self-indexed second regex"
                    selection = query(index, "relations"; subjects = ["edge:rule:Top:0"],
                                      relation_kinds = ["selects_regex"])
                    @test [relation["to_id"] for relation in selection["relations"]] == ["regex:rule:Top:1"]
                end
            end
        end
    end

    @testset "Indexed selectors use the published duplicate occurrence" begin
        target = "Top::\n /a/ -> Child { return(match_text()) }\n first = /a/\n second = /a/\n" * children
        selector = "Selector::\n /x/ -> Top[1] { return(match_text()) }\n" *
                   " /y/ -> Top[2] { return(match_text()) }\n /z/ -> Top[0] { return(match_text()) }\n"
        for (source, first_slot_line) in ((target * selector, 3), (selector * target, 7))
            compiled = compile_spec(parse_spec_with_staged_user_function_definitions(source))
            @test [edge.child_regex_index for edge in compiled.rules_by_label["Selector"].action_edges] == [1, 2, 0]
            @test [runtime_execute(LinkedSpecRuntimeEngine(compiled), input; top_rule = "Selector").value
                   for input in ("x", "y", "z")] == ["x", "y", "z"]
            index = semantic_index(source; options...)
            for (offset, excerpt) in enumerate(("first = /a/", "second = /a/"))
                edge_id = "edge:rule:Selector:$(offset - 1)"
                expected = "regex:rule:Top:$(offset - 1)"
                selected = query(index, "relations"; subjects = [edge_id], relation_kinds = ["selects_regex"])
                @test selected["ok"]
                @test [item["to_id"] for item in selected["relations"]] == [expected]
                found = query(index, "get"; subjects = [expected])
                @test found["ok"]
                check_source(only(found["records"]), source, first_slot_line + offset - 1, excerpt)
            end
            hidden = query(index, "relations"; subjects = ["edge:rule:Selector:2"],
                           relation_kinds = ["dispatches_to", "selects_regex"])
            @test hidden["ok"]
            @test [(item["kind"], item["to_id"]) for item in hidden["relations"]] ==
                  [("dispatches_to", "rule:Top")]
        end
    end

    @testset "Authored selectors determine edge relations" begin
        targets = "Child:OR\n /x/\n second = /x/\nPeer:OR\n second = /x/\n /x/\n"
        for (name, member, selector, resolved_indices) in (
            ("omitted", "/x/ -> Child { return(match_text()) }", "unindexed", [0]),
            ("zero", "/x/ -> Child[0] { return(match_text()) }", "numeric", [0]),
            ("nonzero", "/x/ -> Child[1] { return(match_text()) }", "numeric", [1]),
            ("named", "/x/ -> Child[second] { return(match_text()) }", "named", [1]),
            ("regex decoy", "/Child[0]/ -> Child { return(match_text()) }", "unindexed", [0]),
            ("action decoy", "/x/ -> Child { return(\"Child[0]\") }", "unindexed", [0]),
            ("label suffix decoy", "/x/ -> Child { return(\"OtherChild[0]\") }", "unindexed", [0]),
            ("comment decoy", "/x/ -> Child { return(match_text()) } # Child[0]", "unindexed", [0]),
            ("grouped numeric", "/x/ -> Child|Peer[1] { return(match_text()) }", "numeric", [1, 1]),
            ("grouped named", "/x/ -> Child|Peer[second] { return(match_text()) }", "named", [1, 0]),
        )
            @testset "$name" begin
                source = "Top::\n $member\n$targets"
                compiled = compile_spec(parse_spec(source))
                edges = compiled.rules_by_label["Top"].action_edges
                @test [edge.selector_kind for edge in edges] == fill(selector, length(resolved_indices))
                @test [edge.child_regex_index for edge in edges] == resolved_indices
                index = semantic_index(source; options...)
                for (offset, edge) in enumerate(edges)
                    edge_id = "edge:rule:Top:$(offset - 1)"
                    target = only(edge.targets).label
                    indexed = selector != "unindexed"
                    found = query(index, "get"; subjects = [edge_id])
                    @test found["ok"] && isempty(found["diagnostics"])
                    record = only(found["records"])
                    @test record["facts"]["source_form"] == (indexed ? "indexed" : "direct")
                    @test record["facts"]["target_shape"]["kind"] == (indexed ? "regex_slot" : "rule")
                    check_source(record, source, 2, member)
                    relations = query(index, "relations"; subjects = [edge_id],
                                      relation_kinds = ["dispatches_to", "selects_regex"])
                    expected = [("dispatches_to", "rule:$target")]
                    if indexed
                        slot_id = "regex:rule:$target:$(resolved_indices[offset])"
                        push!(expected, ("selects_regex", slot_id))
                        slot = only(query(index, "get"; subjects = [slot_id])["records"])
                        expected_excerpt = edge.target_slot_id === nothing ? "/x/" : "second = /x/"
                        @test slot["source"]["excerpt"] == expected_excerpt
                    end
                    @test relations["ok"] && isempty(relations["diagnostics"])
                    @test [(item["kind"], item["to_id"]) for item in relations["relations"]] == expected
                end
            end
        end
    end

    @testset "Invalid selectors retain their diagnostics" begin
        for (selector, code, stage) in (
            ("[]", "regex_slot_selector_invalid", "parse_selector"),
            ("[missing]", "regex_slot_unknown_name", "resolve_selector"),
            ("[2]", "regex_slot_index_out_of_range", "resolve_selector"),
        )
            member = "-> Child$selector { return(match_text()) }"
            source = "Top::\n $member\nChild:OR\n /x/\n second = /x/\n"
            index = semantic_index(source; options...)
            response = query(index, "list"; record_kinds = ["diagnostic"])
            diagnostic = only(response["records"])
            @test diagnostic["facts"]["code"] == code
            @test diagnostic["facts"]["stage"] == stage
            check_source(diagnostic, source, 2, member)
            @test isempty(query(index, "list"; record_kinds = ["edge"])["records"])
        end
    end
end
