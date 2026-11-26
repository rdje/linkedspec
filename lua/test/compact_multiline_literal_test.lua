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

local fixtures = {
  { "closing-line string space", [=["a]=] .. "\n" .. [=[ }b"]=], "a\n }b", 2 },
  { "opening-line trailing bytes and CRLF", "\"é \t\r\n  }🦀\"", "é \t\r\n  }🦀", 2 },
  { "spaces on a blank literal line", "\"a\n   \n b\"", "a\n   \n b", 3 },
  { "single-quoted literal", "'a\n  \"}b'", "a\n  \"}b", 2 },
  { "escaped quote in continuation", [=["a]=] .. "\n" .. [=[  \"}b"]=], "a\n  \"}b", 2 },
  { "backslash before physical newline", [=["a\]=] .. "\n" .. [=[  }b"]=], "a\\\n  }b", 2 },
  { "quote begins after the first continuation",
    "\"a \t\n  b\"", "a \t\n  b", 4, "\n   ", "\n " },
  { "regex significant opening bytes", [=[matches(" ", /[ ]=] .. "\t\n\t]/)", true, 2 },
  { "regex significant continuation bytes", [=[matches(" ", /[a]=] .. "\n  ]/)", true, 2 },
  { "regex parentheses before the physical newline",
    [=[matches(")", /[))]=] .. "\n  ]/)", true, 2 },
  { "grouped regex continuation", [=[matches(" ", /([a]=] .. "\n  ])/)", true, 2 },
  { "regex without literal space", [=[matches(" ", /[a]=] .. "\n\t]/)", false, 2 },
  { "ordinary argument indentation", "7", 7, 3, "\n  ", " \t\n " },
  { "division with ordinary indentation", "/(8,\n2)", 4, 2, authored = "/(8,\n  2)" },
}

for _, fixture in ipairs(fixtures) do
  check(fixture[1], function()
    local args = fixture.authored or (fixture[5] or "") .. fixture[2] .. (fixture[6] or "")
    local source = "Top:: I.return(" .. args .. ") /x/\nNext: /y/"
    local spec = ls.parse_spec(source)
    local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
    local restored = ls.spec_ast.from_json("SpecFile", document)
    for _, carrier in ipairs({ spec, restored }) do
      local body = carrier.rules[1].body
      assert(#body == 2 and body[1].kind.code == "return(" .. fixture[2] .. ")",
        ls.json.encode(body[1].kind.code or ls.json.null))
      assert(body[1].line == 1 and body[2].source == "/x/" and body[2].line == fixture[4])
      assert(carrier.rules[2].header.line == fixture[4] + 1)
      local engine = ls.runtime_engine(ls.compile_spec(carrier))
      assert(ls.runtime_parse(engine, "x").value == fixture[3])
    end
  end)
end

check("multiline call follows a bare method", function()
  local source = [=[Top:: I.return_undef.return("a]=] .. "\n  " .. [=[b") /x/]=]
  local body = ls.parse_spec(source).rules[1].body
  assert(body[1].kind.code == [=[return_undef(); return("a]=] .. "\n  " .. [=[b")]=])
  assert(body[2].source == "/x/" and body[2].line == 2)
end)

check("unclosed regex with apparent parenthesis closes", function()
  local source = [=[Top:: I.return(matches(")", /[))]=] .. "\n  ]"
  local ok, failure = pcall(ls.parse_spec, source)
  assert(not ok and ls.is_spec_parse_error(failure), tostring(failure))
  assert(tostring(failure) == "SpecParseException(line 1): unclosed arguments for fluent .return",
    tostring(failure))
end)

print(("compact multiline literals: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
