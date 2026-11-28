local linkedspec = require("linkedspec")
local source = 'Top::\n /x/\n E { return(false) }\n'
local compiled = linkedspec.compile_spec(linkedspec.parse_spec(source))
local engine = linkedspec.runtime_engine(compiled)
local disabled = linkedspec.trace_config_disabled()

local routes = {
  { "runtime_engine", "runtime engine options must be a table", function(options)
    return linkedspec.runtime_parse(linkedspec.runtime_engine(compiled, options), "x")
  end },
  { "runtime_parse", "runtime parse options must be a table", function(options)
    return linkedspec.runtime_parse(engine, "x", options)
  end },
  { "runtime_execute", "runtime parse options must be a table", function(options)
    return linkedspec.runtime_execute(engine, "x", options)
  end },
  { "runtime_parse_with_trace", "runtime parse options must be a table", function(options)
    return linkedspec.runtime_parse_with_trace(engine, "x", disabled, options)
  end },
  { "runtime_execute_with_trace", "runtime parse options must be a table", function(options)
    return linkedspec.runtime_execute_with_trace(engine, "x", disabled, options)
  end },
}

local failures = {}
for _, route in ipairs(routes) do
  local name, message, invoke = route[1], route[2], route[3]
  assert(invoke().value == false and invoke({}).value == false, name)
  for _, invalid in ipairs({ true, 0, "options", false }) do
    local ok, result = pcall(invoke, invalid)
    if ok then
      failures[#failures + 1] = name .. " accepted " .. tostring(invalid)
    else
      assert(linkedspec.is_runtime_interpreter_error(result) and result.message == message, name)
    end
  end
  local removed = { parse_mode = "seek" }
  local ok, failure = pcall(invoke, removed)
  assert(not ok and linkedspec.is_runtime_interpreter_error(failure), name)
  assert(failure.code == "parse_mode_override_removed" and failure.diagnostic.stage == "prepare_options", name)
  assert(removed.parse_mode == "seek" and removed.trace == nil, name)
end

local engine_options = { max_iterations = 2, spec_name = "runtime-options" }
assert(linkedspec.runtime_engine(compiled, engine_options).max_iterations == 2)
assert(engine_options.max_iterations == 2 and engine_options.spec_name == "runtime-options")

for _, invoke in ipairs({ linkedspec.runtime_parse_with_trace, linkedspec.runtime_execute_with_trace }) do
  local lines = {}
  local writer = function(line) lines[#lines + 1] = line end
  local options = { top_rule = "Top", stdout_writer = writer }
  assert(invoke(engine, "x", disabled, options).value == false and #lines == 0)
  local enabled = linkedspec.trace_config_enabled(linkedspec.TRACE_HIGH)
  assert(invoke(engine, "x", enabled, options).value == false)
  assert(table.concat(lines):find("lua_runtime:parse", 1, true))
  assert(options.top_rule == "Top" and options.stdout_writer == writer and options.trace == nil)
end

assert(#failures == 0, table.concat(failures, "\n"))
