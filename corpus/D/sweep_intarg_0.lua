-- surface: tools/numsweep.py sweep_intarg_0.lua (generated: do not edit; rerun the tool)
local NCH, CH = 1, 0
local function mine(i) return (i - 1) % NCH == CH end
local mt, fmt, concat = math.type, string.format, table.concat
local function R(v)
  local k = mt(v)
  if k == "float" then
    if v ~= v then return "float:nan" end
    if v == 0 then return (1 / v < 0) and "float:-0.0" or "float:0.0" end
    return "float:" .. fmt("%.17g", v)
  elseif k == "integer" then return "int:" .. fmt("%d", v)
  elseif type(v) == "string" then return "str:[" .. v .. "]"
  else return type(v) end
end
local function S(ok, ...)
  if not ok then return "ERR " .. tostring((...)) end
  local n = select("#", ...)
  local t = {}
  for i = 1, n do t[i] = R((select(i, ...))) end
  return "(" .. concat(t, " ") .. ")"
end
-- The sign of NaN is unspecified (GAPS.md, "Unspecified behavior is a ledger
-- class"), and C prints it in a NaN's rendering ("-nan", "+NAN"), where the
-- sign also moves the padding. So the rows that render a value as text
-- (string.format, tostring, concatenation, table.concat) use shown, which is
-- given the argument: when that VALUE is a NaN, the one character slot of
-- its sign prints as "?" (see nansign). Everything else stays exact: the
-- field width, the case, zero padding, a
-- "(0/0)" from %q, numbers (R spells every NaN "float:nan") and error
-- messages. A precision on %s cuts the signed text itself ("-n" against
-- "na"), so that row (cut=true) prints its string as a marker.
local function nansign(s)
  -- The sign takes one character slot, and the field width does not depend
  -- on it. So the slot prints "?": a sign before the nan; else the pad space
  -- before it (right-justified, or the ' ' flag); else the pad space after
  -- it (left-justified); else an added "?" (no width, where both spellings
  -- grow by one).
  local r, k = s:gsub("[+-]([nN][aA][nN])", "?%1")
  if k > 0 then return r end
  r, k = s:gsub(" ([nN][aA][nN])", "?%1", 1)
  if k > 0 then return r end
  r, k = s:gsub("([nN][aA][nN]) ", "?%1", 1)
  if k > 0 then return r end
  return (s:gsub("([nN][aA][nN])", "?%1"))
end
local function SN(cut, ok, ...)
  if not ok then return "ERR " .. tostring((...)) end
  local n = select("#", ...)
  local t = {}
  for i = 1, n do
    local v = (select(i, ...))
    if type(v) == "string" then
      t[i] = cut and "str:<a cut rendering of a NaN>" or ("str:[" .. nansign(v) .. "]")
    else
      t[i] = R(v)
    end
  end
  return "(" .. concat(t, " ") .. ")"
end
local function show(tag, ...) print(tag, S(...)) end
local function shown(tag, v, cut, ...)
  if mt(v) == "float" and v ~= v then print(tag, SN(cut, ...)) else print(tag, S(...)) end
end
local IA = {
  {"2", 2},
  {"2.0", 2.0},
  {"s\"2\"", "2"},
  {"s\"2.0\"", "2.0"},
  {"s\"0x2\"", "0x2"},
  {"2.5", 2.5},
  {"-1.0", -1.0},
  {"-0.0", (-0.0)},
  {"1e300", 1e300},
  {"nan", (0/0)},
  {"s\"abc\"", "abc"},
  {"nil", nil},
  {"minint", math.mininteger},
  {"-2.0^63", (-2.0^63)},
  {"s\"-9223372036854775808\"", "-9223372036854775808"},
  {"s\"-9.2233720368547758e18\"", "-9.2233720368547758e18"},
  {"maxint", math.maxinteger},
  {"2.0^62", (2.0^62)},
  {"s\"4611686018427387904\"", "4611686018427387904"},
}
local IC = {
  {"string.find(s,p,{})", function(a) return string.find("abab", "b", a) end},
  {"string.find(plain,{})", function(a) return string.find("abab", "b", a, true) end},
  {"string.match((),{})", function(a) return string.match("abab", "()b", a) end},
  {"string.gmatch((),{})", function(a) return (function(a) local o = {} for q in string.gmatch("abab", "()b", a) do o[#o + 1] = q end return table.unpack(o) end)(a) end},
  {"string.byte(s,{})", function(a) return string.byte("abcd", a) end},
  {"string.byte(s,1,{})", function(a) return string.byte("abcd", 1, a) end},
  {"string.sub(s,{})", function(a) return string.sub("abcd", a) end},
  {"string.sub(s,1,{})", function(a) return string.sub("abcd", 1, a) end},
  {"string.rep(s,{})", function(a) return string.rep("ab", a) end},
  {"string.rep(s,{},sep)", function(a) return string.rep("ab", a, ",") end},
  {"string.char({}+63)", function(a) return string.char((a) + 63) end},
  {"string.format(%d,{})", function(a) return string.format("%d", a) end},
  {"string.format(%5.{}f)", function(a) return string.format("%5." .. tostring(a) .. "f", 1) end},
  {"string.unpack(i1,s,{})", function(a) return string.unpack("i1", "abcd", a) end},
  {"utf8.char({}+63)", function(a) return utf8.char((a) + 63) end},
  {"utf8.codepoint(s,{})", function(a) return utf8.codepoint("abcd", a) end},
  {"utf8.codepoint(s,1,{})", function(a) return utf8.codepoint("abcd", 1, a) end},
  {"utf8.offset(s,1,{})", function(a) return utf8.offset("abcd", 1, a) end},
  {"utf8.offset(s,{})", function(a) return utf8.offset("abcd", a) end},
  {"utf8.len(s,{})", function(a) return utf8.len("abcd", a) end},
  {"utf8.codes", function(a) return (function(a) local o = {} for q, c in utf8.codes(string.rep("a", 3)) do o[#o + 1] = q end return table.unpack(o) end)(a) end},
  {"select(@,...)", function(a) return select(a, "a", "b", "c") end},
  {"table.insert(t,{},x)", function(a) return (function(a) local u = {1, 2, 3} table.insert(u, a, 9) return u[1], u[2], u[3], u[4] end)(a) end},
  {"table.remove(t,{})", function(a) return (function(a) local u = {1, 2, 3} local r = table.remove(u, a) return r, #u end)(a) end},
  {"table.concat(t,s,{})", function(a) return table.concat({1, 2, 3}, ",", a) end},
  {"table.unpack(t,{})", function(a) return table.unpack({1, 2, 3}, a) end},
  {"table.move(t,1,{},1,u)", function(a) return (function(a) local v = tonumber(a) if v and v > 100 then return "big" end local u = table.move({1, 2, 3}, 1, a, 1, {}) return #u end)(a) end},
  {"math.random(1,{})", function(a) return (function(a) math.randomseed(7) return math.random(1, a) end)(a) end},
  {"math.tointeger(@)", function(a) return math.tointeger(a) end},
  {"t[{}]", function(a) return (function(a) local u = {"x", "y"} return u[a] end)(a) end},
}
for _, c in ipairs(IC) do
  for _, p in ipairs(IA) do show(c[1] .. " a=" .. p[1], pcall(c[2], p[2])) end
end
