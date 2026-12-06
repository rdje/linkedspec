using Test
using JSON3
using LinkedSpecJulia

function _attached_switch_fixture_source(action)
    return "Top::\n /x/ -> Done { result = 0\n$action\nreturn(result) }\n\n" *
        "Done::\n /x/\n"
end

function _attached_switch_fixture_compile(action)
    return compile_spec(parse_spec_with_staged_user_function_definitions(
        _attached_switch_fixture_source(action),
    ))
end

function _attached_switch_scalar_offset(action, utf16_offset)
    units = transcode(UInt16, action)
    return length(transcode(String, units[1:utf16_offset]))
end

@testset "Complete attached switch body" begin
    fixture_path = joinpath(
        @__DIR__, "..", "..", "dart", "test", "fixtures", "attached_switch_contract.json",
    )
    fixture = JSON3.read(read(fixture_path, String))
    @test length(fixture.cases) == 26
    for row in fixture.cases
        @testset "$(row.id)" begin
            action = String(row.action)
            if haskey(row, :reject)
                caught = try
                    parse_action_block(action)
                    nothing
                catch error
                    error
                end
                @test caught isa ActionParseException
                if caught isa ActionParseException
                    @test caught.code == row.reject.code
                    @test caught.stage == "action_parse"
                    @test [caught.source_span.start, caught.source_span.stop] == row.reject.span
                    @test to_json(caught)["source_span"]["unit"] == row.reject.span_unit
                end
                @test_throws ActionParseException _attached_switch_fixture_compile(action)
            else
                resolved = resolve_action_block_contracts(parse_action_block(action))
                @test [(d.code, d.source_span.start, d.source_span.stop) for d in resolved.diagnostics] == [
                    (String(d.code), _attached_switch_scalar_offset(action, d.span[1]),
                        _attached_switch_scalar_offset(action, d.span[2])) for d in row.diagnostics
                ]
                engine = LinkedSpecRuntimeEngine(_attached_switch_fixture_compile(action))
                if haskey(row, :runtime_error)
                    @test_throws "unsupported runtime helper '$(row.runtime_error.name)' in rule Top" runtime_execute(engine, "x")
                else
                    @test runtime_execute(engine, "x").value == row.value
                end
            end
        end
    end

    @testset "Side effects and fallback order" begin
        effectful = """
        selector = 0; probe = 0; log = "";
        switch(selector = num_add(selector, 1)) {
          log = cat(log, "before");
          case(1) { log = cat(log, ":selected") }
          log = cat(log, ":after");
          case(probe = num_add(probe, 1)) { log = "late-case" }
          default { log = "late-default" }
        }
        return([selector, probe, log])
        """
        fallback = """
        switch(0) {
          default { result = 9 }
          case(1) { result = 7 };
          result = num_add(result, 1);
        }
        """
        for (action, expected) in [(effectful, [1, 0, "before:selected:after"]), (fallback, 10)]
            engine = LinkedSpecRuntimeEngine(_attached_switch_fixture_compile(action))
            @test runtime_execute(engine, "x").value == expected
        end

        @test_throws ActionParseException _attached_switch_fixture_compile(
            "switch(mystery_probe(1)) { default {} default {} }",
        )
    end
end
