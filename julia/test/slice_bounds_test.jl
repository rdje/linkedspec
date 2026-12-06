using Test
using JSON3
using LinkedSpecJulia

@testset "Julia slice and drop bounds" begin
    maximum = string(typemax(Int))
    adjacent = string(typemax(Int) - 1)
    cases = (
        ("drop maximum", "drop_front([1,2], $maximum)", Any[]),
        ("drop receiver maximum", "[1,2].drop_front($maximum)", Any[]),
        ("drop adjacent", "drop_front([1,2], $adjacent)", Any[]),
        ("drop empty", "drop_front([], $maximum)", Any[]),
        ("drop zero", "drop_front([1,2], 0)", Any[1,2]),
        ("drop omitted", "drop_front([1,2])", Any[2]),
        ("drop negative", "drop_front([1,2], -1)", Any[2]),
        ("drop fractional", "drop_front([1,2], 1.5)", Any[2]),
        ("drop back maximum", "drop_back([1,2], $maximum)", Any[]),
        ("take maximum", "take([1,2], $maximum)", Any[1,2]),
        ("take last maximum", "take_last([1,2], $maximum)", Any[1,2]),
        ("slice maximum", "slice([1,2], 1, $maximum)", Any[2]),
        ("slice receiver maximum", "[1,2].slice(1, $maximum)", Any[2]),
        ("slice adjacent", "slice([1,2,3], 2, $adjacent)", Any[3]),
        ("slice start zero", "slice([1,2], 0, $maximum)", Any[1,2]),
        ("slice exact end", "slice([1,2], 2, $maximum)", Any[]),
        ("slice beyond end", "slice([1,2], $maximum, $maximum)", Any[]),
        ("slice empty", "slice([], 0, $maximum)", Any[]),
        ("slice omitted", "slice([1,2], 1)", Any[2]),
        ("slice zero width", "slice([1,2], 1, 0)", Any[]),
        ("slice negative start", "slice([1,2], -1, 1)", Any[1]),
        ("slice fractional width", "slice([1,2], 1, 1.5)", Any[2]),
        ("substr maximum", "substr(\"ab\", 1, $maximum)", "b"),
        ("substr receiver maximum", "\"ab\".substr(1, $maximum)", "b"),
        ("substr adjacent with Unicode", "substr(\"a🙂éZ\", 2, $adjacent)", "éZ"),
        ("substr Unicode maximum", "substr(\"a🙂é\", 1, $maximum)", "🙂é"),
        ("substr start zero", "substr(\"ab\", 0, $maximum)", "ab"),
        ("substr exact end", "substr(\"ab\", 2, $maximum)", ""),
        ("substr beyond end", "substr(\"ab\", $maximum, $maximum)", ""),
        ("substr empty", "substr(\"\", 0, $maximum)", ""),
        ("substr omitted", "substr(\"ab\", 1)", "b"),
        ("substr zero width", "substr(\"ab\", 1, 0)", ""),
        ("substr negative start", "substr(\"ab\", -1, 1)", "a"),
        ("substr fractional width", "substr(\"ab\", 1, 1.5)", ""),
    )

    function carriers(action)
        parsed = parse_spec("Top::\n /x/ -> Done { $action }\n\nDone::\n /x/\n")
        return (parsed, from_json(SpecFile, JSON3.read(JSON3.write(to_json(parsed)))))
    end

    for (name, expression, expected) in cases
        @testset "$name" begin
            for spec in carriers("return($expression)")
                result = runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "x")
                @test isequal(result.value, expected)
                @test result.matched && result.cursor_codeunit == 1
            end
        end
    end

    @testset "slice results keep the source detached" begin
        action = "items = [[1],[2]]; result = items.slice(1, $maximum); " *
            "result[0][0] = 9; return([items, result])"
        for spec in carriers(action)
            result = runtime_execute(LinkedSpecRuntimeEngine(compile_spec(spec)), "x")
            @test result.value == Any[Any[Any[1],Any[2]], Any[Any[9]]]
        end
    end

    @testset "out-of-range conversion remains distinct from clipping" begin
        for expression in (
            "drop_front([1,2], 100000000000000000000.0)",
            "slice([1,2], 1, 100000000000000000000.0)",
            "substr(\"ab\", 1, 100000000000000000000.0)",
        )
            for spec in carriers("return($expression)")
                engine = LinkedSpecRuntimeEngine(compile_spec(spec))
                @test_throws "InexactError: Int64(1.0e20)" runtime_execute(engine, "x")
            end
        end
    end
end
