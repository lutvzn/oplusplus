local s=0 for i=1,4000000 do s=s+math.sin(i)*math.abs(-i)+math.max(i,3)-math.floor(i/3)+i%7+i//3+(i~5) end print(string.format("%.0f",s))
