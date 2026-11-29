local linkedspec = require("linkedspec")
local source = 'Top::\n -> Done { return(7) }\nDone::\n /x/\n'
local identity = "generated/options.spec"
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local plan = linkedspec.build_generated_rule_plan(compiled)
local load_chunk = loadstring or load
local emitted = assert(load_chunk(linkedspec.emit_lua_source_v2(compiled, identity)))()
local trace = linkedspec.trace_config_disabled()

local routes = {
  { "generated direct", function(options)
    return linkedspec.execute_generated_parser_v2(compiled, plan, "x", identity, options)
  end },
  { "generated traced", function(options)
    return linkedspec.execute_generated_parser_with_trace_v2(compiled, plan, "x", trace, identity, options)
  end },
  { "emitted direct", function(options) return emitted.execute("x", options) end },
  { "emitted traced", function(options) return emitted.execute_with_trace("x", trace, options) end },
}

local failures = {}
local function check_invalid_options(name, invoke, message)
  for _, invalid in ipairs({ true, 0, "options", false }) do
    local ok, value = pcall(invoke, invalid)
    if ok then
      failures[#failures + 1] = name .. " accepted " .. tostring(invalid)
    else
      assert(value == message, name .. ": " .. tostring(value))
    end
  end
end

for _, route in ipairs(routes) do
  local name, invoke = route[1], route[2]
  local options = { top_rule = "Top" }
  assert(invoke() == 7 and invoke({}) == 7 and invoke(options) == 7, name)
  assert(options.top_rule == "Top" and options.trace == nil and options._generated_families == nil, name)
  check_invalid_options(name, invoke, "GeneratedSourceError: generated execution options must be a table")
end

local function failure(options)
  return linkedspec.generated_source_execution_failed(identity, "detail", options)
end
assert(linkedspec.is_generated_source_error(failure()))
assert(linkedspec.is_generated_source_error(failure({})))
local diagnosed = failure({ rule_label = "Top", handler_family = "default" })
assert(linkedspec.is_generated_source_error(diagnosed) and diagnosed.source_identity == identity)
assert(diagnosed.rule_label == "Top" and diagnosed.handler_family == "default" and diagnosed.detail == "detail")
check_invalid_options("failure construction", failure,
  "GeneratedSourceError: generated execution failure options must be a table")

assert(#failures == 0, table.concat(failures, "\n"))
