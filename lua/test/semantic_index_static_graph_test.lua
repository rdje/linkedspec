-- FUTURE-PARITY-BACKLOG.10.7.3.1 — private immutable static graph projection.

local assertions = 0
local failures = {}

local function check(condition, label)
  assertions = assertions + 1
  if not condition then failures[#failures + 1] = label or "assertion failed" end
end

local function check_equal(actual, expected, label)
  check(actual == expected, (label or "values differ") ..
    ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end

local function read_file(path)
  local handle = assert(io.open(path, "rb"))
  local value = assert(handle:read("*a"))
  assert(handle:close())
  return value
end

local linkedspec = require("linkedspec")
local json = linkedspec.json
local sha256 = require("linkedspec.sha256")
local semantic_index_module = require("linkedspec.semantic_index")

local function options(logical_name, source_detail_ceiling, entry_rule)
  return {
    logical_name = logical_name,
    source_detail_ceiling = source_detail_ceiling,
    entry_rule = entry_rule,
  }
end

local function snapshot_by_id(model, snapshot_id)
  for _, snapshot in ipairs(model.snapshots) do
    if snapshot.id == snapshot_id then return snapshot end
  end
  error("missing semantic snapshot " .. snapshot_id, 0)
end

local function detached(value)
  return json.decode(json.encode(value))
end

local function expected_snapshot(model, snapshot_id)
  local result = detached(snapshot_by_id(model, snapshot_id))
  result.id = nil
  result.fixture = nil
  return result
end

local function materialize_sources(projection)
  local result = detached(projection)
  local source_refs = result.source_refs
  result.source_refs = nil
  for _, group in ipairs({ "records", "relations" }) do
    for _, item in ipairs(result[group]) do
      if type(item.source) == "string" then
        item.source = detached(source_refs[item.source])
      end
    end
  end
  return result
end

local function count_keys(value)
  local count = 0
  for _ in pairs(value) do count = count + 1 end
  return count
end

local function plain_and_host_free(value)
  if value == json.null then return true end
  local kind = json.kind(value)
  if kind == "string" or kind == "number" or kind == "boolean" then return true end
  if kind ~= "array" and kind ~= "harray" then return false end
  local forbidden = {
    source_text = true,
    source_bytes = true,
    ast = true,
    action_ir = true,
    descriptor = true,
    compiled_regex = true,
    executor = true,
    trace = true,
    diagnostic_sink = true,
    runtime_observer = true,
  }
  for key, item in pairs(value) do
    if kind == "harray" and (type(key) ~= "string" or forbidden[key]) then return false end
    if not plain_and_host_free(item) then return false end
  end
  return true
end

local function records_of_kind(projection, kind)
  local result = {}
  for _, item in ipairs(projection.records) do
    if item.kind == kind then result[#result + 1] = item end
  end
  return result
end

local model = json.decode(read_file("capability_conformance/semantic_introspection_model.json"))
local graph_source = read_file("capability_conformance/semantic_introspection/graph.spec")
local graph_index = linkedspec.semantic_index(graph_source, options("graph.spec", "text"))
local projection = semantic_index_module._static_projection_for_testing(graph_index)
local expected = expected_snapshot(model, "graph")

check_equal(#projection.records, 16, "graph record count")
check_equal(#projection.relations, 17, "graph relation count")
check_equal(count_keys(projection.source_refs), 9, "graph source-reference count")
check_equal(
  json.encode(materialize_sources(projection)),
  json.encode(materialize_sources(expected)),
  "graph projection deep equality"
)
check_equal(json.encode(detached(projection)), json.encode(projection), "projection JSON round-trip")
check(plain_and_host_free(projection), "projection contains only plain portable values")

check_equal(projection.snapshot.id, "snapshot:0", "snapshot id")
check_equal(projection.snapshot.state, "compiled", "snapshot state")
check_equal(projection.snapshot.has_execution, false, "snapshot execution absence")
check_equal(projection.snapshot.source_detail_ceiling, "text", "snapshot construction ceiling")
check_equal(projection.snapshot.content_digest_available, true, "snapshot digest availability")

local rules = records_of_kind(projection, "rule")
local slots = records_of_kind(projection, "regex_slot")
local edges = records_of_kind(projection, "edge")
local lifecycles = records_of_kind(projection, "lifecycle")
check_equal(#rules, 2, "graph rule count")
check_equal(#slots, 2, "graph slot count excludes Top parent matchers")
check_equal(slots[1].id, "regex:rule:Child:0", "first duplicate slot id")
check_equal(slots[2].id, "regex:rule:Child:1", "second duplicate slot id")
check_equal(slots[1].facts.pattern, "a", "first duplicate pattern")
check_equal(slots[2].facts.pattern, "a", "second duplicate pattern")

local function check_mixed_regex_slots()
  local parent = "/a/ -> Child { return(match_text()) }"
  local self_indexed = "/b/ -> Top[0] { return(match_text()) }"
  local function top_slots(label, members, inline)
    local header = inline and "Top:: " or "Top::\n "
    local source = header .. table.concat(members, "\n ") .. "\nChild::\n /a/\n"
    local ok, index = pcall(linkedspec.semantic_index, source, options("mixed.spec", "text"))
    check(ok, label .. " semantic index constructs: " .. tostring(index))
    if not ok then return nil, source end
    local request = linkedspec.semantic_query_request("list", {
      record_kinds = {"regex_slot"},
      source = {detail = "text"},
    })
    local response = linkedspec.semantic_query_to_json(index:query(request))
    local records = {}
    for _, record in ipairs(response.records) do
      if record.owner_id == "rule:Top" then records[#records + 1] = record end
    end
    return records, source
  end

  for _, example in ipairs({
    {"parent first", {parent, "/b/"}, {{"/b/", 3}}},
    {"slot first", {"/b/", parent}, {{"/b/", 2}}},
    {"interleaved duplicates", {"/b/", parent, "second = /b/"}, {{"/b/", 2}, {"second = /b/", 4}}},
    {"self-indexed", {parent, self_indexed}, {{self_indexed, 3}}},
  }) do
    local label, records, source = example[1], top_slots(example[1], example[2])
    if records then
      check_equal(#records, #example[3], label .. " structural slot count")
      for position, expected_slot in ipairs(example[3]) do
        local record = records[position]
        if record then
          check_equal(record.id, "regex:rule:Top:" .. (position - 1), label .. " stable id")
          check_equal(record.facts.authored_index, position - 1, label .. " authored order")
          check_equal(record.facts.pattern, "b", label .. " compiled structural pattern")
          check_equal(record.source.excerpt, expected_slot[1], label .. " exact excerpt")
          local span = record.source.span
          check_equal(span.start_line, expected_slot[2], label .. " authored line")
          check_equal(source:sub(span.start_byte + 1, span.end_byte), expected_slot[1],
            label .. " source byte range")
        end
      end
    end
  end

  local later = top_slots("earlier same-line matchers", {"/b/ /c/", parent, "/d/"})
  if later then
    local last = later[#later]
    check(last ~= nil and last.source.excerpt == "/d/", "later structural slot keeps its own source")
  end

  local decoy = '/b/ I { return("/c/") } '
  for _, example in ipairs({
    {"same-line siblings", "/b/ /c/", {{"/b/", 2}, {"/c/", 6}}},
    {"same-line parent", "/b/ " .. parent, {{"/b/", 2}}},
    {"same-line named Unicode", "first = /é/ /é/", {{"first = /é/", 2}, {"/é/", 14}}},
    {"adjacent named slot", "/b/second=/c/", {{"/b/", 2}, {"second=/c/", 5}}},
    {"same-line action decoy", decoy .. "/c/", {{"/b/", 2}, {"/c/", #decoy + 2}}},
    {"same-line self-indexed", "/b/ /b/ -> Top[1] { return(match_text()) }", {{"/b/", 2}, {"/b/", 6}}},
    {"same-line header", "/b/ /c/", {{"/b/", 7}, {"/c/", 11}}, true},
  }) do
    local label, records, source = example[1], top_slots(example[1], {example[2]}, example[4])
    if records then
      check_equal(#records, #example[3], label .. " structural slot count")
      for position, expected_slot in ipairs(example[3]) do
        local record = records[position]
        if record then
          check_equal(record.id, "regex:rule:Top:" .. (position - 1), label .. " stable id")
          check_equal(record.source.excerpt, expected_slot[1], label .. " exact token")
          local span = record.source.span
          check_equal(span.start_line, example[4] and 1 or 2, label .. " authored line")
          check_equal(span.start_column, expected_slot[2], label .. " authored column")
          check_equal(source:sub(span.start_byte + 1, span.end_byte), expected_slot[1],
            label .. " source byte range")
        end
      end
    end
  end
end

check_mixed_regex_slots()

local function check_mixed_regex_selectors()
  local target = "Top::\n /m/ -> Child { return(match_text()) }\n /b/\n /b/\nChild::\n /m/\n"
  local selector = "Other::\n /x/ -> Top[1] { return(match_text()) }\n"
    .. " /y/ -> Top[2] { return(match_text()) }\n /z/ -> Top[0] { return(match_text()) }\n"
  for _, example in ipairs({
    {"backward target", target .. selector, 3},
    {"forward target", selector .. target, 7},
  }) do
    local label, source, first_slot_line = example[1], example[2], example[3]
    local index = linkedspec.semantic_index(source, options("mixed-selectors.spec", "text"))
    local function query(operation, query_options)
      query_options.source = {detail = "text"}
      local request = linkedspec.semantic_query_request(operation, query_options)
      return linkedspec.semantic_query_to_json(index:query(request))
    end
    local listed = query("list", {record_kinds = {"regex_slot"}})
    local retained = {}
    for _, record in ipairs(listed.records) do
      if record.owner_id == "rule:Top" then retained[#retained + 1] = record end
    end
    check_equal(#retained, 2, label .. " retains both duplicate target slots")
    for offset = 0, 1 do
      local edge_id = "edge:rule:Other:" .. offset
      local response = query("relations", {subjects = {edge_id}, relation_kinds = {"selects_regex"}})
      check_equal(#response.relations, 1, label .. " retained selector relation")
      if response.relations[1] then
        local target_id = response.relations[1].to_id
        check_equal(target_id, "regex:rule:Top:" .. offset, label .. " actual retained target")
        local found = query("get", {subjects = {target_id}})
        check_equal(found.ok, true, label .. " selector target resolves")
        if found.records[1] then
          check_equal(found.records[1].source.span.start_line, first_slot_line + offset,
            label .. " selector chooses the exact duplicate occurrence")
        end
      end
    end

    local hidden = query("relations", {
      subjects = {"edge:rule:Other:2"},
      relation_kinds = {"dispatches_to", "selects_regex"},
    })
    check_equal(#hidden.relations, 1, label .. " only projects the visible rule target")
    if hidden.relations[1] then
      check_equal(hidden.relations[1].kind, "dispatches_to", label .. " rule dispatch preserved")
      check_equal(hidden.relations[1].to_id, "rule:Top", label .. " dispatches to the target rule")
    end
  end
end

check_mixed_regex_selectors()

check_equal(#edges, 2, "graph edge count")
check_equal(edges[1].facts.source_form, "indexed", "first edge source form")
check_equal(edges[2].facts.source_form, "indexed", "second edge source form")
check_equal(edges[1].facts.value_shape.kind, "string", "first edge return shape")
check_equal(edges[2].facts.value_shape.kind, "string", "second edge return shape")
check_equal(#lifecycles, 1, "graph lifecycle count")
check_equal(lifecycles[1].id, "lifecycle:rule:Top:E:0", "lifecycle occurrence id")
check_equal(lifecycles[1].facts.value_shape.kind, "array", "lifecycle return shape")
check_equal(lifecycles[1].facts.value_shape.element.kind, "string", "lifecycle element shape")

local edge_source = projection.source_refs["source_ref:edge:rule:Top:0"]
check_equal(edge_source.excerpt, '/a/ -> Child[0] { return("first") }', "complete edge excerpt")
check_equal(edge_source.span.start_byte, 10, "edge source start byte")
check_equal(edge_source.span.end_byte, 45, "edge source end byte")
check_equal(edge_source.span.start_line, 2, "edge source start line")
check_equal(edge_source.span.start_column, 2, "edge source start column")
check_equal(edge_source.span.end_column, 37, "edge source end column")
check_equal(
  edge_source.content_digest,
  "sha256:28505ba8524900f55e11452988acc6b7d35dccbccc1c0cb6194c8cda80a0cbcf",
  "edge source digest"
)

local relation_counts = {}
for _, relation in ipairs(projection.relations) do
  relation_counts[relation.kind] = (relation_counts[relation.kind] or 0) + 1
end
check_equal(relation_counts.declares, 2, "declares relation count")
check_equal(relation_counts.contains, 6, "contains relation count")
check_equal(relation_counts.dispatches_to, 2, "dispatch relation count")
check_equal(relation_counts.selects_regex, 2, "slot-selection relation count")
check_equal(relation_counts.resolves_to, 2, "helper resolution relation count")
check_equal(relation_counts.generated_as, 1, "generated-plan relation count")
check_equal(relation_counts.explained_by, 2, "entry explanation relation count")

projection.records[1].facts.definition_order[1] = "rule:Injected"
projection.source_refs["source_ref:rule:Top"].logical_name = "/tmp/private.spec"
projection.relations[1].facts.injected = true
local second_projection = semantic_index_module._static_projection_for_testing(graph_index)
check_equal(second_projection.records[1].facts.definition_order[1], "rule:Top", "record clone detached")
check_equal(
  second_projection.source_refs["source_ref:rule:Top"].logical_name,
  "graph.spec",
  "source clone detached"
)
check_equal(second_projection.relations[1].facts.injected, nil, "relation clone detached")
check(projection ~= second_projection, "materializations are fresh roots")

check_equal(getmetatable(graph_index), "protected", "index metatable protected")
check_equal(next(graph_index), nil, "index raw state remains empty")
check_equal(graph_index.static_projection, nil, "index exposes no static projection property")
check_equal(linkedspec._static_projection_for_testing, nil, "root exports no test materializer")
check_equal(linkedspec.semantic_static_projection, nil, "root exports no static graph accessor")
check_equal(linkedspec.semantic_records, nil, "root exports no semantic record accessor")

local default_index = linkedspec.semantic_index(
  "Top::\n /x/\n",
  options("default.spec", "text")
)
local default_projection = semantic_index_module._static_projection_for_testing(default_index)
local default_rule = records_of_kind(default_projection, "rule")[1]
check_equal(default_rule.facts.is_repetition, false, "Default neutral repetition")
check_equal(default_rule.facts.rep_min, json.null, "Default neutral minimum")
check_equal(default_rule.facts.rep_max, json.null, "Default neutral maximum")

local entry_fixtures = json.decode(read_file(
  "capability_conformance/semantic_introspection/entry_selection_cases.json"
))
local selection_bases = {
  first_marker = "first_authored_marker",
  first_rule = "first_authored_rule",
  explicit_selector = "explicit_selector",
}
local selection_steps = {
  first_marker = "entry_first_marker",
  first_rule = "entry_first_rule",
  explicit_selector = "entry_explicit_rule",
}
local decision_id = "decision:entry:spec:0"
for _, case in ipairs(entry_fixtures.cases) do
  local label, source, basis = case.id, case.source, case.basis
  local header = case.header ~= json.null and case.header or nil
  local selector = case.entry_rule ~= json.null and case.entry_rule or nil
  for _, ceiling in ipairs({ "text", "none" }) do
    local context = label .. " (" .. ceiling .. ") "
    local index = linkedspec.semantic_index(source, options(entry_fixtures.logical_name, ceiling, selector))
    local selected = index:entry_selection()
    local request = linkedspec.semantic_query_request("explain", {
      subjects = { "spec:0" }, source = { detail = ceiling, include_content_digest = ceiling == "text" },
    })
    local answer = index:query(request):to_json()
    local encoded = json.encode(answer)
    check_equal(sha256.hex(encoded), case.response_sha256[ceiling], context .. "response digest")
    check_equal(json.encode(index:query_neutral(request:to_json()):to_json()), encoded,
      context .. "typed and neutral response identity")
    check_equal(answer.snapshot.has_execution, false, context .. "static snapshot")
    if header == nil then
      check_equal(selected, nil, context .. "no selection")
      check_equal(answer.snapshot.state, "failed_compilation", context .. "failed selection")
      check_equal(answer.ok, false, context .. "no entry explanation")
      check_equal(#answer.records, 0, context .. "no entry records")
      check_equal(#answer.relations, 0, context .. "no entry relations")
      check_equal(answer.diagnostics[1].fields.reason, "not_explainable", context .. "reason")
    else
      local rule = header:match("^[^:]+")
      local rule_id = "rule:" .. rule
      check_equal(selected.label, rule, context .. "entry label")
      check_equal(selected.basis, selection_bases[basis], context .. "selection basis")
      check_equal(answer.snapshot.state, "compiled", context .. "successful selection")
      check_equal(answer.ok, true, context .. "entry explain succeeds")
      check_equal(#answer.records, 3, context .. "entry record count")
      check_equal(#answer.relations, 2, context .. "entry relation count")
      if answer.ok then
        local decision, first, second = answer.records[1], answer.records[2], answer.records[3]
        check_equal(decision.id, decision_id, context .. "decision id")
        check_equal(decision.owner_id, "spec:0", context .. "decision owner")
        check_equal(decision.facts.outcome, rule_id, context .. "decision outcome")
        check_equal(first.facts.rule_code,
          selector and "entry_explicit_selector" or "entry_explicit_selector_absent",
          context .. "selector step")
        check_equal(second.facts.rule_code, selection_steps[basis], context .. "resolution step")
        check_equal(json.encode(first.facts.output_fact), json.encode(json.harray({
          record_id = "spec:0", path = "/facts/entry_selection_basis", value = basis,
        })), context .. "basis fact")
        check_equal(json.encode(second.facts.output_fact), json.encode(json.harray({
          record_id = "spec:0", path = "/facts/entry_rule_id", value = rule_id,
        })), context .. "rule fact")
        for ordinal, step in ipairs({ first, second }) do
          local step_id = "explanation:" .. decision_id .. ":" .. (ordinal - 1)
          local edge = answer.relations[ordinal]
          check_equal(step.id, step_id, context .. "step id")
          check_equal(step.order, ordinal - 1, context .. "step order")
          check_equal(edge.kind, "explained_by", context .. "relation kind")
          check_equal(edge.from_id, decision_id, context .. "relation source id")
          check_equal(edge.to_id, step_id, context .. "relation target id")
          check_equal(edge.order, ordinal - 1, context .. "relation order")
          check_equal(json.encode(edge.evidence_ids), json.encode(json.array({ rule_id })),
            context .. "relation evidence")
          check_equal(json.encode(edge.source), json.encode(decision.source), context .. "relation source")
          check_equal(json.encode(step.source), json.encode(decision.source), context .. "step source")
          if ceiling == "none" then
            check_equal(step.facts.summary, json.null, context .. "summary withheld")
            check_equal(step.redactions[1], "/facts/summary", context .. "redaction identifies summary")
          end
        end
        if ceiling == "none" then
          check_equal(decision.source, json.null, context .. "header withheld")
        else
          local start_byte, end_byte = source:find(header, 1, true)
          check_equal(decision.source.excerpt, header, context .. "authored header")
          check_equal(decision.source.span.start_byte, start_byte - 1, context .. "header start")
          check_equal(decision.source.span.end_byte, end_byte, context .. "header end")
        end
      end
    end
  end
end

local default_shape_request = linkedspec.semantic_query_request("get", { subjects = { "rule:Top" } })
local unpack_case = table.unpack or unpack
for _, case in ipairs({
  { "mixed choice", "|", '"one"', "7", "y", "7", { "unknown" } },
  { "same choice", "|", "1", "7", "y", "7", { "number" } },
  { "string helper agrees", "|", '"one"', "match_text()", "y", '"y"', { "string" } },
  { "string helper differs", "|", "match_text()", "7", "y", "7", { "unknown" } },
  { "different nested actions", "|", '[["one"]]', "[[7]]", "y", "[[7]]", { "unknown" } },
  { "same nested actions", "|", "[[1]]", "[[7]]", "y", "[[7]]", { "array", "array", "number" } },
  { "mixed repetition", "OR{2}", '"one"', "7", "yy", "[7,7]", { "array", "unknown" } },
  { "same repetition", "OR{2}", "1", "7", "yy", "[7,7]", { "array", "number" } },
  { "known exit", "OR{2}", '"one"', "7", "yy", '["done"]', { "array", "string" },
    ' E { return(["done"]) }\n' },
}) do
  local label, mode, first, second, input, expected_value, shape_kinds, exit = unpack_case(case)
  local source = ("Top::%s\n /x/ -> Top[0] { return(%s) }\n /y/ -> Top[1] { return(%s) }\n")
    :format(mode, first, second) .. (exit or "")
  local parsed = linkedspec.parse_spec(source)
  linkedspec.validate_spec(parsed)
  local engine = linkedspec.runtime_engine(linkedspec.compile_spec(parsed))
  local result = linkedspec.runtime_parse(engine, input)
  check_equal(json.encode(result.value), expected_value, label .. " native value")
  check_equal(result.cursor_char_offset, #input, label .. " native cursor")

  local index = linkedspec.semantic_index(source, options("action-shapes.spec", "none"))
  local response = index:query(default_shape_request)
  check_equal(response.ok, true, label .. " static query")
  local shape = response.records[1].facts.value_shape
  local actual_kinds = {}
  while shape ~= json.null do
    actual_kinds[#actual_kinds + 1] = shape.kind
    shape = shape.element
  end
  check_equal(table.concat(actual_kinds, "/"), table.concat(shape_kinds, "/"), label .. " default shape")
end

local implementation = read_file("lua/src/linkedspec/semantic_static_projection.lua")
for _, forbidden in ipairs({
  'require("linkedspec.spec_parser")',
  'require("linkedspec.compiled_spec")',
  'require("linkedspec.source_emitter")',
  'require("linkedspec.interpreter")',
  'require("linkedspec.matching")',
  "runtime_execute(",
  "execute_generated",
  "diagnostic_sink",
  "semantic_observation",
  "os.getenv",
  "io.open",
  "loadfile",
  "dofile",
}) do
  check(implementation:find(forbidden, 1, true) == nil, "implementation excludes " .. forbidden)
end

if #failures > 0 then
  io.stderr:write("semantic static graph failures:\n")
  for _, failure in ipairs(failures) do io.stderr:write("- " .. failure .. "\n") end
  os.exit(1)
end

print("semantic static graph assertions: " .. assertions)
