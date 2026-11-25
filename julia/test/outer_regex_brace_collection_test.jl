module JuliaOuterRegexBraceCollection

using LinkedSpecJulia, Test

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

run_value(spec) = outcome(() -> runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "").value)

@testset "Outer braced action collection" begin
    @testset "closed regex and ordinary tokens" begin
        cases = (
            (raw"""return(matches("{", /{/))""", true),
            (raw"""return(matches("}", /}/))""", true),
            (raw"""return(matches("x}", /(x})/))""", true),
            (raw"""return(matches("x }", /(x) }/))""", true),
            (raw"""return(matches("}", /[}]/))""", true),
            (raw"""return(matches("}/", /\}\//))""", true),
            (raw"""return(matches("x", /x/))""", true),
            (raw"""return("é{ / }")""", "é{ / }"),
            ("return(/(8, 2))", 4),
            (raw"""return(matches("}", /[}/))""", false),
        )
        for (code, expected) in cases
            body = "I { " * code * " }"
            spec = parse_spec("Top::\n " * body * " # trailing comment\nNext: /x/\n")
            elements = top_rule(spec).body
            @test length(elements) == 1
            element = first(elements)
            @test element.kind isa CodeBlockBodyElementKind && element.kind.lifecycle == "I"
            @test element.kind isa CodeBlockBodyElementKind && element.kind.code == code
            @test element.source == body
            @test element.line == 2
            @test run_value(spec) == expected
            @test length(spec.rules) == 2 && spec.rules[2].header.line == 3
        end
    end

    @testset "multiline, nesting and remaining source" begin
        cases = (
            (raw"""if(true) { return(matches("}", /}/)) }""", false),
            ("division = /(8, 2)\n" * raw"""return(matches("}", /}/))""", false),
            ("return(matches(\"é}\",\n/[}]/))", false),
            ("return(matches(\" \", /[é\n}]/))", true),
            ("return(matches(\"}\", /}\nAlias: |}/))", true),
        )
        for (code, inside_literal) in cases
            authored_code = replace(code, '\n' => "\n   ")
            source = "I {\n   " * authored_code * "\n }"
            spec = parse_spec("Top::\n " * source * "\nNext: /x/\n")
            elements = top_rule(spec).body
            @test length(elements) == 1
            element = first(elements)
            @test element.kind isa CodeBlockBodyElementKind && element.kind.lifecycle == "I"
            @test element.kind isa CodeBlockBodyElementKind &&
                element.kind.code == (inside_literal ? authored_code : code)
            @test element.source == source
            @test element.line == 2
            @test run_value(spec) == true
            @test length(spec.rules) == 2 && spec.rules[2].header.line == 5 + count(==('\n'), code)
        end

        code = raw"""return(matches("}", /}/))"""
        block = "{ " * code * " }"
        standalone = parse_spec("Top::\n " * block * "\n")
        @test first(top_rule(standalone).body).source == block
        @test run_value(standalone) == true

        division_then_regex = "I {\n   quotient = /(8, 2)\n   /}/\n   return(quotient)\n }"
        spec = parse_spec("Top::\n " * division_then_regex)
        @test first(top_rule(spec).body).source == division_then_regex
        @test outcome(() -> validate_spec(spec)) === nothing
        @test run_value(spec) == 4

        # An unpaired parenthesis inside a regex class is literal here.
        grouped_class = raw"""I { return(matches("}", /([})])/)) }"""
        spec = parse_spec("Top::\n " * grouped_class)
        @test first(top_rule(spec).body).source == grouped_class
        @test length(top_rule(spec).body) == 1
        @test outcome(() -> validate_spec(spec)) === nothing

        for marker in ("I", "LS", "LE", "LX", "E", "EX", "IT")
            body = marker * " " * block
            header = "Top::\n " * body * " /x/\n"
            elements = top_rule(parse_spec(header)).body
            @test [element.source for element in elements] == [body, "/x/"]
            kind = first(elements).kind
            @test kind isa CodeBlockBodyElementKind && kind.lifecycle == marker && kind.code == code
        end
    end

    @testset "unfinished action and literal diagnostics" begin
        code = raw"""return(matches("}", /}/))"""
        for prefix in ("I { ", "{ ")
            body = prefix * code
            spec = parse_spec("Top::\n " * body)
            elements = top_rule(spec).body
            @test length(elements) == 1
            @test first(elements).source == body
            failure = outcome(() -> validate_spec(spec))
            @test failure isa SpecValidationException
            @test failure isa Exception &&
                sprint(showerror, failure) == "rule 'Top' has unbalanced braces: 1 unmatched open"
        end

        malformed = raw"""I { return(matches("}", /[})) }"""
        for following in ("", "\nNext: /x/", "\nNext: /}/")
            spec = parse_spec("Top::\n " * malformed * following)
            @test length(spec.rules) == (isempty(following) ? 1 : 2)
            failure = outcome(() -> validate_spec(spec))
            @test failure isa SpecValidationException
            @test failure isa Exception &&
                sprint(showerror, failure) == "rule 'Top': unrecognized body syntax at line 2: )) }"
        end
    end
end

end
