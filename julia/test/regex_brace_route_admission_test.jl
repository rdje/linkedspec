module JuliaRegexBraceRouteAdmission

using JSON3, LinkedSpecJulia, Test

const IDENTITY = "regex-brace-routes.spec"
const ROOT = normpath(joinpath(@__DIR__, "..", ".."))

function source_carriers(source)
    native = parse_spec(source)
    return (
        native,
        parse_spec_with_staged_user_function_definitions(source),
        from_json(SpecFile, JSON3.read(JSON3.write(to_json(native)))),
    )
end

function cli_output(source_option, source, input)
    output, errors = IOBuffer(), IOBuffer()
    status = run_cli([source_option, source, "--input", input]; io = output, err = errors)
    return status, String(take!(output)), String(take!(errors))
end

function semantic_outcome(source)
    return semantic_index(
        source; logical_name = IDENTITY, source_detail_ceiling = SemanticSourceIdentityDetail,
    )
end

@testset "Regex braces through supported Julia routes" begin
    grouped = raw"""return(matches("}", /([})])/))"""
    multiline = "return(matches(\" \", /[é\r\n   }]/))"
    crlf = "Top::\r\n I {\r\n  $multiline\r\n } /x/\r\nNext: /y/"
    quoted = raw"""Top:: I { return(["é{ / }", matches("x", /x/)]) } /x/"""
    valid_cases = (
        ("shared file", read(joinpath(ROOT, "examples", "regex-brace-blocks.spec"), String),
            "x", Any[true, true, true, true, false, 4, "é🦀}"], [2, 13]),
        ("compound file", read(joinpath(ROOT, "examples", "compound-slash-braces.spec"), String),
            "x", Any[4, true], [2, 7]),
        ("explicit", "Top:: I { $grouped } /x/", "x", true, [1, 1]),
        ("standalone", "Top::\n { $grouped } /x/", "x", true, [2, 2]),
        ("action", "Top:: /x/ -> Child { $grouped }\nChild: /y/", "xy", true, [1, 1]),
        ("blind", "Top::AND\n => Child { $grouped }\nChild: /xy/", "xy", true, [2]),
        ("bare", "Top::AND\n Child { $grouped }\nChild: /xy/", "xy", true, [2]),
        ("nested", "Top:: I { if(true) { $grouped } } /x/", "x", true, [1, 1]),
        ("CRLF", crlf, "x", true, [2, 5]),
        ("quoted and ordinary regex", quoted, "x", Any["é{ / }", true], [1, 1]),
    )

    end_of_file = raw"""return(matches("}", /}/))"""
    unfinished = raw"""I { return(matches("}", /[})) }"""
    extra = raw"""I { return(matches("{", /{/)) }"""
    unmatched_open = "rule 'Top' has unbalanced braces: 1 unmatched open"
    invalid_cases = (
        ("explicit EOF", "Top::\n I { $end_of_file", unmatched_open,
            [("I { $end_of_file", 2)], [("Top", 1)]),
        ("standalone EOF", "Top::\n { $end_of_file", unmatched_open,
            [("{ $end_of_file", 2)], [("Top", 1)]),
        ("unfinished pattern", "Top::\n $unfinished\nNext: /}/",
            "rule 'Top': unrecognized body syntax at line 2: )) }",
            [(raw"""I { return(matches("}", /[}""", 2), (")) }", 2)], [("Top", 1), ("Next", 3)]),
        ("extra close", "Top:: $extra }", "rule 'Top': unrecognized body syntax at line 1: }",
            [(extra, 1), ("}", 1)], [("Top", 1)]),
    )

    @testset "physical regex source" begin
        for spec in source_carriers(crlf)
            element = first(top_rule(spec).body)
            @test element.kind isa CodeBlockBodyElementKind && element.kind.code == multiline
            @test element.source == "I {\r\n  $multiline\r\n }"
            @test spec.rules[2].header.line == 6
        end
    end

    project_data = joinpath(ROOT, ".linkedspec-data", "scratch")
    mkpath(project_data)
    mktempdir(project_data) do scratch
        path = joinpath(scratch, IDENTITY)
        request = path_spec_request(IDENTITY)
        options = SpecLoadOptions(scratch)

        for (label, source, input, expected, lines) in valid_cases
            @testset "valid $label" begin
                native, staged, restored = source_carriers(source)
                @test to_json(staged) == to_json(native)
                @test to_json(restored) == to_json(native)
                for spec in (native, staged, restored)
                    @test [element.line for element in top_rule(spec).body] == lines
                    @test validate_spec(spec) === nothing
                    engine = LinkedSpecRuntimeEngine(compile_spec(spec))
                    @test runtime_execute(engine, input).value == expected
                end

                compiled = compile_spec(restored)
                plan = build_generated_rule_plan(compiled)
                @test execute_generated_parser_v2(compiled, plan, input, IDENTITY) == expected
                host = Module(gensym(:RegexBraceEmitted))
                Base.include_string(host, emit_julia_source_v2(compiled, IDENTITY))
                parser = Base.invokelatest(getfield, host, :LinkedSpecGeneratedParser)
                execute = Base.invokelatest(getfield, parser, :execute)
                @test Base.invokelatest(execute, input) == expected

                write(path, source)
                @test load_spec(request, options).source_text == source
                loaded = load_and_compile_spec(request, options)
                @test runtime_parse(create_engine(loaded), input).value == expected
                @test cli_output("--inline-spec", source, input) == (0, JSON3.write(expected) * "\n", "")
                @test cli_output("--spec-file", path, input) == (0, JSON3.write(expected) * "\n", "")

                index = semantic_outcome(Vector{UInt8}(codeunits(source)))
                authority = compilation_authority(index)
                @test (authority.parsed, authority.validated, authority.compiled) == (true, true, true)
                @test compilation_diagnostic(index) === nothing
                @test generated_plan_input(index) !== nothing
            end
        end

        for (label, source, message, bodies, headers) in invalid_cases
            @testset "invalid $label" begin
                native, staged, restored = source_carriers(source)
                expected = SpecValidationException(message)
                for spec in (native, staged, restored)
                    @test [(element.source, element.line) for element in top_rule(spec).body] == bodies
                    @test [(rule.header.label, rule.header.line) for rule in spec.rules] == headers
                    @test_throws expected validate_spec(spec)
                    @test_throws expected validate_spec(spec; strict_syntax = true)
                    @test_throws expected compile_spec(spec)
                end
                @test_throws expected build_generated_rule_plan(compile_spec(staged))
                @test_throws expected emit_julia_source_v2(compile_spec(staged), IDENTITY)

                write(path, source)
                failure = try
                    load_and_compile_spec(request, options)
                catch error
                    error
                end
                @test failure isa SpecPipelineException && failure.stage == ValidateSpecStage &&
                    failure.code == SpecValidationFailedCode && failure.detail == message
                cli_error = (1, "", "linkedspec: parser compilation failed\n")
                @test cli_output("--inline-spec", source, "x") == cli_error
                @test cli_output("--spec-file", path, "x") == cli_error

                for carrier in (source, Vector{UInt8}(codeunits(source)))
                    index = semantic_outcome(carrier)
                    authority = compilation_authority(index)
                    @test (authority.parsed, authority.validated, authority.compiled) == (true, false, false)
                    diagnostic = compilation_diagnostic(index)
                    @test diagnostic !== nothing && diagnostic.code == "semantic_index_validation_failed"
                    @test diagnostic !== nothing && diagnostic.stage == "validate_source" &&
                        diagnostic.message == message
                    @test generated_plan_input(index) === nothing
                    @test !semantic_snapshot(index).has_execution
                end
            end
        end
    end
end

end
