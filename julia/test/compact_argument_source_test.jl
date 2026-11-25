module JuliaCompactArgumentSource

using LinkedSpecJulia, Test

function value(spec, input)
    try
        return runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), input).value
    catch failure
        return failure
    end
end

@testset "Compact argument source on one line" begin
    @testset "normal lifecycle parse and execution" begin
        cases = (
            (raw"""return("(")""", "("),
            (raw"""return(")")""", ")"),
            (raw"""return(')(')""", ")("),
            (raw"""return("é🦀)(")""", "é🦀)("),
            ("return(\"a\\\")(\")", "a\")("),
            (raw"""return(matches("{/", /\{\//))""", true),
            (raw"""return(matches(")", /\)/))""", true),
            (raw"""return(matches("}", /([})])/))""", true),
            (raw"""return([/(8, 2), matches("}", /}/)])""", Any[4, true]),
            ("return(true)", true),
        )
        for (code, expected) in cases, prefix in ("Top:: I.", "Top::\n I.")
            spec = parse_spec(prefix * code * " /x/")
            elements = top_rule(spec).body
            @test length(elements) == 2
            kind = first(elements).kind
            @test kind isa CodeBlockBodyElementKind && kind.code == code
            @test last(elements).kind isa RegexBodyElementKind
            @test value(spec, "x") == expected
        end
    end

    @testset "edge, body and continued calls" begin
        argument = raw"""matches("é)(", /([})])/)"""
        for (prefix, expected_type) in (
            ("-> Child .test(", ActionEdgeBodyElementKind),
            ("=> Child .test(", BlindEdgeBodyElementKind),
            ("Child .test(", BareEdgeBodyElementKind),
            (".test(", FluentChainBodyElementKind),
            ("-> Child\n .test(", ActionEdgeBodyElementKind),
        )
            spec = parse_spec("Top::\n " * prefix * argument * ")\nChild: /x/")
            elements = top_rule(spec).body
            @test length(elements) == 1
            kind = first(elements).kind
            @test kind isa expected_type
            if kind isa expected_type
                calls = kind isa FluentChainBodyElementKind ? kind.calls : kind.fluent_chain
                @test [(call.method, call.args) for call in calls] == [("test", argument)]
            else
                @test false
            end
        end
    end

    @testset "attached conditions" begin
        condition = raw"""matches(")", /\)/)"""
        body = ".when(" * condition * raw""") { return("yes") }.otherwise { return("no") }"""
        for (prefix, expected_type, input) in (
            ("I", CodeBlockBodyElementKind, ""),
            ("-> Child", ActionEdgeBodyElementKind, "x"),
        )
            spec = parse_spec("Top::\n " * prefix * body * "\nChild: /x/")
            elements = top_rule(spec).body
            @test length(elements) == 1
            kind = first(elements).kind
            @test kind isa expected_type && kind.code !== nothing && occursin(condition, kind.code)
            @test value(spec, input) == "yes"
        end
    end
end

end
