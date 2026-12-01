-- surface: numeric-for subtype selection for float and numeric-string controls
for i = 1, 2, 1.0 do print(math.type(i)) end
for i = 1, 2.0, 1 do print(math.type(i)) end
for i = "1", "2" do print(i, math.type(i)) end
