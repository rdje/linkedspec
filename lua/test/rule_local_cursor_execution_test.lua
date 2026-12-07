local linkedspec = require("linkedspec")
local json = linkedspec.json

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

local function check_contains(actual, expected, label)
  check(tostring(actual):find(expected, 1, true) ~= nil, (label or "text differs") ..
    ": expected to contain " .. expected .. ", got " .. tostring(actual))
end

local function check_same_json(actual, expected, label)
  check_equal(json.encode(actual), json.encode(expected), label)
end

local function read_file(path)
  local handle = assert(io.open(path, "rb"))
  local value = assert(handle:read("*a"))
  assert(handle:close())
  return value
end

local function write_file(path, value)
  local handle = assert(io.open(path, "wb"))
  assert(handle:write(value))
  assert(handle:close())
end

local function capture(operation)
  local ok, value = pcall(operation)
  return ok, value
end

local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function command_succeeded(command)
  local first, _, third = os.execute(command)
  if type(first) == "number" then return first == 0 end
  return first == true and (third == nil or third == 0)
end

local function with_temp_directory(operation)
  local temp_root = assert(os.getenv("TMPDIR"), "TMPDIR is required")
  assert(temp_root ~= "", "TMPDIR must not be empty")
  local template = temp_root:gsub("/+$", "") .. "/linkedspec-lua-cursor-execution.XXXXXX"
  local handle = assert(io.popen("mktemp -d " .. shell_quote(template), "r"))
  local root = assert(handle:read("*l"))
  assert(handle:close())
  local ok, value = pcall(operation, root)
  local cleaned = command_succeeded("rm -rf " .. shell_quote(root))
  if not cleaned then error("unable to clean cursor-execution test directory", 0) end
  if not ok then error(value, 0) end
end

local function compile_source(source)
  return linkedspec.compile_spec(linkedspec.parse_spec(source))
end

local function normalized_compiled(source)
  local parsed = linkedspec.parse_spec(source)
  local normalized = linkedspec.spec_ast.from_json(
    "SpecFile",
    json.decode(json.encode(linkedspec.spec_ast.to_json(parsed)))
  )
  return linkedspec.compile_spec(normalized)
end

local function runtime_value(compiled, input, engine_options, parse_options)
  return linkedspec.runtime_parse(
    linkedspec.runtime_engine(compiled, engine_options),
    input,
    parse_options
  ).value
end

local contract = json.decode(read_file("capability_conformance/rule_local_cursor_contract.json"))

local parent_child_cases = {
  {
    id = "and_to_or_blind",
    input = "prefix x",
    expected = json.array({ "hit" }),
    source = [[
Top::AND
 => Child
Child:
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "or_to_and_blind",
    input = "prefix x",
    expected = json.null,
    source = [[
Top::|
 => Child
Child:AND
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "and_to_or_action",
    input = "x junk x",
    expected = "hit",
    source = [[
Top::AND
 -> Child { return(call(Child)) }
Child:
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "or_to_and_action",
    input = "prefix x junk x",
    expected = json.null,
    source = [[
Top::|
 -> Child { return(call(Child)) }
Child:AND
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "and_to_or_call",
    input = "p junk x",
    expected = "hit",
    source = [[
Top::AND
 /p/
 -> Top { return(call(Child)) }
Child:
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "or_to_and_call",
    input = "prefix p junk x",
    expected = json.null,
    source = [[
Top::|
 /p/
 -> Top { return(call(Child)) }
Child:AND
 /x/
 -> Child { return("hit") }
]],
  },
  {
    id = "and_to_or_recursion",
    input = "p junk xp junk z",
    expected = json.array({ json.array({ "done" }) }),
    source = [[
Top::AND
 /p/
 -> Top { return(call(Child)) }
Child:OR
 /x/ -> Child[0] { return(call(Top)) }
 /z/ -> Child[1] { return("done") }
]],
  },
  {
    id = "or_to_and_recursion",
    input = "junk p junk x z",
    expected = json.null,
    source = [[
Top::|
 /p/ -> Top[0] { return(call(Child)) }
 /z/ -> Top[1] { return("done") }
Child:AND
 /x/ -> Child { return(call(Top)) }
]],
  },
}

local structural_cases = {
  {
    id = "ordered_landmarks",
    input = "junk h junk b",
    expected = json.array({ "header", "body" }),
    source = [[
Top::AND
 => Header
 => Body
Header:
 /h/
 -> Header { return("header") }
Body:
 /b/
 -> Body { return("body") }
]],
  },
  {
    id = "anchored_choice",
    input = "prefix x",
    expected = json.null,
    source = [[
Top::|
 => X
 => Y
X:AND
 /x/
 -> X { return("x") }
Y:AND
 /y/
 -> Y { return("y") }
]],
  },
}

local function id_set(rows)
  local result = {}
  for _, row in ipairs(rows) do result[row.id] = true end
  return result
end

local function contract_id_set(rows)
  local result = {}
  for _, row in ipairs(rows) do result[row.id] = true end
  return result
end

local function sorted_keys(values)
  local result = {}
  for key in pairs(values) do result[#result + 1] = key end
  table.sort(result)
  return table.concat(result, ",")
end

check_equal(
  sorted_keys(id_set(parent_child_cases)),
  sorted_keys(contract_id_set(contract.parent_child_cases)),
  "parent-child case ids"
)
check_equal(
  sorted_keys(id_set(structural_cases)),
  sorted_keys(contract_id_set(contract.structural_replacements)),
  "structural case ids"
)

for _, case in ipairs(parent_child_cases) do
  check_same_json(
    runtime_value(compile_source(case.source), case.input),
    case.expected,
    case.id .. " live"
  )
  check_same_json(
    runtime_value(normalized_compiled(case.source), case.input),
    case.expected,
    case.id .. " normalized"
  )
end

for _, case in ipairs(structural_cases) do
  check_same_json(
    runtime_value(compile_source(case.source), case.input),
    case.expected,
    case.id .. " live"
  )
  check_same_json(
    runtime_value(normalized_compiled(case.source), case.input),
    case.expected,
    case.id .. " normalized"
  )
end

check_equal(#contract.family_cases, 36, "family row count")
local action_collecting_modes = {
  Star = true,
  Plus = true,
  Optional = true,
  Or = true,
  OrPlus = true,
  OrBounded = true,
}
for _, row in ipairs(contract.family_cases) do
  local prefix = row.header:sub(1, 5) == "Top::" and "" or
    "Root::\n I { return(\"unused\") }\n\n"
  local source = prefix .. row.header .. "\n /x/ -> Top { return(\"hit\") }\n"
  for _, route in ipairs({
    { name = "live", compiled = compile_source(source) },
    { name = "normalized", compiled = normalized_compiled(source) },
  }) do
    local ok, result = capture(function()
      return runtime_value(route.compiled, "prefix x", nil, { top_rule = "Top" })
    end)
    if row.cursor_policy == "seek" then
      local mode_name = route.compiled:rule("Top").mode_metadata.name
      local expected = "hit"
      if action_collecting_modes[mode_name] then
        expected = mode_name == "Optional" and json.array({ "hit" }) or
          json.array({ "hit", "hit" })
      end
      check(
        ok and json.encode(result) == json.encode(expected),
        row.id .. " " .. route.name .. " seeks"
      )
    elseif row.id == "word_and_upper_open_body" or row.id == "word_and_upper_open_top" then
      check_equal(
        ok and json.encode(result) or "error: " .. tostring(result),
        "[]",
        row.id .. " " .. route.name .. " permits zero consuming iterations"
      )
    else
      check(
        (ok and result == json.null) or
          (not ok and tostring(result):find("expected at least", 1, true) ~= nil),
        row.id .. " " .. route.name .. " consumes"
      )
    end
  end
end

with_temp_directory(function(root)
  local case = parent_child_cases[5]
  local path = root .. "/loaded.spec"
  write_file(path, case.source)
  local loaded = linkedspec.load_and_compile_spec(
    linkedspec.path_spec_request(path),
    linkedspec.spec_load_options({ cwd = root, search_roots = {} })
  )
  check_same_json(
    linkedspec.runtime_parse(loaded:create_engine(), case.input).value,
    case.expected,
    "loaded execution derives entered policies"
  )
end)

do
  local case = parent_child_cases[5]
  local emitter = linkedspec.trace_emitter(
    linkedspec.trace_config_enabled(linkedspec.TRACE_DEBUG),
    { stdout_writer = function() end }
  )
  local result = linkedspec.runtime_parse(
    linkedspec.runtime_engine(compile_source(case.source)),
    case.input,
    { trace = emitter }
  )
  check_same_json(result.value, case.expected, "traced execution value")
  local entries = {}
  local decisions = {}
  for _, event in ipairs(linkedspec.trace_events(emitter)) do
    if event.topic == "lua_runtime:rule" and event.kind == linkedspec.TRACE_ENTER then
      entries[#entries + 1] = event.details
    elseif event.topic == "lua_runtime:regex_match" and event.kind == linkedspec.TRACE_DECISION then
      decisions[#decisions + 1] = event.details
    end
  end
  local entry_text = table.concat(entries, "\n")
  local decision_text = table.concat(decisions, "\n")
  check_contains(entry_text, "rule=Top ", "trace has parent entry")
  check_contains(entry_text, "family=and cursor_policy=consume", "trace has parent policy")
  check_contains(entry_text, "rule=Child ", "trace has child entry")
  check_contains(entry_text, "family=or_default cursor_policy=seek", "trace has child policy")
  check_contains(decision_text, "rule=Top cursor_policy=consume", "regex trace has parent policy")
  check_contains(decision_text, "rule=Child cursor_policy=seek", "regex trace has child policy")
end

do
  local and_compiled = compile_source([[
Top::AND
 /x/ -> Top { return("hit") }
]])
  check_same_json(
    runtime_value(and_compiled, "prefix x"),
    json.null,
    "default normal engine derives AND consume"
  )

  check_equal(
    linkedspec.execute_generated_parser_v2(
      and_compiled,
      linkedspec.build_generated_rule_plan(and_compiled),
      "prefix x",
      "cursor-v2-and.spec"
    ),
    json.null,
    "generated v2 derives AND consume"
  )

  local pipe_compiled = compile_source([[
Top::|
 => X
 => Y
X:
 I { return("x") }
 /x/
Y:
 I { return("y") }
 /y/
]])
  check_equal(runtime_value(pipe_compiled, "xy"), "x", "normal compact pipe is choice")
  local pipe_plan = linkedspec.build_generated_rule_plan(pipe_compiled)
  check_equal(pipe_plan[1].family, "or_bcode", "generated v2 compact pipe is OR family")
  check_equal(
    linkedspec.execute_generated_parser_v2(
      pipe_compiled,
      pipe_plan,
      "xy",
      "cursor-v2-pipe.spec"
    ),
    "x",
    "generated v2 compact pipe uses choice interpretation"
  )
end

do
  local edge = ' /x/ -> Top[0] { return("action") }\n'
  local ordered = ' /x/ -> Top[0] { set(flag, true) }\n /y/ -> Top[1] { return("action") }\n'
  local regex_only = ' /x/\n /y/\n'
  local exit = ' E { return("exit") }\n'
  local cases = {
    {"first required slot", "Top::AND\n" .. edge .. exit, "z", json.null, false, 0, {}},
    {"later required slot", "Top::AND\n" .. ordered .. exit, "x", json.null, false, 1, {}},
    {"LX fallthrough", "Top::AND\n" .. edge .. " LX { set(flag, true) }\n" .. exit,
     "z", json.null, false, 0, {"LX"}},
    {"explicit LX result", "Top::AND\n" .. edge .. ' LX { return("local-miss") }\n' .. exit,
     "z", "local-miss", true, 0, {"LX"}},
    {"explicit action result", "Top::AND\n" .. ordered .. exit, "xy", "action", true, 2, {}},
    {"repetition finalization", "Top::OR{2}\n" .. edge .. exit, "xx", "exit", true, 2, {"E"}},
    {"single structural slot miss", "Top::AND\n /x/\n" .. exit,
     "z", json.null, false, 0, {}},
    {"later structural slot miss", "Top::AND\n" .. regex_only .. exit,
     "x", json.null, false, 1, {}},
    {"structural LX fallthrough", "Top::AND\n LX { set(flag, true) }\n" .. regex_only .. exit,
     "x", json.null, false, 1, {"LX"}},
    {"explicit structural LX result", 'Top::AND\n LX { return("local-miss") }\n' .. regex_only .. exit,
     "x", "local-miss", true, 1, {"LX"}},
    {"completed structural rule", "Top::AND\n" .. regex_only .. exit,
     "xy", "exit", true, 2, {"E"}},
    {"coordinator finalization", "Top::AND\n" .. exit, "z", "exit", true, 0, {"E"}},
  }
  local unpack_case = table.unpack or unpack
  for _, case in ipairs(cases) do
    local label, source, input, value, matched, offset, expected_hooks = unpack_case(case)
    local compiled = compile_source(source)
    local native = linkedspec.runtime_parse(linkedspec.runtime_engine(compiled), input)
    check_equal(native.value, value, label .. " native result")
    check_equal(native.matched, matched, label .. " native match")
    check_equal(native.cursor_char_offset, offset, label .. " cursor")
    local hooks = {}
    for _, event in ipairs(native.lifecycle_events) do hooks[#hooks + 1] = event.lifecycle end
    check_same_json(json.array(hooks), json.array(expected_hooks), label .. " lifecycle hooks")
    local generated = linkedspec.execute_generated_parser_v2(
      compiled, linkedspec.build_generated_rule_plan(compiled), input, "and-lx.spec"
    )
    check_equal(generated, value, label .. " generated result")
  end
end

if #failures == 0 then
  io.stdout:write("rule-local cursor execution: ", assertions, " assertions passed\n")
else
  io.stderr:write("rule-local cursor execution: ", #failures, " of ", assertions, " assertions failed\n")
  for _, message in ipairs(failures) do io.stderr:write("- ", message, "\n") end
  os.exit(1)
end
