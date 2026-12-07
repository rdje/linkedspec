local M = {}

-- Cross-rule or reordered dependencies select the authored edges in order.
-- Increasing self edges share the rule's full structural sequence.
function M.and_required_steps(rule)
  local previous = -1
  for _, edge in ipairs(rule.action_edges) do
    local target = edge.targets[1]
    if target.label ~= rule.label or target.index <= previous then
      local steps = {}
      for _, action in ipairs(rule.action_edges) do
        steps[#steps + 1] = { regex_index = action.regex_index, action = action }
      end
      return steps
    end
    previous = target.index
  end
  local steps = {}
  for _, slot in ipairs(rule.regex_slots) do
    steps[#steps + 1] = { regex_index = slot.regex_index }
  end
  return steps
end

return M
