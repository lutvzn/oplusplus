-- Two large tables whose values change.
local t={} for i=1,1000 do t["k"..i]=i end local a={} for i=1,1000 do a[i]=i end
local s=0 for r=1,1500 do for k,v in pairs(t) do s=s+v t[k]=v%1000+1 end for i,v in ipairs(a) do s=s+v a[i]=v%1000+1 end for k,v in next,a do s=s+k*v end end print(s)
-- Many small ones, with keys and values of several types.
local ts={} for n=1,100 do local t={} for i=1,n%10*3 do t[i]=i end for i=1,n%7*4 do t["k"..i*n%50]=i%3==0 and "v"..i or i end if n%5==0 then t[true]=1 t.k1=nil end ts[n]=t end
local s,c=0,0 for _=1,1500 do for i=1,#ts do for k,v in pairs(ts[i]) do if type(v)=="number" then s=s+v else c=c+#v end end for j,v in ipairs(ts[i]) do s=s+j end end end print(s,c)
