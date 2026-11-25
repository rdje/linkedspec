module JuliaFunctionProjectionSourceCoordinates

using LinkedSpecJulia, JSON3, Test

const RULES = "\nTop::\n /x/ -> Done { return(normal()) }\nDone: /x/\n"
const VALUE_RULES = "\nTop::\n /x/ -> Done { return(normal(match_text())) }\nDone: /x/\n"
const CALLBACK_RULES = "\nTop::\n /x/ -> Done { output=normal(match_text()) { return(value) }; return(output) }\nDone: /x/\n"
const UNUSED_RULES = "\nTop::\n /x/ -> Done { return(\"ok\") }\nDone: /x/\n"
decoded(value) = JSON3.read(JSON3.write(value), Dict{String,Any})

line_at(source, offset) = 1 + count(==('\n'), Iterators.take(source, offset))
span_at(source, start, stop) = Dict{String,Any}(
    "start" => start, "end" => stop,
    "line_start" => line_at(source, start), "line_end" => line_at(source, stop),
)

function fixture(id, prefix, parameters, body, tail, expected)
    opening = "fn normal($parameters) {"
    text = opening * body * "}"
    source = prefix * text * tail
    body_start = length(prefix * opening)
    return (; id, source, body, text, expected,
        source_span = span_at(source, length(prefix), length(prefix * text)),
        body_span = span_at(source, body_start, body_start + length(body)))
end

const FIXTURES = [
    fixture(:single, "", "", " return(\"ok\") ", RULES, "ok"),
    fixture(:unicode_lf, "# π🙂e\u0301\n", "", "\n return(\"é🙂e\u0301\")\n", RULES, "é🙂e\u0301"),
    fixture(:crlf, "# π🙂\r\n", "", "\r\n return(\"ok\")\r\n", RULES, "ok"),
    fixture(:cr, "# prefix\n", "", "\r return(\"ok\")\r", RULES, "ok"),
    fixture(:empty, "", "", "", UNUSED_RULES, "ok"),
    fixture(:variadic, "# 🙂\n", "value, ...items", "\n return(value)\n", VALUE_RULES, "x"),
    fixture(:final, "# 🙂\r\n", "value, callback: codeblock", "\r\n return(callback())\r\n", CALLBACK_RULES, "x"),
    fixture(:eof, "Top::\n /x/ -> Done { return(normal()) }\nDone: /x/\n\n", "", " return(\"ok\") ", "", "ok"),
    fixture(:same_text, "# return(\"ok\") \n", "", " return(\"ok\") ", RULES, "ok"),
]

const FLAT_SPANS = (["source_span"], ["body_span"], ["body_payload", "source_span"], ["body_parse_job", "source_span"])
provenance(node) = only(node["body_payload"]["provenance"])
function at(node, path)
    for key in path
        node = node[key]
    end
    return node
end
function false_lines!(span)
    span["line_start"] = 99
    span["line_end"] = 99
    return span
end

function observed(operation)
    try
        operation()
        return (kind = :returned, message = "")
    catch failure
        return (kind = nameof(typeof(failure)), message = sprint(showerror, failure))
    end
end
failure(message) = (kind = :UserFunctionDefinitionException, message = message)
const PROVENANCE_MISMATCH = failure("function_definition node 0 body_payload provenance source_span does not match body_span")

function line_failure(f, field)
    span = field == "source_text" ? f.source_span : f.body_span
    return failure("function_definition node 0 $field line span 99..99 does not match source lines $(span["line_start"])..$(span["line_end"])")
end

function rejection(f, nodes, expected)
    before = JSON3.write(nodes)
    @test observed(() -> project_user_function_definition_asts(f.source, nodes)) == expected
    trace = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io = IOBuffer())
    @test observed(() -> project_user_function_definition_asts(f.source, nodes; trace)) == expected
    @test any(event.topic == "julia_frontend:function_shell:project:definition" &&
              occursin("taken=0", event.details) for event in trace_events(trace))
    @test observed(() -> parse_spec_with_staged_user_function_definition_asts(f.source, nodes)) == expected
    @test JSON3.write(nodes) == before
end

@testset "Julia function source coordinates and provenance" begin
    baselines = Dict{Symbol,Any}()
    @testset "source-defined controls: $(f.id)" for f in FIXTURES
        node = only(parse_user_function_definition_asts(f.source))
        @test node["source_span"] == f.source_span
        @test node["body_span"] == f.body_span
        @test node["source_text"] == f.text
        @test node["body_source"] == f.body
        @test node["body_payload"]["source_span"] == f.body_span
        @test node["body_parse_job"]["source_span"] == f.body_span
        @test node["body_payload"]["provenance"] == [Dict("kind" => "source_slice", "source_span" => f.body_span)]
        baselines[f.id] = decoded(node)
        for input in (node, decoded(node))
            before = JSON3.write(input)
            projection = project_user_function_definition_asts(f.source, [input])
            definition = only(projection.functions)
            @test definition.source_span == SourceSpan(f.source_span["line_start"], f.source_span["line_end"])
            @test definition.body_span == SourceSpan(f.body_span["line_start"], f.body_span["line_end"])
            @test length(projection.stripped_source) == length(f.source)
            @test [c for c in projection.stripped_source if c in ('\r', '\n')] == [c for c in f.source if c in ('\r', '\n')]
            spec = parse_spec_with_staged_user_function_definition_asts(f.source, [input])
            @test only(spec.functions).body_ast !== nothing
            @test only(spec.functions).body_payload["provenance"] == input["body_payload"]["provenance"]
            for value in (spec, from_json(SpecFile, decoded(to_json(spec))))
                @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(value)), "xx").value == f.expected
            end
            @test JSON3.write(input) == before
        end
        @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(
            parse_spec_with_staged_user_function_definitions(f.source))), "xx").value == f.expected
    end

    @testset "line authority: $(f.id)" for f in FIXTURES
        for (i, path) in enumerate(FLAT_SPANS)
            node = deepcopy(baselines[f.id])
            false_lines!(at(node, path))
            expected = i == 1 ? line_failure(f, "source_text") : i == 2 ? line_failure(f, "body_source") :
                failure("function_definition node 0 $(path[1]) source_span does not match body_span")
            rejection(f, [node], expected)
        end
        for body_only in (false, true)
            node = deepcopy(baselines[f.id])
            for path in (body_only ? FLAT_SPANS[2:end] : FLAT_SPANS)
                false_lines!(at(node, path))
            end
            false_lines!(provenance(node)["source_span"])
            rejection(f, [node], line_failure(f, body_only ? "body_source" : "source_text"))
        end
        node = deepcopy(baselines[f.id])
        false_lines!(provenance(node)["source_span"])
        rejection(f, [node], PROVENANCE_MISMATCH)
    end

    @testset "source-slice provenance shape and identity" begin
        f = first(FIXTURES)
        original = baselines[f.id]
        for value in (nothing, Dict{String,Any}(), Any[], [deepcopy(provenance(original)), deepcopy(provenance(original))])
            node = deepcopy(original); node["body_payload"]["provenance"] = value
            rejection(f, [node], failure("function_definition node 0 body_payload provenance must contain one source_slice"))
        end
        node = deepcopy(original); delete!(node["body_payload"], "provenance")
        rejection(f, [node], failure("function_definition node 0 body_payload provenance must contain one source_slice"))
        for value in (nothing, "source_slice")
            node = deepcopy(original); node["body_payload"]["provenance"] = [value]
            rejection(f, [node], failure("function_definition node 0 body_payload provenance must be a JSON object"))
        end
        for value in (nothing, false, "derived_text")
            node = deepcopy(original); provenance(node)["kind"] = value
            rejection(f, [node], failure("function_definition node 0 body_payload provenance kind must be source_slice"))
        end
        for field in ("start", "end", "line_start", "line_end"), value in (true, 1.5, -1)
            node = deepcopy(original); provenance(node)["source_span"][field] = value
            rejection(f, [node], failure("function_definition node 0 field '$field' must be a non-negative integer"))
        end
        node = deepcopy(original); delete!(provenance(node), "source_span")
        rejection(f, [node], failure("function_definition node 0 is missing field 'source_span'"))
        f = last(FIXTURES); node = deepcopy(baselines[f.id])
        provenance(node)["source_span"] = span_at(f.source, 1, 1 + length(f.body))
        @test String(collect(f.source)[2:(1 + length(f.body))]) == f.body
        rejection(f, [node], PROVENANCE_MISMATCH)
    end

    @testset "existing character bounds, containment and overlap" begin
        f = first(FIXTURES)
        node = deepcopy(baselines[f.id]); node["source_span"]["end"] = length(f.source) + 1
        rejection(f, [node], failure("function_definition node 0 source_text span 0..$(length(f.source) + 1) is outside source"))
        node = deepcopy(baselines[f.id]); node["body_source"] = "drift"
        rejection(f, [node], failure("function_definition node 0 body_source does not match its source span"))
        node = deepcopy(baselines[f.id]); node["source_text"] = ""; node["source_span"] = span_at(f.source, 0, 0)
        rejection(f, [node], failure("function_definition node 0 body span is outside source span"))
        rejection(f, [deepcopy(baselines[f.id]), deepcopy(baselines[f.id])],
            failure("function definition spans overlap at 0..$(f.source_span["end"])"))
        source = "Top::\n /x/\n"
        projection = project_user_function_definition_asts(source, Any[])
        @test isempty(projection.functions)
        @test projection.stripped_source == source
    end
end

end # module
