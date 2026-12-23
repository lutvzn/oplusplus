local n=120 local function mk() local m={} for i=1,n do local r={} for j=1,n do r[j]=(i-j)*(i+j-2)/n end m[i]=r end return m end
local a,b=mk(),mk() local s=0 for _=1,4 do local c={} for i=1,n do local ci,ai={},a[i] for j=1,n do local x=0 for k=1,n do x=x+ai[k]*b[k][j] end ci[j]=x end c[i]=ci end s=s+c[10][10] end print(s)
