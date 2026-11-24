-- DART-STARTUP-READING.2.17.1.1: private admitted-API accounting probe.
local json = require("linkedspec.json")
local staged = require("linkedspec.staged_ast_enrichment")
local function read_json(path)
  local handle = assert(io.open(path, "rb"))
  local value = assert(handle:read("*a"))
  assert(handle:close())
  return json.decode(value)
end
local function copy(value) return json.decode(json.encode(value)) end
local fixture, contract = read_json(arg[1]), read_json(arg[2])
for _, row in ipairs(fixture.cases) do
  local snapshot = copy(contract.resolution_snapshot)
  for _, entry in ipairs(snapshot.entries) do
    if row.entry_bytes ~= nil and entry.resolved_spec_id == "registry:expr-v2" then
      entry.ceilings.max_diagnostic_bytes = row.entry_bytes
    end
  end
  local function marker(text, start)
    local value = copy(fixture.marker)
    local sidecar = value.staged_parse_job_v2
    sidecar.text, sidecar.failure_policy = text, row.failure_policy
    sidecar.provenance.start, sidecar.provenance["end"] = start, start + #text
    return value
  end
  local calls, requests = 0, json.array()
  local function callback(request, _context)
    calls = calls + 1
    requests[#requests + 1] = json.harray({
      depth = request.stage_depth, text = request.text, stage_chain = copy(request.stage_chain),
    })
    if row.mode == "lineage" and request.stage_depth == 1 then
      return staged.child_success(marker("x", 1))
    end
    return staged.child_failure(json.harray({
      code = fixture.failure.code,
      detail = string.rep(fixture.failure.detail_character, fixture.failure.detail_length),
    }))
  end
  local record = json.harray({backend = "lua", id = row.id})
  local ok, value = pcall(function()
    local callbacks = {}
    for _, entry in ipairs(snapshot.entries) do callbacks[entry.compiled_authority] = callback end
    local registry = staged.freeze_registry(snapshot, callbacks)
    local options = copy(fixture.options)
    options.caller_ceilings.max_diagnostic_bytes = row.caller_bytes
    local authority = staged.recursive_authority(copy(fixture.recursive),
      function() return false end, function() return 0 end)
    local nodes = json.array()
    for index = 0, row.markers - 1 do
      nodes[#nodes + 1] = marker(row.mode == "lineage" and "xxx" or "x", index)
    end
    return staged.enrich_recursively(registry, json.harray({nodes = nodes}), options, authority)
  end)
  if ok then record.result = value
  elseif staged.is_error(value) then record.error = staged.to_json(value)
  else error(value, 0) end
  record.callbacks, record.requests = calls, requests
  io.write(json.encode(record), "\n")
end
