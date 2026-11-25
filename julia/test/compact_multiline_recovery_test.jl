module JuliaCompactMultilineRecovery

using LinkedSpecJulia, Test

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

run_value(spec, input) = outcome(() -> runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), input).value)

@testset "Compact multiline arguments and unfinished calls" begin
    @testset "literal contents and closing-line siblings" begin
        argument = "\"a\n  (\""
        for (prefix, opening_line) in (("Top:: I.return(", 1), ("Top::\n I.return(", 2))
            source = prefix * argument * ") /x/ I.set(flag, true)\nNext: /y/"
            spec = parse_spec(source)
            elements = top_rule(spec).body
            @test length(elements) == 3
            @test [element.line for element in elements] == [opening_line, opening_line + 1, opening_line + 1]
            @test first(elements).kind isa CodeBlockBodyElementKind &&
                first(elements).kind.code == "return(" * argument * ")"
            @test run_value(spec, "x") == "a\n  ("
            @test length(spec.rules) == 2 && spec.rules[2].header.line == opening_line + 2
        end

        source = "Top::\n I.set(message,\n  \"ok\") I.return(\n  message) /x/\nNext: /y/"
        spec = parse_spec(source)
        @test [element.line for element in top_rule(spec).body] == [2, 3, 4]
        @test run_value(spec, "x") == "ok"
        @test length(spec.rules) == 2 && spec.rules[2].header.line == 5

        for newline in ("\n", "\r\n")
            argument = "\"a \t" * newline * "Alias: /x/" * newline * "  (\""
            spec = parse_spec("Top:: I.return(" * argument * ")")
            element = only(top_rule(spec).body)
            @test element.kind isa CodeBlockBodyElementKind && element.kind.code == "return(" * argument * ")"
            @test run_value(spec, "") == "a \t" * newline * "Alias: /x/" * newline * "  ("
        end

        code = "return(matches(\" \", /[x\n   )]/))"
        spec = parse_spec("Top:: I." * code)
        @test only(top_rule(spec).body).kind.code == code
        @test run_value(spec, "") === true
    end

    @testset "edge and continuation arguments" begin
        argument = "\"é\n  )\""
        for (prefix, expected_type) in (
            ("-> Child .return(", ActionEdgeBodyElementKind),
            ("=> Child .return(", BlindEdgeBodyElementKind),
            ("Child .return(", BareEdgeBodyElementKind),
            (".return(", FluentChainBodyElementKind),
            ("-> Child\n .return(", ActionEdgeBodyElementKind),
        )
            spec = parse_spec("Top::\n " * prefix * argument * ")\nChild: /x/")
            elements = top_rule(spec).body
            @test length(elements) == 1
            kind = first(elements).kind
            @test kind isa expected_type
            calls = if kind isa FluentChainBodyElementKind
                kind.calls
            elseif kind isa expected_type
                kind.fluent_chain
            else
                FluentCall[]
            end
            @test [(call.method, call.args) for call in calls] == [("return", argument)]
            @test length(spec.rules) == 2
        end
    end

    @testset "attached conditions use the closing line" begin
        condition = raw"""matches(")", /\)/)"""
        branch = ".when(\n  " * condition * "\n ) { return(\"yes\") }.otherwise { return(\"no\") }"
        for (prefix, expected_type, input) in (
            ("I", CodeBlockBodyElementKind, ""),
            ("-> Child", ActionEdgeBodyElementKind, "x"),
        )
            spec = parse_spec("Top::\n " * prefix * branch * "\nChild: /x/")
            elements = top_rule(spec).body
            @test length(elements) == 1
            kind = first(elements).kind
            @test kind isa expected_type && kind.code !== nothing && occursin(condition, kind.code)
            @test run_value(spec, input) == "yes"
            @test length(spec.rules) == 2 && spec.rules[2].header.line == 5
        end
    end

    @testset "unfinished source and following rules" begin
        for (opening, unfinished, line) in (
            ("Top:: ", "I.return(\"unfinished", 1),
            ("Top::\n ", "I.return(", 2),
            ("Top::\n ", "-> Child .return(", 2),
            ("Top::\n ", "=> Child .return(", 2),
            ("Top::\n ", "Child .return(", 2),
            ("Top::\n ", ".return(", 2),
            ("Top::\n -> Child\n ", ".return(", 3),
            ("Top::\n ", "I.when(true", 2),
            ("Top::\n ", "-> Child .when(true", 2),
        )
            spec = parse_spec(opening * unfinished * "\nChild: /x/")
            elements = top_rule(spec).body
            @test any(element -> element.kind isa RawBodyElementKind &&
                      element.line == line && element.source == unfinished, elements)
            @test length(spec.rules) == 2 && spec.rules[2].header.line == line + 1
            failure = outcome(() -> validate_spec(spec))
            @test failure isa SpecValidationException
            @test failure isa Exception &&
                sprint(showerror, failure) == "rule 'Top': unrecognized body syntax at line $line: $unfinished"
        end

        for next_rule in ("\nChild: /x/ I.return(\")\")", "\nChild: /x/\n I.return(\")\")")
            spec = parse_spec("Top:: I.return(\"unfinished" * next_rule)
            @test length(spec.rules) == 2
            element = first(top_rule(spec).body)
            @test element.kind isa RawBodyElementKind && element.source == "I.return(\"unfinished"
        end
    end
end

end
