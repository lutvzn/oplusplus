local function A(i,j) local ij=i+j-1 return 1.0/(ij*(ij-1)*0.5+i) end
local function Av(x,y,N) for i=1,N do local a=0 for j=1,N do a=a+x[j]*A(i,j) end y[i]=a end end
local N=300 local u,v={}, {} for i=1,N do u[i]=1 end for i=1,10 do Av(u,v,N) Av(v,u,N) end print(string.format("%.6f",u[1]/1e3))
