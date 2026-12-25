local V={} V.__index=V V.__add=function(a,b) return setmetatable({x=a.x+b.x},V) end V.__eq=function(a,b) return a.x==b.x end V.__lt=function(a,b) return a.x<b.x end V.__call=function(s,n) return s.x+n end
-- The objects are kept for a while, so that they have to be made.
local a,z,keep=setmetatable({x=0},V),setmetatable({x=1},V),{} local c=0 for i=1,700000 do a.x=i%1000 local b=a+z keep[i%64+1]=b if b<a then c=c+1 end if b==a then c=c+1 end c=c+b(1) end print(c,#keep)
