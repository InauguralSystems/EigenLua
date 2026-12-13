#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat >"$work/bytes.lua" <<'LUA'
print("first")
io.stderr:write("a\0", "b\n")
print("last")
local f = assert(load("return 'x\0y'"))
assert(f() == "x\0y")
assert(string.unpack("z", "zz\0", 2) == "z")
assert(not pcall(string.pack, "z", "a\0b"))
LUA
bin/eigenlua "$work/bytes.lua" >"$work/out" 2>"$work/err"
printf 'first\nlast\n' >"$work/out.want"
printf 'a\000b\nEIGENLUA-ASSERTS:4\n' >"$work/err.want"
cmp "$work/out.want" "$work/out"
cmp "$work/err.want" "$work/err"
bin/eigenlua "$work/bytes.lua" >"$work/log" 2>&1
printf 'first\na\000b\nlast\nEIGENLUA-ASSERTS:4\n' >"$work/log.want"
cmp "$work/log.want" "$work/log"
echo 'PASS byte strings and stderr'
