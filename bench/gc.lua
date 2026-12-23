local keep={} for i=1,200000 do keep[i]={i} end local s=0 for i=1,3000000 do local t={i,i+1} s=s+t[1] end print(s,#keep)
