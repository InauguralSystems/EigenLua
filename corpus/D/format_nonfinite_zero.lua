-- surface: string.format zero, sign, and width flags on infinities and NaNs
print("[" .. string.format("%010f", math.huge) .. "]")
print(string.format("[%+010f][%+010G][% 05g]", math.huge, 0/0, -math.huge))
