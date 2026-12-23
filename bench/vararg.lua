local function sum(...) local s=0 for i=1,select('#',...) do s=s+(select(i,...)) end return s end local function pk(...) local t={...} return #t end
local c=0 for i=1,400000 do c=c+sum(i,2,3,4)+pk(1,2,i) end print(c)
