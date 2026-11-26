local ls = require("linkedspec")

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

local function restored(spec)
  local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
  return ls.spec_ast.from_json("SpecFile", document)
end

local function trace_options()
  return {
    trace = ls.trace_emitter(ls.trace_config_enabled(ls.TRACE_DEBUG), {
      stdout_writer = function() end,
    }),
  }
end

local function validate_through_routes(spec, expected)
  for _, carrier in ipairs({ spec, restored(spec) }) do
    for _, options in ipairs({ {}, trace_options() }) do
      local ok, failure = pcall(ls.validate_spec, carrier, options)
      if expected then
        assert(not ok and tostring(failure) == "SpecValidationException: " .. expected, tostring(failure))
      else
        assert(ok, tostring(failure))
      end
    end
  end
end

local function runtime_value(spec, input)
  return ls.runtime_parse(ls.runtime_engine(ls.compile_spec(spec)), input).value
end

local open_regex = [=[return(matches("{", /{/))]=]
local close_regex = [=[return(matches("}", /}/))]=]
for _, marker in ipairs({ "I", "LS", "LE", "LX", "E", "EX", "IT" }) do
  check("compact marker " .. marker, function()
    local spec = ls.parse_spec("Top::\n " .. marker .. "." .. open_regex)
    local element = spec.rules[1].body[1]
    assert(element.source == marker and element.kind.code == open_regex)
    validate_through_routes(spec)
  end)
end

for _, fixture in ipairs({
  { "compact close", "Top:: I." .. close_regex, "", "true" },
  { "explicit group", [=[Top:: I { return(matches("}", /([})])/)) } /x/]=], "x", "true" },
  { "standalone", "Top:: { " .. open_regex .. " } /x/", "x", "true" },
  { "quoted braces", [=[Top:: I { return("{ / }") } /x/]=], "x", [=["{ / }"]=] },
  { "ordinary regex", [=[Top:: I { return(matches("x", /x/)) } /x/]=], "x", "true" },
  { "division", "Top:: I.return(/(8, 2))", "", "4" },
  { "multiline regex", "Top:: I {\n return(matches(\" \", /[é\r\n   }]/))\n } /x/", "x", "true" },
  { "division then regex", "Top:: I {\n a = /(8, 2)\n" ..
    [=[ return([a, matches("}", /}/)]) } /x/]=], "x", "[4,true]" },
}) do
  check(fixture[1], function()
    local spec = ls.parse_spec(fixture[2])
    validate_through_routes(spec)
    assert(ls.json.encode(runtime_value(spec, fixture[3])) == fixture[4])
    assert(ls.json.encode(runtime_value(restored(spec), fixture[3])) == fixture[4])
  end)
end

local function lifecycle_source(code, source)
  local spec = ls.parse_spec("Top:: I.return(true)")
  local element = spec.rules[1].body[1]
  element.kind.code = code
  element.source = source
  return spec
end

local missing_close = "rule 'Top' has unbalanced braces: 1 unmatched open"
local extra_close = "rule 'Top' has unbalanced braces: 1 unmatched close"
for _, fixture in ipairs({
  { "missing close beside closing regex", lifecycle_source(close_regex, "I { " .. close_regex), missing_close },
  { "extra close beside opening regex", lifecycle_source(open_regex, "I { " .. open_regex .. " } }"), extra_close },
  { "close then open", lifecycle_source("}{", "I"), extra_close },
  { "ordinary explicit EOF", ls.parse_spec("Top:: I { return(true)"), missing_close },
  { "ordinary shorthand EOF", ls.parse_spec("Top:: { return(true)"), missing_close },
}) do
  check(fixture[1], function()
    validate_through_routes(fixture[2], fixture[3])
  end)
end

check("imbalances in separate lifecycle blocks cannot cancel", function()
  local spec = ls.parse_spec("Top:: I.return(true) E.return(true)")
  local body = spec.rules[1].body
  body[1].source = "I { return(true)"
  body[2].source = "E { return(true) } }"
  validate_through_routes(spec, missing_close)
end)

io.write(string.format("lifecycle regex braces: %d passed, %d failed\n", passed, failed))
assert(failed == 0, "lifecycle regex brace validation regressions")
