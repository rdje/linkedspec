-- Reuse exact native scheduler bodies; full carriers follow native port completion.
local path = "lua/test/staged_ast_enrichment_contract_test.lua"
local file = assert(io.open(path, "rb"))
local source = assert(file:read("*a")); assert(file:close())
local function one(token)
  local first, last = assert(source:find(token, 1, true))
  assert(not source:find(token, last + 1, true), "duplicate native selection boundary")
  return first
end
local definitions_end = one("check_equal(contract.contract_id, CONTRACT_ID, \"neutral contract id\")")
local native_start = one("local inert_callback = function()")
local native_end = one("local production_parsed, production_compiled = compile_source(PRODUCTION_SOURCE)")
local summary_start = one("if #failures == 0 then")
local recursive_scope = one(";(function()")
local recursive_close = one("\nend)()\n")
assert(definitions_end < native_start and native_start < recursive_scope and
  recursive_scope < native_end and native_end < recursive_close and recursive_close < summary_start)
local function blank(first, last)
  local _, lines = source:sub(first, last):gsub("\n", "")
  return string.rep("\n", lines)
end
local selected = source:sub(1, definitions_end - 1) .. blank(definitions_end, native_start - 1) ..
  source:sub(native_start, native_end - 1) .. "end)()" .. blank(native_end, summary_start - 1) ..
  source:sub(summary_start)
local count
selected, count = selected:gsub("Lua staged%-AST enrichment contract:", "Focused Lua native staged-AST compatibility:")
assert(count == 2, "native summary inventory changed")
local loader = loadstring or load
local chunk, diagnostic = loader(selected, "@" .. path)
assert(chunk, diagnostic)
io.write("Selected original native scheduler span; frontend/admission/carrier groups deferred\n")
chunk()
