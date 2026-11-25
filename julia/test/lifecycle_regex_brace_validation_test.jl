module JuliaLifecycleRegexBraceValidation

using JSON3, LinkedSpecJulia, Test

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

function balance_results(spec)
    trace = LinkedSpecTraceEmitter(trace_config_enabled(LinkedSpecTraceDebug); stdout_io = IOBuffer())
    quiet = outcome(() -> validate_spec(spec))
    traced = outcome(() -> validate_spec(spec; trace))
    decision = only(event for event in trace_events(trace)
                    if event.topic == "julia_frontend:validate_spec:balanced_lifecycle_blocks")
    return quiet, traced, decision.details
end

function with_lifecycle_source(code, source)
    document = JSON3.read(JSON3.write(to_json(parse_spec("Top:: I.return(true)"))), Dict{String,Any})
    element = only(only(document["rules"])["body"])
    element["kind"]["code"] = code
    element["source"] = source
    return from_json(SpecFile, document)
end

@testset "Lifecycle validation distinguishes regex and structural braces" begin
    code = raw"""return(matches("{", /{/))"""
    @testset "compact $marker" for marker in ("I", "LS", "LE", "LX", "E", "EX", "IT")
        spec = parse_spec("Top::\n /x/\n " * marker * "." * code)
        element = only(filter(element -> element.kind isa CodeBlockBodyElementKind, top_rule(spec).body))
        @test element.kind.lifecycle == marker
        @test element.kind.code == code
        @test element.source == marker
        quiet, traced, details = balance_results(spec)
        @test quiet === nothing
        @test traced === nothing
        @test occursin("taken=1", details)
    end

    @testset "normal compile and execute" begin
        cases = (
            (raw"""return(matches("{", /{/))""", true),
            (raw"""return(matches("}", /}/))""", true),
            (raw"""return(matches("{", /[{]/))""", true),
            (raw"""return(matches("}", /[}]/))""", true),
            (raw"""return(matches("{", /\{/))""", true),
            (raw"""return(matches("{", /[{"]/))""", true),
            (raw"""return(matches("x{", /(x{)/))""", true),
            (raw"""return(matches("x{x{", /(x{)+/))""", true),
            (raw"""return(matches("x{b", /(x{)b/))""", true),
            (raw"""return(matches("x}", /(x)}/))""", true),
            (raw"""return(matches("{", /[{}]/))""", true),
            (raw"""return(matches("x", /x/))""", true),
            (raw"""return("{ / }")""", "{ / }"),
            ("return(/(8, 2))", 4),
        )
        for (code, expected) in cases
            spec = parse_spec("Top:: I." * code)
            @test only(top_rule(spec).body).kind.code == code
            @test outcome(() -> runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "").value) == expected
        end
    end

    @testset "structural brace errors survive reconstruction" begin
        open_regex = raw"""return(matches("{", /{/))"""
        close_regex = raw"""return(matches("}", /}/))"""
        for (spec, side) in (
            (with_lifecycle_source(close_regex, "I { " * close_regex), "open"),
            (with_lifecycle_source(open_regex, "I { " * open_regex * " } }"), "close"),
            (parse_spec(raw"""Top:: I { return("ok")"""), "open"),
            (parse_spec(raw"""Top:: { return("ok")"""), "open"),
        )
            quiet, traced, details = balance_results(spec)
            message = "rule 'Top' has unbalanced braces: 1 unmatched $side"
            @test quiet isa SpecValidationException
            @test traced isa SpecValidationException
            @test quiet isa Exception && sprint(showerror, quiet) == message
            @test traced isa Exception && sprint(showerror, traced) == message
            @test occursin("taken=0", details)
        end
        nested = "if(true) { " * open_regex * " }"
        balanced = with_lifecycle_source(nested, "I { " * nested * " }")
        @test outcome(() -> validate_spec(balanced)) === nothing
    end
end

end
