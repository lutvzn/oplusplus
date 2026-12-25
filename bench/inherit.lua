local A={} A.__index=A function A:get() return self.v end local B=setmetatable({},A) B.__index=B function B:inc() self.v=self.v+1 end local C=setmetatable({},B) C.__index=C
local D=setmetatable({},B) D.__index=D function D:get() return self.v*2 end
-- Many objects of three classes, in no simple order.
local os={} for i=1,100 do os[i]=setmetatable({v=i},({B,C,D})[i*i%7%3+1]) end
local s=0 for r=1,50000 do for i=1,#os do local o=os[i] o:inc() s=s+o:get() end end print(s)
