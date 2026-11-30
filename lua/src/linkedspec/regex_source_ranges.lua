-- Private zero-based byte ranges within each parsed regex's authored line.
-- Weak keys keep the ranges tied to the lifetime of the parsed body elements.
return setmetatable({}, { __mode = "k" })
