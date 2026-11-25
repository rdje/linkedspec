-- DART-STARTUP-READING.2.17.3: real post-AST carrier observations.
local json = require("linkedspec.json")
local override = os.getenv("LINKEDSPEC_DIAGNOSTIC_RUNTIME_SOURCE")
if override then
  assert(override:match("^%.linkedspec%-data/") and not override:match("%.%."),
    "runtime fault source must be repository-local ignored data")
  package.loaded["linkedspec.staged_ast_enrichment"] = assert(loadfile(override))()
end
local linkedspec = require("linkedspec")
local staged = require("linkedspec.staged_ast_enrichment")
local function read_json(path)
  local file = assert(io.open(path, "rb")); local text = assert(file:read("*a")); assert(file:close())
  return json.decode(text)
end
local function copy(value) return json.decode(json.encode(value)) end
local fixture, contract, native_fixture = read_json(arg[1]), read_json(arg[2]), read_json(arg[3])
local carriers = {}
for _, policy in ipairs({"keep_text", "diagnostic_node", "fail"}) do
  local source = fixture.spec_template:gsub("@FAILURE_POLICY@", policy)
  local parsed = linkedspec.parse_spec(source)
  linkedspec.validate_spec(parsed)
  local compiled = linkedspec.compile_spec(parsed)
  local normalized = json.decode(json.encode(linkedspec.spec_ast.to_json(parsed)))
  local reconstructed = linkedspec.spec_ast.from_json("SpecFile", normalized)
  linkedspec.validate_spec(reconstructed)
  local reconstructed_compiled = linkedspec.compile_spec(reconstructed)
  local plan = linkedspec.build_generated_rule_plan(compiled)
  local identity = "staged-diagnostic-carriers/lua-" .. policy .. ".spec"
  local emitted = linkedspec.emit_lua_source_v2(compiled, identity)
  local loader = loadstring or load
  local chunk, diagnostic = loader(emitted, "@staged-diagnostic-carrier-generated.lua")
  assert(chunk, diagnostic)
  local generated = chunk()
  carriers[policy] = {
    native = function(input, seed)
      return linkedspec.runtime_parse(linkedspec.runtime_engine(compiled,
        {staged_ast_enrichment_seed = seed}), input).value
    end,
    normalized_reconstructed = function(input, seed)
      return linkedspec.runtime_parse(linkedspec.runtime_engine(reconstructed_compiled,
        {staged_ast_enrichment_seed = seed}), input).value
    end,
    generated_plan = function(input, seed)
      return linkedspec.execute_generated_parser_v2(compiled, plan, input, identity,
        {staged_ast_enrichment_seed = seed})
    end,
    independently_loaded_emitted = function(input, seed)
      return generated.execute(input, {staged_ast_enrichment_seed = seed})
    end,
  }
end
for _, row in ipairs(fixture.cases) do
  for _, carrier in ipairs({"native", "normalized_reconstructed", "generated_plan", "independently_loaded_emitted"}) do
    local calls, starts, requests = 0, 0, json.array()
    local snapshot = copy(contract.resolution_snapshot)
    snapshot.aliases[#snapshot.aliases + 1] = json.harray({
      declaring_spec_id = fixture.declaring_spec_id, authored_id = fixture.parser_selector,
      resolved_spec_id = "registry:expr-v2",
    })
    for _, entry in ipairs(snapshot.entries) do
      if row.entry_bytes and entry.resolved_spec_id == "registry:expr-v2" then
        entry.ceilings.max_diagnostic_bytes = row.entry_bytes
      end
    end
    local options = copy(native_fixture.options)
    options.declaring_spec_id = fixture.declaring_spec_id
    options.caller_ceilings.max_diagnostic_bytes = row.caller_bytes
    options.caller_ceilings.max_steps = 200
    options.caller_ceilings.max_result_nodes = 128
    local seed = staged.execution_seed(snapshot, options, function()
      starts = starts + 1
      local function callback(request)
        calls = calls + 1
        requests[#requests + 1] = json.harray({depth = request.stage_depth,
          path = copy(request.parent_ast_path), effective_bytes = request.effective.max_diagnostic_bytes,
          text = request.text})
        local right = json.encode(request.parent_ast_path) == "[1]"
        if row.behavior == "right_success" and right then return staged.child_success("ok") end
        if row.behavior == "right_marker" and right and request.stage_depth == 1 then
          local marker = copy(native_fixture.marker)
          local sidecar = marker.staged_parse_job_v2
          sidecar.parser_spec_id, sidecar.text = fixture.parser_selector, "x"
          sidecar.result_policy, sidecar.failure_policy = "replace_marker", row.failure_policy
          sidecar.provenance = copy(request.source_provenance)
          local start = sidecar.provenance.start
          sidecar.provenance.start, sidecar.provenance["end"] = start + 1, start + 2
          return staged.child_success(marker)
        end
        return staged.child_failure(json.harray({code = fixture.failure.code,
          detail = string.rep(fixture.failure.detail, fixture.failure["repeat"])}))
      end
      local callbacks = {}
      for _, entry in ipairs(snapshot.entries) do callbacks[entry.compiled_authority] = callback end
      return {compiled_authorities = callbacks,
        recursive_authority = json.harray({cancellation_token = "carrier", deadline = 100,
          remaining_steps = 100, required_steps = 1, max_depth = 4, max_calls = 10}),
        cancelled = function() return false end, clock = function() return 0 end}
    end)
    for run = 1, fixture.runs do
      local before_calls, before_starts, before_requests = calls, starts, #requests
      local record = json.harray({backend = "lua", carrier = carrier, id = row.id, run = run})
      local input = fixture.input
      local ok, value = pcall(carriers[row.failure_policy][carrier], input, seed)
      if ok then record.result = value
      elseif staged.is_error(value) then record.error_record = staged.to_json(value)
      else record.error_text = tostring(value) end
      record.callbacks, record.authority_starts = calls - before_calls, starts - before_starts
      record.requests = json.array()
      for index = before_requests + 1, #requests do record.requests[#record.requests + 1] = requests[index] end
      record.input_unchanged = input == fixture.input
      io.write(json.encode(record), "\n")
    end
  end
end
