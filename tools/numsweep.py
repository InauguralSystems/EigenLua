#!/usr/bin/env python3
"""Generate the number-layer differential sweep (corpus/D/sweep_*.lua).

Usage: tools/numsweep.py <outdir>     writes every sweep file into <outdir>
       tools/numsweep.py --list       prints the sweep file names

The sweep is a full cross product, not a sample: every number entry point of
the Lua 5.4 standard library (math.*, tonumber, tostring, string.format per
numeric specifier, string.pack/unpack/packsize numeric formats, the numeric
for loop, the arithmetic, bitwise and comparison operators with string
coercion, and number table keys) is called with every value of the value
classes below: integers (small, 2^31/2^32/2^53 edges, maxinteger,
mininteger), floats (signed zero, halves, subnormals, 2^53/2^63/2^64,
infinities, NaN), numeric strings (decimal, hexadecimal, hex float, signed
zero, overflowing, padded) and non-numbers. Tier D compares each file's whole
stdout with reference Lua 5.4.9, so every line is a check.

Every result is printed with its exact kind and an exact rendering:
integers with %d, floats with %.17g (signed zero and NaN spelled out), so a
difference tostring's 14 digits would hide still shows. The entry-point list
is checked against corpus/builtins.inventory: a number function of the
reference library with no sweep row fails the generator (exit 1).

Each family is split into chunks (sweep_<family>_<k>.lua, a round-robin
slice of its outer loop) so that one file runs in a few seconds on the
candidate: tools/grade.sh gives a tier D row 20 times the reference's time
rounded up to whole seconds, so at least 20 s.

Not swept: the table.unpack result limit. The reference's limit is
LUAI_MAXSTACK less the stack slots of the live frames, and a frame's slots are
the register count luac allocates for its function, so the limit moves with
every caller's locals and temporaries: 999987 for a two-line main chunk, one
less for each local added before the call (999982 with five), 999949 at the
top of a sweep file. It is matched only by reproducing luac's register
allocation.
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

HDR = r'''-- surface: tools/numsweep.py %s (generated: do not edit; rerun the tool)
local NCH, CH = %d, %d
local function mine(i) return (i - 1) %% NCH == CH end
local mt, fmt, concat = math.type, string.format, table.concat
local function R(v)
  local k = mt(v)
  if k == "float" then
    if v ~= v then return "float:nan" end
    if v == 0 then return (1 / v < 0) and "float:-0.0" or "float:0.0" end
    return "float:" .. fmt("%%.17g", v)
  elseif k == "integer" then return "int:" .. fmt("%%d", v)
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
-- "(0/0)" from %%q, numbers (R spells every NaN "float:nan") and error
-- messages. A precision on %%s cuts the signed text itself ("-n" against
-- "na"), so that row (cut=true) prints its string as a marker.
local function nansign(s)
  -- The sign takes one character slot, and the field width does not depend
  -- on it. So the slot prints "?": a sign before the nan; else the pad space
  -- before it (right-justified, or the ' ' flag); else the pad space after
  -- it (left-justified); else an added "?" (no width, where both spellings
  -- grow by one).
  local r, k = s:gsub("[+-]([nN][aA][nN])", "?%%1")
  if k > 0 then return r end
  r, k = s:gsub(" ([nN][aA][nN])", "?%%1", 1)
  if k > 0 then return r end
  r, k = s:gsub("([nN][aA][nN]) ", "?%%1", 1)
  if k > 0 then return r end
  return (s:gsub("([nN][aA][nN])", "?%%1"))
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
'''

# Value classes: (label, Lua expression). The label is printed, so a row
# names its arguments without relying on the candidate's own number printing.
INTS = [("0", "0"), ("1", "1"), ("-1", "-1"), ("2", "2"), ("-2", "-2"), ("3", "3"), ("-3", "-3"),
        ("7", "7"), ("-7", "-7"), ("10", "10"), ("255", "255"),
        ("2^31", "2147483648"), ("-2^31", "-2147483648"), ("2^32", "4294967296"),
        ("2^53", "9007199254740992"), ("2^53+1", "9007199254740993"), ("-2^53-1", "-9007199254740993"),
        ("maxint", "math.maxinteger"), ("minint", "math.mininteger"),
        ("maxint-1", "(math.maxinteger - 1)"), ("minint+1", "(math.mininteger + 1)")]
FLOATS = [("0.0", "0.0"), ("-0.0", "(-0.0)"), ("0.5", "0.5"), ("-0.5", "-0.5"), ("1.5", "1.5"), ("-1.5", "-1.5"),
          ("2.5", "2.5"), ("-2.5", "-2.5"), ("3.0", "3.0"), ("-3.0", "-3.0"), ("0.1", "0.1"),
          ("0.49999999999999994", "0.49999999999999994"), ("1e15+0.5", "1000000000000000.5"),
          ("1e100", "1e100"), ("-1e100", "-1e100"), ("1e308", "1e308"), ("-1e308", "-1e308"),
          ("2.0^53", "(2.0^53)"), ("2.0^63", "(2.0^63)"), ("-2.0^63", "(-2.0^63)"), ("2.0^64", "(2.0^64)"),
          ("1e-310", "1e-310"), ("5e-324", "5e-324"), ("-5e-324", "-5e-324"),
          ("pi", "math.pi"), ("inf", "math.huge"), ("-inf", "(-math.huge)"), ("nan", "(0/0)"), ("-nan", "(-(0/0))")]
STRS = ["10", "-2", "0x10", "1e2", " 7 ", "-0", "-0.0", "0.0", "-9223372036854775808",
        "9223372036854775807", "9223372036854775808", "-9223372036854775809", "0x7fffffffffffffff",
        "0xffffffffffffffff", "0x8000000000000000", "0x10000000000000000", "1.5", "-1.5", "-0x0p0", "0x0p0",
        "0x1p-1074", "0x1P+4", "-0x1.8p1", "0x.8", "0xA.8p0", "1e", "", "abc", "inf", "nan", " 0x10 ",
        "1e400", "-1e400", "2^53", "0x", "1 2", "\t-3\n", "+5", "- 5", "0x-1", "1.", ".5", "5e-324", "2.0",
        "-3.0", "4503599627370496.5"]
OTHERS = [("nil", "nil"), ("true", "true"), ("table", "setmetatable({}, {__tostring = function() return \"TBL\" end})")]


def lua_str(s):
    out = []
    for ch in s:
        if ch == "\\": out.append("\\\\")
        elif ch == '"': out.append('\\"')
        elif ch == "\n": out.append("\\n")
        elif ch == "\t": out.append("\\t")
        else: out.append(ch)
    return '"' + "".join(out) + '"'


def V_all():
    return INTS + FLOATS + [("s" + lua_str(s), lua_str(s)) for s in STRS] + OTHERS


B_INTS = ["0", "1", "-1", "2", "-2", "3", "-3", "7", "2^53+1", "maxint", "minint", "minint+1", "63", "64"]
B_FLOATS = ["0.0", "-0.0", "0.5", "-1.5", "3.0", "-3.0", "2.0^53", "2.0^63", "-2.0^63", "inf", "-inf", "nan"]
B_STRS = ["3", "-2", "0x10", "1.5", "-0", "9223372036854775808", " 3 ", "abc", "3.0", "0x7fffffffffffffff"]


def V_bin():
    ints = dict(INTS + [("63", "63"), ("64", "64")])
    floats = dict(FLOATS)
    return ([(k, ints[k]) for k in B_INTS] + [(k, floats[k]) for k in B_FLOATS]
            + [("s" + lua_str(s), lua_str(s)) for s in B_STRS] + [("nil", "nil")])


def vtable(name, vals):
    # A list of {label, value} pairs; a nil value is kept as an explicit field
    # count so that the loop sees it (t[2] = nil would drop it).
    lines = ["local %s = {" % name]
    for lab, expr in vals:
        lines.append("  {%s, %s}," % (lua_str(lab), expr))
    lines.append("}")
    return "\n".join(lines)


# ---------------------------------------------------------------- families

MATH1 = ["abs", "ceil", "floor", "sqrt", "sin", "cos", "tan", "asin", "acos", "atan", "exp", "log",
         "deg", "rad", "modf", "tointeger", "type"]
MATH2 = ["fmod", "max", "min", "ult", "atan", "log"]
MATH3 = ["max", "min"]


def fam_math():
    out = [vtable("V", V_all()), vtable("B", V_bin())]
    out.append("local f1 = {%s}" % ", ".join(lua_str(f) for f in MATH1))
    out.append("local f2 = {%s}" % ", ".join(lua_str(f) for f in MATH2))
    out.append('''for i, f in ipairs(f1) do if mine(i) then
  local fn = math[f]
  for _, p in ipairs(V) do show("math." .. f .. "(" .. p[1] .. ")", pcall(fn, p[2])) end
end end
for i, f in ipairs(f2) do
  local fn = math[f]
  for j, a in ipairs(B) do if mine(i * 100 + j) then
    for _, b in ipairs(B) do show("math." .. f .. "(" .. a[1] .. "," .. b[1] .. ")", pcall(fn, a[2], b[2])) end
  end end
end
local T3 = {B[1], B[3], B[8], B[10], B[11], B[15], B[17], B[24], B[25], B[26], B[30]}
for i, f in ipairs({"max", "min"}) do
  local fn = math[f]
  for j, a in ipairs(T3) do if mine(i * 100 + j + 7) then for _, b in ipairs(T3) do for _, c in ipairs(T3) do
    show("math." .. f .. "(" .. a[1] .. "," .. b[1] .. "," .. c[1] .. ")", pcall(fn, a[2], b[2], c[2]))
  end end end end
end
if CH == 0 then
  show("math.max()", pcall(math.max))
  show("math.min()", pcall(math.min))
  for _, p in ipairs(V) do show("math.abs-extra-arg(" .. p[1] .. ")", pcall(math.abs, p[2], 1)) end
end''')
    return out


TONUM_STRS = STRS + ["ff", "FF", " ff ", "z", "Z", "zz", "7fffffffffffffff", "8000000000000000", "ffffffffffffffff",
                     "10000000000000000", "-8000000000000000", "-ffffffffffffffff", "-", " -1 ", "1 0",
                     "1" * 64, "1" * 65, "-" + "1" * 64, "777777777777777777777", "1777777777777777777777",
                     "2000000000000000000000", "9" * 30, "-0x10", "0x10p0", "08", "1_0"]
BASES = ["2", "8", "10", "16", "36", "1", "37", "0", "-1", '"10"', "10.0", "10.5", '"0x10"', "nil"]


def fam_tonumber():
    out = [vtable("V", V_all())]
    out.append("local TS = {%s}" % ", ".join(lua_str(s) for s in TONUM_STRS))
    out.append("local BS = {%s}" % ", ".join("{%s, %s}" % (lua_str(b), b) for b in BASES))
    out.append('''for _, p in ipairs(V) do show("tonumber(" .. p[1] .. ")", pcall(tonumber, p[2])) end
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
end''')
    return out


SPECS = ["%d", "%5d", "%-5d|", "%+d", "% d", "%05d", "%.3d", "%.0d", "%i", "%x", "%X", "%#x", "%o", "%#o",
         "%e", "%.3e", "%E", "%10.2e", "%-12.3e|", "%f", "%.0f", "%.1f", "%.20f", "%-12.3f|", "%+f",
         "%010f", "%#.0f", "%F", "%g", "%.3g", "%10g", "%#g", "%G", "%.17g", "%.0g", "%+.3g", "%a", "%A",
         "%.3a", "%.0a", "%q", "%s", "%10s", "%.3s", "%u", "%5.2s", "%%", "%99d", "%100d", "%.99f", "%.100f",
         "%010.3f", "%-010d|", "%+.1e", "%010e", "%010g", "%010a", "%010x", "%#X", "%#o", "%#e", "%#a"]


def fam_format():
    out = [vtable("V", V_all())]
    out.append("local SP = {%s}" % ", ".join(lua_str(s) for s in SPECS))
    out.append('''for i, sp in ipairs(SP) do if mine(i) then
  for _, p in ipairs(V) do shown("fmt(" .. sp .. "," .. p[1] .. ")", p[2], sp:find("%.%d+s") ~= nil, pcall(fmt, sp, p[2])) end
end end
if CH == 0 then
for _, p in ipairs(V) do shown("fmt(%d%s," .. p[1] .. ")", p[2], false, pcall(fmt, "%d %s %g", p[2], p[2], p[2])) end
show("fmt(%d)", pcall(fmt, "%d"))
end''')
    return out


OPS = ["+", "-", "*", "/", "//", "%", "^", "&", "|", "~", "<<", ">>", "==", "~=", "<", "<=", ">", ">="]


def fam_arith():
    vb = V_bin()
    out = [vtable("B", vb), vtable("V", V_all())]
    out.append("local OPF = {")
    for op in OPS:
        out.append("  {%s, function(a, b) return a %s b end}," % (lua_str(op), op))
    out.append("}")
    out.append('''for i, o in ipairs(OPF) do
  local f = o[2]
  for j, a in ipairs(B) do if mine(i * 100 + j) then
    for _, b in ipairs(B) do show(a[1] .. " " .. o[1] .. " " .. b[1], pcall(f, a[2], b[2])) end
  end end
end
for i, p in ipairs(V) do if mine(i) then
  show("-" .. p[1], pcall(function(v) return -v end, p[2]))
  show("~" .. p[1], pcall(function(v) return ~v end, p[2]))
  show("#" .. p[1], pcall(function(v) return #v end, p[2]))
end end''')
    return out


def fam_arith_lit():
    # The same operators with both operands as source literals, so a compile
    # time fold (if the compiler does one) is checked against the reference.
    lits = [("0", "0"), ("1", "1"), ("-1", "-1"), ("3", "3"), ("-3", "-3"), ("7", "7"), ("2^53+1", "9007199254740993"),
            ("maxint", "9223372036854775807"), ("minint", "math.mininteger"), ("0.0", "0.0"), ("-0.0", "-0.0"),
            ("0.5", "0.5"), ("-1.5", "-1.5"), ("3.0", "3.0"), ("2.0^63", "9.2233720368547758e18"),
            ("1e308", "1e308"), ("hexint", "0xffffffffffffffff"), ("hexflt", "0x1p4"), ("s3", '"3"'),
            ("s0x10", '"0x10"'), ("s1.5", '"1.5"'), ("2^63lit", "9223372036854775808")]
    out = []
    for op in OPS:
        for la, ea in lits:
            for lb, eb in lits:
                out.append("show(%s, pcall(function() return %s %s %s end))"
                           % (lua_str("L " + la + " " + op + " " + lb), ea, op, eb))
    for la, ea in lits:
        out.append("show(%s, pcall(function() return -(%s) end))" % (lua_str("L -" + la), ea))
        out.append("show(%s, pcall(function() return ~(%s) end))" % (lua_str("L ~" + la), ea))
        out.append("show(%s, pcall(function() return - -(%s) end))" % (lua_str("L - -" + la), ea))
    return out


PACKF = ["i1", "i2", "i3", "i4", "i7", "i8", "i9", "i16", "I1", "I2", "I3", "I4", "I7", "I8", "I9", "I16",
         "b", "B", "h", "H", "l", "L", "j", "J", "T", "f", "d", "n", ">i3", "<I3", ">j", "!4 i3", "i17", "i0"]
UNPACK_BYTES = ['"\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0\\0"',
                'string.rep("\\255", 16)',
                '"\\128" .. string.rep("\\0", 15)',
                'string.rep("\\0", 15) .. "\\128"',
                '"\\255" .. string.rep("\\127", 15)',
                'string.rep("\\127", 15) .. "\\255"',
                'string.rep("\\255", 8) .. string.rep("\\0", 8)',
                'string.rep("\\0", 7) .. "\\128" .. string.rep("\\255", 8)',
                '"\\1\\2\\3\\4\\5\\6\\7\\8\\9\\10\\11\\12\\13\\14\\15\\16"',
                '"\\0\\0\\240\\127\\0\\0\\0\\0\\0\\0\\240\\255\\0\\0\\0\\0"',
                '"\\0\\0\\192\\127\\0\\0\\0\\0\\0\\0\\248\\127\\0\\0\\0\\0"',
                '"\\0\\0\\0\\128\\0\\0\\0\\0\\0\\0\\0\\128\\0\\0\\0\\0"',
                # NUL-free patterns: the unpack arithmetic apart from the runtime's NUL limit
                'string.rep("\\1", 16)', 'string.rep("\\128", 16)', 'string.rep("\\127", 16)',
                '"\\254" .. string.rep("\\255", 15)', 'string.rep("\\255", 15) .. "\\254"',
                '"\\1" .. string.rep("\\128", 15)', 'string.rep("\\128", 15) .. "\\1"',
                '"\\255\\255\\255\\255\\255\\255\\239\\127\\1\\1\\1\\1\\1\\1\\240\\255"',
                '"\\1\\1\\192\\127\\1\\1\\240\\127\\1\\1\\1\\1\\1\\1\\1\\1"']


# EigenScript strings cannot hold a NUL byte (LEDGER.md `nul-in-string`), and
# tier D records only a row's first differing line, so a row whose output
# holds a NUL would hide every number difference after it. The pack rows are
# split: sweep_pack_0 holds the rows whose reference output has no NUL byte
# (integer formats with the values below, and unpacking the NUL-free byte
# patterns); sweep_nul_0 holds the rest.
PACK_INT = [f for f in PACKF if f not in ("f", "d", "n", "i17", "i0")]
PACK_ERR = ["0.5", "-1.5", "2.0^63", "inf", "-inf", "nan", 's"1.5"', 's"9223372036854775808"', 's"abc"', "nil"]
PACK_NEG = ["-1", "-2", "-3", "-3.0", 's"-2"']
PACK_MAX = ["maxint", 's"0x7fffffffffffffff"']
WIDE = ("i9", "i16", "I9", "I16")
NULFREE_UB = [2, 5, 9] + list(range(13, len(UNPACK_BYTES) + 1))


def pack_clean(f, label):
    # Integer bytes of -1/-2/-3 are ff/fe/fd; an unsigned format wider than
    # eight bytes pads with 00. maxinteger is ff..7f, and a format wider than
    # eight bytes pads it with 00; narrower formats refuse it.
    if label in PACK_ERR: return True
    if label in PACK_NEG: return not (f.startswith("I") and f in WIDE)
    if label in PACK_MAX: return f not in WIDE
    return False


PACK_BODY = r'''local BV = {}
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
end'''
PACK_CLEAN_TAIL = r'''for _, f in ipairs(PF) do show("packsize(" .. f .. ")", pcall(string.packsize, f)) end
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
end'''
PACK_NUL_TAIL = r'''for _, p in ipairs(B) do
  show("pack(i4,v,v)(" .. p[1] .. ")", pcall(function(v) return hex(string.pack("<i4i4", v, v)) end, p[2]))
end'''
NUL_CONV = r'''for _, p in ipairs(V) do
  show("fmt(%c," .. p[1] .. ")", pcall(fmt, "%c", p[2]))
  show("char(" .. p[1] .. ")", pcall(string.char, p[2]))
  show("utf8.char(" .. p[1] .. ")", pcall(function(v) return #utf8.char(v) end, p[2]))
end'''


def pack_rows(clean):
    out = [vtable("B", V_bin())]
    rows = []
    for f in PACKF:
        for lab, _ in V_bin():
            if f in PACK_INT:
                if pack_clean(f, lab) == clean: rows.append((f, lab))
            elif not clean and lab not in ("nan", "-nan"):
                # a NaN's packed bytes carry its sign, which is unspecified;
                # whether the pack succeeds is in the packok rows
                rows.append((f, lab))
    out.append("local PR = {%s}" % ", ".join("{%s, %s}" % (lua_str(f), lua_str(l)) for f, l in rows))
    ubs = [i for i in range(1, len(UNPACK_BYTES) + 1) if (i in NULFREE_UB) == clean]
    out.append("local UB = {%s}" % ", ".join(UNPACK_BYTES))
    out.append("local UBI = {%s}" % ", ".join(str(i) for i in ubs))
    out.append("local PF = {%s}" % ", ".join(lua_str(s) for s in PACKF))
    out.append(PACK_BODY)
    out.append(PACK_CLEAN_TAIL if clean else PACK_NUL_TAIL)
    return out


def fam_pack():
    return pack_rows(True)


def fam_nul():
    # The rows whose reference output holds a NUL byte (see pack_rows), and
    # the NUL-producing conversions: %c, string.char, utf8.char.
    out = pack_rows(False)
    out.append(vtable("V", V_all()))
    out.append(NUL_CONV)
    return out


LOOP_VALS = [("0", "0"), ("1", "1"), ("-1", "-1"), ("3", "3"), ("maxint", "math.maxinteger"),
             ("minint", "math.mininteger"), ("maxint-2", "(math.maxinteger - 2)"),
             ("minint+2", "(math.mininteger + 2)"), ("0.5", "0.5"), ("1.0", "1.0"), ("-0.0", "(-0.0)"),
             ("2.0^53", "(2.0^53)"), ("2.0^63", "(2.0^63)"), ("inf", "math.huge"), ("-inf", "(-math.huge)"),
             ("nan", "(0/0)"), ('s"1"', '"1"'), ("nil", "nil")]
LOOP_STEPS = [("1", "1"), ("-1", "-1"), ("2", "2"), ("0", "0"), ("0.5", "0.5"), ("-0.5", "-0.5"),
              ("maxint", "math.maxinteger"), ("minint", "math.mininteger"), ("0.0", "0.0"), ("inf", "math.huge"),
              ("nan", "(0/0)"), ('s"1"', '"1"'), ("2^62", "4611686018427387904"), ("1e300", "1e300")]


VL_LITS = [("0", "0"), ("1", "1"), ("-1", "-1"), ("3", "3"), ("maxint", "9223372036854775807"),
           ("minint", "math.mininteger"), ("0.0", "0.0"), ("-0.0", "-0.0"), ("0.5", "0.5"), ("s3", '"3"')]


def fam_arith_vl():
    # One operand a run-time value, the other a source literal, on each side:
    # luac compiles `x - <integer constant>` as an add of the negated
    # immediate (lcode.c finishbinexpneg), and compares against immediates
    # (EQI, LTI, ...), so these are separate code paths from both-variable
    # and both-literal expressions.
    out = [vtable("B", V_bin())]
    out.append("local OPV = {")
    for op in OPS:
        for lab, lit in VL_LITS:
            out.append("  {%s, function(a) return a %s %s end, %s, function(a) return %s %s a end},"
                       % (lua_str(op + " " + lab), op, lit, lua_str(lab + " " + op), lit, op))
    out.append("}")
    out.append('''for i, o in ipairs(OPV) do if mine(i) then
  for _, a in ipairs(B) do
    show(a[1] .. " " .. o[1], pcall(o[2], a[2]))
    show(o[3] .. " " .. a[1], pcall(o[4], a[2]))
  end
end end''')
    return out


INT_ARGS = [("2", "2"), ("2.0", "2.0"), ('s"2"', '"2"'), ('s"2.0"', '"2.0"'), ('s"0x2"', '"0x2"'),
            ("2.5", "2.5"), ("-1.0", "-1.0"), ("-0.0", "(-0.0)"), ("1e300", "1e300"), ("nan", "(0/0)"),
            ('s"abc"', '"abc"'), ("nil", "nil"),
            # the integer limits, in float and string spellings: positions are
            # made relative by negating them (u_posrelat, posrelatI)
            ("minint", "math.mininteger"), ("-2.0^63", "(-2.0^63)"), ('s"-9223372036854775808"', '"-9223372036854775808"'),
            ('s"-9.2233720368547758e18"', '"-9.2233720368547758e18"'), ("maxint", "math.maxinteger"),
            ("2.0^62", "(2.0^62)"), ('s"4611686018427387904"', '"4611686018427387904"')]
# Integer parameters of the library (luaL_checkinteger / luaL_optinteger in
# lstrlib.c, lutf8lib.c, ltablib.c, lbaselib.c), the ones listed: each call prints every
# result with its kind, so a position or count that comes back as a float
# (an integral float argument passed through) is a difference.
INT_CALLS = [
    ("string.find(s,p,{})", 'string.find("abab", "b", @)'),
    ("string.find(plain,{})", 'string.find("abab", "b", @, true)'),
    ("string.match((),{})", 'string.match("abab", "()b", @)'),
    ("string.gmatch((),{})", '(function(a) local o = {} for q in string.gmatch("abab", "()b", a) do o[#o + 1] = q end return table.unpack(o) end)(@)'),
    ("string.byte(s,{})", 'string.byte("abcd", @)'),
    ("string.byte(s,1,{})", 'string.byte("abcd", 1, @)'),
    ("string.sub(s,{})", 'string.sub("abcd", @)'),
    ("string.sub(s,1,{})", 'string.sub("abcd", 1, @)'),
    ("string.rep(s,{})", 'string.rep("ab", @)'),
    ("string.rep(s,{},sep)", 'string.rep("ab", @, ",")'),
    ("string.char({}+63)", 'string.char((@) + 63)'),
    ("string.format(%d,{})", 'string.format("%d", @)'),
    ("string.format(%5.{}f)", 'string.format("%5." .. tostring(@) .. "f", 1)'),
    ("string.unpack(i1,s,{})", 'string.unpack("i1", "abcd", @)'),
    ("utf8.char({}+63)", 'utf8.char((@) + 63)'),
    ("utf8.codepoint(s,{})", 'utf8.codepoint("abcd", @)'),
    ("utf8.codepoint(s,1,{})", 'utf8.codepoint("abcd", 1, @)'),
    ("utf8.offset(s,1,{})", 'utf8.offset("abcd", 1, @)'),
    ("utf8.offset(s,{})", 'utf8.offset("abcd", @)'),
    ("utf8.len(s,{})", 'utf8.len("abcd", @)'),
    ("utf8.codes", '(function(a) local o = {} for q, c in utf8.codes(string.rep("a", 3)) do o[#o + 1] = q end return table.unpack(o) end)(@)'),
    ("select(@,...)", 'select(@, "a", "b", "c")'),
    ("table.insert(t,{},x)", '(function(a) local u = {1, 2, 3} table.insert(u, a, 9) return u[1], u[2], u[3], u[4] end)(@)'),
    ("table.remove(t,{})", '(function(a) local u = {1, 2, 3} local r = table.remove(u, a) return r, #u end)(@)'),
    ("table.concat(t,s,{})", 'table.concat({1, 2, 3}, ",", @)'),
    ("table.unpack(t,{})", 'table.unpack({1, 2, 3}, @)'),
    ("table.move(t,1,{},1,u)", '(function(a) local v = tonumber(a) if v and v > 100 then return "big" end local u = table.move({1, 2, 3}, 1, a, 1, {}) return #u end)(@)'),
    ("math.random(1,{})", '(function(a) math.randomseed(7) return math.random(1, a) end)(@)'),
    ("math.tointeger(@)", 'math.tointeger(@)'),
    ("t[{}]", '(function(a) local u = {"x", "y"} return u[a] end)(@)'),
]


def fam_intarg():
    out = [vtable("IA", INT_ARGS)]
    out.append("local IC = {")
    for lab, call in INT_CALLS:
        out.append("  {%s, function(a) return %s end}," % (lua_str(lab), call.replace("@", "a")))
    out.append("}")
    out.append('''for _, c in ipairs(IC) do
  for _, p in ipairs(IA) do show(c[1] .. " a=" .. p[1], pcall(c[2], p[2])) end
end''')
    return out


KEY_LITS = [("0", "0"), ("1", "1"), ("-1", "-1"), ("63", "63"), ("64", "64"), ("-64", "-64"), ("3", "3"),
            ("0x7fff..", "0x7fffffffffffffff"), ("0x8000..", "0x8000000000000000"), ("0xffff..", "0xffffffffffffffff"),
            ("2^53+1", "9007199254740993"), ("1.5", "1.5"), ("-0.0", "-0.0"), ("2.0", "2.0")]
KEY_OPS = ["+", "-", "*", "//", "%", "&", "|", "~", "<<", ">>", "/", "^"]


def fam_arith_key():
    # The compiler folds constant arithmetic (lcode.c constfolding; EigenLua's
    # em_rawarith) on three paths the plain-expression rows do not reach: a
    # table key, which an error names ("field '...'", "integer index"); a
    # call argument, whose float tag it keeps (em_floatargs); and the right
    # operand of `x - k` (finishbinexpneg). Each pair runs all three.
    out = []
    for op in KEY_OPS:
        for la, ea in KEY_LITS:
            for lb, eb in KEY_LITS:
                e = "%s %s %s" % (ea, op, eb)
                lab = la + " " + op + " " + lb
                out.append("show(%s, pcall(function() local t = {} return t[%s].x end))" % (lua_str("K " + lab), e))
                out.append("show(%s, pcall(function() return math.type(%s), %s end))" % (lua_str("A " + lab), e, e))
                out.append("show(%s, pcall(function() local y = 5 return y - (%s) end))" % (lua_str("S " + lab), e))
    for la, ea in KEY_LITS:
        out.append("show(%s, pcall(function() local t = {} return t[-(%s)].x end))" % (lua_str("K -" + la), ea))
        out.append("show(%s, pcall(function() local t = {} return t[~(%s)].x end))" % (lua_str("K ~" + la), ea))
    return out


def fam_loops():
    out = [vtable("LV", LOOP_VALS), vtable("LS", LOOP_STEPS)]
    out.append('''local function run(a, b, c)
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
end end end''')
    return out


def fam_loops_lit():
    # literal loops: the compiler may treat constant bounds specially
    out = []
    lits = [("0", "0"), ("1", "1"), ("-1", "-1"), ("maxint", "9223372036854775807"), ("minint", "math.mininteger"),
            ("maxint-2", "9223372036854775805"), ("0.5", "0.5"), ("1.0", "1.0"), ("inf", "math.huge"),
            ("3", "3"), ("s1", '"1"')]
    steps = [("1", "1"), ("-1", "-1"), ("2", "2"), ("0", "0"), ("0.5", "0.5"), ("maxint", "9223372036854775807"),
             ("minint", "math.mininteger"), ("0.0", "0.0")]
    for la, ea in lits:
        for lb, eb in lits:
            for lc, ec in steps:
                out.append("show(%s, pcall(function() local t, n = {}, 0 for i = %s, %s, %s do n = n + 1 t[n] = R(i) "
                           "if n == 4 then t[5] = '...' break end end return n .. ' ' .. concat(t, ',') end))"
                           % (lua_str("L for " + la + "," + lb + "," + lc), ea, eb, ec))
    return out


def fam_misc():
    out = [vtable("V", V_all()), vtable("B", V_bin())]
    out.append('''for _, p in ipairs(V) do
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
end''')
    return out


# (family, generator, chunks, literal): a literal family is a list of
# independent statements, sliced in Python; the others slice their outer loop
# at run time through mine(i).
FAMILIES = [("math", fam_math, 5, False), ("tonumber", fam_tonumber, 1, False), ("format", fam_format, 5, False),
            ("arith", fam_arith, 8, False), ("arith_lit", fam_arith_lit, 10, True), ("arith_vl", fam_arith_vl, 4, False), ("arith_key", fam_arith_key, 9, True), ("pack", fam_pack, 1, False),
            ("loops", fam_loops, 5, False), ("loops_lit", fam_loops_lit, 3, True), ("misc", fam_misc, 1, False), ("intarg", fam_intarg, 1, False),
            ("nul", fam_nul, 1, False)]


def files():
    for fam, fn, nch, literal in FAMILIES:
        body = fn()
        for k in range(nch):
            part = body[k::nch] if literal else body
            yield "sweep_%s_%d.lua" % (fam, k), k, nch, part

# Number entry points of the reference library: each must have a sweep row.
NUMBER_ENTRIES = {"math.abs", "math.ceil", "math.floor", "math.sqrt", "math.sin", "math.cos", "math.tan",
                  "math.asin", "math.acos", "math.atan", "math.exp", "math.log", "math.deg", "math.rad",
                  "math.modf", "math.tointeger", "math.type", "math.fmod", "math.max", "math.min", "math.ult",
                  "tonumber", "tostring", "string.format", "string.pack", "string.unpack", "string.packsize",
                  "string.rep", "string.char", "string.byte", "string.sub", "utf8.char",
                  "string.find", "string.match", "string.gmatch", "utf8.codepoint", "utf8.offset", "utf8.len",
                  "table.remove", "table.move",
                  "select", "table.insert", "table.concat"}
# Number functions deliberately outside the sweep, with the reason.
EXCLUDED = {"math.random": "output depends on the seed; covered by rng_xoshiro.lua",
            "math.randomseed": "covered by rng_xoshiro.lua",
            "math.huge": "a constant; swept as a value", "math.pi": "a constant; swept as a value",
            "math.maxinteger": "a constant; swept as a value", "math.mininteger": "a constant; swept as a value",
            "table.unpack": "its result limit follows luac's register allocation (see the header)"}


def check_inventory(text_by_file):
    # math.*: each name the reference library has is called by a swept list
    # (MATH1, MATH2) or excluded with a reason. The other entry points are a
    # declared list, each named as a call (followed by "," or ")" or "(") in
    # some sweep file.
    inv = os.path.join(ROOT, "corpus", "builtins.inventory")
    names = [l.split()[0] for l in open(inv) if l.strip()]
    lib_math = [n for n in names if n.startswith("math.")]
    if not lib_math:
        return ["(no math.* names in corpus/builtins.inventory)"]
    swept = {"math." + f for f in MATH1 + MATH2}
    missing = [n for n in lib_math if n not in swept and n not in EXCLUDED]
    text = "\n".join(text_by_file.values())
    for n in sorted(NUMBER_ENTRIES - swept):
        if n in EXCLUDED:
            continue
        if not re.search(re.escape(n) + r"[,()]", text):
            missing.append(n)
    return sorted(set(missing))


def main():
    if sys.argv[1:] == ["--list"]:
        for name, _, _, _ in files(): print(name)
        return 0
    if len(sys.argv) != 2:
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2
    outdir = sys.argv[1]
    texts = {}
    for name, k, nch, part in files():
        texts[name] = HDR % (name, nch, k) + "\n".join(part) + "\n"
    missing = check_inventory(texts)
    if missing:
        print("numsweep: number entry points with no sweep row: " + " ".join(missing), file=sys.stderr)
        return 1
    for name, text in texts.items():
        with open(os.path.join(outdir, name), "w") as f:
            f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
