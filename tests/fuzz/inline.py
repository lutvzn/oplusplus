import random,sys
R=random.Random(int(sys.argv[1])); c=R.choice; r=R.random
V=["a","b","x","y","n"]
def n(): return c(V+V+["i","i","i"]+["1","2","3","0.5","1.5","-2","7","0","1e9","t[i]","t.k","u","u2","G"])
def e(k=0):
    q=r()
    if k>2 or q<.3: return n()
    if q<.62: return "(%s %s %s)"%(e(k+1),c("+ - * + - * / % // ".split()),e(k+1))
    if q<.66: return "(%s %s %s)"%(e(k+1),c(["%","//"]),c(["3","7","8","2.5","-3"]))
    if q<.68: return "-(%s)"%e(k+1)
    if q<.80: return c(["h1(%s, %s)","h2(%s, %s)","h3(%s, %s)","H4(%s, %s)"])%(e(k+1),e(k+1)) if r()<.85 else c(["h1(%s)","h2(%s, 1, 2)","h3(%s)","H4(%s)"])%e(k+1)
    if q<.86: return "math.%s(%s)"%(c("sin floor abs ceil sqrt exp cos floor abs type tointeger".split()),e(k+1))
    if q<.93: return "math.%s(%s)"%(c("max min max min fmod atan".split()),", ".join(e(k+1) for _ in range(c([2,2,2,3,4]))))
    if q<.96: return "(%s %s %s and %s or %s)"%(e(k+1),c(["<","<=","==","~=",">"]),e(k+1),n(),n())
    return c(["floor(%s)","fl(%s)","mabs(%s)"])%e(k+1)
def cond(): return "%s %s %s"%(e(1),c(["<","<=","==","~=",">",">="]),c([e(1),"0","5","1.5"]))
def st(d=0):
    q=r()
    if q<.55: return "%s = %s"%(c(V),e())
    if q<.62: return "t[%s] = %s"%(c(["i","i + 1","i % 3 + 1"]),c(["i",e(1)]))
    if q<.66: return "t.%s = %s"%(c(["k","sin","z"]),n())
    if q<.70: return "%s = %s"%(c(["u","u2","G"]),e(1))
    if q<.80 and d<2: return "if %s then %s end"%(cond(),st(d+1))
    if q<.84 and d<2: return "if %s then %s else %s end"%(cond(),st(d+1),st(d+1))
    if q<.88: return "local %s = %s"%(c(V),e())
    if q<.90: return "if %s then break end"%cond()
    if q<.92: return "if i == %d then return a, b, x, y, n end"%R.randint(1,90)
    if q<.935: return "if i == %d then goto cont end"%R.randint(1,90)
    if q<.95: return "if i == %d then math.%s = %s end"%(R.randint(30,90),c(["sin","abs","floor"]),c(["cos","math.ceil","function(v) return 1 end"]))
    if q<.957: return "if i == %d then %s = %s collectgarbage() end"%(R.randint(20,90),c(["h1","h2","h3","H4"]),c(["h1","h2","h3","H4","mkf()","math.max","z"]))
    if q<.96: return "f1(i)"
    if q<.97: return "if i == %d then x = z + i end"%R.randint(1,90)
    return c(["x, y = y, x","n = nil n = 1","a = tostring(a) a = tonumber(a) or 1"])
def loop(d=0):
    h=c(["for i = 1, %d do"%c([5,60,90]),"for i = 1, 90 do","for i = %d, 1, -1 do"%c([60,80]),"for i = 1.0, 20.0, 0.25 do","for i = 1, 90 do"])
    b=[st() for _ in range(R.randint(1,6))]
    if d==0 and r()<.25: b.insert(R.randint(0,len(b)),loop(1).replace("::cont::",""))
    if any(x.startswith("if i") and "goto cont" in x for x in b): b=["do"]+b+["end"]
    b="\n".join(b)
    if d: b=b.replace("goto cont","n = 2")
    return h+"\n"+b+("\n::cont::" if d==0 and "goto cont" in b else "")+"\nend"
def he(k=0):
    q=r()
    if k>2 or q<.35: return c(["p","q","p","q","1","2","0.5","3","1.5"])
    if q<.85: return "(%s %s %s)"%(he(k+1),c("+ - * + - * / % //".split()),he(k+1))
    if q<.9: return "-(%s)"%he(k+1)
    if q<.93: return "(%s %s %s and %s or %s)"%(he(k+1),c(["<","<=","==","~=",">"]),he(k+1),he(3),he(3))
    if q<.96: return c(["(p ~ q)","(p & 7)","(p | 1)","(q >> 1)","(p << 2)"])
    return c(["p.x","p[q]","(not p)","p[1]"])
def hb():
    q=r()
    if q<.45: return "return "+he()
    if q<.6: return "local w = %s return %s"%(he(),he().replace("p","w"))
    if q<.7: return "p = %s return %s"%(he(),he())
    if q<.85: return "if p < q then return %s end return %s"%(he(1),he(1))
    if q<.92: return "if p == %s then return %s else p = %s end return %s"%(c(["1","q","2.5"]),he(1),he(1),he(1))
    if q<.95: return "if p > 3 then return %s end"%he()
    return "local w if p <= 2 then w = %s else w = q end return w"%he(1)
o=["local sin0, cos, abs0, floor0 = math.sin, math.cos, math.abs, math.floor local floor, fl = math.floor, math.floor local mabs = math.abs G = 3 local u, u2 = 1, 2.5",
"local lines = 0 local function f(v) if type(v) == 'number' then if v ~= v then return 'nan' end return math.type(v) == 'float' and ('%.14g'):format(v) .. 'f' or tostring(v) end return tostring(v):match('^[%a%d]+') end",
"local function out(...) lines = lines + 1 if lines > 3000 then return end local t = table.pack(...) for i = 1, t.n do t[i] = f(t[i]) end print(table.concat(t, ' ')) end",
"local z = setmetatable({}, {__add = function(p, q) %s return q end})"%c(["","math.sin = cos","math.abs = function(v) return 2 end","G = G + 1"]),
"" + "\n".join("%s = function(p, q) %s end"%(h,hb()) for h in ["local h1","local h2","local h3","H4"]) + "\nlocal function mkf() return load('return function(p, q) %s end')() end local f1 f1 = function(i)"%hb() + " %s end"%c(["","if i == 50 then math.floor = math.ceil end","u = u + 1"])]
for k in range(R.randint(1,3)):
    o+=["local function g%d(a, b) local x, y, n, t = %s, %s, %s, {1, 2.5, 3}"%(k,c(["0","0.0","a","1.5"]),c(["1","b","2.5"]),c(["0","0","1.0"])),"t.k = %s"%c(["1","2.5"]),loop(),"return a, b, x, y, n, t.k, t[2], t[5] end"]
    for q in range(R.randint(2,4)): o+=["out(%d, pcall(g%d, %s, %s))"%(k,k,c(["1","2.5","-3","0","7"]),c(["1","0.5","4","'5'"])), "math.sin, math.abs, math.floor = sin0, abs0, floor0"]
    o+=["out(u, u2, G) G = 3"]
print("\n".join(o))
