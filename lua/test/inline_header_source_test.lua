local ls = require("linkedspec")
local unpack = table.unpack or unpack

local slash_match = [=[return(matches("{/", /\{\//))]=]
local bare_slash = [=[return("a/b")]=]
local spaced_slash = [=[return("a  /  b")]=]
local unicode_slash = [=[return("é🦀/  水")]=]
local quote_and_slash = [=[return("a\"/b")]=]
local regex_first_slash = [=[return(matches("x",/x/))]=]

local fixtures = {
  { "escaped brace and slash", "Top:: I." .. slash_match .. " /x/",
    "I." .. slash_match .. " /x/", "Default", slash_match, "true" },
  { "adjacent quoted slash", "Top::I." .. bare_slash .. " /x/",
    "I." .. bare_slash .. " /x/", "Default", bare_slash, [=["a/b"]=] },
  { "repeated literal spaces", "Top::\tI." .. spaced_slash .. " /x/",
    "I." .. spaced_slash .. " /x/", "Default", spaced_slash, [=["a  /  b"]=] },
  { "Unicode before slash", "Top:: I." .. unicode_slash .. " /x/",
    "I." .. unicode_slash .. " /x/", "Default", unicode_slash, [=["é🦀/  水"]=] },
  { "escaped quote before slash", "Top:: I." .. quote_and_slash .. " /x/",
    "I." .. quote_and_slash .. " /x/", "Default", quote_and_slash, [=["a\"/b"]=] },
  { "regex adjacent to comma", "Top:: I." .. regex_first_slash .. " /x/",
    "I." .. regex_first_slash .. " /x/", "Default", regex_first_slash, "true" },
  { "internal header spacing", [=[Top:: I {  return("a/b") } /x/]=],
    [=[I {  return("a/b") } /x/]=], "Default", bare_slash, [=["a/b"]=] },
  { "body-line twin", "Top::\n I." .. slash_match .. " /x/",
    "", "Default", slash_match, "true" },
  { "explicit AND", "Top::AND\t I." .. unicode_slash .. " /x/",
    "I." .. unicode_slash .. " /x/", "And", unicode_slash, [=["é🦀/  水"]=] },
  { "explicit bounded OR", "Top::OR{1,2} I." .. bare_slash .. " /x/",
    "I." .. bare_slash .. " /x/", "OrBounded", bare_slash, [=["a/b"]=] },
  { "explicit mode beside regex", "Top::AND/x/", "/x/", "And" },
  { "default mode beside regex", "Top::/x/", "/x/", "Default" },
  { "empty header", "Top::", "", "Default" },
  { "empty non-top header", "Child:", "", "Default" },
}

local passed, failed = 0, 0
for _, fixture in ipairs(fixtures) do
  local name, source, rest, mode, code, value = unpack(fixture, 1, 6)
  local ok, failure = pcall(function()
    local spec = ls.parse_spec(source)
    local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
    local restored = ls.spec_ast.from_json("SpecFile", document)
    for _, carrier in ipairs({ spec, restored }) do
      local rule = carrier.rules[1]
      assert(rule.header.rest == rest, ls.json.encode(rule.header.rest))
      assert(rule.header.mode.name == mode, rule.header.mode.name)
      if code then
        assert(rule.body[1].kind.code == code, ls.json.encode(rule.body[1].kind.code))
        local engine = ls.runtime_engine(ls.compile_spec(carrier))
        assert(ls.json.encode(ls.runtime_parse(engine, "x").value) == value)
      end
    end
  end)
  if ok then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write(name, ": ", tostring(failure), "\n")
  end
end
print(("inline header source: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
