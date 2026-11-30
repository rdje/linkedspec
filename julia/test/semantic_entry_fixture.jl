const _SEMANTIC_ENTRY_FIXTURE_SCHEMA = JSON3.read(
    read(joinpath(@__DIR__, "..", "..", "capability_conformance",
        "semantic_introspection_contract.json"), String),
    Dict{String,Any},
)["schema"]

# Adapt the authored graph entry example to another complete fixture snapshot.
function _semantic_entry_add_fixture!(snapshot, model)
    graph = only(candidate for candidate in model["snapshots"] if candidate["id"] == "graph")
    records = snapshot["records"]
    spec = only(record for record in records if record["id"] == "spec:0")["facts"]
    @assert spec["entry_selection_basis"] == "first_marker"
    entry_id = spec["entry_rule_id"]
    entry = only(record for record in records if record["id"] == entry_id)
    decision_id = "decision:entry:spec:0"
    for row in graph["records"]
        row["id"] == decision_id || row["owner_id"] == decision_id || continue
        item = deepcopy(row)
        item["source"] = entry["source"]
        if item["id"] == decision_id
            item["facts"]["outcome"] = entry_id
        elseif item["facts"]["rule_code"] == "entry_first_marker"
            item["facts"]["summary"] = "The first authored entry marker selects $(entry["name"])."
            item["facts"]["input_ids"] = [entry_id]
            item["facts"]["output_fact"]["value"] = entry_id
        end
        push!(records, item)
    end
    record_kinds = _SEMANTIC_ENTRY_FIXTURE_SCHEMA["record_kinds"]
    kind_rank = Dict(kind => index for (index, kind) in enumerate(record_kinds))
    sort!(records; by = row -> (kind_rank[row["kind"]], row["order"], row["id"]))
    record_rank = Dict(row["id"] => index for (index, row) in enumerate(records))
    relations = snapshot["relations"]
    for row in graph["relations"]
        row["from_id"] == decision_id || continue
        item = deepcopy(row)
        item["source"] = entry["source"]
        item["evidence_ids"] = [entry_id]
        push!(relations, item)
    end
    relation_kinds = _SEMANTIC_ENTRY_FIXTURE_SCHEMA["relation_kinds"]
    relation_rank = Dict(kind => index for (index, kind) in enumerate(relation_kinds))
    sort!(relations; by = row -> (
        record_rank[row["from_id"]], relation_rank[row["kind"]],
        record_rank[row["to_id"]], row["id"],
    ))
    return snapshot
end
