-- surface: table.unpack result-slot boundary with twenty live non-tail Lua calls
local function f()
  return table.unpack({}, 1, 999982)
end
for _ = 1, 20 do
  local inner = f
  f = function()
    local first = inner()
    return first
  end
end
print(pcall(f))
