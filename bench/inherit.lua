local A={} A.__index=A function A:get() return self.v end local B=setmetatable({},A) B.__index=B function B:inc() self.v=self.v+1 end local C=setmetatable({},B) C.__index=C
local o=setmetatable({v=0},C) local s=0 for i=1,5000000 do o:inc() s=s+o:get() end print(s)
