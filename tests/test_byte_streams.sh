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
-- Also cover the zero-byte checks after the long-string identity test in strings.lua.
assert(string.format("\0%s\0", "\0\0\1") == "\0\0\0\1\0")
local ok, err = pcall(string.format, "%10s", "\0")
assert(not ok and err:find("contains zeros"))
assert(string.format("%p", "\0") ~= string.format("%p", "%00"))
local x = "\0\1\0023\5\0009"
assert(load(string.format("return %q", x))() == x)
assert(table.concat({'\0', '\0\1', '\0\1\2'}, '.\0.') == "\0.\0.\0\1.\0.\0\1\2")
LUA
bin/eigenlua "$work/bytes.lua" >"$work/out" 2>"$work/err"
printf 'first\nlast\n' >"$work/out.want"
printf 'a\000b\nEIGENLUA-ASSERTS:9\n' >"$work/err.want"
cmp "$work/out.want" "$work/out"
cmp "$work/err.want" "$work/err"
bin/eigenlua "$work/bytes.lua" >"$work/log" 2>&1
printf 'first\na\000b\nlast\nEIGENLUA-ASSERTS:9\n' >"$work/log.want"
cmp "$work/log.want" "$work/log"
echo 'PASS byte strings and stderr'
