-- surface: table.unpack's result limit under twenty live non-tail Lua calls, away from the boundary.
-- The exact limit is unspecified (LEDGER.md, "The table.unpack result limit"), so these
-- counts hold under any cap from 999000 to 999999: they do not show that the boundary matches.
local function nest(n)
  local f = function() return select("#", table.unpack({}, 1, n)) end
  for _ = 1, 20 do
    local inner = f
    f = function()
      local first = inner()
      return first
    end
  end
  return pcall(f)
end
print(nest(999000))
print(nest(1000000))
