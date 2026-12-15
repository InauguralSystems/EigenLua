-- surface: weak keys and values, traversal and restoration of strong storage
local keep = {}
local t = setmetatable({keep, {}, label = "alive"}, {__mode = "v"})
t.extra = {}
collectgarbage()
print(t[1] == keep, t[2], rawget(t, "extra"), #t, rawlen(t), t.label)
local k = setmetatable({}, {__mode = "k"})
k[keep] = "live"
k[{}] = "lost"
collectgarbage()
for key, value in pairs(k) do print(key == keep, value) end
local both = setmetatable({}, {__mode = "kv"})
both[keep] = {}
both[{}] = keep
collectgarbage()
print(next(both))
setmetatable(t, nil)
t[2] = {}
collectgarbage()
print(type(t[2]))
local observers = setmetatable({}, {__mode = "v"})
do
  local v = {}
  k[{}] = v
  observers[1] = v
  v = nil
end
collectgarbage()
print(observers[1])
for key in pairs(k) do k[key] = nil end
print(next(k))
local f = function() end
k[f] = "live"
observers[1] = f
print(k[f], observers[1] == f)
f = nil
collectgarbage()
print(next(k), observers[1])
