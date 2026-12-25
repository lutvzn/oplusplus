-- Short-lived tables next to many that stay. The last few are kept, so that they have to be made.
local keep,last={},{} for i=1,200000 do keep[i]={i} end for i=1,64 do last[i]={0,0} end
local s=0 for i=1,3000000 do local t={i,i+1} last[i%64+1]=t s=s+last[i%7+1][1] end print(s,#keep)
