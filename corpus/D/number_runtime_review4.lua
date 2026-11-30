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
-- the sign of NaN is unspecified (GAPS.md): the NaN rendering is printed without it
print((string.format("%G %E", 1/0, 0/0):gsub("[+-]NAN", "NAN")))
-- a NaN prints as its test, since its sign is unspecified (GAPS.md)
local function nn(x) if x ~= x then return "nan" end return x end
print(math.fmod(-0.0, 1), nn(math.fmod(math.huge, math.huge)), nn(math.fmod(-math.huge, math.huge)), nn(math.fmod(math.huge, -math.huge)), nn(math.fmod(-math.huge, -math.huge)))
print(string.unpack("i7", string.pack("i7", -(1<<54)-3)))
-- the exact unpack limit is unspecified (LEDGER.md): a count below any cap in 999000..999999
print(pcall(table.unpack, {}, 1, 999000) == true)
