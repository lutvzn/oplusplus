-- Several functions, some of which fail, and the results are kept for a while.
local fs={function(x) return x end,function(x) if x%100==0 then error("x") end return x*2 end,function(x) return x,{x} end,function(x) if x%1000==0 then error({x}) end return -x end}
local s,n,keep=0,0,{} for i=1,1000000 do local ok,v,t=pcall(fs[i*i%7%4+1],i) if ok then s=s+v keep[i%64+1]=t else n=n+1 keep[i%64+1]=v end end print(s,n)
