using Test
using JSON3
using LinkedSpecJulia

@testset "Julia input_slice signature" begin
    fixture_path = joinpath(@__DIR__, "..", "..", "tests", "fixtures", "input_slice_arity_cases.json")
    fixture = JSON3.read(read(fixture_path, String))
    function source_for(expression)
        return "Top::\n -> Done { return($expression) }\n\nDone:\n /x/\n$(fixture.rules)"
    end
    function carriers(expression)
        spec = parse_spec(source_for(expression))
        restored = from_json(SpecFile, JSON3.read(JSON3.write(to_json(spec))))
        return (spec, restored)
    end

    for row in fixture.valid
        @testset "$(row.id)" begin
            for spec in carriers(row.expression)
                events = String[]
                result = runtime_parse(
                    LinkedSpecRuntimeEngine(compile_spec(spec)), get(row, :input, "xabc");
                    diagnostic_output_sink = event -> push!(events, event.message),
                )
                @test result.value == row.expected
                @test result.matched && result.cursor_codeunit == 1
                @test join(events) == get(row, :output, "")
            end
        end
    end

    for row in fixture.invalid
        @testset "$(row.id)" begin
            for spec in carriers(row.expression)
                @test_throws "helper_arity_mismatch: helper_name=input_slice actual_arity=$(row.actual_arity)" compile_spec(spec)
            end
        end
    end

    @testset "receiver and attached block are rejected" begin
        for spec in carriers("call(SliceStart).input_slice(1, 2)")
            @test_throws "input_slice_receiver_unsupported" compile_spec(spec)
        end
        block_source = replace(source_for("input_slice(1, 2)"),
            "return(input_slice(1, 2))" => "input_slice(1, 2) { print(\"block\") }")
        @test_throws "callable_contract_rejected" compile_spec(parse_spec(block_source))
    end

    @testset "native runtime defends against unvalidated compiled calls" begin
        for (expression, code) in [
            ("input_slice(call(SliceStart))", "helper_arity_mismatch"),
            ("call(SliceStart).input_slice(1, 2)", "input_slice_receiver_unsupported"),
        ]
            compiled = compile_spec(parse_spec(source_for("input_slice(1, 2)")))
            edge = only(compiled_rule(compiled, "Top").action_edges)
            body = edge.action_payload.action_ast
            body.statements[1] = parse_action_statement("return($expression)")
            events = String[]
            caught = try
                runtime_parse(LinkedSpecRuntimeEngine(compiled), "xabc";
                    diagnostic_output_sink = event -> push!(events, event.message))
                nothing
            catch error
                error
            end
            @test caught isa RuntimeInterpreterException
            if caught isa RuntimeInterpreterException
                @test caught.diagnostic !== nothing
                if caught.diagnostic !== nothing
                    @test caught.diagnostic.code == code
                    @test caught.diagnostic.helper_name == "input_slice"
                    @test caught.diagnostic.rule_label == "Top"
                    if code == "helper_arity_mismatch"
                        @test caught.diagnostic.actual_arity == 1
                        @test caught.diagnostic.expected_arity == "exactly 2 positional arguments"
                    end
                end
            end
            @test isempty(events)
        end
    end
end
