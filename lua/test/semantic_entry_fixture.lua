local json = require("linkedspec").json

local file = assert(io.open("capability_conformance/semantic_introspection_contract.json", "rb"))
local schema = json.decode(assert(file:read("*a"))).schema
assert(file:close())

local function rank(values)
  local result = {}
  for position, value in ipairs(values) do result[value] = position end
  return result
end

local record_kind_rank = rank(schema.record_kinds)
local relation_kind_rank = rank(schema.relation_kinds)

local function by_id(items, id)
  for _, item in ipairs(items) do
    if item.id == id then return item end
  end
  error("missing entry fixture item " .. id, 0)
end

-- Transfer the authored first-marker example to another exact fixture projection.
-- The shared fixture and its governed query digests remain the baseline.
return function(model, snapshot)
  local graph = by_id(model.snapshots, "graph")
  local spec = by_id(snapshot.records, "spec:0")
  assert(spec.facts.entry_selection_basis == "first_marker")
  local entry = by_id(snapshot.records, spec.facts.entry_rule_id)
  local decision_id = "decision:entry:spec:0"
  local decision = json.decode(json.encode(by_id(graph.records, decision_id)))
  decision.source = entry.source
  decision.facts.outcome = entry.id
  snapshot.records[#snapshot.records + 1] = decision
  for ordinal = 0, 1 do
    local step_id = "explanation:" .. decision_id .. ":" .. ordinal
    local step = json.decode(json.encode(by_id(graph.records, step_id)))
    step.source = entry.source
    if ordinal == 1 then
      step.facts.summary = "The first authored entry marker selects " .. entry.name .. "."
      step.facts.input_ids[1] = entry.id
      step.facts.output_fact.value = entry.id
    end
    snapshot.records[#snapshot.records + 1] = step
    local edge_id = "relation:explained_by:" .. decision_id .. ":" .. step_id .. ":" .. ordinal
    local edge = json.decode(json.encode(by_id(graph.relations, edge_id)))
    edge.source = entry.source
    edge.evidence_ids[1] = entry.id
    snapshot.relations[#snapshot.relations + 1] = edge
  end

  table.sort(snapshot.records, function(a, b)
    if a.kind ~= b.kind then return record_kind_rank[a.kind] < record_kind_rank[b.kind] end
    if a.order ~= b.order then return a.order < b.order end
    return a.id < b.id
  end)
  local ids = {}
  for position, item in ipairs(snapshot.records) do ids[position] = item.id end
  local record_rank = rank(ids)
  table.sort(snapshot.relations, function(a, b)
    if a.from_id ~= b.from_id then return record_rank[a.from_id] < record_rank[b.from_id] end
    if a.kind ~= b.kind then return relation_kind_rank[a.kind] < relation_kind_rank[b.kind] end
    if a.to_id ~= b.to_id then return record_rank[a.to_id] < record_rank[b.to_id] end
    return a.id < b.id
  end)
  return snapshot
end
