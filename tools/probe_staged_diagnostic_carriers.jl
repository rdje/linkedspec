# DART-STARTUP-READING.2.17.3: real post-AST carrier observations.
using JSON3
using LinkedSpecJulia

function main(args)
    fixture, contract, native_fixture = [JSON3.read(read(path, String), Dict{String,Any}) for path in args]
    carriers = Dict{String,Any}()
    for policy in ["keep_text", "diagnostic_node", "fail"]
        parsed = parse_spec(replace(fixture["spec_template"], "@FAILURE_POLICY@" => policy))
        validate_spec(parsed)
        compiled = compile_spec(parsed)
        reconstructed = from_json(SpecFile, JSON3.read(JSON3.write(to_json(parsed)), Dict{String,Any}))
        validate_spec(reconstructed)
        reconstructed_compiled = compile_spec(reconstructed)
        plan = build_generated_rule_plan(compiled)
        identity = "staged-diagnostic-carriers/julia-$policy.spec"
        host = Module(gensym(:DiagnosticBudgetCarrier))
        Base.include_string(host, emit_julia_source_v2(compiled, identity), "staged_diagnostic_carrier.jl")
        generated = Base.invokelatest(() -> getfield(getfield(host, :LinkedSpecGeneratedParser), :execute))
        carriers[policy] = Dict(
            "native" => (input, seed) -> runtime_parse(LinkedSpecRuntimeEngine(compiled; staged_ast_enrichment_seed = seed), input).value,
            "normalized_reconstructed" => (input, seed) -> runtime_parse(LinkedSpecRuntimeEngine(reconstructed_compiled; staged_ast_enrichment_seed = seed), input).value,
            "generated_plan" => (input, seed) -> execute_generated_parser_v2(compiled, plan, input, identity; staged_ast_enrichment_seed = seed),
            "independently_loaded_emitted" => (input, seed) -> Base.invokelatest(generated, input; staged_ast_enrichment_seed = seed),
        )
    end
    for row in fixture["cases"], carrier in ["native", "normalized_reconstructed", "generated_plan", "independently_loaded_emitted"]
        calls, starts, requests = Ref(0), Ref(0), Any[]
        snapshot = deepcopy(contract["resolution_snapshot"])
        push!(snapshot["aliases"], Dict{String,Any}("declaring_spec_id" => fixture["declaring_spec_id"], "authored_id" => fixture["parser_selector"], "resolved_spec_id" => "registry:expr-v2"))
        for entry in snapshot["entries"]
            if haskey(row, "entry_bytes") && entry["resolved_spec_id"] == "registry:expr-v2"
                entry["ceilings"]["max_diagnostic_bytes"] = row["entry_bytes"]
            end
        end
        options = deepcopy(native_fixture["options"])
        options["declaring_spec_id"] = fixture["declaring_spec_id"]
        options["caller_ceilings"]["max_diagnostic_bytes"] = row["caller_bytes"]
        options["caller_ceilings"]["max_steps"] = 200
        options["caller_ceilings"]["max_result_nodes"] = 128
        factory = function()
            starts[] += 1
            callback = function(request, _context)
                calls[] += 1
                push!(requests, Dict{String,Any}("depth" => request["stage_depth"], "path" => deepcopy(request["parent_ast_path"]), "effective_bytes" => request["effective"]["max_diagnostic_bytes"], "text" => request["text"]))
                right = request["parent_ast_path"] == Any[1]
                if row["behavior"] == "right_success" && right
                    return LinkedSpecJulia._staged_child_success("ok")
                elseif row["behavior"] == "right_marker" && right && request["stage_depth"] == 1
                    marker = deepcopy(native_fixture["marker"])
                    sidecar = marker["staged_parse_job_v2"]
                    sidecar["parser_spec_id"], sidecar["text"] = fixture["parser_selector"], "x"
                    sidecar["result_policy"], sidecar["failure_policy"] = "replace_marker", row["failure_policy"]
                    sidecar["provenance"] = deepcopy(request["source_provenance"])
                    start = sidecar["provenance"]["start"]
                    sidecar["provenance"]["start"], sidecar["provenance"]["end"] = start + 1, start + 2
                    return LinkedSpecJulia._staged_child_success(marker)
                end
                return LinkedSpecJulia._staged_child_failure(Dict{String,Any}("code" => fixture["failure"]["code"], "detail" => repeat(fixture["failure"]["detail"], fixture["failure"]["repeat"])))
            end
            return Dict{String,Any}(
                "compiled_authorities" => Dict{String,Function}(entry["compiled_authority"] => callback for entry in snapshot["entries"]),
                "recursive_authority" => Dict{String,Any}("cancellation_token" => "carrier", "deadline" => 100, "remaining_steps" => 100, "required_steps" => 1, "max_depth" => 4, "max_calls" => 10),
                "cancelled" => _ -> false, "clock" => () -> 0,
            )
        end
        seed = LinkedSpecJulia.StagedAstEnrichmentSeed(snapshot = snapshot, options = options, authority_factory = factory)
        for run in 1:fixture["runs"]
            before_calls, before_starts, before_requests = calls[], starts[], length(requests)
            record = Dict{String,Any}("backend" => "julia", "carrier" => carrier, "id" => row["id"], "run" => run)
            input = fixture["input"]
            try
                record["result"] = carriers[row["failure_policy"]][carrier](input, seed)
            catch error
                if error isa LinkedSpecJulia.StagedAstEnrichmentException
                    record["error_record"] = to_json(error)
                else
                    record["error_text"] = sprint(showerror, error)
                end
            end
            record["callbacks"], record["authority_starts"] = calls[] - before_calls, starts[] - before_starts
            record["requests"] = requests[(before_requests + 1):end]
            record["input_unchanged"] = input == fixture["input"]
            println(JSON3.write(record))
        end
    end
end
main(ARGS)
