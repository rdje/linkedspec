local linkedspec = require("linkedspec")
local native = require("linkedspec_regex_pcre2")

local failures = {}
local function check(label, operation)
  local ok, failure = pcall(operation)
  if not ok then failures[#failures + 1] = label .. ": " .. tostring(failure) end
end

for _, case in ipairs({
  { "(", 1, "missing closing parenthesis" },
  { "[", 1, "missing terminating ] for character class" },
  { "é(", 3, "missing closing parenthesis" },
}) do
  local pattern, byte_offset, provider_text = case[1], case[2], case[3]
  local diagnostic = "PCRE2 compile error at byte " .. byte_offset .. ": " .. provider_text

  check("native " .. pattern, function()
    local ok, failure = pcall(native.compile, pattern)
    assert(not ok and type(failure) == "string", tostring(failure))
    assert(failure:sub(-#diagnostic) == diagnostic, failure)
  end)

  check("public " .. pattern, function()
    local ok, failure = pcall(linkedspec.compile_runtime_regex_alternation, { "a", pattern })
    assert(not ok and linkedspec.is_runtime_regex_error(failure), tostring(failure))
    assert(failure.stage == "regex_compile" and failure.alternative_index == 1 and failure.pattern == pattern)
    assert(failure.message:sub(-#diagnostic) == diagnostic, failure.message)
  end)
end

check("native match after compile failures", function()
  local match = native.match(native.compile("(?<letter>é)"), "é!", 0, true)
  assert(match.start_byte == 0 and match.end_byte == 2)
  assert(match.captures[1] == "é" and match.named.letter == "é")
end)

check("public match after compile failures", function()
  local regex = linkedspec.compile_runtime_regex_alternation({ "a", "(?<letter>é)" })
  local match = regex:consume_match("é!", 0)
  assert(match.alternative_index == 1 and match:text() == "é" and match.byte_end == 2)
end)

assert(#failures == 0, table.concat(failures, "\n"))
