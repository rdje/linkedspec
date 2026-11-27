local linkedspec = require("linkedspec")

local failures = {}
for _, source in ipairs({
  "values.sorted.count()",
  "data.child.count()",
  "values.sorted[0]",
  "values.sorted[0].lowercase()",
}) do
  local expression = linkedspec.parse_action_expression(source)
  if expression.kind ~= "raw_perl" or expression.reason ~= "invalid_fluent_chain" then
    failures[#failures + 1] = source .. " admitted as " .. expression.kind
  end
end

local final = linkedspec.parse_action_expression("values.sorted")
assert(final.kind == "fluent_chain" and #final.calls == 1 and final.calls[1].method == "sorted")

local explicit = linkedspec.parse_action_expression("values.sorted().count")
assert(explicit.kind == "fluent_chain" and explicit.receiver.kind == "variable" and #explicit.calls == 2)

local indexed = linkedspec.parse_action_expression("values.sorted()[0].lowercase()")
assert(indexed.kind == "fluent_chain" and indexed.receiver.kind == "value_access")
assert(indexed.receiver.source == "values.sorted()[0]" and indexed.calls[1].method == "lowercase")

assert(#failures == 0, table.concat(failures, "\n"))
