-- surface: table.unpack's result limit in a direct protected call, away from the boundary.
-- The exact limit is unspecified (LEDGER.md, "The table.unpack result limit"), so these
-- counts hold under any cap from 999000 to 999999: they do not show that the boundary matches.
print(pcall(table.unpack, {}, 1, 999000) == true)
print(pcall(table.unpack, {}, 1, 1000000))
print(pcall(table.unpack, {}, 1, 2^31))
print(pcall(table.unpack, {}, 0, math.maxinteger))
