-- Many texts, and the results are kept for a while, so that they have to be made.
local texts,keep,c={},{},0 for i=1,50 do texts[i]=("hello world "..i.." "):rep(80) end
for i=1,1500 do local s=texts[i%50+1] for j=1,#s,3 do local b=s:byte(j) if b==111 then c=c+1 end end local t=s:sub(i%50+1,60) keep[i%64+1]=t c=c+#t end print(c)
for i=1,20000 do local t=texts[i%50+1]:sub(i%400+1):upper():lower() keep[i%64+1]=t c=c+#t end print(c,#keep)
