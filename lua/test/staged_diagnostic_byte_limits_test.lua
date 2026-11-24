-- LUA-STARTUP-READING.2.26.2: native diagnostic hard caps, Lua5.1-compatible.
local json = require("linkedspec.json")
local staged = require("linkedspec.staged_ast_enrichment")
local function read_json(path)
  local handle = assert(io.open(path, "rb"))
  local text = assert(handle:read("*a")); assert(handle:close())
  return json.decode(text)
end
local copy = function(value) return json.decode(json.encode(value)) end
local fixture = read_json("tests/fixtures/staged_diagnostic_byte_cases.json")
local contract = read_json("capability_conformance/staged_ast_enrichment_contract.json")
local terminal = json.harray({code = "staged_diagnostic_limit_exceeded", phase = "execute"})
local failures, cases, assertions = {}, {}, 0
local function check(condition, message)
  assertions = assertions + 1
  if not condition then failures[#failures + 1] = message end
end
local function same(actual, expected, message)
  check(json.encode(actual) == json.encode(expected), message)
end
local function case(label, operation)
  local before = #failures
  local ok, value = pcall(operation)
  if not ok then failures[#failures + 1] = "unexpected exception: " .. tostring(value) end
  cases[#cases + 1] = {label = label, passed = before == #failures}
  for index = before + 1, #failures do failures[index] = label .. ": " .. failures[index] end
end
local function row(maximum, markers, entry)
  return json.harray({caller_bytes = maximum, markers = markers or 1,
    entry_bytes = entry, failure_policy = "keep_text", mode = "flat"})
end
local function marker(data, text, start, policy, result_policy, into)
  local value = copy(fixture.marker)
  local sidecar = value.staged_parse_job_v2
  sidecar.text, sidecar.failure_policy = text, policy or data.failure_policy
  sidecar.provenance.start, sidecar.provenance["end"] = start, start + #text
  if result_policy then sidecar.result_policy = result_policy end
  if into then sidecar.into = into end
  return value
end
local function harness(api, data, behavior, detail_character, bad_probe, probe_when)
  local snapshot, calls, entry_maximum = copy(contract.resolution_snapshot), 0
  for _, entry in ipairs(snapshot.entries) do
    if entry.resolved_spec_id == "registry:expr-v2" then
      if data.entry_bytes then entry.ceilings.max_diagnostic_bytes = data.entry_bytes end
      entry_maximum = entry.ceilings.max_diagnostic_bytes
    end
  end
  local function callback(request)
    calls = calls + 1
    if behavior == "success" or (behavior == "success_after_first" and calls > 1) then
      return staged.child_success("ok")
    elseif behavior == "cycle" then
      return staged.child_success(marker(data, "x", 0, "fail"))
    elseif behavior == "preflight_after_spending" and request.text ~= "a" then
      return staged.child_success(marker(data, "b", 1, "fail"))
    elseif behavior == "growing_chain" and request.stage_depth <= 2 then
      local depth = request.stage_depth
      return staged.child_success(marker(data, string.rep("x", 8 - 2 * depth), depth))
    elseif data.mode == "lineage" and request.stage_depth == 1 then
      return staged.child_success(marker(data, "x", 1))
    end
    return staged.child_failure(json.harray({code = fixture.failure.code,
      detail = string.rep(detail_character or fixture.failure.detail_character,
        fixture.failure.detail_length)}))
  end
  local callbacks = {}
  for _, entry in ipairs(snapshot.entries) do callbacks[entry.compiled_authority] = callback end
  local registry = staged.freeze_registry(snapshot, callbacks)
  local cancelled_checks, clock_checks = 0, 0
  local invalid_at = probe_when == "post" and 2 or 1
  local function cancelled()
    cancelled_checks = cancelled_checks + 1
    if bad_probe == "cancelled" and cancelled_checks >= invalid_at then return 0 end
    return false
  end
  local function clock()
    clock_checks = clock_checks + 1
    if bad_probe == "clock" and clock_checks >= invalid_at then return -1 end
    return 0
  end
  return {api = api, data = data, registry = registry, entry_maximum = entry_maximum,
    calls = function() return calls end, cancelled = cancelled, clock = clock,
    authority_overrides = {}}
end
local function input(h)
  local nodes = json.array()
  for index = 0, h.data.markers - 1 do
    nodes[#nodes + 1] = marker(h.data, h.data.mode == "lineage" and "xxx" or "x", index)
  end
  return json.harray({nodes = nodes})
end
local function execute(h, ast)
  local options = copy(fixture.options)
  options.caller_ceilings.max_diagnostic_bytes = h.data.caller_bytes
  if h.api == "one_depth" then return staged.enrich_current_depth(h.registry, ast, options) end
  local config = copy(fixture.recursive)
  for key, value in pairs(h.authority_overrides) do config[key] = value end
  local authority = staged.recursive_authority(config, h.cancelled, h.clock)
  return staged.enrich_recursively(h.registry, ast, options, authority)
end
local function expect_terminal(h, ast, calls)
  ast, calls = ast or input(h), calls or 1
  local before = json.encode(ast)
  local ok, value = pcall(execute, h, ast)
  check(not ok, "must not publish an outcome")
  check(staged.is_error(value), "must use native error type")
  if staged.is_error(value) then
    local record = staged.to_json(value)
    same(record, terminal, "exact terminal record")
    local size = #json.encode(record)
    check(size == 61, "terminal bytes61; actual " .. size)
    check(size <= 128, "terminal transport ceiling")
    check(#tostring(value) <= 128, "standard native message ceiling")
    check(json.encode(record) == json.encode(terminal) or size <= h.data.caller_bytes,
      "ordinary thrown record obeys grant; actual " .. size)
  end
  check(h.calls() == calls, "callback count")
  check(json.encode(ast) == before, "caller AST unchanged")
end
local function expect_budget(h, result, count, code)
  check(#result.diagnostics == count, "diagnostic count")
  local remaining = h.data.caller_bytes
  for _, diagnostic in ipairs(result.diagnostics) do
    check(diagnostic.code == code, "diagnostic code")
    local size = #json.encode(diagnostic)
    check(size <= math.min(h.entry_maximum, remaining), "retained bytes fit current allowance")
    remaining = remaining - size
    if code == "staged_diagnostic_truncated" then
      local names = json.array(); for key in pairs(diagnostic) do names[#names + 1] = key end
      table.sort(names)
      same(names, json.array({"code", "job_id", "maximum_bytes", "phase", "stage_chain"}), "complete fallback keys")
    end
  end
  if h.api == "recursive" then
    check(result.resources.remaining_diagnostic_bytes == remaining, "exact cumulative debit")
  end
end
for _, api in ipairs({"one_depth", "recursive"}) do
  for _, original in ipairs(fixture.cases) do
    local data = copy(original)
    case(api .. " original " .. data.id, function()
      local h = harness(api, data)
      local maximum = data.caller_bytes
      if maximum == 0 then
        local ok, value = pcall(execute, h, input(h))
        check(not ok, "zero initial grant rejects")
        check(staged.is_error(value), "zero uses native error")
        if staged.is_error(value) then
          check(staged.to_json(value).code == "staged_registry_snapshot_invalid", "zero validation code")
        end
        check(h.calls() == 0, "zero callbacks")
      elseif api == "one_depth" and data.mode == "lineage" then
        local result = execute(h, input(h))
        check(#result.diagnostics == 0, "inert returned marker has no diagnostic")
        check(result.ast.nodes[1].kind == "STAGED_PARSE_JOB_MARKER", "returned marker stays inert")
        check(h.calls() == 1, "one depth remains one callback")
      elseif maximum >= 256 and data.entry_bytes == nil then
        local result = execute(h, input(h))
        expect_budget(h, result, data.markers,
          maximum == 256 and "staged_diagnostic_truncated" or "staged_child_failed")
        check(h.calls() == data.markers, "callback count")
      else
        expect_terminal(h, nil, data.mode == "lineage" and 2 or 1)
      end
    end)
  end
  case(api .. " exact fallback189", function()
    local h = harness(api, row(189)); local result = execute(h, input(h))
    expect_budget(h, result, 1, "staged_diagnostic_truncated")
    check(#json.encode(result.diagnostics[1]) == 189, "exact fallback189")
  end)
  case(api .. " one byte short188", function() expect_terminal(harness(api, row(188))) end)
  case(api .. " success after zero", function()
    local h = harness(api, row(189, 2), "success_after_first")
    local result = execute(h, input(h)); expect_budget(h, result, 1, "staged_diagnostic_truncated")
    same(result.ast.nodes, json.array({"x", "ok"}), "success after spent allowance")
    check(h.calls() == 2, "callback count")
  end)
  case(api .. " failure after zero", function() expect_terminal(harness(api, row(189, 2)), nil, 2) end)
  case(api .. " entry narrowing", function()
    local h = harness(api, row(4096, 2, 256)); local result = execute(h, input(h))
    expect_budget(h, result, 2, "staged_diagnostic_truncated")
    same(json.array({result.diagnostics[1].maximum_bytes, result.diagnostics[2].maximum_bytes}),
      json.array({256, 256}), "entry ceilings remain narrowed")
    check(h.calls() == 2, "callback count")
  end)
  for _, maximum in ipairs({64, 4096}) do
    case(api .. " prepared collision" .. maximum, function()
      local h = harness(api, row(maximum)); local into = string.rep("field", 200)
      local ast = json.harray({payload = marker(h.data, "x", 0, nil, "sibling_field", into),
        [into] = "existing"})
      if maximum == 64 then expect_terminal(h, ast, 0)
      else
        local before = json.encode(ast); local ok, value = pcall(execute, h, ast)
        check(not ok, "collision aborts"); check(staged.is_error(value), "native collision")
        if staged.is_error(value) then
          check(staged.to_json(value).code == "staged_stitch_target_collision", "fitting collision code")
          check(#json.encode(staged.to_json(value)) <= maximum, "fitting collision bytes")
        end
        check(h.calls() == 0, "preflight callbacks zero")
        check(json.encode(ast) == before, "caller AST unchanged")
      end
    end)
  end
  case(api .. " accented full diagnostic", function()
    local h = harness(api, row(4096), nil, "é"); local result = execute(h, input(h))
    expect_budget(h, result, 1, "staged_child_failed")
    local encoded, scalars = json.encode(result.diagnostics[1]), 0
    for index = 1, #encoded do
      local byte = encoded:byte(index); if byte < 128 or byte >= 192 then scalars = scalars + 1 end
    end
    check(#encoded > scalars, "UTF-8 bytes exceed scalar count")
  end)
  case(api .. " four-byte detail needs fallback", function()
    local h = harness(api, row(4096), nil, "🧭"); local result = execute(h, input(h))
    expect_budget(h, result, 1, "staged_diagnostic_truncated")
    check(result.diagnostics[1].maximum_bytes == 4096, "four-byte detail fallback grant")
  end)
end
for _, maximum in ipairs({64, 4096}) do
  case("recursive static preflight" .. maximum, function()
    local h = harness("recursive", row(maximum), "cycle")
    local ast = json.harray({nodes = json.array({marker(h.data, "x", 0, "fail")})})
    if maximum == 64 then expect_terminal(h, ast)
    else
      local ok, value = pcall(execute, h, ast)
      check(not ok, "preflight aborts"); check(staged.is_error(value), "native preflight")
      if staged.is_error(value) then
        check(staged.to_json(value).code == "staged_cycle", "fitting cycle code")
        check(#json.encode(staged.to_json(value)) <= maximum, "fitting cycle bytes")
      end
      check(h.calls() == 1, "callback count")
    end
  end)
end
case("recursive preflight after spending", function()
  local h = harness("recursive", row(512, 2), "preflight_after_spending")
  local ast = json.harray({nodes = json.array({marker(h.data, "a", 0), marker(h.data, "b", 1, "fail")})})
  expect_terminal(h, ast, 2)
end)
for _, maximum in ipairs({64, 4096}) do
  case("recursive growing chain" .. maximum, function()
    local h = harness("recursive", row(maximum), "growing_chain")
    local ast = json.harray({nodes = json.array({marker(h.data, string.rep("x", 8), 0)})})
    if maximum == 64 then expect_terminal(h, ast, 3)
    else
      local result = execute(h, ast); expect_budget(h, result, 1, "staged_child_failed")
      check(#result.diagnostics[1].stage_chain == 2, "two ancestors")
      check(h.calls() == 3, "callback count")
    end
  end)
end
for _, probe in ipairs({"cancelled", "clock"}) do
  for _, when in ipairs({"entry", "post"}) do
    for _, maximum in ipairs({64, 4096}) do
      case("prepared " .. probe .. " probe " .. when .. maximum, function()
        local h = harness("recursive", row(maximum), "success", nil, probe, when)
        local calls = when == "entry" and 0 or 1
        if maximum == 64 then expect_terminal(h, nil, calls)
        else
          local ast = input(h); local before = json.encode(ast); local ok, value = pcall(execute, h, ast)
          check(not ok, "probe aborts"); check(staged.is_error(value), "native probe error")
          if staged.is_error(value) then
            local record = staged.to_json(value)
            check(record.code == "staged_registry_snapshot_invalid", "fitting probe code")
            check(record.snapshot_component == probe .. "_callback", "original probe component")
            check(#json.encode(record) <= maximum, "fitting probe bytes")
          end
          check(h.calls() == calls, "callback count")
          check(json.encode(ast) == before, "caller AST unchanged")
        end
      end)
    end
  end
end
for _, bounds in ipairs({{31, 32}, {32, 32}, {9007199254740990, 9007199254740991},
  {9007199254740991, 9007199254740991}}) do
  case("unchanged call bound " .. string.format("%.0f", bounds[1]), function()
    local data = row(4096); data.failure_policy = "fail"
    local h = harness("recursive", data, "success")
    h.authority_overrides = {total_calls = bounds[1], max_calls = bounds[2]}
    local ok, value = pcall(execute, h, input(h))
    if bounds[1] == bounds[2] then
      check(not ok, "exhausted calls abort"); check(h.calls() == 0, "exhausted callback count")
      check(staged.is_error(value), "native call denial")
      if staged.is_error(value) then
        local record = staged.to_json(value)
        check(record.code == "staged_call_limit_exceeded", "call denial code")
        check(record.calls == math.min(9007199254740991, bounds[1] + 1), "saturated attempted call")
      end
    else
      check(ok, "remaining call admitted")
      if ok then
        check(value.resources.total_calls == bounds[2], "exact admitted count")
        check(value.ast.nodes[1] == "ok", "successful child")
      end
      check(h.calls() == 1, "admitted callback count")
    end
  end)
end
local passed = 0
for _, result in ipairs(cases) do
  io.write(result.passed and "PASS " or "FAIL ", result.label, "\n")
  if result.passed then passed = passed + 1 end
end
io.write(json.encode(json.harray({cases = #cases, passed = passed, failed = #cases - passed,
  assertions = assertions, failed_assertions = #failures})), "\n")
for _, failure in ipairs(failures) do io.stderr:write(failure, "\n") end
if #failures > 0 then os.exit(1) end
