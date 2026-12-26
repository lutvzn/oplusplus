local N=11 local c=0 local function ok(a,n,x) for i=1,n-1 do if a[i]==x or a[i]-i==x-n or a[i]+i==x+n then return false end end return true end
local function add(a,n) if n>N then c=c+1 else for x=1,N do if ok(a,n,x) then a[n]=x add(a,n+1) end end end end add({},1) print(c)
