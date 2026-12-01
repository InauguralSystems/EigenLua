-- surface: tools/numsweep.py sweep_tonumber_0.lua (generated: do not edit; rerun the tool)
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
local TS = {"10", "-2", "0x10", "1e2", " 7 ", "-0", "-0.0", "0.0", "-9223372036854775808", "9223372036854775807", "9223372036854775808", "-9223372036854775809", "0x7fffffffffffffff", "0xffffffffffffffff", "0x8000000000000000", "0x10000000000000000", "1.5", "-1.5", "-0x0p0", "0x0p0", "0x1p-1074", "0x1P+4", "-0x1.8p1", "0x.8", "0xA.8p0", "1e", "", "abc", "inf", "nan", " 0x10 ", "1e400", "-1e400", "2^53", "0x", "1 2", "\t-3\n", "+5", "- 5", "0x-1", "1.", ".5", "5e-324", "2.0", "-3.0", "4503599627370496.5", "ff", "FF", " ff ", "z", "Z", "zz", "7fffffffffffffff", "8000000000000000", "ffffffffffffffff", "10000000000000000", "-8000000000000000", "-ffffffffffffffff", "-", " -1 ", "1 0", "1111111111111111111111111111111111111111111111111111111111111111", "11111111111111111111111111111111111111111111111111111111111111111", "-1111111111111111111111111111111111111111111111111111111111111111", "777777777777777777777", "1777777777777777777777", "2000000000000000000000", "999999999999999999999999999999", "-0x10", "0x10p0", "08", "1_0"}
local BS = {{"2", 2}, {"8", 8}, {"10", 10}, {"16", 16}, {"36", 36}, {"1", 1}, {"37", 37}, {"0", 0}, {"-1", -1}, {"\"10\"", "10"}, {"10.0", 10.0}, {"10.5", 10.5}, {"\"0x10\"", "0x10"}, {"nil", nil}}
for _, p in ipairs(V) do show("tonumber(" .. p[1] .. ")", pcall(tonumber, p[2])) end
for _, s in ipairs(TS) do show("tonumber(s[" .. s .. "])", pcall(tonumber, s)) end
for _, b in ipairs(BS) do
  for _, s in ipairs(TS) do show("tonumber(s[" .. s .. "]," .. b[1] .. ")", pcall(tonumber, s, b[2])) end
end
for _, b in ipairs({BS[1], BS[3], BS[4], BS[14]}) do
  for _, p in ipairs(V) do show("tonumber(" .. p[1] .. "," .. b[1] .. ")", pcall(tonumber, p[2], b[2])) end
end
show("tonumber()", pcall(tonumber))
for _, p in ipairs(V) do
  shown("tostring(" .. p[1] .. ")", p[2], false, pcall(tostring, p[2]))
  shown("concat(" .. p[1] .. ")", p[2], false, pcall(function(v) return v .. "|" end, p[2]))
  shown("concat2(" .. p[1] .. ")", p[2], false, pcall(function(v) return "|" .. v end, p[2]))
  show("tointeger(" .. p[1] .. ")", pcall(math.tointeger, p[2]))
end
