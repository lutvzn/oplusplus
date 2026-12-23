local t={} for i=1,300000 do t[#t+1]=tostring(i)..":"..(i*2) end local s=table.concat(t,",") print(#s) local n=0 for w in s:gmatch("%d+") do n=n+#w end print(n)
