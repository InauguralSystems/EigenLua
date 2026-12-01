-- surface: string.format zero, sign, and width flags on infinities and NaNs
print("[" .. string.format("%010f", math.huge) .. "]")
-- the sign of NaN is unspecified (GAPS.md): %+ always prints one, so it is masked, keeping the width
print((string.format("[%+010f][%+010G][% 05g]", math.huge, 0/0, -math.huge):gsub("[+-]NAN", "?NAN")))
