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

local function execute(spec, input)
  return ls.runtime_parse(ls.runtime_engine(ls.compile_spec(spec)), input).value
end

local function assert_member(element, expected_type, expected_code, expected_line, expected_source)
  local kind = ls.spec_ast.node_type(element.kind)
  assert(kind == expected_type, kind)
  assert(element.kind.code == expected_code, ls.json.encode(element.kind.code or ls.json.null))
  assert(element.line == expected_line, tostring(element.line))
  assert(element.source == expected_source, ls.json.encode(element.source))
end

local strings = {
  { "plain newline", [=[return("a]=] .. "\n" .. [=[b")]=], "a\nb", 2 },
  { "closing brace on following line", [=[return("a]=] .. "\n" .. [=[}b")]=], "a\n}b", 2 },
  { "significant spaces and CRLF", "return(\"a \t\r\n   }é\")", "a \t\r\n   }é", 2 },
  { "single-quoted braces and double quote", "return('é\n\n { \"🦀')", "é\n\n { \"🦀", 3 },
  { "escaped quote on following line", [=[return("a]=] .. "\n" .. [=[  \"}b")]=],
    "a\n  \"}b", 2 },
  { "backslash at the physical newline", [=[return("a\]=] .. "\n" .. [=[  }b")]=],
    "a\\\n  }b", 2 },
}

for _, fixture in ipairs(strings) do
  check(fixture[1], function()
    local authored = "I { " .. fixture[2] .. " }"
    local source = "Top:: " .. authored .. " /x/\nNext: /y/"
    local spec = ls.parse_spec(source)
    local document = ls.json.decode(ls.json.encode(ls.spec_ast.to_json(spec)))
    local restored = ls.spec_ast.from_json("SpecFile", document)
    for _, carrier in ipairs({ spec, restored }) do
      local body = carrier.rules[1].body
      assert_member(body[1], "CodeBlockBodyElementKind", fixture[2], 1, authored)
      assert(#body == 2 and body[2].source == "/x/" and body[2].line == fixture[4])
      assert(carrier.rules[2].header.line == fixture[4] + 1)
      assert(execute(carrier, "x") == fixture[3])
    end
  end)
end

local string_code = [=[return("x]=] .. "\n" .. [=[  }y")]=]
for _, fixture in ipairs({
  { "standalone block", "Top::\n ", "", 1, "CodeBlockBodyElementKind", "{ " .. string_code .. " }",
    "x", " /x/" },
  { "action edge", "Top::\n /x/ ", "-> Child ", 2, "ActionEdgeBodyElementKind", "-> Child", "xy", "" },
  { "blind edge", "Top::AND\n ", "=> Child ", 1, "BlindEdgeBodyElementKind", "=> Child", "y", "" },
  { "bare edge", "Top::AND\n ", "Child ", 1, "BareEdgeBodyElementKind", "Child", "y", "" },
}) do
  check(fixture[1], function()
    local source = fixture[2] .. fixture[3] .. "{ " .. string_code .. " }" .. fixture[8] .. "\nChild: /y/"
    local spec = ls.parse_spec(source)
    assert_member(spec.rules[1].body[fixture[4]], fixture[5], string_code, 2, fixture[6])
    assert(spec.rules[2].header.line == 4)
    assert(execute(spec, fixture[7]) == "x\n  }y")
  end)
end

check("closing-line sibling opens a new multiline block", function()
  local init_code = [=[set(out, "x]=] .. "\n" .. [=[  }y")]=]
  local end_code = "return([out, 7])"
  local source = "Top::\n I { " .. init_code .. " } /x/ E {\n " .. end_code .. "\n }\nNext: /y/"
  local spec = ls.parse_spec(source)
  local body = spec.rules[1].body
  assert_member(body[1], "CodeBlockBodyElementKind", init_code, 2, "I { " .. init_code .. " }")
  assert(body[2].source == "/x/" and body[2].line == 3)
  assert_member(body[3], "CodeBlockBodyElementKind", end_code, 3, "E {\n " .. end_code .. "\n }")
  assert(spec.rules[2].header.line == 6)
  assert(ls.json.encode(execute(spec, "x")) == [=[["x\n  }y",7]]=])
end)

check("identical opener on the closing line still advances", function()
  local source = "Top::AND\n => Child {\n return(3)\n } => Child {\n return(7)\n }\nChild: /y/"
  local spec = ls.parse_spec(source)
  local body = spec.rules[1].body
  assert(#body == 2 and spec.rules[2].header.line == 7)
  assert_member(body[1], "BlindEdgeBodyElementKind", "return(3)", 2, "=> Child")
  assert_member(body[2], "BlindEdgeBodyElementKind", "return(7)", 4, "=> Child")
end)

check("invalid suffix uses its physical line", function()
  local spec = ls.parse_spec("Top:: I {\n return(7)\n } $bad")
  assert(spec.rules[1].body[2].line == 3)
  local ok, failure = pcall(ls.validate_spec, spec)
  assert(not ok and tostring(failure) ==
    "SpecValidationException: rule 'Top': unrecognized body syntax at line 3: $bad", tostring(failure))
end)

check("ordinary multiline code and next rule", function()
  local spec = ls.parse_spec("Top::\n I {\n return(7)\n }\nNext: /x/")
  assert(#spec.rules[1].body == 1 and spec.rules[2].header.line == 5)
  assert(execute(spec, "") == 7)
end)

check("multiline compact control", function()
  local spec = ls.parse_spec("Top:: I.return(\"a\n}b\") /x/")
  assert(execute(spec, "x") == "a\n}b")
end)

check("incomplete quote cannot close an edge", function()
  local ok, failure = pcall(ls.parse_spec, "Done: /x/\nTop::\n -> Done { return(\"a\n  }b")
  assert(not ok and ls.is_spec_parse_error(failure), tostring(failure))
  assert(tostring(failure) == "SpecParseException(line 3): unclosed action edge block", tostring(failure))
end)

print(("multiline block source: %d passed, %d failed"):format(passed, failed))
assert(failed == 0)
