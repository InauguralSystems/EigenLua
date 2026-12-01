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

# These are deliberately not random.  They make the grammar's structural bar
# executable even if the seeded population happens not to draw one class.
SHAPE_WITNESSES = [
    ("((cmin + c53) << 1)", "int", "left-nonleaf/right-leaf"),
    ("(1 + ((cmax ~ cmin) & c53))", "int", "left-leaf/right-nonleaf"),
    ("((c1 + c52) + ((cmax ~ cmin) & c53))", "int", "unequal-nonleaf"),
    ("((c1 + c52) + (cmax ~ cmin))", "int", "balanced-binary"),
]

# One expression for every em_folded_key refusal.  statement() sends every
# witness through em_desc (a folded index key), em_floatargs (a call argument),
# and the x-k subtraction path.  Separate labels make this an auditable oracle,
# rather than an inference from the occurrence of an operator in random text.
REFUSAL_WITNESSES = [
    ("bitwise-conversion", "(cfh & c1)", "int"),
    ("division-zero", "(c1 / c0)", "float"),
    ("idiv-zero", "(c1 // c0)", "int"),
    ("modulo-zero", "(c1 % c0)", "int"),
    ("negative-base-power", "((-1) ^ cfh)", "float"),
    ("null-child", "((c1 / c0) + c1)", "float"),
    ("integer-outside-exact-range", "(c53 + c0)", "int"),
    ("binary-float-nan", "((cfbig * cfbig) - (cfbig * cfbig))", "float"),
    ("binary-float-positive-zero", "(cf0 + cf0)", "float"),
    ("binary-float-negative-zero", "(cfn0 + cfn0)", "float"),
    ("unary-float-zero", "(-(cf0))", "float"),
]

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
    # Draw the child depths separately.  Retain one depth-1 child so `depth`
    # remains the actual tree depth, not merely an upper bound.
    ad = rng.randrange(depth)
    bd = rng.randrange(depth)
    if max(ad, bd) != depth - 1:
        if rng.randrange(2) == 0:
            ad = depth - 1
        else:
            bd = depth - 1
    a, ak = make_expr(rng, ad, serial + 3)
    if op in UNARY:
        # Unary nodes alone determine their depth.
        if ad != depth - 1:
            a, ak = make_expr(rng, depth - 1, serial + 3)
        return "(%s(%s))" % (op, a), result_kind(op, ak)
    b, bk = make_expr(rng, bd, serial + 11)
    return "((%s) %s (%s))" % (a, op, b), result_kind(op, ak, bk)


def statement(i, expr, kind, label=None):
    tag = "e%04d" % i
    if label is not None:
        tag += " " + label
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
        if i < len(SHAPE_WITNESSES):
            expr, kind, label = SHAPE_WITNESSES[i]
            buckets[i % ROWS].append(statement(i, expr, kind, "shape:" + label))
            continue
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

    body = []
    for i, (label, expr, kind) in enumerate(REFUSAL_WITNESSES):
        body.append(statement(20000 + i, expr, kind, "refusal:" + label))
    name = "fold_refusals.lua"
    yield name, HEADER % name + "\n".join(body) + "\n"


def audit():
    shape_labels = {label for _, _, label in SHAPE_WITNESSES}
    required_shapes = {"left-nonleaf/right-leaf", "left-leaf/right-nonleaf",
                       "unequal-nonleaf", "balanced-binary"}
    if shape_labels != required_shapes:
        raise AssertionError("structural coverage is incomplete")
    refusal_labels = {label for label, _, _ in REFUSAL_WITNESSES}
    required_refusals = {
        "bitwise-conversion", "division-zero", "idiv-zero", "modulo-zero",
        "negative-base-power", "null-child", "integer-outside-exact-range",
        "binary-float-nan", "binary-float-positive-zero",
        "binary-float-negative-zero", "unary-float-zero",
    }
    if refusal_labels != required_refusals:
        raise AssertionError("refusal coverage is incomplete")
    consumers = ("key", "call", "sub-n0", "sub-5")
    for label, expr, kind in REFUSAL_WITNESSES:
        text = statement(0, expr, kind, "refusal:" + label)
        if not all(('refusal:%s %s"' % (label, consumer)) in text
                   for consumer in consumers):
            raise AssertionError("consumer coverage missing for " + label)
    print("PASS fold coverage: %d structural classes; %d refusals x %d consumers" %
          (len(required_shapes), len(required_refusals), len(consumers)))


def main():
    if sys.argv[1:] == ["--audit"]:
        audit()
        return 0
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
