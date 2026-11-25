module JuliaFunctionProjectionNumericMetadata

using LinkedSpecJulia, JSON3, Test

const SOURCES = Dict(
    :fixed_zero => "fn normal() { return(\"ok\") }\nTop::\n /x/ -> Done { return(normal()) }\nDone: /x/\n",
    :fixed_one => "fn normal(value) { return(\"ok\") }\nTop::\n /x/ -> Done { return(normal(match_text())) }\nDone: /x/\n",
    :rest_zero => "fn normal(...items) { return(\"ok\") }\nTop::\n /x/ -> Done { return(normal()) }\nDone: /x/\n",
    :rest_one => "fn normal(value, ...items) { return(\"ok\") }\nTop::\n /x/ -> Done { return(normal(match_text())) }\nDone: /x/\n",
    :final_zero => "fn normal(callback: codeblock) { return(callback()) }\nTop::\n /x/ -> Done { output=normal() { return(\"ok\") }; return(output) }\nDone: /x/\n",
    :final_one => "fn normal(value, callback: codeblock) { return(callback()) }\nTop::\n /x/ -> Done { output=normal(match_text()) { return(\"ok\") }; return(output) }\nDone: /x/\n",
)

const MISSING = :missing_field
decoded(value) = JSON3.read(JSON3.write(value), Dict{String,Any})

function changed(node, path, value)
    output = deepcopy(node)
    object = output
    for key in path[1:end-1]
        object = object[key]
    end
    value === MISSING ? delete!(object, last(path)) : (object[last(path)] = value)
    return output
end

function observed(operation)
    try
        operation()
        return (kind = :returned, message = "")
    catch failure
        return (kind = Symbol(nameof(typeof(failure))), message = sprint(showerror, failure))
    end
end

function expected_integer(field, value)
    detail = value isa Integer && !(value isa Bool) && value > typemax(Int) ?
             "is outside the supported integer range 0..$(typemax(Int))" :
             "must be a non-negative integer"
    return (kind = :UserFunctionDefinitionException,
            message = "function_definition node 0 field '$field' $detail")
end

function rejection(source, node, expected)
    before = JSON3.write(node)
    @test observed(() -> project_user_function_definition_asts(source, [node])) == expected
    trace = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io = IOBuffer())
    @test observed(() -> project_user_function_definition_asts(source, [node]; trace)) == expected
    @test any(event.topic == "julia_frontend:function_shell:project:definition" &&
              occursin("taken=0", event.details) for event in trace_events(trace))
    @test observed(() -> parse_spec_with_staged_user_function_definition_asts(source, [node])) == expected
    @test JSON3.write(node) == before
end

function acceptance(source, node)
    before = JSON3.write(node)
    @test observed(() -> project_user_function_definition_asts(source, [node])) == (kind = :returned, message = "")
    trace = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io = IOBuffer())
    @test observed(() -> project_user_function_definition_asts(source, [node]; trace)) == (kind = :returned, message = "")
    @test any(event.topic == "julia_frontend:function_shell:project:definition" &&
              occursin("taken=1", event.details) for event in trace_events(trace))
    spec = parse_spec_with_staged_user_function_definition_asts(source, [node])
    @test only(spec.functions).body_ast !== nothing
    @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "xx").value == "ok"
    @test JSON3.write(node) == before
end

@testset "Julia projected numeric metadata" begin
    baselines = Dict(family => decoded(only(parse_user_function_definition_asts(source)))
                     for (family, source) in SOURCES)
    fields = [
        (:fixed_one, ["version"]), (:fixed_one, ["arity"]),
        (:fixed_one, ["body_payload", "version"]), (:fixed_one, ["body_payload", "arity"]),
        (:fixed_one, ["body_parse_job", "version"]), (:fixed_one, ["body_parse_job", "arity"]),
        (:rest_one, ["version"]),
        (:final_one, ["version"]), (:final_one, ["body_payload", "version"]),
        (:final_one, ["body_parse_job", "version"]),
    ]
    for context in (String[], ["body_payload"], ["body_parse_job"]), field in ("version", "min_arity")
        push!(fields, (:rest_one, [context..., "signature", field]))
    end
    @testset "integer domain: $family, $(join(path, '.')), $(repr(value))" for
            (family, path) in fields, value in (true, false, nothing, "1", 1.0, 1.5, -1, typemax(UInt64), MISSING)
        node = changed(baselines[family], path, value)
        expected = if value === MISSING && "signature" in path
            (kind = :UserFunctionDefinitionException,
             message = "function_definition node 0 field 'signature' has invalid callable signature fields")
        else
            expected_integer(last(path), value)
        end
        rejection(SOURCES[family], node, expected)
        reconstructed = decoded(node)
        actual = reconstructed
        if value !== MISSING
            for key in path
                actual = actual[key]
            end
        end
        if value !== MISSING && actual isa Integer && !(actual isa Bool) && actual == 1
            if family == :rest_one && path == ["version"]
                rejection(SOURCES[family], reconstructed, (kind = :UserFunctionDefinitionException,
                    message = "function_definition node 0 version 1 must not contain signature"))
            else
                acceptance(SOURCES[family], reconstructed)
            end
        else
            reconstructed_expected = value === MISSING ? expected : expected_integer(last(path), actual)
            rejection(SOURCES[family], reconstructed, reconstructed_expected)
        end
    end

    @testset "supported version unions" begin
        for (family, path) in filter(item -> last(item[2]) == "version", fields), version in (0, 99)
            node = changed(baselines[family], path, version)
            context = length(path) == 1 ? "" : "signature" in path ? "field 'signature' " : path[1] * " "
            detail = "signature" in path ? "signature version" : "version"
            message = family == :final_one && length(path) == 1 ?
                "function_definition node 0 final-codeblock metadata must use version 1 fixed_params plus codeblock_param" :
                "function_definition node 0 $(context)has unsupported $detail $version"
            expected = (kind = :UserFunctionDefinitionException, message = message)
            rejection(SOURCES[family], node, expected)
        end
    end

    @testset "every projected span integer is checked before conversion" begin
        for context in (["source_span"], ["body_span"], ["body_payload", "source_span"], ["body_parse_job", "source_span"]),
                field in ("start", "end", "line_start", "line_end"), value in (true, typemax(UInt64))
            node = changed(baselines[:fixed_one], [context..., field], value)
            rejection(SOURCES[:fixed_one], node, expected_integer(field, value))
        end
    end

    @testset "large native integers and exclusive upper arity" begin
        huge = big(2)^100
        for path in (["version"], ["arity"], ["body_payload", "version"], ["body_parse_job", "version"], ["source_span", "start"])
            rejection(SOURCES[:fixed_one], changed(baselines[:fixed_one], path, huge), expected_integer(last(path), huge))
        end
        node = changed(baselines[:fixed_one], ["arity"], typemax(Int))
        rejection(SOURCES[:fixed_one], node, (kind = :UserFunctionDefinitionException,
            message = "function_definition node 0 arity $(typemax(Int)) does not match 1 params"))
        for context in (String[], ["body_payload"], ["body_parse_job"]), value in (true, false, 0, 1)
            node = changed(baselines[:rest_one], [context..., "signature", "max_arity"], value)
            rejection(SOURCES[:rest_one], node, (kind = :UserFunctionDefinitionException,
                message = "function_definition node 0 field 'signature' max_arity must be null"))
        end
    end

    @testset "error-node line conversion preserves typed parse errors" begin
        for value in (nothing, "1", 1.0, true, false, -1, 0, typemax(UInt64), big(2)^100)
            node = Dict{String,Any}("type" => "function_definition_error", "message" => "malformed",
                                   "source_span" => Dict{String,Any}("line_start" => value))
            @test observed(() -> project_user_function_definition_asts("", [node])) ==
                (kind = :SpecParseException, message = "SpecParseException(line 1): user function definition parse error at node 0: malformed")
        end
        for line in (1, typemax(Int))
            node = Dict{String,Any}("type" => "function_definition_error", "message" => "malformed",
                                   "source_span" => Dict{String,Any}("line_start" => line))
            @test observed(() -> project_user_function_definition_asts("", [node])) ==
                (kind = :SpecParseException, message = "SpecParseException(line $line): user function definition parse error at line $line: malformed")
        end
    end

    @testset "normal source and decoded fixed/variadic/final definitions: $family" for (family, source) in SOURCES
        for nodes in ([baselines[family]], [decoded(baselines[family])])
            saved = JSON3.write(nodes)
            spec = parse_spec_with_staged_user_function_definition_asts(source, nodes)
            definition = only(spec.functions)
            @test definition.body_ast !== nothing
            @test definition.body_payload["version"] === 1
            @test definition.body_parse_job.version === 1
            @test definition.arity == (family in (:fixed_zero, :rest_zero) ? 0 : family == :final_one ? 2 : 1)
            @test validate_spec(spec) === nothing
            restored = from_json(SpecFile, decoded(to_json(spec)))
            for input_spec in (spec, restored)
                @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(input_spec)), "xx").value == "ok"
            end
            @test JSON3.write(nodes) == saved
        end
        @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(
            parse_spec_with_staged_user_function_definitions(source))), "xx").value == "ok"
    end
end

end # module
