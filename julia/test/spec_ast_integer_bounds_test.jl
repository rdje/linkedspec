module JuliaSpecAstIntegerBounds

using LinkedSpecJulia, JSON3, Test

const SOURCE = "fn normal(value) { return(\"ok\") }\nTop::\n /x/ -> Done[0] { return(normal(match_text())) }\nDone: /x/\n"
const TOO_HIGH = big(typemax(Int)) + 1
const TOO_LOW = big(typemin(Int)) - 1

function changed(document, path, value)
    copy = deepcopy(document)
    object = copy
    for key in path[1:end-1]
        object = object[key]
    end
    object[last(path)] = value
    return copy
end

@testset "Typed AST integer decoding" begin
    spec = parse_spec_with_staged_user_function_definitions(SOURCE)
    encoded = JSON3.write(to_json(spec))
    raw = JSON3.read(encoded, Dict{String,Any})
    @test to_json(from_json(SpecFile, raw)) == to_json(spec)
    decoded = from_json(SpecFile, JSON3.read(encoded))
    @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(decoded)), "xx").value == "ok"

    body = raw["rules"][1]["body"]
    edge = findfirst(element -> element["kind"]["kind"] == "action_edge", body)
    target = ("rules", 1, "body", edge, "kind", "targets", 1)
    fields = (
        ("line_start", ("functions", 1, "source_span", "line_start"), "must be an integer"),
        ("version", ("functions", 1, "body_parse_job", "version"), "must be an integer when present"),
        ("index", (target..., "index"), "must be an integer"),
        ("authored_selector", (target..., "authored_selector"),
            "must be an integer, string, or null"),
    )
    @testset "$field" for (field, path, type_diagnostic) in fields
        for value in (TOO_LOW, TOO_HIGH, typemax(UInt64), typemax(Int128))
            candidate = changed(raw, path, value)
            @test_throws SpecAstException("$field must fit in Julia Int") from_json(SpecFile, candidate)
            @test foldl(getindex, path; init = candidate) === value
        end
        for value in (true, 1.0, Any[])
            @test_throws SpecAstException("$field $type_diagnostic") from_json(SpecFile, changed(raw, path, value))
        end
        for value in (big(typemin(Int)), big(typemax(Int)), UInt16(2), Int128(-1))
            restored = to_json(from_json(SpecFile, changed(raw, path, value)))
            stored = foldl(getindex, path; init = restored)
            @test stored === Int(value)
        end
        large_json = JSON3.write(changed(raw, path, typemax(UInt64)))
        large_token = JSON3.read(large_json, Dict{String,Any})
        @test foldl(getindex, path; init = large_token) isa AbstractFloat
        @test_throws SpecAstException("$field $type_diagnostic") from_json(SpecFile, large_token)
    end

    job_path = ("functions", 1, "body_parse_job", "version")
    @test only(from_json(SpecFile, changed(raw, job_path, nothing)).functions).body_parse_job.version === nothing
    selector_path = fields[end][2]
    for value in (nothing, "0", "é")
        restored = to_json(from_json(SpecFile, changed(raw, selector_path, value)))
        @test foldl(getindex, selector_path; init = restored) == value
    end
    @test JSON3.write(raw) == JSON3.write(JSON3.read(encoded, Dict{String,Any}))
end

end
