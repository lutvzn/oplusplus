local t={} for i=1,1000 do t["k"..i]=i end local a={} for i=1,1000 do a[i]=i end
local s=0 for _=1,1500 do for k,v in pairs(t) do s=s+v end for i,v in ipairs(a) do s=s+v end for k,v in next,a do s=s+k end end print(s)
