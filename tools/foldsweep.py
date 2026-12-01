#!/usr/bin/env python3
"""Generate the seeded nested-constant-fold differential (fold_*.lua)."""
import os
import random
import sys

SEED = 7702
ROWS = 4
PER_ROW = 220
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

LITERALS = [
    ("0", "int"), ("1", "int"), ("-1", "int"),
    ("4503599627370496", "int"), ("9007199254740992", "int"),
    ("9007199254740993", "int"), ("4611686018427387904", "int"),
    ("0x7fffffffffffffff", "int"), ("0x8000000000000000", "int"),
    ("0.0", "float"), ("-0.0", "float"), ("0.5", "float"),
    ("1e308", "float"),
]
BINARY = ["+", "-", "*", "/", "//", "%", "^", "&", "|", "~", "<<", ">>"]
UNARY = ["-", "~"]

HEADER = """-- surface: tools/foldsweep.py %s (generated: do not edit; seed 7702)
local mt, fmt = math.type, string.format
local function R(v)
  local k = mt(v)
  if k == "float" then
    if v ~= v then return "float:nan" end
    if v == 0 then return (1 / v < 0) and "float:-0.0" or "float:0.0" end
    return "float:" .. fmt("%%.17g", v)
  elseif k == "integer" then return "int:" .. fmt("%%d", v)
  elseif type(v) == "string" then return "str:[" .. v .. "]"
  else return type(v) .. ":" .. tostring(v) end
end
local function P(tag, f)
  local z = table.pack(pcall(f))
  io.write(tag, " ", z[1] and "OK" or "ERR")
  for i = 2, z.n do io.write(" ", R(z[i])) end
  io.write("\\n")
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
"""
CONSTS = [(n, k) for n, (_, k) in zip(
    ["c0", "c1", "cm1", "c52", "c53", "c53p1", "c62", "cmax", "cmin",
     "cf0", "cfn0", "cfh", "cfbig"], LITERALS)]


def result_kind(op, a, b=None):
    if op in ("~", "&", "|", "<<", ">>"):
        return "int"
    if op in ("/", "^"):
        return "float"
    return "float" if a == "float" or b == "float" else "int"


def make_expr(rng, depth, serial):
    if depth == 0:
        pool = LITERALS + CONSTS
        return pool[serial % len(pool)] if serial < len(pool) else rng.choice(pool)
    # Force every unary operator as well as every binary operator into roots.
    roots = BINARY + UNARY
    op = roots[serial % len(roots)] if serial < len(roots) else rng.choice(roots)
    a, ak = make_expr(rng, depth - 1, serial + 3)
    if op in UNARY:
        return "(%s(%s))" % (op, a), result_kind(op, ak)
    b, bk = make_expr(rng, depth - 1, serial + 11)
    return "((%s) %s (%s))" % (a, op, b), result_kind(op, ak, bk)


def statement(i, expr, kind):
    tag = "e%04d" % i
    lines = [
        'P("%s key", function() local t = {}; return t[%s].x end)' % (tag, expr),
        'P("%s call", function() return math.type(%s), (%s) end)' % (tag, expr, expr),
        'P("%s sub-n0", function() local y = -0.0; return y - (%s) end)' % (tag, expr),
        'P("%s sub-5", function() local y = 5; return y - (%s) end)' % (tag, expr),
    ]
    if kind == "float":
        lines.append('P("%s next", function() return next({10, 20}, (%s)) end)' % (tag, expr))
    return "\n".join(lines)


def files():
    rng = random.Random(SEED)
    buckets = [[] for _ in range(ROWS)]
    for i in range(ROWS * PER_ROW):
        depth = 2 + (i % 3)
        expr, kind = make_expr(rng, depth, i)
        buckets[i % ROWS].append(statement(i, expr, kind))
    for n, body in enumerate(buckets):
        name = "fold_%d.lua" % n
        yield name, HEADER % name + "\n".join(body) + "\n"
    # A clean-control row for the exact limit: unlike the broad randomized
    # rows, every expression here has the same otherwise-supported shape.
    # Distinct neutral nestings keep it a useful compiler workload.
    body = []
    for i in range(PER_ROW):
        e = "((((-1) ^ (-1)) << (cmin + c53)) + (%d - %d))" % (i, i)
        body.append(statement(10000 + i, e, "int"))
    name = "fold_limit.lua"
    yield name, HEADER % name + "\n".join(body) + "\n"


def main():
    if sys.argv[1:] == ["--list"]:
        for name, _ in files(): print(name)
        return 0
    if len(sys.argv) != 2:
        print("usage: tools/foldsweep.py OUTDIR | --list", file=sys.stderr)
        return 2
    os.makedirs(sys.argv[1], exist_ok=True)
    for name, text in files():
        with open(os.path.join(sys.argv[1], name), "w") as f: f.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
