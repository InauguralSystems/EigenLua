-- surface: tools/numsweep.py sweep_pack_0.lua (generated: do not edit; rerun the tool)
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
local PR = {{"i1", "-1"}, {"i1", "-2"}, {"i1", "-3"}, {"i1", "maxint"}, {"i1", "0.5"}, {"i1", "-1.5"}, {"i1", "-3.0"}, {"i1", "2.0^63"}, {"i1", "inf"}, {"i1", "-inf"}, {"i1", "nan"}, {"i1", "s\"-2\""}, {"i1", "s\"1.5\""}, {"i1", "s\"9223372036854775808\""}, {"i1", "s\"abc\""}, {"i1", "s\"0x7fffffffffffffff\""}, {"i1", "nil"}, {"i2", "-1"}, {"i2", "-2"}, {"i2", "-3"}, {"i2", "maxint"}, {"i2", "0.5"}, {"i2", "-1.5"}, {"i2", "-3.0"}, {"i2", "2.0^63"}, {"i2", "inf"}, {"i2", "-inf"}, {"i2", "nan"}, {"i2", "s\"-2\""}, {"i2", "s\"1.5\""}, {"i2", "s\"9223372036854775808\""}, {"i2", "s\"abc\""}, {"i2", "s\"0x7fffffffffffffff\""}, {"i2", "nil"}, {"i3", "-1"}, {"i3", "-2"}, {"i3", "-3"}, {"i3", "maxint"}, {"i3", "0.5"}, {"i3", "-1.5"}, {"i3", "-3.0"}, {"i3", "2.0^63"}, {"i3", "inf"}, {"i3", "-inf"}, {"i3", "nan"}, {"i3", "s\"-2\""}, {"i3", "s\"1.5\""}, {"i3", "s\"9223372036854775808\""}, {"i3", "s\"abc\""}, {"i3", "s\"0x7fffffffffffffff\""}, {"i3", "nil"}, {"i4", "-1"}, {"i4", "-2"}, {"i4", "-3"}, {"i4", "maxint"}, {"i4", "0.5"}, {"i4", "-1.5"}, {"i4", "-3.0"}, {"i4", "2.0^63"}, {"i4", "inf"}, {"i4", "-inf"}, {"i4", "nan"}, {"i4", "s\"-2\""}, {"i4", "s\"1.5\""}, {"i4", "s\"9223372036854775808\""}, {"i4", "s\"abc\""}, {"i4", "s\"0x7fffffffffffffff\""}, {"i4", "nil"}, {"i7", "-1"}, {"i7", "-2"}, {"i7", "-3"}, {"i7", "maxint"}, {"i7", "0.5"}, {"i7", "-1.5"}, {"i7", "-3.0"}, {"i7", "2.0^63"}, {"i7", "inf"}, {"i7", "-inf"}, {"i7", "nan"}, {"i7", "s\"-2\""}, {"i7", "s\"1.5\""}, {"i7", "s\"9223372036854775808\""}, {"i7", "s\"abc\""}, {"i7", "s\"0x7fffffffffffffff\""}, {"i7", "nil"}, {"i8", "-1"}, {"i8", "-2"}, {"i8", "-3"}, {"i8", "maxint"}, {"i8", "0.5"}, {"i8", "-1.5"}, {"i8", "-3.0"}, {"i8", "2.0^63"}, {"i8", "inf"}, {"i8", "-inf"}, {"i8", "nan"}, {"i8", "s\"-2\""}, {"i8", "s\"1.5\""}, {"i8", "s\"9223372036854775808\""}, {"i8", "s\"abc\""}, {"i8", "s\"0x7fffffffffffffff\""}, {"i8", "nil"}, {"i9", "-1"}, {"i9", "-2"}, {"i9", "-3"}, {"i9", "0.5"}, {"i9", "-1.5"}, {"i9", "-3.0"}, {"i9", "2.0^63"}, {"i9", "inf"}, {"i9", "-inf"}, {"i9", "nan"}, {"i9", "s\"-2\""}, {"i9", "s\"1.5\""}, {"i9", "s\"9223372036854775808\""}, {"i9", "s\"abc\""}, {"i9", "nil"}, {"i16", "-1"}, {"i16", "-2"}, {"i16", "-3"}, {"i16", "0.5"}, {"i16", "-1.5"}, {"i16", "-3.0"}, {"i16", "2.0^63"}, {"i16", "inf"}, {"i16", "-inf"}, {"i16", "nan"}, {"i16", "s\"-2\""}, {"i16", "s\"1.5\""}, {"i16", "s\"9223372036854775808\""}, {"i16", "s\"abc\""}, {"i16", "nil"}, {"I1", "-1"}, {"I1", "-2"}, {"I1", "-3"}, {"I1", "maxint"}, {"I1", "0.5"}, {"I1", "-1.5"}, {"I1", "-3.0"}, {"I1", "2.0^63"}, {"I1", "inf"}, {"I1", "-inf"}, {"I1", "nan"}, {"I1", "s\"-2\""}, {"I1", "s\"1.5\""}, {"I1", "s\"9223372036854775808\""}, {"I1", "s\"abc\""}, {"I1", "s\"0x7fffffffffffffff\""}, {"I1", "nil"}, {"I2", "-1"}, {"I2", "-2"}, {"I2", "-3"}, {"I2", "maxint"}, {"I2", "0.5"}, {"I2", "-1.5"}, {"I2", "-3.0"}, {"I2", "2.0^63"}, {"I2", "inf"}, {"I2", "-inf"}, {"I2", "nan"}, {"I2", "s\"-2\""}, {"I2", "s\"1.5\""}, {"I2", "s\"9223372036854775808\""}, {"I2", "s\"abc\""}, {"I2", "s\"0x7fffffffffffffff\""}, {"I2", "nil"}, {"I3", "-1"}, {"I3", "-2"}, {"I3", "-3"}, {"I3", "maxint"}, {"I3", "0.5"}, {"I3", "-1.5"}, {"I3", "-3.0"}, {"I3", "2.0^63"}, {"I3", "inf"}, {"I3", "-inf"}, {"I3", "nan"}, {"I3", "s\"-2\""}, {"I3", "s\"1.5\""}, {"I3", "s\"9223372036854775808\""}, {"I3", "s\"abc\""}, {"I3", "s\"0x7fffffffffffffff\""}, {"I3", "nil"}, {"I4", "-1"}, {"I4", "-2"}, {"I4", "-3"}, {"I4", "maxint"}, {"I4", "0.5"}, {"I4", "-1.5"}, {"I4", "-3.0"}, {"I4", "2.0^63"}, {"I4", "inf"}, {"I4", "-inf"}, {"I4", "nan"}, {"I4", "s\"-2\""}, {"I4", "s\"1.5\""}, {"I4", "s\"9223372036854775808\""}, {"I4", "s\"abc\""}, {"I4", "s\"0x7fffffffffffffff\""}, {"I4", "nil"}, {"I7", "-1"}, {"I7", "-2"}, {"I7", "-3"}, {"I7", "maxint"}, {"I7", "0.5"}, {"I7", "-1.5"}, {"I7", "-3.0"}, {"I7", "2.0^63"}, {"I7", "inf"}, {"I7", "-inf"}, {"I7", "nan"}, {"I7", "s\"-2\""}, {"I7", "s\"1.5\""}, {"I7", "s\"9223372036854775808\""}, {"I7", "s\"abc\""}, {"I7", "s\"0x7fffffffffffffff\""}, {"I7", "nil"}, {"I8", "-1"}, {"I8", "-2"}, {"I8", "-3"}, {"I8", "maxint"}, {"I8", "0.5"}, {"I8", "-1.5"}, {"I8", "-3.0"}, {"I8", "2.0^63"}, {"I8", "inf"}, {"I8", "-inf"}, {"I8", "nan"}, {"I8", "s\"-2\""}, {"I8", "s\"1.5\""}, {"I8", "s\"9223372036854775808\""}, {"I8", "s\"abc\""}, {"I8", "s\"0x7fffffffffffffff\""}, {"I8", "nil"}, {"I9", "0.5"}, {"I9", "-1.5"}, {"I9", "2.0^63"}, {"I9", "inf"}, {"I9", "-inf"}, {"I9", "nan"}, {"I9", "s\"1.5\""}, {"I9", "s\"9223372036854775808\""}, {"I9", "s\"abc\""}, {"I9", "nil"}, {"I16", "0.5"}, {"I16", "-1.5"}, {"I16", "2.0^63"}, {"I16", "inf"}, {"I16", "-inf"}, {"I16", "nan"}, {"I16", "s\"1.5\""}, {"I16", "s\"9223372036854775808\""}, {"I16", "s\"abc\""}, {"I16", "nil"}, {"b", "-1"}, {"b", "-2"}, {"b", "-3"}, {"b", "maxint"}, {"b", "0.5"}, {"b", "-1.5"}, {"b", "-3.0"}, {"b", "2.0^63"}, {"b", "inf"}, {"b", "-inf"}, {"b", "nan"}, {"b", "s\"-2\""}, {"b", "s\"1.5\""}, {"b", "s\"9223372036854775808\""}, {"b", "s\"abc\""}, {"b", "s\"0x7fffffffffffffff\""}, {"b", "nil"}, {"B", "-1"}, {"B", "-2"}, {"B", "-3"}, {"B", "maxint"}, {"B", "0.5"}, {"B", "-1.5"}, {"B", "-3.0"}, {"B", "2.0^63"}, {"B", "inf"}, {"B", "-inf"}, {"B", "nan"}, {"B", "s\"-2\""}, {"B", "s\"1.5\""}, {"B", "s\"9223372036854775808\""}, {"B", "s\"abc\""}, {"B", "s\"0x7fffffffffffffff\""}, {"B", "nil"}, {"h", "-1"}, {"h", "-2"}, {"h", "-3"}, {"h", "maxint"}, {"h", "0.5"}, {"h", "-1.5"}, {"h", "-3.0"}, {"h", "2.0^63"}, {"h", "inf"}, {"h", "-inf"}, {"h", "nan"}, {"h", "s\"-2\""}, {"h", "s\"1.5\""}, {"h", "s\"9223372036854775808\""}, {"h", "s\"abc\""}, {"h", "s\"0x7fffffffffffffff\""}, {"h", "nil"}, {"H", "-1"}, {"H", "-2"}, {"H", "-3"}, {"H", "maxint"}, {"H", "0.5"}, {"H", "-1.5"}, {"H", "-3.0"}, {"H", "2.0^63"}, {"H", "inf"}, {"H", "-inf"}, {"H", "nan"}, {"H", "s\"-2\""}, {"H", "s\"1.5\""}, {"H", "s\"9223372036854775808\""}, {"H", "s\"abc\""}, {"H", "s\"0x7fffffffffffffff\""}, {"H", "nil"}, {"l", "-1"}, {"l", "-2"}, {"l", "-3"}, {"l", "maxint"}, {"l", "0.5"}, {"l", "-1.5"}, {"l", "-3.0"}, {"l", "2.0^63"}, {"l", "inf"}, {"l", "-inf"}, {"l", "nan"}, {"l", "s\"-2\""}, {"l", "s\"1.5\""}, {"l", "s\"9223372036854775808\""}, {"l", "s\"abc\""}, {"l", "s\"0x7fffffffffffffff\""}, {"l", "nil"}, {"L", "-1"}, {"L", "-2"}, {"L", "-3"}, {"L", "maxint"}, {"L", "0.5"}, {"L", "-1.5"}, {"L", "-3.0"}, {"L", "2.0^63"}, {"L", "inf"}, {"L", "-inf"}, {"L", "nan"}, {"L", "s\"-2\""}, {"L", "s\"1.5\""}, {"L", "s\"9223372036854775808\""}, {"L", "s\"abc\""}, {"L", "s\"0x7fffffffffffffff\""}, {"L", "nil"}, {"j", "-1"}, {"j", "-2"}, {"j", "-3"}, {"j", "maxint"}, {"j", "0.5"}, {"j", "-1.5"}, {"j", "-3.0"}, {"j", "2.0^63"}, {"j", "inf"}, {"j", "-inf"}, {"j", "nan"}, {"j", "s\"-2\""}, {"j", "s\"1.5\""}, {"j", "s\"9223372036854775808\""}, {"j", "s\"abc\""}, {"j", "s\"0x7fffffffffffffff\""}, {"j", "nil"}, {"J", "-1"}, {"J", "-2"}, {"J", "-3"}, {"J", "maxint"}, {"J", "0.5"}, {"J", "-1.5"}, {"J", "-3.0"}, {"J", "2.0^63"}, {"J", "inf"}, {"J", "-inf"}, {"J", "nan"}, {"J", "s\"-2\""}, {"J", "s\"1.5\""}, {"J", "s\"9223372036854775808\""}, {"J", "s\"abc\""}, {"J", "s\"0x7fffffffffffffff\""}, {"J", "nil"}, {"T", "-1"}, {"T", "-2"}, {"T", "-3"}, {"T", "maxint"}, {"T", "0.5"}, {"T", "-1.5"}, {"T", "-3.0"}, {"T", "2.0^63"}, {"T", "inf"}, {"T", "-inf"}, {"T", "nan"}, {"T", "s\"-2\""}, {"T", "s\"1.5\""}, {"T", "s\"9223372036854775808\""}, {"T", "s\"abc\""}, {"T", "s\"0x7fffffffffffffff\""}, {"T", "nil"}, {">i3", "-1"}, {">i3", "-2"}, {">i3", "-3"}, {">i3", "maxint"}, {">i3", "0.5"}, {">i3", "-1.5"}, {">i3", "-3.0"}, {">i3", "2.0^63"}, {">i3", "inf"}, {">i3", "-inf"}, {">i3", "nan"}, {">i3", "s\"-2\""}, {">i3", "s\"1.5\""}, {">i3", "s\"9223372036854775808\""}, {">i3", "s\"abc\""}, {">i3", "s\"0x7fffffffffffffff\""}, {">i3", "nil"}, {"<I3", "-1"}, {"<I3", "-2"}, {"<I3", "-3"}, {"<I3", "maxint"}, {"<I3", "0.5"}, {"<I3", "-1.5"}, {"<I3", "-3.0"}, {"<I3", "2.0^63"}, {"<I3", "inf"}, {"<I3", "-inf"}, {"<I3", "nan"}, {"<I3", "s\"-2\""}, {"<I3", "s\"1.5\""}, {"<I3", "s\"9223372036854775808\""}, {"<I3", "s\"abc\""}, {"<I3", "s\"0x7fffffffffffffff\""}, {"<I3", "nil"}, {">j", "-1"}, {">j", "-2"}, {">j", "-3"}, {">j", "maxint"}, {">j", "0.5"}, {">j", "-1.5"}, {">j", "-3.0"}, {">j", "2.0^63"}, {">j", "inf"}, {">j", "-inf"}, {">j", "nan"}, {">j", "s\"-2\""}, {">j", "s\"1.5\""}, {">j", "s\"9223372036854775808\""}, {">j", "s\"abc\""}, {">j", "s\"0x7fffffffffffffff\""}, {">j", "nil"}, {"!4 i3", "-1"}, {"!4 i3", "-2"}, {"!4 i3", "-3"}, {"!4 i3", "maxint"}, {"!4 i3", "0.5"}, {"!4 i3", "-1.5"}, {"!4 i3", "-3.0"}, {"!4 i3", "2.0^63"}, {"!4 i3", "inf"}, {"!4 i3", "-inf"}, {"!4 i3", "nan"}, {"!4 i3", "s\"-2\""}, {"!4 i3", "s\"1.5\""}, {"!4 i3", "s\"9223372036854775808\""}, {"!4 i3", "s\"abc\""}, {"!4 i3", "s\"0x7fffffffffffffff\""}, {"!4 i3", "nil"}}
local UB = {"\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0", string.rep("\255", 16), "\128" .. string.rep("\0", 15), string.rep("\0", 15) .. "\128", "\255" .. string.rep("\127", 15), string.rep("\127", 15) .. "\255", string.rep("\255", 8) .. string.rep("\0", 8), string.rep("\0", 7) .. "\128" .. string.rep("\255", 8), "\1\2\3\4\5\6\7\8\9\10\11\12\13\14\15\16", "\0\0\240\127\0\0\0\0\0\0\240\255\0\0\0\0", "\0\0\192\127\0\0\0\0\0\0\248\127\0\0\0\0", "\0\0\0\128\0\0\0\0\0\0\0\128\0\0\0\0", string.rep("\1", 16), string.rep("\128", 16), string.rep("\127", 16), "\254" .. string.rep("\255", 15), string.rep("\255", 15) .. "\254", "\1" .. string.rep("\128", 15), string.rep("\128", 15) .. "\1", "\255\255\255\255\255\255\239\127\1\1\1\1\1\1\240\255", "\1\1\192\127\1\1\240\127\1\1\1\1\1\1\1\1"}
local UBI = {2, 5, 9, 13, 14, 15, 16, 17, 18, 19, 20, 21}
local PF = {"i1", "i2", "i3", "i4", "i7", "i8", "i9", "i16", "I1", "I2", "I3", "I4", "I7", "I8", "I9", "I16", "b", "B", "h", "H", "l", "L", "j", "J", "T", "f", "d", "n", ">i3", "<I3", ">j", "!4 i3", "i17", "i0"}
local BV = {}
for _, p in ipairs(B) do BV[p[1]] = {p[2]} end
local function hex(s) return (s:gsub(".", function(c) return fmt("%02x", c:byte()) end)) end
for _, r in ipairs(PR) do
  local f, lab = r[1], r[2]
  local ok, s = pcall(string.pack, f, BV[lab][1])
  if ok then
    print("pack(" .. f .. "," .. lab .. ")", hex(s), S(pcall(string.unpack, f, s)))
  else
    print("pack(" .. f .. "," .. lab .. ")", "ERR " .. tostring(s))
  end
end
for _, f in ipairs(PF) do
  for _, i in ipairs(UBI) do show("unpack(" .. f .. ",UB" .. i .. ")", pcall(string.unpack, f, UB[i])) end
end
for _, f in ipairs(PF) do show("packsize(" .. f .. ")", pcall(string.packsize, f)) end
-- Double and float bytes of values whose encoding holds no NUL byte, so the
-- encoders (str_pack Kdouble, Kfloat) are compared byte for byte here.
local DV = {{"0.1", 0.1}, {"-0.1", -0.1}, {"1/3", 1/3}, {"-1/3", -1/3}, {"0.3", 0.3},
  {"-1.7976931348623157e308", -1.7976931348623157e308}, {"inf-ish 1.7e308", 1.7e308},
  {"-2.2250738585072e-308", -2.2250738585072e-308}, {"0.7", 0.7}, {"-123.456", -123.456}}
local DVF = {DV[1], DV[2], DV[3], DV[4], DV[5], DV[9], DV[10]}  -- float32 holds these with no zero byte
for _, f in ipairs({"<d", ">d", "=d", "<n", ">n", "<f", ">f"}) do
  for _, p in ipairs(f:find("f") and DVF or DV) do
    local ok, s = pcall(string.pack, f, p[2])
    if ok then
      print("packd(" .. f .. "," .. p[1] .. ")", hex(s), S(pcall(string.unpack, f, s)))
    else
      print("packd(" .. f .. "," .. p[1] .. ")", "ERR " .. tostring(s))
    end
  end
end
-- Whether each pack succeeds, without its bytes (NUL-safe): a correct result
-- may hold a NUL byte, which no EigenScript string can, so only success or the
-- error text is compared here; the bytes are in sweep_nul_0.lua.
for _, f in ipairs(PF) do
  for _, p in ipairs(B) do
    local ok, e = pcall(string.pack, f, p[2])
    print("packok(" .. f .. "," .. p[1] .. ")", ok and "ok" or ("ERR " .. tostring(e)))
  end
end
for _, p in ipairs(B) do
  show("unpack(i4,s,pos=" .. p[1] .. ")", pcall(string.unpack, "i4", UB[9], p[2]))
end
