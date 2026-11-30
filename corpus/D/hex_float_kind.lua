-- surface: hexadecimal float literals and tonumber results retain float kind, including exact integers and zero
print(0x1p0, math.type(0x1p0), tonumber("0x1p0"), tonumber("0x0p0"))
print(math.type(0x1.0), math.type(0x1p-2000), math.type(tonumber("0x1p0")))
