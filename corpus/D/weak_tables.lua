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
local mt = {__mode = "v"}
local a, b = setmetatable({}, mt), setmetatable({}, mt)
local detached = setmetatable({}, mt)
setmetatable(detached, nil)
local saved = {}
a[1] = saved
mt.__mode = nil
saved = nil
a[2], b[1], detached[1] = {}, {}, {}
collectgarbage()
print(type(a[1]), type(a[2]), type(b[1]))
rawset(mt, "__mode", "v")
collectgarbage()
collectgarbage()
print(a[1], a[2], b[1], type(detached[1]))
local x = 1
local function up() return x end
local ids = setmetatable({}, {__mode = "kv"})
ids[debug.upvalueid(up, 1)] = "live"
ids.id = debug.upvalueid(up, 1)
collectgarbage()
print(ids[debug.upvalueid(up, 1)], ids.id == debug.upvalueid(up, 1))
local cache = setmetatable({}, {__mode = "v"})
for i = 1, 2048 do cache[i] = true; cache[i] = nil end
for i = 1, 30 do cache[i] = i end
local n = 0
for i in pairs(cache) do
  cache[i] = nil
  n = n + 1
end
print(n, next(cache))
