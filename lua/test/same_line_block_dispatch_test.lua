local ls = require("linkedspec")

local division = "a = /(8, 2); return(a)"
local regex = [=[pattern = /}/; return(matches("}", pattern))]=]
local fixtures = {
  { "explicit inline initializer", "Top:: I { " .. division .. " } /x/",
    1, 1, "CodeBlockBodyElementKind", division, "x", "4", "I { " .. division .. " }" },
  { "standalone block", "Top:: { " .. regex .. " } /x/",
    1, 1, "CodeBlockBodyElementKind", regex, "x", "true", "{ " .. regex .. " }" },
  { "body-line initializer before named slot", "Top::\n I { " .. division .. " } head = /x/",
    1, 2, "CodeBlockBodyElementKind", division, "x", "4", "I { " .. division .. " }", "head" },
  { "action edge", "Top::\n /x/ -> Child { " .. regex .. " }\nChild: /y/",
    2, 2, "ActionEdgeBodyElementKind", regex, "xy", "true", "-> Child" },
  { "action edge beside the header", "Top:: /x/ -> Child { " .. division .. " }\nChild: /y/",
    2, 1, "ActionEdgeBodyElementKind", division, "xy", "4", "-> Child" },
  { "blind edge", "Top::AND\n => Child { " .. regex .. " }\nChild: /xy/",
    1, 2, "BlindEdgeBodyElementKind", regex, "xy", "true", "=> Child" },
  { "bare edge", "Top::AND\n Child { " .. regex .. " }\nChild: /xy/",
    1, 2, "BareEdgeBodyElementKind", regex, "xy", "true", "Child" },
  { "attached condition", "Top::\n /x/ -> Child .when(true) { " .. regex ..
    " }.otherwise { return(false) }\nChild: /y/",
    2, 2, "ActionEdgeBodyElementKind", "when(true) { " .. regex .. " } otherwise { return(false) }",
    "xy", "true", "-> Child" },
  { "block-opening-line twin", "Top:: I {\n " .. division .. "\n} /x/",
    1, 1, "CodeBlockBodyElementKind", division, "x", "4", "I {\n " .. division .. "\n}" },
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

for _, fixture in ipairs(fixtures) do
  check(fixture[1], function()
    local spec = ls.parse_spec(fixture[2])
    local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
    local restored = ls.spec_ast.from_json("SpecFile", document)
    for _, carrier in ipairs({ spec, restored }) do
      local body = carrier.rules[1].body
      local element = assert(body[fixture[3]], "missing block")
      local kind = ls.spec_ast.node_type(element.kind)
      assert(kind == fixture[5], kind)
      assert(element.line == fixture[4] and element.source == fixture[9], element.source)
      assert(element.kind.code == fixture[6], tostring(element.kind.code))
      if fixture[10] then
        assert(body[fixture[3] + 1].kind.slot_id == fixture[10])
      end
      local engine = ls.runtime_engine(ls.compile_spec(carrier))
      local value = ls.json.encode(ls.runtime_parse(engine, fixture[7]).value)
      assert(value == fixture[8], value)
    end
  end)
end

for _, name in ipairs({ "head", "I", "Ié", "名_e", "1a" }) do
  check("named slot " .. name, function()
    local declaration = name .. "\t= /[{}x]/"
    local spec = ls.parse_spec("Top::\n " .. declaration)
    local element = spec.rules[1].body[1]
    assert(element.kind.slot_id == name and element.kind.pattern == "[{}x]")
    assert(element.source == declaration and element.line == 2)
    ls.validate_spec(spec)
  end)
end

for _, name in ipairs({ "-bad", "123", "-bad{name" }) do
  check("invalid named slot " .. name, function()
    local spec = ls.parse_spec("Top::\n " .. name .. "=/x/")
    local ok, failure = pcall(ls.validate_spec, spec)
    local expected = "SpecValidationException: rule 'Top' has invalid regex slot name '" .. name .. "'"
    assert(not ok and tostring(failure) == expected, tostring(failure))
  end)
end

print(("same-line block dispatch: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
