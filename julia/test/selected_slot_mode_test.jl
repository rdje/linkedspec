using Test
using LinkedSpecJulia

@testset "Selected regex slot mode validation" begin
    alternation = RuntimeRegexAlternation(["(?<token>x)", "(?<token>x)"])
    for (mode, expected) in [("scan", "unsupported parse mode 'scan'"),
                             (7, "parse mode must be seek or consume")]
        for input in ("x", "y", "")
            @test_throws RuntimeRegexException(expected) runtime_match(
                alternation, input; parse_mode = mode,
            )
            @test_throws RuntimeRegexException(expected) match_runtime_regex_slot(
                alternation, 1, input; parse_mode = mode,
            )
        end
    end

    @testset "Existing slot and cursor precedence" begin
        @test_throws RuntimeRegexException("regex alternative index -1 is outside 0:1") match_runtime_regex_slot(
            alternation, -1, "éx", 1; parse_mode = "scan",
        )
        @test_throws RuntimeRegexException("regex alternative index 2 is outside 0:1") match_runtime_regex_slot(
            alternation, 2, "x"; parse_mode = 7,
        )
        @test_throws ArgumentError("code-unit offset 1 is not a character boundary") match_runtime_regex_slot(
            alternation, 1, "éx", 1; parse_mode = "scan",
        )
    end

    @testset "Valid modes keep offsets and authored slot identity" begin
        seek = match_runtime_regex_slot(alternation, 1, "éx"; parse_mode = "seek")
        @test seek.alternative_index == 1
        @test (seek.codeunit_start, seek.codeunit_end) == (2, 3)
        @test named_capture(seek, "token") == "x"

        @test match_runtime_regex_slot(alternation, 1, "éx"; parse_mode = ConsumeParseMode) === nothing
        consume = match_runtime_regex_slot(alternation, 1, "éx", 2; parse_mode = ConsumeParseMode)
        @test (consume.alternative_index, consume.codeunit_start) == (1, 2)
        @test match_runtime_regex_slot(alternation, 1, "y"; parse_mode = SeekParseMode) === nothing
        @test match_runtime_regex_slot(alternation, 1, ""; parse_mode = "consume") === nothing

        clamped = match_runtime_regex_slot(alternation, 1, "x", -1)
        @test clamped.codeunit_start == 0
        @test match_runtime_regex_slot(alternation, 1, "x", typemax(Int)) === nothing
        zero_width = match_runtime_regex_slot(RuntimeRegexAlternation([raw"^$"]), 0, "";
            parse_mode = ConsumeParseMode)
        @test (zero_width.codeunit_start, zero_width.codeunit_end) == (0, 0)
    end
end
