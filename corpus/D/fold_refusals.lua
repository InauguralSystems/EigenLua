-- surface: tools/foldsweep.py fold_refusals.lua (generated: do not edit; seed 7702)
local mt, fmt = math.type, string.format
local function R(v)
  local k = mt(v)
  if k == "float" then
    if v ~= v then return "float:nan" end
    if v == 0 then return (1 / v < 0) and "float:-0.0" or "float:0.0" end
    return "float:" .. fmt("%.17g", v)
  elseif k == "integer" then return "int:" .. fmt("%d", v)
  elseif type(v) == "string" then return "str:[" .. v .. "]"
  else return type(v) .. ":" .. tostring(v) end
end
local function P(tag, f)
  local z = table.pack(pcall(f))
  io.write(tag, " ", z[1] and "OK" or "ERR")
  for i = 2, z.n do io.write(" ", R(z[i])) end
  io.write("\n")
end
local c0 <const> = 0
local c1 <const> = 1
local cm1 <const> = -1
local c52 <const> = 4503599627370496
local c53 <const> = 9007199254740992
local c53p1 <const> = 9007199254740993
local c62 <const> = 4611686018427387904
local cmax <const> = 0x7fffffffffffffff
local cmin <const> = 0x8000000000000000
local cf0 <const> = 0.0
local cfn0 <const> = -0.0
local cfh <const> = 0.5
local cfbig <const> = 1e308
P("e20000 refusal:bitwise-conversion key", function() local t = {}; return t[(cfh & c1)].x end)
P("e20000 refusal:bitwise-conversion call", function() return math.type((cfh & c1)), ((cfh & c1)) end)
P("e20000 refusal:bitwise-conversion sub-n0", function() local y = -0.0; return y - ((cfh & c1)) end)
P("e20000 refusal:bitwise-conversion sub-5", function() local y = 5; return y - ((cfh & c1)) end)
P("e20001 refusal:division-zero key", function() local t = {}; return t[(c1 / c0)].x end)
P("e20001 refusal:division-zero call", function() return math.type((c1 / c0)), ((c1 / c0)) end)
P("e20001 refusal:division-zero sub-n0", function() local y = -0.0; return y - ((c1 / c0)) end)
P("e20001 refusal:division-zero sub-5", function() local y = 5; return y - ((c1 / c0)) end)
P("e20001 refusal:division-zero next", function() return next({10, 20}, ((c1 / c0))) end)
P("e20002 refusal:idiv-zero key", function() local t = {}; return t[(c1 // c0)].x end)
P("e20002 refusal:idiv-zero call", function() return math.type((c1 // c0)), ((c1 // c0)) end)
P("e20002 refusal:idiv-zero sub-n0", function() local y = -0.0; return y - ((c1 // c0)) end)
P("e20002 refusal:idiv-zero sub-5", function() local y = 5; return y - ((c1 // c0)) end)
P("e20003 refusal:modulo-zero key", function() local t = {}; return t[(c1 % c0)].x end)
P("e20003 refusal:modulo-zero call", function() return math.type((c1 % c0)), ((c1 % c0)) end)
P("e20003 refusal:modulo-zero sub-n0", function() local y = -0.0; return y - ((c1 % c0)) end)
P("e20003 refusal:modulo-zero sub-5", function() local y = 5; return y - ((c1 % c0)) end)
P("e20004 refusal:negative-base-power key", function() local t = {}; return t[((-1) ^ cfh)].x end)
P("e20004 refusal:negative-base-power call", function() return math.type(((-1) ^ cfh)), (((-1) ^ cfh)) end)
P("e20004 refusal:negative-base-power sub-n0", function() local y = -0.0; return y - (((-1) ^ cfh)) end)
P("e20004 refusal:negative-base-power sub-5", function() local y = 5; return y - (((-1) ^ cfh)) end)
P("e20004 refusal:negative-base-power next", function() return next({10, 20}, (((-1) ^ cfh))) end)
P("e20005 refusal:null-child key", function() local t = {}; return t[((c1 / c0) + c1)].x end)
P("e20005 refusal:null-child call", function() return math.type(((c1 / c0) + c1)), (((c1 / c0) + c1)) end)
P("e20005 refusal:null-child sub-n0", function() local y = -0.0; return y - (((c1 / c0) + c1)) end)
P("e20005 refusal:null-child sub-5", function() local y = 5; return y - (((c1 / c0) + c1)) end)
P("e20005 refusal:null-child next", function() return next({10, 20}, (((c1 / c0) + c1))) end)
P("e20006 refusal:integer-outside-exact-range key", function() local t = {}; return t[(c53 + c0)].x end)
P("e20006 refusal:integer-outside-exact-range call", function() return math.type((c53 + c0)), ((c53 + c0)) end)
P("e20006 refusal:integer-outside-exact-range sub-n0", function() local y = -0.0; return y - ((c53 + c0)) end)
P("e20006 refusal:integer-outside-exact-range sub-5", function() local y = 5; return y - ((c53 + c0)) end)
P("e20007 refusal:binary-float-nan key", function() local t = {}; return t[((cfbig * cfbig) - (cfbig * cfbig))].x end)
P("e20007 refusal:binary-float-nan call", function() return math.type(((cfbig * cfbig) - (cfbig * cfbig))), (((cfbig * cfbig) - (cfbig * cfbig))) end)
P("e20007 refusal:binary-float-nan sub-n0", function() local y = -0.0; return y - (((cfbig * cfbig) - (cfbig * cfbig))) end)
P("e20007 refusal:binary-float-nan sub-5", function() local y = 5; return y - (((cfbig * cfbig) - (cfbig * cfbig))) end)
P("e20007 refusal:binary-float-nan next", function() return next({10, 20}, (((cfbig * cfbig) - (cfbig * cfbig)))) end)
P("e20008 refusal:binary-float-positive-zero key", function() local t = {}; return t[(cf0 + cf0)].x end)
P("e20008 refusal:binary-float-positive-zero call", function() return math.type((cf0 + cf0)), ((cf0 + cf0)) end)
P("e20008 refusal:binary-float-positive-zero sub-n0", function() local y = -0.0; return y - ((cf0 + cf0)) end)
P("e20008 refusal:binary-float-positive-zero sub-5", function() local y = 5; return y - ((cf0 + cf0)) end)
P("e20008 refusal:binary-float-positive-zero next", function() return next({10, 20}, ((cf0 + cf0))) end)
P("e20009 refusal:binary-float-negative-zero key", function() local t = {}; return t[(cfn0 + cfn0)].x end)
P("e20009 refusal:binary-float-negative-zero call", function() return math.type((cfn0 + cfn0)), ((cfn0 + cfn0)) end)
P("e20009 refusal:binary-float-negative-zero sub-n0", function() local y = -0.0; return y - ((cfn0 + cfn0)) end)
P("e20009 refusal:binary-float-negative-zero sub-5", function() local y = 5; return y - ((cfn0 + cfn0)) end)
P("e20009 refusal:binary-float-negative-zero next", function() return next({10, 20}, ((cfn0 + cfn0))) end)
P("e20010 refusal:unary-float-zero key", function() local t = {}; return t[(-(cf0))].x end)
P("e20010 refusal:unary-float-zero call", function() return math.type((-(cf0))), ((-(cf0))) end)
P("e20010 refusal:unary-float-zero sub-n0", function() local y = -0.0; return y - ((-(cf0))) end)
P("e20010 refusal:unary-float-zero sub-5", function() local y = 5; return y - ((-(cf0))) end)
P("e20010 refusal:unary-float-zero next", function() return next({10, 20}, ((-(cf0)))) end)
