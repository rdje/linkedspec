module JuliaCompactArgumentRouteAdmission

using JSON3, LinkedSpecJulia, Test

const IDENTITY = "compact-argument-routes.spec"

function parsed_routes(source)
    native = parse_spec(source)
    staged = parse_spec_with_staged_user_function_definitions(source)
    restored = from_json(SpecFile, JSON3.read(JSON3.write(to_json(native))))
    return (native, staged, restored)
end

function failure_of(operation)
    try
        operation()
    catch failure
        return failure
    end
    return nothing
end

function cli_output(args, input)
    output, errors = IOBuffer(), IOBuffer()
    status = run_cli([args; "--input"; input]; io = output, err = errors)
    return status, String(take!(output)), String(take!(errors))
end

function semantic_outcome(source)
    return semantic_index(
        source; logical_name = IDENTITY, source_detail_ceiling = SemanticSourceIdentityDetail,
    )
end

function check_validation_error(operation, message)
    failure = failure_of(operation)
    @test failure isa SpecValidationException
    @test failure isa SpecValidationException && sprint(showerror, failure) == message
end

@testset "Compact arguments through supported Julia routes" begin
    value = "é\r\n  )"
    argument = "\"$value\""
    inline = raw"""Top:: I.return(["(", ")", matches("{/", /\{\//), /(8, 2)])"""
    condition = raw"""matches(")", /\)/)"""
    attached = "Top::\n /x/ -> Child .when(\n  $condition\n ) " *
        "{ return(\"yes\") }.otherwise { return(\"no\") }\nChild: /y/"
    valid_cases = (
        ("inline", inline, "", Any["(", ")", true, 4]),
        ("lifecycle", "Top::\n I.return($argument) /x/\nNext: /y/", "x", value),
        ("action", "Top:: /x/ -> Child .return($argument)\nChild: /y/", "xy", value),
        ("blind", "Top::AND\n => Child .return($argument)\nChild: /xy/", "xy", value),
        ("bare", "Top::AND\n Child .return($argument)\nChild: /xy/", "xy", value),
        ("continuation", "Top::\n /x/ -> Child\n .return($argument)\nChild: /y/", "xy", value),
        ("body", "Top:: /x/ .test($argument) E { return(\"body\") }\nChild: /y/", "x", "body"),
        ("condition", attached, "xy", "yes"),
    )
    invalid_cases = (
        ("lifecycle", "Top::\n", "I.return(\"unfinished", 2, "Next", "x", "x"),
        ("continuation", "Top::\n /x/ -> Child\n", ".return(\"unfinished", 3, "Child", "y", "xy"),
    )

    project_data = joinpath(@__DIR__, "..", "..", ".linkedspec-data", "scratch")
    mkpath(project_data)
    mktempdir(project_data) do scratch
        path = joinpath(scratch, IDENTITY)
        request = path_spec_request(IDENTITY)
        options = SpecLoadOptions(scratch)

        for (label, source, input, expected) in valid_cases
            @testset "valid $label" begin
                native, staged, restored = parsed_routes(source)
                @test to_json(staged) == to_json(native)
                @test to_json(restored) == to_json(native)
                for spec in (native, staged, restored)
                    @test validate_spec(spec) === nothing
                    engine = LinkedSpecRuntimeEngine(compile_spec(spec))
                    @test runtime_execute(engine, input).value == expected
                end

                compiled = compile_spec(restored)
                plan = build_generated_rule_plan(compiled)
                @test execute_generated_parser_v2(compiled, plan, input, IDENTITY) == expected
                host = Module(gensym(:CompactArgumentEmitted))
                Base.include_string(host, emit_julia_source_v2(compiled, IDENTITY))
                parser = Base.invokelatest(getfield, host, :LinkedSpecGeneratedParser)
                execute = Base.invokelatest(getfield, parser, :execute)
                @test Base.invokelatest(execute, input) == expected

                write(path, source)
                @test load_spec(request, options).source_text == source
                loaded = load_and_compile_spec(request, options)
                @test runtime_parse(create_engine(loaded), input).value == expected
                for args in (["--inline-spec", source], ["--spec-file", path])
                    @test cli_output(args, input) == (0, JSON3.write(expected) * "\n", "")
                end

                index = semantic_outcome(Vector{UInt8}(codeunits(source)))
                authority = compilation_authority(index)
                @test (authority.parsed, authority.validated, authority.compiled) == (true, true, true)
                @test compilation_diagnostic(index) === nothing
                @test generated_plan_input(index) !== nothing
            end
        end

        for (label, prefix, unfinished, line, following, pattern, input) in invalid_cases
            @testset "unfinished $label" begin
                source = prefix * " $unfinished\n$following: /$pattern/ I.return(\")\")"
                message = "rule 'Top': unrecognized body syntax at line $line: $unfinished"
                native, staged, restored = parsed_routes(source)
                for spec in (native, staged, restored)
                    raw_members = [(element.source, element.line) for element in top_rule(spec).body
                                   if element.kind isa RawBodyElementKind]
                    @test raw_members == [(unfinished, line)]
                    @test [(rule.header.label, rule.header.line) for rule in spec.rules] ==
                        [("Top", 1), (following, line + 1)]
                    check_validation_error(() -> validate_spec(spec), message)
                    check_validation_error(() -> validate_spec(spec; strict_syntax = true), message)
                    check_validation_error(() -> compile_spec(spec), message)
                end
                check_validation_error(() -> build_generated_rule_plan(compile_spec(staged)), message)
                check_validation_error(() -> emit_julia_source_v2(compile_spec(staged), IDENTITY), message)

                write(path, source)
                failure = failure_of(() -> load_and_compile_spec(request, options))
                @test failure isa SpecPipelineException
                @test failure isa SpecPipelineException && failure.stage == ValidateSpecStage &&
                    failure.code == SpecValidationFailedCode && failure.detail == message
                for args in (["--inline-spec", source], ["--spec-file", path])
                    @test cli_output(args, input) == (1, "", "linkedspec: parser compilation failed\n")
                end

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
