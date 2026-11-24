module JuliaStagedDiagnosticByteLimits

using Test
using JSON3
using LinkedSpecJulia

const J = LinkedSpecJulia
const ROOT = normpath(joinpath(@__DIR__, "..", ".."))
const FIXTURE = JSON3.read(read(joinpath(ROOT, "tests", "fixtures",
    "staged_diagnostic_byte_cases.json"), String), Dict{String,Any})
const CONTRACT = JSON3.read(read(joinpath(ROOT, "capability_conformance",
    "staged_ast_enrichment_contract.json"), String), Dict{String,Any})
const TERMINAL = Dict{String,Any}(
    "code" => "staged_diagnostic_limit_exceeded", "phase" => "execute",
)

json_bytes(value) = ncodeunits(JSON3.write(value))
case_row(maximum; markers = 1, entry = nothing) = Dict{String,Any}(
    "caller_bytes" => maximum, "markers" => markers,
    "failure_policy" => "keep_text", "mode" => "flat",
    (entry === nothing ? Pair{String,Any}[] : ["entry_bytes" => entry])...,
)

function marker(data, text, start; policy = data["failure_policy"],
    result_policy = nothing, into = nothing)
    value = deepcopy(FIXTURE["marker"])
    sidecar = value["staged_parse_job_v2"]
    sidecar["text"] = text
    sidecar["failure_policy"] = policy
    sidecar["provenance"]["start"] = start
    sidecar["provenance"]["end"] = start + length(text)
    result_policy === nothing || (sidecar["result_policy"] = result_policy)
    into === nothing || (sidecar["into"] = into)
    return value
end

struct Harness
    api::Symbol
    data::Dict{String,Any}
    registry::J._FrozenStagedRegistry
    calls::Base.RefValue{Int}
    entry_maximum::Int
    cancelled::Function
    clock::Function
end

function harness(api, data; behavior = :failure,
    detail_character = FIXTURE["failure"]["detail_character"],
    bad_probe = :none, probe_when = :entry)
    snapshot = deepcopy(CONTRACT["resolution_snapshot"])
    entry_maximum = 0
    for entry in snapshot["entries"]
        if entry["resolved_spec_id"] == "registry:expr-v2"
            haskey(data, "entry_bytes") &&
                (entry["ceilings"]["max_diagnostic_bytes"] = data["entry_bytes"])
            entry_maximum = entry["ceilings"]["max_diagnostic_bytes"]
        end
    end
    calls = Ref(0)
    callback = function(request, _context)
        calls[] += 1
        if behavior == :success || (behavior == :success_after_first && calls[] > 1)
            return J._staged_child_success("ok")
        elseif behavior == :cycle
            return J._staged_child_success(marker(data, "x", 0; policy = "fail"))
        elseif behavior == :preflight_after_spending && request["text"] != "a"
            return J._staged_child_success(marker(data, "b", 1; policy = "fail"))
        elseif behavior == :growing_chain && request["stage_depth"] <= 2
            depth = request["stage_depth"]
            return J._staged_child_success(marker(data, repeat("x", 8 - 2 * depth), depth))
        elseif data["mode"] == "lineage" && request["stage_depth"] == 1
            return J._staged_child_success(marker(data, "x", 1))
        end
        return J._staged_child_failure(Dict{String,Any}(
            "code" => FIXTURE["failure"]["code"],
            "detail" => repeat(detail_character, FIXTURE["failure"]["detail_length"]),
        ))
    end
    registry = J._freeze_staged_registry(snapshot, Dict{String,Function}(
        entry["compiled_authority"] => callback for entry in snapshot["entries"]))
    cancel_checks, clock_checks = Ref(0), Ref(0)
    invalid_at = probe_when == :entry ? 1 : 2
    cancelled = function(_token)
        cancel_checks[] += 1
        return bad_probe == :cancelled && cancel_checks[] >= invalid_at ? 0 : false
    end
    clock = function()
        clock_checks[] += 1
        return bad_probe == :clock && clock_checks[] >= invalid_at ? -1 : 0
    end
    return Harness(api, data, registry, calls, entry_maximum, cancelled, clock)
end

function input(h)
    return Dict{String,Any}("nodes" => Any[
        marker(h.data, h.data["mode"] == "lineage" ? "xxx" : "x", index)
        for index in 0:(h.data["markers"] - 1)
    ])
end

function execute(h, ast)
    options = deepcopy(FIXTURE["options"])
    options["caller_ceilings"]["max_diagnostic_bytes"] = h.data["caller_bytes"]
    if h.api == :one_depth
        return to_json(J._enrich_staged_current_depth(h.registry, ast, options))
    end
    authority = J._StagedRecursiveAuthority(deepcopy(FIXTURE["recursive"]),
        h.cancelled, h.clock)
    return to_json(J._enrich_staged_recursively(h.registry, ast, options, authority))
end

function captured(operation)
    try
        return (result = operation(), error = nothing)
    catch error
        return (result = nothing, error = error)
    end
end

function expect_terminal(h; ast = input(h), calls = 1)
    before = deepcopy(ast)
    observed = captured(() -> execute(h, ast))
    @test observed.result === nothing
    @test observed.error isa J.StagedAstEnrichmentException
    if observed.error isa J.StagedAstEnrichmentException
        record = to_json(observed.error)
        @test record == TERMINAL
        @test json_bytes(record) == 61
        @test json_bytes(record) <= 128
        @test ncodeunits(sprint(showerror, observed.error)) <= 128
        # A nonterminal record must obey its ordinary grant; the terminal has
        # the separate fixed transport authority selected by ADR0143.
        @test record == TERMINAL || json_bytes(record) <= h.data["caller_bytes"]
    end
    @test h.calls[] == calls
    @test ast == before
end

function expect_budget(h, result, count, code)
    diagnostics = result["diagnostics"]
    @test length(diagnostics) == count
    remaining = h.data["caller_bytes"]
    for diagnostic in diagnostics
        @test diagnostic["code"] == code
        size = json_bytes(diagnostic)
        @test size <= min(h.entry_maximum, remaining)
        remaining -= size
        if code == "staged_diagnostic_truncated"
            @test Set(keys(diagnostic)) == Set([
                "code", "phase", "stage_chain", "job_id", "maximum_bytes",
            ])
        end
    end
    if h.api == :recursive
        @test result["resources"]["remaining_diagnostic_bytes"] == remaining
    end
end

@testset verbose = true "Julia staged diagnostic hard caps" begin
    for api in (:one_depth, :recursive)
        for original in FIXTURE["cases"]
            data = deepcopy(original)
            @testset "$(api) original $(data["id"])" begin
                h = harness(api, data)
                maximum = data["caller_bytes"]
                if maximum == 0
                    observed = captured(() -> execute(h, input(h)))
                    @test observed.result === nothing
                    @test observed.error isa J.StagedAstEnrichmentException
                    if observed.error isa J.StagedAstEnrichmentException
                        @test to_json(observed.error)["code"] == "staged_registry_snapshot_invalid"
                    end
                    @test h.calls[] == 0
                elseif api == :one_depth && data["mode"] == "lineage"
                    result = execute(h, input(h))
                    @test isempty(result["diagnostics"])
                    @test result["ast"]["nodes"][1]["kind"] == "STAGED_PARSE_JOB_MARKER"
                    @test h.calls[] == 1
                elseif maximum >= 256 && !haskey(data, "entry_bytes")
                    result = execute(h, input(h))
                    expect_budget(h, result, data["markers"], maximum == 256 ?
                        "staged_diagnostic_truncated" : "staged_child_failed")
                    @test h.calls[] == data["markers"]
                else
                    expect_terminal(h; calls = data["mode"] == "lineage" ? 2 : 1)
                end
            end
        end
        @testset "$(api) exact fallback189" begin
            h = harness(api, case_row(189))
            result = execute(h, input(h))
            expect_budget(h, result, 1, "staged_diagnostic_truncated")
            @test json_bytes(only(result["diagnostics"])) == 189
        end
        @testset "$(api) one byte short188" begin
            expect_terminal(harness(api, case_row(188)))
        end
        @testset "$(api) success after zero" begin
            h = harness(api, case_row(189; markers = 2); behavior = :success_after_first)
            result = execute(h, input(h))
            expect_budget(h, result, 1, "staged_diagnostic_truncated")
            @test result["ast"]["nodes"] == ["x", "ok"]
            @test h.calls[] == 2
        end
        @testset "$(api) failure after zero" begin
            expect_terminal(harness(api, case_row(189; markers = 2)); calls = 2)
        end
        @testset "$(api) entry narrowing" begin
            h = harness(api, case_row(4096; markers = 2, entry = 256))
            result = execute(h, input(h))
            expect_budget(h, result, 2, "staged_diagnostic_truncated")
            @test [get(d, "maximum_bytes", nothing) for d in result["diagnostics"]] == [256, 256]
            @test h.calls[] == 2
        end
        for maximum in (64, 4096)
            @testset "$(api) prepared collision$(maximum)" begin
                h = harness(api, case_row(maximum))
                into = repeat("field", 200)
                ast = Dict{String,Any}("payload" => marker(h.data, "x", 0;
                    result_policy = "sibling_field", into = into), into => "existing")
                if maximum == 64
                    expect_terminal(h; ast = ast, calls = 0)
                else
                    observed = captured(() -> execute(h, ast))
                    @test observed.result === nothing
                    @test observed.error isa J.StagedAstEnrichmentException
                    if observed.error isa J.StagedAstEnrichmentException
                        @test to_json(observed.error)["code"] == "staged_stitch_target_collision"
                        @test json_bytes(to_json(observed.error)) <= maximum
                    end
                    @test h.calls[] == 0
                end
            end
        end
        @testset "$(api) accented full diagnostic" begin
            h = harness(api, case_row(4096); detail_character = "é")
            result = execute(h, input(h))
            expect_budget(h, result, 1, "staged_child_failed")
            record = only(result["diagnostics"])
            @test json_bytes(record) > length(JSON3.write(record))
        end
        @testset "$(api) four-byte detail needs fallback" begin
            h = harness(api, case_row(4096); detail_character = "🧭")
            result = execute(h, input(h))
            expect_budget(h, result, 1, "staged_diagnostic_truncated")
            @test get(only(result["diagnostics"]), "maximum_bytes", nothing) == 4096
        end
    end
    for maximum in (64, 4096)
        @testset "recursive static preflight$(maximum)" begin
            h = harness(:recursive, case_row(maximum); behavior = :cycle)
            ast = Dict{String,Any}("nodes" => Any[marker(h.data, "x", 0; policy = "fail")])
            if maximum == 64
                expect_terminal(h; ast = ast)
            else
                observed = captured(() -> execute(h, ast))
                @test observed.result === nothing
                @test observed.error isa J.StagedAstEnrichmentException
                if observed.error isa J.StagedAstEnrichmentException
                    @test to_json(observed.error)["code"] == "staged_cycle"
                    @test json_bytes(to_json(observed.error)) <= maximum
                end
                @test h.calls[] == 1
            end
        end
    end
    @testset "recursive preflight after spending" begin
        h = harness(:recursive, case_row(512; markers = 2); behavior = :preflight_after_spending)
        ast = Dict{String,Any}("nodes" => Any[marker(h.data, "a", 0),
            marker(h.data, "b", 1; policy = "fail")])
        expect_terminal(h; ast = ast, calls = 2)
    end
    for maximum in (64, 4096)
        @testset "recursive growing chain$(maximum)" begin
            h = harness(:recursive, case_row(maximum); behavior = :growing_chain)
            ast = Dict{String,Any}("nodes" => Any[marker(h.data, repeat("x", 8), 0)])
            if maximum == 64
                expect_terminal(h; ast = ast, calls = 3)
            else
                result = execute(h, ast)
                expect_budget(h, result, 1, "staged_child_failed")
                @test length(only(result["diagnostics"])["stage_chain"]) == 2
                @test h.calls[] == 3
            end
        end
    end
    for bad_probe in (:cancelled, :clock), probe_when in (:entry, :post), maximum in (64, 4096)
        @testset "prepared $(bad_probe) probe $(probe_when)$(maximum)" begin
            h = harness(:recursive, case_row(maximum); behavior = :success,
                bad_probe = bad_probe, probe_when = probe_when)
            calls = probe_when == :entry ? 0 : 1
            if maximum == 64
                expect_terminal(h; calls = calls)
            else
                ast = input(h)
                before = deepcopy(ast)
                observed = captured(() -> execute(h, ast))
                @test observed.result === nothing
                @test observed.error isa J.StagedAstEnrichmentException
                if observed.error isa J.StagedAstEnrichmentException
                    record = to_json(observed.error)
                    @test record["code"] == "staged_registry_snapshot_invalid"
                    @test record["snapshot_component"] == string(bad_probe, "_callback")
                    @test json_bytes(record) <= maximum
                end
                @test h.calls[] == calls
                @test ast == before
            end
        end
    end
end

end # module
