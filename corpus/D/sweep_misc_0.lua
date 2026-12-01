-- surface: tools/numsweep.py sweep_misc_0.lua (generated: do not edit; rerun the tool)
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
local V = {
  {"0", 0},
  {"1", 1},
  {"-1", -1},
  {"2", 2},
  {"-2", -2},
  {"3", 3},
  {"-3", -3},
  {"7", 7},
  {"-7", -7},
  {"10", 10},
  {"255", 255},
  {"2^31", 2147483648},
  {"-2^31", -2147483648},
  {"2^32", 4294967296},
  {"2^53", 9007199254740992},
  {"2^53+1", 9007199254740993},
  {"-2^53-1", -9007199254740993},
  {"maxint", math.maxinteger},
  {"minint", math.mininteger},
  {"maxint-1", (math.maxinteger - 1)},
  {"minint+1", (math.mininteger + 1)},
  {"0.0", 0.0},
  {"-0.0", (-0.0)},
  {"0.5", 0.5},
  {"-0.5", -0.5},
  {"1.5", 1.5},
  {"-1.5", -1.5},
  {"2.5", 2.5},
  {"-2.5", -2.5},
  {"3.0", 3.0},
  {"-3.0", -3.0},
  {"0.1", 0.1},
  {"0.49999999999999994", 0.49999999999999994},
  {"1e15+0.5", 1000000000000000.5},
  {"1e100", 1e100},
  {"-1e100", -1e100},
  {"1e308", 1e308},
  {"-1e308", -1e308},
  {"2.0^53", (2.0^53)},
  {"2.0^63", (2.0^63)},
  {"-2.0^63", (-2.0^63)},
  {"2.0^64", (2.0^64)},
  {"1e-310", 1e-310},
  {"5e-324", 5e-324},
  {"-5e-324", -5e-324},
  {"pi", math.pi},
  {"inf", math.huge},
  {"-inf", (-math.huge)},
  {"nan", (0/0)},
  {"-nan", (-(0/0))},
  {"s\"10\"", "10"},
  {"s\"-2\"", "-2"},
  {"s\"0x10\"", "0x10"},
  {"s\"1e2\"", "1e2"},
  {"s\" 7 \"", " 7 "},
  {"s\"-0\"", "-0"},
  {"s\"-0.0\"", "-0.0"},
  {"s\"0.0\"", "0.0"},
  {"s\"-9223372036854775808\"", "-9223372036854775808"},
  {"s\"9223372036854775807\"", "9223372036854775807"},
  {"s\"9223372036854775808\"", "9223372036854775808"},
  {"s\"-9223372036854775809\"", "-9223372036854775809"},
  {"s\"0x7fffffffffffffff\"", "0x7fffffffffffffff"},
  {"s\"0xffffffffffffffff\"", "0xffffffffffffffff"},
  {"s\"0x8000000000000000\"", "0x8000000000000000"},
  {"s\"0x10000000000000000\"", "0x10000000000000000"},
  {"s\"1.5\"", "1.5"},
  {"s\"-1.5\"", "-1.5"},
  {"s\"-0x0p0\"", "-0x0p0"},
  {"s\"0x0p0\"", "0x0p0"},
  {"s\"0x1p-1074\"", "0x1p-1074"},
  {"s\"0x1P+4\"", "0x1P+4"},
  {"s\"-0x1.8p1\"", "-0x1.8p1"},
  {"s\"0x.8\"", "0x.8"},
  {"s\"0xA.8p0\"", "0xA.8p0"},
  {"s\"1e\"", "1e"},
  {"s\"\"", ""},
  {"s\"abc\"", "abc"},
  {"s\"inf\"", "inf"},
  {"s\"nan\"", "nan"},
  {"s\" 0x10 \"", " 0x10 "},
  {"s\"1e400\"", "1e400"},
  {"s\"-1e400\"", "-1e400"},
  {"s\"2^53\"", "2^53"},
  {"s\"0x\"", "0x"},
  {"s\"1 2\"", "1 2"},
  {"s\"\\t-3\\n\"", "\t-3\n"},
  {"s\"+5\"", "+5"},
  {"s\"- 5\"", "- 5"},
  {"s\"0x-1\"", "0x-1"},
  {"s\"1.\"", "1."},
  {"s\".5\"", ".5"},
  {"s\"5e-324\"", "5e-324"},
  {"s\"2.0\"", "2.0"},
  {"s\"-3.0\"", "-3.0"},
  {"s\"4503599627370496.5\"", "4503599627370496.5"},
  {"nil", nil},
  {"true", true},
  {"table", setmetatable({}, {__tostring = function() return "TBL" end})},
}
local B = {
  {"0", 0},
  {"1", 1},
  {"-1", -1},
  {"2", 2},
  {"-2", -2},
  {"3", 3},
  {"-3", -3},
  {"7", 7},
  {"2^53+1", 9007199254740993},
  {"maxint", math.maxinteger},
  {"minint", math.mininteger},
  {"minint+1", (math.mininteger + 1)},
  {"63", 63},
  {"64", 64},
  {"0.0", 0.0},
  {"-0.0", (-0.0)},
  {"0.5", 0.5},
  {"-1.5", -1.5},
  {"3.0", 3.0},
  {"-3.0", -3.0},
  {"2.0^53", (2.0^53)},
  {"2.0^63", (2.0^63)},
  {"-2.0^63", (-2.0^63)},
  {"inf", math.huge},
  {"-inf", (-math.huge)},
  {"nan", (0/0)},
  {"s\"3\"", "3"},
  {"s\"-2\"", "-2"},
  {"s\"0x10\"", "0x10"},
  {"s\"1.5\"", "1.5"},
  {"s\"-0\"", "-0"},
  {"s\"9223372036854775808\"", "9223372036854775808"},
  {"s\" 3 \"", " 3 "},
  {"s\"abc\"", "abc"},
  {"s\"3.0\"", "3.0"},
  {"s\"0x7fffffffffffffff\"", "0x7fffffffffffffff"},
  {"nil", nil},
}
for _, p in ipairs(V) do
  show("rep(x," .. p[1] .. ")", pcall(function(v) return #string.rep("x", v) end, p[2]))
  show("byte(abc," .. p[1] .. ")", pcall(string.byte, "abc", p[2]))
  show("sub(hello," .. p[1] .. ")", pcall(string.sub, "hello", p[2]))
  show("sub(hello,1," .. p[1] .. ")", pcall(string.sub, "hello", 1, p[2]))
  show("select(" .. p[1] .. ")", pcall(function(v) return select(v, "a", "b", "c") end, p[2]))
  show("tbl.insert(" .. p[1] .. ")", pcall(function(v) local t = {1, 2, 3}; table.insert(t, v, 9); return t[1], t[2], t[3], t[4] end, p[2]))
  shown("concatsep(" .. p[1] .. ")", p[2], false, pcall(table.concat, {1, 2.5, "x"}, p[2]))
  shown("concat(" .. p[1] .. ")", p[2], false, pcall(table.concat, {p[2]}))
  show("key(" .. p[1] .. ")", pcall(function(v) local t = {}; t[v] = 1; local k = next(t); return k, t[v] end, p[2]))
  show("find(" .. p[1] .. ")", pcall(string.find, "a1b2.5c", p[2]))
  show("rawlen/rawequal(" .. p[1] .. ")", pcall(rawequal, p[2], 1))
end
for _, a in ipairs(B) do
  for _, b in ipairs(B) do
    show("keyeq(" .. a[1] .. "," .. b[1] .. ")",
      pcall(function(x, y) local t = {}; t[x] = "x"; return t[y], rawequal(x, y) end, a[2], b[2]))
  end
end
