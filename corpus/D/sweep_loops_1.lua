-- surface: tools/numsweep.py sweep_loops_1.lua (generated: do not edit; rerun the tool)
local NCH, CH = 5, 1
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
local LV = {
  {"0", 0},
  {"1", 1},
  {"-1", -1},
  {"3", 3},
  {"maxint", math.maxinteger},
  {"minint", math.mininteger},
  {"maxint-2", (math.maxinteger - 2)},
  {"minint+2", (math.mininteger + 2)},
  {"0.5", 0.5},
  {"1.0", 1.0},
  {"-0.0", (-0.0)},
  {"2.0^53", (2.0^53)},
  {"2.0^63", (2.0^63)},
  {"inf", math.huge},
  {"-inf", (-math.huge)},
  {"nan", (0/0)},
  {"s\"1\"", "1"},
  {"nil", nil},
}
local LS = {
  {"1", 1},
  {"-1", -1},
  {"2", 2},
  {"0", 0},
  {"0.5", 0.5},
  {"-0.5", -0.5},
  {"maxint", math.maxinteger},
  {"minint", math.mininteger},
  {"0.0", 0.0},
  {"inf", math.huge},
  {"nan", (0/0)},
  {"s\"1\"", "1"},
  {"2^62", 4611686018427387904},
  {"1e300", 1e300},
}
local function run(a, b, c)
  local t, n = {}, 0
  for i = a, b, c do
    n = n + 1
    t[n] = R(i)
    if n == 4 then t[5] = "..."; break end
  end
  return n .. " " .. concat(t, ",")
end
local function run2(a, b)
  local t, n = {}, 0
  for i = a, b do
    n = n + 1
    t[n] = R(i)
    if n == 4 then t[5] = "..."; break end
  end
  return n .. " " .. concat(t, ",")
end
for i, a in ipairs(LV) do if mine(i) then for _, b in ipairs(LV) do
  show("for " .. a[1] .. "," .. b[1], pcall(run2, a[2], b[2]))
  for _, c in ipairs(LS) do
    show("for " .. a[1] .. "," .. b[1] .. "," .. c[1], pcall(run, a[2], b[2], c[2]))
  end
end end end
