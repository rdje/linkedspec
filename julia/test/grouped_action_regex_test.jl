module JuliaGroupedActionRegex

using LinkedSpecJulia, Test

function runtime_value(code)
    try
        spec = parse_spec("Top::\n I {\n " * code * "\n }")
        return runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "").value
    catch failure
        return failure
    end
end

@testset "Grouped action regex operands" begin
    @testset "call delimiters" begin
        for (subject, pattern) in (
            ("}", raw"([})])"),
            ("{", raw"([({])"),
            ("}", raw"([};)])"),
            ("}/", raw"([})])\/"),
            ("}", raw"([}\])])"),
            ("}", raw"([}')])"),
            ("}", raw"([[:digit:])}])"),
            ("x }", raw"(x) [}]"),
            ("x", raw"(x)"),
        )
            code = "return(matches(\"" * subject * "\", /" * pattern * "/))"
            block = parse_action_block(code)
            @test length(block.statements) == 1
            statement = first(block.statements)
            @test statement.source == code
            @test statement.expr isa ActionCallExpr
            match_call = statement.expr isa ActionCallExpr && length(statement.expr.args) == 1 ?
                only(statement.expr.args).value : nothing
            @test match_call isa ActionCallExpr && length(match_call.args) == 2
            operand = match_call isa ActionCallExpr && length(match_call.args) == 2 ?
                match_call.args[2].value : nothing
            @test operand isa ActionRegexLiteralExpr && operand.pattern == pattern
            @test runtime_value(code) === true
        end
    end

    @testset "statement separators and division" begin
        for separator in ("; ", "\n ")
            parts = ("quotient = /(8, 2)", raw"/([});])/", "return(quotient)")
            code = join(parts, separator)
            block = parse_action_block(code)
            @test Tuple(statement.source for statement in block.statements) == parts
            @test length(block.statements) == 3 && block.statements[2].expr isa ActionRegexLiteralExpr
            @test runtime_value(code) == 4
        end

        for (value, expected) in (
            ("return(/(8, 2))", 4),
            ("return(/(16, /(8, 2)))", 4),
            (raw"""return("/([})])/")""", "/([})])/"),
            (raw"""return(matches("}", /[}]/))""", true),
        )
            @test only(parse_action_block(value).statements).expr isa ActionCallExpr
            @test runtime_value(value) == expected
        end
        @test parse_action_expression(raw"/([})])") isa ActionRawExpr
    end
end

end
