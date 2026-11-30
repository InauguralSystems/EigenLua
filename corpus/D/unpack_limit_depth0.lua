-- surface: table.unpack result-slot boundary in a direct protected call
local ok = pcall(table.unpack, {}, 1, 999982)
print(ok)
