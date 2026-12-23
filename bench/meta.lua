local V={} V.__index=V V.__add=function(a,b) return setmetatable({x=a.x+b.x},V) end V.__eq=function(a,b) return a.x==b.x end V.__lt=function(a,b) return a.x<b.x end V.__call=function(s,n) return s.x+n end
local a=setmetatable({x=1},V) local c=0 for i=1,700000 do local b=a+a if b<a then c=c+1 end if b==a then c=c+1 end c=c+b(1) end print(c)
