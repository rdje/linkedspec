module JuliaOuterRegexBraceCollection

using JSON3, LinkedSpecJulia, Test

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

run_value(spec) = outcome(() -> runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "").value)

@testset "Action line comments" begin
    @testset "statements retain character offsets and literal hashes" begin
        assignment = "name=\"é#🦀\""
        result = "return(name)"
        for newline in ("\r", "\n", "\r\n"), gap in ("", " ", "; ")
            prefix = "# intro" * newline * assignment * gap * "# } 🦀 ; )" * newline
            text = prefix * result * " # eof"
            block = parse_action_block(text)
            @test block.source == text
            @test [s.source for s in block.statements] == [assignment, result]
            @test first(block.statements).expr isa ActionAssignScalarExpr
            @test last(block.statements).expr isa ActionCallExpr
            @test last(block.statements).source_span == ActionSourceSpan(length(prefix), length(prefix * result))
        end
        @test isempty(parse_action_block("# only").statements)
        @test parse_action_statement("  return(name) # tail", 3).source_span == ActionSourceSpan(5, 17)
    end

    @testset "commented edge through source and generated routes" begin
        for newline in ("\r", "\n", "\r\n")
            code = "name=\"ok\" # ignored }" * newline * "return(name)"
            source = "Top::\n /x/ -> Top {\n  $code\n }\n"
            native = parse_spec(source)
            restored = from_json(SpecFile, JSON3.read(JSON3.write(to_json(native))))
            for spec in (native, restored, parse_spec_with_staged_user_function_definitions(source))
                compiled = compile_spec(spec)
                @test runtime_execute(LinkedSpecRuntimeEngine(compiled), "x").value == "ok"
                plan = build_generated_rule_plan(compiled)
                @test execute_generated_parser_v2(compiled, plan, "x", "comment.spec") == "ok"
            end
            host = Module(gensym(:CommentEmitted))
            Base.include_string(host, emit_julia_source_v2(compile_spec(native), "comment.spec"))
            parser = Base.invokelatest(getfield, host, :LinkedSpecGeneratedParser)
            execute = Base.invokelatest(getfield, parser, :execute)
            @test Base.invokelatest(execute, "x") == "ok"
        end
    end

    @testset "protected bodies" begin
        for (code, expected) in (
            ("if(true) { # } ) ; /\n name=\"ok\" # {\n return(name)\n}", "ok"),
            ("name=\"a#b\" # }\rreturn(name)", "a#b"),
            ("name=\"a\n  # }b\" # }\nreturn(name)", "a\n  # }b"),
            ("name=/(14,2) # note\nreturn(name)", 7),
            ("name=/(14,2) # note\nrx=/x/\nreturn(name)", 7),
            ("rx=/(x)#y\n  z/\nreturn(true)", true),
            ("rx=/(x)#y/ # }\nreturn(matches(\"x#y\", /(x)#y/))", true),
        )
            @test run_value(parse_spec("Top:: I {\n$code\n}\n /x/")) == expected
        end
        for condition in (true, false)
            source = "Top:: I.when($condition) { return(1) # yes\n }.otherwise { return(2) # no\n }\n /x/"
            @test run_value(parse_spec(source)) == (condition ? 1 : 2)
        end
    end

    @testset "actual closing braces" begin
        bare = parse_spec("Top::|\n Child { rx=/(x)/ # }\n }\nChild: /x/")
        kind = first(top_rule(bare).body).kind
        @test kind isa BareEdgeBodyElementKind && kind.code == "rx=/(x)/ # }"
        for marker in ("-> Top", "=> Top", "Top", "I.when(true)"), tail in ("", " # }")
            failure = outcome(() -> parse_spec("Top::\n $marker { return(7)$tail\n"))
            @test failure isa SpecParseException && failure.line == 2
        end
        invalid = parse_spec("Top::\n I { return(7) # }\n")
        @test_throws SpecValidationException compile_spec(invalid)
    end
end

@testset "Outer braced action collection" begin
    @testset "braced edges retain physical code" begin
        code = "if(true) {\r\n  return(matches(\"}\", /(})/))\r\n}"
        for edge in ("-> Child", "=> Child", "Child")
            spec = parse_spec("Top::\n /x/\n $edge { $code }\nChild: /x/\n")
            @test last(top_rule(spec).body).kind.code == code
            result = runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "x").value
            @test result == (edge == "=> Child" ? Any[true] : true)
        end
    end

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
