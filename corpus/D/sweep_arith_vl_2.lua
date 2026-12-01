-- surface: tools/numsweep.py sweep_arith_vl_2.lua (generated: do not edit; rerun the tool)
local NCH, CH = 4, 2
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
local OPV = {
  {"+ 0", function(a) return a + 0 end, "0 +", function(a) return 0 + a end},
  {"+ 1", function(a) return a + 1 end, "1 +", function(a) return 1 + a end},
  {"+ -1", function(a) return a + -1 end, "-1 +", function(a) return -1 + a end},
  {"+ 3", function(a) return a + 3 end, "3 +", function(a) return 3 + a end},
  {"+ maxint", function(a) return a + 9223372036854775807 end, "maxint +", function(a) return 9223372036854775807 + a end},
  {"+ minint", function(a) return a + math.mininteger end, "minint +", function(a) return math.mininteger + a end},
  {"+ 0.0", function(a) return a + 0.0 end, "0.0 +", function(a) return 0.0 + a end},
  {"+ -0.0", function(a) return a + -0.0 end, "-0.0 +", function(a) return -0.0 + a end},
  {"+ 0.5", function(a) return a + 0.5 end, "0.5 +", function(a) return 0.5 + a end},
  {"+ s3", function(a) return a + "3" end, "s3 +", function(a) return "3" + a end},
  {"- 0", function(a) return a - 0 end, "0 -", function(a) return 0 - a end},
  {"- 1", function(a) return a - 1 end, "1 -", function(a) return 1 - a end},
  {"- -1", function(a) return a - -1 end, "-1 -", function(a) return -1 - a end},
  {"- 3", function(a) return a - 3 end, "3 -", function(a) return 3 - a end},
  {"- maxint", function(a) return a - 9223372036854775807 end, "maxint -", function(a) return 9223372036854775807 - a end},
  {"- minint", function(a) return a - math.mininteger end, "minint -", function(a) return math.mininteger - a end},
  {"- 0.0", function(a) return a - 0.0 end, "0.0 -", function(a) return 0.0 - a end},
  {"- -0.0", function(a) return a - -0.0 end, "-0.0 -", function(a) return -0.0 - a end},
  {"- 0.5", function(a) return a - 0.5 end, "0.5 -", function(a) return 0.5 - a end},
  {"- s3", function(a) return a - "3" end, "s3 -", function(a) return "3" - a end},
  {"* 0", function(a) return a * 0 end, "0 *", function(a) return 0 * a end},
  {"* 1", function(a) return a * 1 end, "1 *", function(a) return 1 * a end},
  {"* -1", function(a) return a * -1 end, "-1 *", function(a) return -1 * a end},
  {"* 3", function(a) return a * 3 end, "3 *", function(a) return 3 * a end},
  {"* maxint", function(a) return a * 9223372036854775807 end, "maxint *", function(a) return 9223372036854775807 * a end},
  {"* minint", function(a) return a * math.mininteger end, "minint *", function(a) return math.mininteger * a end},
  {"* 0.0", function(a) return a * 0.0 end, "0.0 *", function(a) return 0.0 * a end},
  {"* -0.0", function(a) return a * -0.0 end, "-0.0 *", function(a) return -0.0 * a end},
  {"* 0.5", function(a) return a * 0.5 end, "0.5 *", function(a) return 0.5 * a end},
  {"* s3", function(a) return a * "3" end, "s3 *", function(a) return "3" * a end},
  {"/ 0", function(a) return a / 0 end, "0 /", function(a) return 0 / a end},
  {"/ 1", function(a) return a / 1 end, "1 /", function(a) return 1 / a end},
  {"/ -1", function(a) return a / -1 end, "-1 /", function(a) return -1 / a end},
  {"/ 3", function(a) return a / 3 end, "3 /", function(a) return 3 / a end},
  {"/ maxint", function(a) return a / 9223372036854775807 end, "maxint /", function(a) return 9223372036854775807 / a end},
  {"/ minint", function(a) return a / math.mininteger end, "minint /", function(a) return math.mininteger / a end},
  {"/ 0.0", function(a) return a / 0.0 end, "0.0 /", function(a) return 0.0 / a end},
  {"/ -0.0", function(a) return a / -0.0 end, "-0.0 /", function(a) return -0.0 / a end},
  {"/ 0.5", function(a) return a / 0.5 end, "0.5 /", function(a) return 0.5 / a end},
  {"/ s3", function(a) return a / "3" end, "s3 /", function(a) return "3" / a end},
  {"// 0", function(a) return a // 0 end, "0 //", function(a) return 0 // a end},
  {"// 1", function(a) return a // 1 end, "1 //", function(a) return 1 // a end},
  {"// -1", function(a) return a // -1 end, "-1 //", function(a) return -1 // a end},
  {"// 3", function(a) return a // 3 end, "3 //", function(a) return 3 // a end},
  {"// maxint", function(a) return a // 9223372036854775807 end, "maxint //", function(a) return 9223372036854775807 // a end},
  {"// minint", function(a) return a // math.mininteger end, "minint //", function(a) return math.mininteger // a end},
  {"// 0.0", function(a) return a // 0.0 end, "0.0 //", function(a) return 0.0 // a end},
  {"// -0.0", function(a) return a // -0.0 end, "-0.0 //", function(a) return -0.0 // a end},
  {"// 0.5", function(a) return a // 0.5 end, "0.5 //", function(a) return 0.5 // a end},
  {"// s3", function(a) return a // "3" end, "s3 //", function(a) return "3" // a end},
  {"% 0", function(a) return a % 0 end, "0 %", function(a) return 0 % a end},
  {"% 1", function(a) return a % 1 end, "1 %", function(a) return 1 % a end},
  {"% -1", function(a) return a % -1 end, "-1 %", function(a) return -1 % a end},
  {"% 3", function(a) return a % 3 end, "3 %", function(a) return 3 % a end},
  {"% maxint", function(a) return a % 9223372036854775807 end, "maxint %", function(a) return 9223372036854775807 % a end},
  {"% minint", function(a) return a % math.mininteger end, "minint %", function(a) return math.mininteger % a end},
  {"% 0.0", function(a) return a % 0.0 end, "0.0 %", function(a) return 0.0 % a end},
  {"% -0.0", function(a) return a % -0.0 end, "-0.0 %", function(a) return -0.0 % a end},
  {"% 0.5", function(a) return a % 0.5 end, "0.5 %", function(a) return 0.5 % a end},
  {"% s3", function(a) return a % "3" end, "s3 %", function(a) return "3" % a end},
  {"^ 0", function(a) return a ^ 0 end, "0 ^", function(a) return 0 ^ a end},
  {"^ 1", function(a) return a ^ 1 end, "1 ^", function(a) return 1 ^ a end},
  {"^ -1", function(a) return a ^ -1 end, "-1 ^", function(a) return -1 ^ a end},
  {"^ 3", function(a) return a ^ 3 end, "3 ^", function(a) return 3 ^ a end},
  {"^ maxint", function(a) return a ^ 9223372036854775807 end, "maxint ^", function(a) return 9223372036854775807 ^ a end},
  {"^ minint", function(a) return a ^ math.mininteger end, "minint ^", function(a) return math.mininteger ^ a end},
  {"^ 0.0", function(a) return a ^ 0.0 end, "0.0 ^", function(a) return 0.0 ^ a end},
  {"^ -0.0", function(a) return a ^ -0.0 end, "-0.0 ^", function(a) return -0.0 ^ a end},
  {"^ 0.5", function(a) return a ^ 0.5 end, "0.5 ^", function(a) return 0.5 ^ a end},
  {"^ s3", function(a) return a ^ "3" end, "s3 ^", function(a) return "3" ^ a end},
  {"& 0", function(a) return a & 0 end, "0 &", function(a) return 0 & a end},
  {"& 1", function(a) return a & 1 end, "1 &", function(a) return 1 & a end},
  {"& -1", function(a) return a & -1 end, "-1 &", function(a) return -1 & a end},
  {"& 3", function(a) return a & 3 end, "3 &", function(a) return 3 & a end},
  {"& maxint", function(a) return a & 9223372036854775807 end, "maxint &", function(a) return 9223372036854775807 & a end},
  {"& minint", function(a) return a & math.mininteger end, "minint &", function(a) return math.mininteger & a end},
  {"& 0.0", function(a) return a & 0.0 end, "0.0 &", function(a) return 0.0 & a end},
  {"& -0.0", function(a) return a & -0.0 end, "-0.0 &", function(a) return -0.0 & a end},
  {"& 0.5", function(a) return a & 0.5 end, "0.5 &", function(a) return 0.5 & a end},
  {"& s3", function(a) return a & "3" end, "s3 &", function(a) return "3" & a end},
  {"| 0", function(a) return a | 0 end, "0 |", function(a) return 0 | a end},
  {"| 1", function(a) return a | 1 end, "1 |", function(a) return 1 | a end},
  {"| -1", function(a) return a | -1 end, "-1 |", function(a) return -1 | a end},
  {"| 3", function(a) return a | 3 end, "3 |", function(a) return 3 | a end},
  {"| maxint", function(a) return a | 9223372036854775807 end, "maxint |", function(a) return 9223372036854775807 | a end},
  {"| minint", function(a) return a | math.mininteger end, "minint |", function(a) return math.mininteger | a end},
  {"| 0.0", function(a) return a | 0.0 end, "0.0 |", function(a) return 0.0 | a end},
  {"| -0.0", function(a) return a | -0.0 end, "-0.0 |", function(a) return -0.0 | a end},
  {"| 0.5", function(a) return a | 0.5 end, "0.5 |", function(a) return 0.5 | a end},
  {"| s3", function(a) return a | "3" end, "s3 |", function(a) return "3" | a end},
  {"~ 0", function(a) return a ~ 0 end, "0 ~", function(a) return 0 ~ a end},
  {"~ 1", function(a) return a ~ 1 end, "1 ~", function(a) return 1 ~ a end},
  {"~ -1", function(a) return a ~ -1 end, "-1 ~", function(a) return -1 ~ a end},
  {"~ 3", function(a) return a ~ 3 end, "3 ~", function(a) return 3 ~ a end},
  {"~ maxint", function(a) return a ~ 9223372036854775807 end, "maxint ~", function(a) return 9223372036854775807 ~ a end},
  {"~ minint", function(a) return a ~ math.mininteger end, "minint ~", function(a) return math.mininteger ~ a end},
  {"~ 0.0", function(a) return a ~ 0.0 end, "0.0 ~", function(a) return 0.0 ~ a end},
  {"~ -0.0", function(a) return a ~ -0.0 end, "-0.0 ~", function(a) return -0.0 ~ a end},
  {"~ 0.5", function(a) return a ~ 0.5 end, "0.5 ~", function(a) return 0.5 ~ a end},
  {"~ s3", function(a) return a ~ "3" end, "s3 ~", function(a) return "3" ~ a end},
  {"<< 0", function(a) return a << 0 end, "0 <<", function(a) return 0 << a end},
  {"<< 1", function(a) return a << 1 end, "1 <<", function(a) return 1 << a end},
  {"<< -1", function(a) return a << -1 end, "-1 <<", function(a) return -1 << a end},
  {"<< 3", function(a) return a << 3 end, "3 <<", function(a) return 3 << a end},
  {"<< maxint", function(a) return a << 9223372036854775807 end, "maxint <<", function(a) return 9223372036854775807 << a end},
  {"<< minint", function(a) return a << math.mininteger end, "minint <<", function(a) return math.mininteger << a end},
  {"<< 0.0", function(a) return a << 0.0 end, "0.0 <<", function(a) return 0.0 << a end},
  {"<< -0.0", function(a) return a << -0.0 end, "-0.0 <<", function(a) return -0.0 << a end},
  {"<< 0.5", function(a) return a << 0.5 end, "0.5 <<", function(a) return 0.5 << a end},
  {"<< s3", function(a) return a << "3" end, "s3 <<", function(a) return "3" << a end},
  {">> 0", function(a) return a >> 0 end, "0 >>", function(a) return 0 >> a end},
  {">> 1", function(a) return a >> 1 end, "1 >>", function(a) return 1 >> a end},
  {">> -1", function(a) return a >> -1 end, "-1 >>", function(a) return -1 >> a end},
  {">> 3", function(a) return a >> 3 end, "3 >>", function(a) return 3 >> a end},
  {">> maxint", function(a) return a >> 9223372036854775807 end, "maxint >>", function(a) return 9223372036854775807 >> a end},
  {">> minint", function(a) return a >> math.mininteger end, "minint >>", function(a) return math.mininteger >> a end},
  {">> 0.0", function(a) return a >> 0.0 end, "0.0 >>", function(a) return 0.0 >> a end},
  {">> -0.0", function(a) return a >> -0.0 end, "-0.0 >>", function(a) return -0.0 >> a end},
  {">> 0.5", function(a) return a >> 0.5 end, "0.5 >>", function(a) return 0.5 >> a end},
  {">> s3", function(a) return a >> "3" end, "s3 >>", function(a) return "3" >> a end},
  {"== 0", function(a) return a == 0 end, "0 ==", function(a) return 0 == a end},
  {"== 1", function(a) return a == 1 end, "1 ==", function(a) return 1 == a end},
  {"== -1", function(a) return a == -1 end, "-1 ==", function(a) return -1 == a end},
  {"== 3", function(a) return a == 3 end, "3 ==", function(a) return 3 == a end},
  {"== maxint", function(a) return a == 9223372036854775807 end, "maxint ==", function(a) return 9223372036854775807 == a end},
  {"== minint", function(a) return a == math.mininteger end, "minint ==", function(a) return math.mininteger == a end},
  {"== 0.0", function(a) return a == 0.0 end, "0.0 ==", function(a) return 0.0 == a end},
  {"== -0.0", function(a) return a == -0.0 end, "-0.0 ==", function(a) return -0.0 == a end},
  {"== 0.5", function(a) return a == 0.5 end, "0.5 ==", function(a) return 0.5 == a end},
  {"== s3", function(a) return a == "3" end, "s3 ==", function(a) return "3" == a end},
  {"~= 0", function(a) return a ~= 0 end, "0 ~=", function(a) return 0 ~= a end},
  {"~= 1", function(a) return a ~= 1 end, "1 ~=", function(a) return 1 ~= a end},
  {"~= -1", function(a) return a ~= -1 end, "-1 ~=", function(a) return -1 ~= a end},
  {"~= 3", function(a) return a ~= 3 end, "3 ~=", function(a) return 3 ~= a end},
  {"~= maxint", function(a) return a ~= 9223372036854775807 end, "maxint ~=", function(a) return 9223372036854775807 ~= a end},
  {"~= minint", function(a) return a ~= math.mininteger end, "minint ~=", function(a) return math.mininteger ~= a end},
  {"~= 0.0", function(a) return a ~= 0.0 end, "0.0 ~=", function(a) return 0.0 ~= a end},
  {"~= -0.0", function(a) return a ~= -0.0 end, "-0.0 ~=", function(a) return -0.0 ~= a end},
  {"~= 0.5", function(a) return a ~= 0.5 end, "0.5 ~=", function(a) return 0.5 ~= a end},
  {"~= s3", function(a) return a ~= "3" end, "s3 ~=", function(a) return "3" ~= a end},
  {"< 0", function(a) return a < 0 end, "0 <", function(a) return 0 < a end},
  {"< 1", function(a) return a < 1 end, "1 <", function(a) return 1 < a end},
  {"< -1", function(a) return a < -1 end, "-1 <", function(a) return -1 < a end},
  {"< 3", function(a) return a < 3 end, "3 <", function(a) return 3 < a end},
  {"< maxint", function(a) return a < 9223372036854775807 end, "maxint <", function(a) return 9223372036854775807 < a end},
  {"< minint", function(a) return a < math.mininteger end, "minint <", function(a) return math.mininteger < a end},
  {"< 0.0", function(a) return a < 0.0 end, "0.0 <", function(a) return 0.0 < a end},
  {"< -0.0", function(a) return a < -0.0 end, "-0.0 <", function(a) return -0.0 < a end},
  {"< 0.5", function(a) return a < 0.5 end, "0.5 <", function(a) return 0.5 < a end},
  {"< s3", function(a) return a < "3" end, "s3 <", function(a) return "3" < a end},
  {"<= 0", function(a) return a <= 0 end, "0 <=", function(a) return 0 <= a end},
  {"<= 1", function(a) return a <= 1 end, "1 <=", function(a) return 1 <= a end},
  {"<= -1", function(a) return a <= -1 end, "-1 <=", function(a) return -1 <= a end},
  {"<= 3", function(a) return a <= 3 end, "3 <=", function(a) return 3 <= a end},
  {"<= maxint", function(a) return a <= 9223372036854775807 end, "maxint <=", function(a) return 9223372036854775807 <= a end},
  {"<= minint", function(a) return a <= math.mininteger end, "minint <=", function(a) return math.mininteger <= a end},
  {"<= 0.0", function(a) return a <= 0.0 end, "0.0 <=", function(a) return 0.0 <= a end},
  {"<= -0.0", function(a) return a <= -0.0 end, "-0.0 <=", function(a) return -0.0 <= a end},
  {"<= 0.5", function(a) return a <= 0.5 end, "0.5 <=", function(a) return 0.5 <= a end},
  {"<= s3", function(a) return a <= "3" end, "s3 <=", function(a) return "3" <= a end},
  {"> 0", function(a) return a > 0 end, "0 >", function(a) return 0 > a end},
  {"> 1", function(a) return a > 1 end, "1 >", function(a) return 1 > a end},
  {"> -1", function(a) return a > -1 end, "-1 >", function(a) return -1 > a end},
  {"> 3", function(a) return a > 3 end, "3 >", function(a) return 3 > a end},
  {"> maxint", function(a) return a > 9223372036854775807 end, "maxint >", function(a) return 9223372036854775807 > a end},
  {"> minint", function(a) return a > math.mininteger end, "minint >", function(a) return math.mininteger > a end},
  {"> 0.0", function(a) return a > 0.0 end, "0.0 >", function(a) return 0.0 > a end},
  {"> -0.0", function(a) return a > -0.0 end, "-0.0 >", function(a) return -0.0 > a end},
  {"> 0.5", function(a) return a > 0.5 end, "0.5 >", function(a) return 0.5 > a end},
  {"> s3", function(a) return a > "3" end, "s3 >", function(a) return "3" > a end},
  {">= 0", function(a) return a >= 0 end, "0 >=", function(a) return 0 >= a end},
  {">= 1", function(a) return a >= 1 end, "1 >=", function(a) return 1 >= a end},
  {">= -1", function(a) return a >= -1 end, "-1 >=", function(a) return -1 >= a end},
  {">= 3", function(a) return a >= 3 end, "3 >=", function(a) return 3 >= a end},
  {">= maxint", function(a) return a >= 9223372036854775807 end, "maxint >=", function(a) return 9223372036854775807 >= a end},
  {">= minint", function(a) return a >= math.mininteger end, "minint >=", function(a) return math.mininteger >= a end},
  {">= 0.0", function(a) return a >= 0.0 end, "0.0 >=", function(a) return 0.0 >= a end},
  {">= -0.0", function(a) return a >= -0.0 end, "-0.0 >=", function(a) return -0.0 >= a end},
  {">= 0.5", function(a) return a >= 0.5 end, "0.5 >=", function(a) return 0.5 >= a end},
  {">= s3", function(a) return a >= "3" end, "s3 >=", function(a) return "3" >= a end},
}
for i, o in ipairs(OPV) do if mine(i) then
  for _, a in ipairs(B) do
    show(a[1] .. " " .. o[1], pcall(o[2], a[2]))
    show(o[3] .. " " .. a[1], pcall(o[4], a[2]))
  end
end end
