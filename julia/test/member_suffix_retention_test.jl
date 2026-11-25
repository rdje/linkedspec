module JuliaMemberSuffixRetention

using LinkedSpecJulia, Test

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

@testset "Julia member source retention" begin
    @testset "recognized members and exact rejected tails" begin
        cases = (
            (raw"""Top:: /x/ -> Top { return("ok") } garbage""", "garbage", 1),
            ("Top::\n " * raw"""/x/ -> Top { return("ok") } garbage""", "garbage", 2),
            ("Top::\n /x/ trailing text", "trailing text", 2),
            ("Top:: .test() @unexpected", "@unexpected", 1),
            ("Top::\n .test() @unexpected", "@unexpected", 2),
            ("Top::\n -> Top .test() trailing text", "trailing text", 2),
            ("Top::\n /x/\n E { return(\"exit\") } garbage", "garbage", 3),
            ("Top::\n /x/\n I { return(\"init\") } garbage", "garbage", 3),
            ("Top::\n { return(\"init\") } garbage", "garbage", 2),
            ("Top::\n E.return(\n  true) closing tail", "closing tail", 3),
            ("Top::\n -> Top {\n  return(true)\n } closing tail", "closing tail", 4),
            ("Top::\n /x/ -> ???", "-> ???", 2),
        )
        for (source, tail, line) in cases
            spec = parse_spec(source)
            raw = [element for element in top_rule(spec).body if element.kind isa RawBodyElementKind]
            @test [(element.kind.text, element.source, element.line) for element in raw] == [(tail, tail, line)]
            message = "rule 'Top': unrecognized body syntax at line $line: $tail"
            for check in (validate_spec, spec -> validate_spec(spec; strict_syntax = true), compile_spec)
                failure = outcome(() -> check(spec))
                @test failure isa SpecValidationException
                @test failure isa Exception && sprint(showerror, failure) == message
            end
        end
    end

    @testset "partial method identities" begin
        for authored in (".Töp()", ".öp()", ".Top-Rule()", ".Te\u0301st()", ".test!()")
            for prefix in ("Top:: ", "Top::\n ")
                spec = parse_spec(prefix * authored)
                elements = top_rule(spec).body
                @test length(elements) == 1
                @test first(elements).kind isa RawBodyElementKind
                @test first(elements).source == authored
                @test outcome(() -> validate_spec(spec)) isa SpecValidationException
            end
        end

        spec = parse_spec("Top::\n -> Top .Töp()")
        elements = top_rule(spec).body
        @test first(elements).kind isa ActionEdgeBodyElementKind &&
            isempty(first(elements).kind.fluent_chain)
        @test last(elements).kind isa RawBodyElementKind && last(elements).source == ".Töp()"
    end

    @testset "valid siblings, comments and continuations" begin
        for suffix in ("", " # garbage")
            source = "Top::\n " * raw"""/x/ -> Top { return("ok") }""" * suffix
            spec = parse_spec(source)
            @test validate_spec(spec; strict_syntax = true) === nothing
            @test runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "x").value == "ok"
        end

        spec = parse_spec("Top::\n .test() /x/ # ordinary sibling")
        elements = top_rule(spec).body
        @test length(elements) == 2
        @test first(elements).kind isa FluentChainBodyElementKind
        @test last(elements).kind isa RegexBodyElementKind
        @test validate_spec(spec) === nothing

        spec = parse_spec("Top::\n -> Child\n .push()\nChild: /x/")
        elements = top_rule(spec).body
        @test length(elements) == 1
        @test first(elements).kind isa ActionEdgeBodyElementKind &&
            [(call.method, call.args) for call in first(elements).kind.fluent_chain] == [("push", "")]
        @test validate_spec(spec) === nothing
    end
end

end
