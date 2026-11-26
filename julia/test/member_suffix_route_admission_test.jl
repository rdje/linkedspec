module JuliaMemberSuffixRouteAdmission

using JSON3, LinkedSpecJulia, Test

const IDENTITY = "member-suffix-routes.spec"
const ROOT = normpath(joinpath(@__DIR__, "..", ".."))

function outcome(operation)
    try
        return operation()
    catch failure
        return failure
    end
end

function cli_result(arguments)
    output = IOBuffer()
    errors = IOBuffer()
    status = run_cli(arguments; io = output, err = errors)
    return status, String(take!(output)), String(take!(errors))
end

function assert_rejection(operation, message)
    failure = outcome(operation)
    @test failure isa SpecValidationException
    @test failure isa Exception && sprint(showerror, failure) == message
end

function assert_semantic_rejection(source, message)
    index = semantic_index(
        source; logical_name = IDENTITY, source_detail_ceiling = SemanticSourceIdentityDetail,
    )
    authority = compilation_authority(index)
    @test (authority.parsed, authority.validated, authority.compiled) == (true, false, false)
    diagnostic = compilation_diagnostic(index)
    @test diagnostic !== nothing && diagnostic.code == "semantic_index_validation_failed"
    @test diagnostic !== nothing && diagnostic.stage == "validate_source" && diagnostic.message == message
    @test generated_plan_input(index) === nothing
    @test !semantic_snapshot(index).has_execution
end

function assert_generated_value(compiled, expected)
    @test execute_generated_parser_v2(compiled, build_generated_rule_plan(compiled), "x", IDENTITY) == expected
    source = emit_julia_source_v2(compiled, IDENTITY)
    host = Module(gensym(:MemberSuffixEmitted))
    Base.include_string(host, source)
    parser = Base.invokelatest(getfield, host, :LinkedSpecGeneratedParser)
    execute = Base.invokelatest(getfield, parser, :execute)
    @test Base.invokelatest(execute, "x") == expected
end

@testset "Member suffix behavior through supported Julia routes" begin
    inline = raw"""Top:: /x/ -> Top { return("ok") }"""
    lifecycle = "Top::\n /x/ -> Top { set(result, \"ok\") }\n E { return(\"exit\") }"
    compact = raw"""Top:: /x/ -> Top .return("ok")"""
    cases = (
        ("inline", inline, inline * " unexpected", "unexpected", 1, "ok"),
        ("lifecycle", lifecycle, lifecycle * " garbage", "garbage", 3, "exit"),
        ("compact", compact, "Top:: /x/ -> Top .Töp()", ".Töp()", 1, "ok"),
    )

    project_data = joinpath(ROOT, ".linkedspec-data", "scratch")
    mkpath(project_data)
    mktempdir(project_data) do scratch
        for (label, valid, invalid, tail, line, expected) in cases
            @testset "$label" begin
                message = "rule 'Top': unrecognized body syntax at line $line: $tail"
                parsed = parse_spec(invalid)
                for spec in (
                    parsed,
                    parse_spec_with_staged_user_function_definitions(invalid),
                    from_json(SpecFile, JSON3.read(JSON3.write(to_json(parsed)))),
                )
                    raw_members = filter(element -> element.kind isa RawBodyElementKind, top_rule(spec).body)
                    @test [(element.source, element.line) for element in raw_members] == [(tail, line)]
                    assert_rejection(() -> validate_spec(spec), message)
                    assert_rejection(() -> validate_spec(spec; strict_syntax = true), message)
                    assert_rejection(() -> compile_spec(spec), message)
                end
                assert_rejection(() -> build_generated_rule_plan(compile_spec(parsed)), message)
                assert_rejection(() -> emit_julia_source_v2(compile_spec(parsed), IDENTITY), message)
                assert_semantic_rejection(invalid, message)
                assert_semantic_rejection(Vector{UInt8}(codeunits(invalid)), message)

                filename = "$label.spec"
                path = joinpath(scratch, filename)
                request = path_spec_request(filename)
                options = SpecLoadOptions(scratch)
                write(path, invalid)
                @test load_spec(request, options).source_text == invalid
                failure = outcome(() -> load_and_compile_spec(request, options))
                @test failure isa SpecPipelineException
                @test failure isa SpecPipelineException && failure.stage == ValidateSpecStage &&
                    failure.code == SpecValidationFailedCode && failure.detail == message

                for args in (["--inline-spec", invalid], ["--spec-file", path])
                    @test cli_result([args; "--input"; "x"]) ==
                        (1, "", "linkedspec: parser compilation failed\n")
                end

                write(path, valid * " # accepted comment")
                loaded = load_and_compile_spec(request, options)
                @test runtime_parse(create_engine(loaded), "x").value == expected
                @test cli_result(["--spec-file", path, "--input", "x"]) ==
                    (0, JSON3.write(expected) * "\n", "")
                for source in (valid, valid * " # accepted comment")
                    spec = parse_spec_with_staged_user_function_definitions(source)
                    @test validate_spec(spec; strict_syntax = true) === nothing
                    compiled = compile_spec(spec)
                    @test runtime_execute(LinkedSpecRuntimeEngine(compiled), "x").value == expected
                    assert_generated_value(compiled, expected)
                    index = semantic_index(
                        source; logical_name = IDENTITY, source_detail_ceiling = SemanticSourceIdentityDetail,
                    )
                    authority = compilation_authority(index)
                    @test (authority.parsed, authority.validated, authority.compiled) == (true, true, true)
                    @test compilation_diagnostic(index) === nothing
                    @test generated_plan_input(index) !== nothing
                end
            end
        end
    end

    @testset "preceding action error and header-like suffix are both preserved" begin
        tail = "Child::AND /x/"
        for (action, expected_code) in (
            (
                raw"""value = observe_recognition(observation["nested"], call(Child))""",
                "source_location_recursive_observation_target",
            ),
            (
                "value = observe_recognition(observation, dynamic_child)",
                "source_location_recursive_observation_operand",
            ),
        )
            spec = parse_spec("Top:: I { $action } $tail")
            @test [(element.source, element.line) for element in top_rule(spec).body
                   if element.kind isa RawBodyElementKind] == [(tail, 1)]
            previous = outcome(() -> parse_action_block(action))
            @test previous isa Exception && occursin(expected_code, sprint(showerror, previous))
            for operation in (validate_spec, spec -> validate_spec(spec; strict_syntax = true), compile_spec)
                failure = outcome(() -> operation(spec))
                @test failure isa typeof(previous) && sprint(showerror, failure) == sprint(showerror, previous)
            end
        end

        valid_action = parse_spec("Top:: I { return(true) } $tail")
        assert_rejection(() -> validate_spec(valid_action),
            "rule 'Top': unrecognized body syntax at line 1: $tail")
    end
end

end
