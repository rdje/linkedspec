local ls = require("linkedspec")

local rule = "Done: /x/\nTop::\n "
local brace_regex = [=[return(matches("}", /}/))]=]
local rejected = {
  { "action edge", rule .. "-> Done { return(7)", 3, "action edge" },
  { "blind edge", rule .. "=> Done { return(7)", 3, "blind edge" },
  { "bare edge", rule .. "Done { return(7)", 3, "bare edge" },
  { "inline header", "Done: /x/\nTop:: -> Done { return(7)", 2, "action edge" },
  { "multiline edge with CRLF", "Done: /x/\r\nTop::\r\n -> Done {\r\n return(7)\r\n",
    3, "action edge" },
  { "regex closing brace", rule .. "-> Done { " .. brace_regex, 3, "action edge" },
  { "quoted closing brace", rule .. [=[=> Done { return("}")]=], 3, "blind edge" },
  { "closed inner block", rule .. "Done { when(true) { return(7) }", 3, "bare edge" },
  { "edge when handler", rule .. "-> Done .when(true) { return(7)", 3, "when handler" },
  { "edge otherwise handler", rule .. "-> Done .when(false) { return(0) }.otherwise { return(7)",
    3, "otherwise handler" },
  { "otherwise on a later physical line",
    rule .. "-> Done .when(false) {\n return(0)\n }.otherwise {\n return(7)",
    5, "otherwise handler" },
  { "lifecycle when handler", rule .. "I.when(true) { return(7)", 3, "when handler" },
  { "lifecycle otherwise handler", rule .. "I.when(false) { return(0) }.otherwise { return(7)",
    3, "otherwise handler" },
}
local accepted = {
  { "closed action", "-> Done { return(7) }", "7", "x" },
  { "closed blind", "=> Done { return(7) }", "[7]", "x" },
  { "closed bare", "Done { return(7) }", "7", "x" },
  { "closed action with regex", "-> Done { " .. brace_regex .. " }", "true", "x" },
  { "closed blind with quote", [=[=> Done { return("}") }]=], [=[["}"]]=], "x" },
  { "closed attached edge condition", "-> Done .when(false) { return(0) }.otherwise { return(7) }",
    "7", "x" },
  { "closed attached lifecycle condition", "I.when(false) { return(0) }.otherwise { return(7) }",
    "7", "" },
}

local passed, failed = 0, 0
local function check(name, body)
  local ok, failure = pcall(body)
  if ok then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write(name, ": ", tostring(failure), "\n")
  end
end

for _, fixture in ipairs(rejected) do
  check(fixture[1], function()
    local ok, failure = pcall(ls.parse_spec, fixture[2])
    assert(not ok and ls.is_spec_parse_error(failure), "expected a typed parse error")
    assert(failure.line == fixture[3], tostring(failure))
    assert(failure.message == "unclosed " .. fixture[4] .. " block", tostring(failure))
  end)
end

for _, fixture in ipairs(accepted) do
  check(fixture[1], function()
    local spec = ls.parse_spec(rule .. fixture[2])
    local engine = ls.runtime_engine(ls.compile_spec(spec))
    local value = ls.json.encode(ls.runtime_parse(engine, fixture[4]).value)
    assert(value == fixture[3], value)
  end)
end

for _, prefix in ipairs({ "I", "" }) do
  check("unclosed lifecycle " .. prefix, function()
    local spec = ls.parse_spec(rule .. prefix .. " { return(7)")
    local ok, failure = pcall(ls.validate_spec, spec)
    assert(not ok and tostring(failure) ==
      "SpecValidationException: rule 'Top' has unbalanced braces: 1 unmatched open", tostring(failure))
  end)
end

print(("unclosed edge and handler blocks: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
