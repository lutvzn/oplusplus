local s=0 local function f(x) if x%1000==0 then error("x") end return x end
for i=1,1000000 do local ok,v=pcall(f,i) if ok then s=s+v end end print(s)
