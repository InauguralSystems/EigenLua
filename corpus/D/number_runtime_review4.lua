-- surface: unsigned numeric-for counts, hex-float conversion, format, fmod, pack, and unpack limits
local function loop(a, b, c)
  local out = {}
  for i = a, b, c do
    out[#out + 1] = i
    if #out == 5 then break end
  end
  print(table.concat(out, ","))
end
loop(0, math.huge, 1)
loop(1, -math.huge, -1)
loop(math.mininteger, math.maxinteger, 1)
loop(math.mininteger, 0, 1)
loop(-1, math.huge, 1)
print(tonumber("-0x1.8p0"))
print(string.format("%G %E", 1/0, 0/0))
print(math.fmod(-0.0, 1), math.fmod(math.huge, math.huge), math.fmod(-math.huge, math.huge), math.fmod(math.huge, -math.huge), math.fmod(-math.huge, -math.huge))
print(string.unpack("i7", string.pack("i7", -(1<<54)-3)))
print(pcall(table.unpack, {}, 1, 999987))
