# DART-STARTUP-READING.2.17.1.1: private admitted-API accounting probe.
using JSON3
using LinkedSpecJulia

function main(args)
    fixture = JSON3.read(read(args[1], String), Dict{String,Any})
    contract = JSON3.read(read(args[2], String), Dict{String,Any})
    for row in fixture["cases"]
        snapshot = deepcopy(contract["resolution_snapshot"])
        for entry in snapshot["entries"]
            if haskey(row, "entry_bytes") && entry["resolved_spec_id"] == "registry:expr-v2"
                entry["ceilings"]["max_diagnostic_bytes"] = row["entry_bytes"]
            end
        end
        marker = function(text, start)
            value = deepcopy(fixture["marker"])
            sidecar = value["staged_parse_job_v2"]
            sidecar["text"] = text
            sidecar["failure_policy"] = row["failure_policy"]
            sidecar["provenance"]["start"] = start
            sidecar["provenance"]["end"] = start + length(text)
            return value
        end
        calls = Ref(0)
        requests = Any[]
        callback = function(request, _context)
            calls[] += 1
            push!(requests, Dict{String,Any}(
                "depth" => request["stage_depth"], "text" => request["text"],
                "stage_chain" => deepcopy(request["stage_chain"]),
            ))
            if row["mode"] == "lineage" && request["stage_depth"] == 1
                return LinkedSpecJulia._staged_child_success(marker("x", 1))
            end
            failure = fixture["failure"]
            return LinkedSpecJulia._staged_child_failure(Dict{String,Any}(
                "code" => failure["code"],
                "detail" => repeat(failure["detail_character"], failure["detail_length"]),
            ))
        end
        record = Dict{String,Any}("backend" => "julia", "id" => row["id"])
        try
            registry = LinkedSpecJulia._freeze_staged_registry(snapshot,
                Dict{String,Function}(entry["compiled_authority"] => callback
                    for entry in snapshot["entries"]))
            options = deepcopy(fixture["options"])
            options["caller_ceilings"]["max_diagnostic_bytes"] = row["caller_bytes"]
            authority = LinkedSpecJulia._StagedRecursiveAuthority(
                deepcopy(fixture["recursive"]), _ -> false, () -> 0)
            ast = Dict{String,Any}("nodes" => Any[
                marker(row["mode"] == "lineage" ? "xxx" : "x", index)
                for index in 0:(row["markers"] - 1)])
            record["result"] = to_json(LinkedSpecJulia._enrich_staged_recursively(
                registry, ast, options, authority))
        catch error
            error isa LinkedSpecJulia.StagedAstEnrichmentException || rethrow()
            record["error"] = to_json(error)
        end
        record["callbacks"] = calls[]
        record["requests"] = requests
        println(JSON3.write(record))
    end
end
main(ARGS)
