# Loops that call small methods and functions which change things, fail, or get replaced on the way.
import random,sys
R=random.Random(int(sys.argv[1])); c=R.choice; r=R.random
F=["x","y","n"]; M=["m1","m2","m3","m4"]; FN=["f1","f2","f3"]
def v(k=0):
    q=r()
    if k>1 or q<.3: return c(["p","p","self.x","self.y","self.n","1","2","0.5","U","G"])
    if q<.7: return "(%s %s %s)"%(v(k+1),c("+ - * + - //".split()),v(k+1))
    if q<.76: return "#self.t"
    if q<.80: return "math.%s(%s)"%(c(["abs","floor","max"]),v(k+1))
    if q<.84: return "(self.t[1] or 0)"
    if q<.88: return "(%s and %s or %s)"%(c(["p == 3","self.x < 9","self.t"]),v(2),v(2))
    return "p"
def call(names): 
    f=c(names)
    return "self:%s(%s)"%(f,v(1)) if f[0]=="m" else "%s(self, %s)"%(f,v(1))
def body(names):
    # `names`: what it may call, so that nothing calls itself.
    o=[]
    for _ in range(R.randint(0,3)):
        q=r()
        if q<.35: o.append("self.%s = %s"%(c(F),v()))
        elif q<.43: o.append("U = %s"%v())
        elif q<.48: o.append("G = %s"%v())
        elif q<.56: o.append("self.t[%s] = (%s) or 0"%(c(["1","2","#self.t + 1"]),v())) # no holes: # may then differ
        elif q<.62: o.append("if p == %d then %s end"%(R.randint(1,60),c(["error('stop')","assert(false, 'stop')","error({})","self = nil","p = nil","self.x = nil","collectgarbage()","trace()","p = 'z'","tweak(self)","coroutine.yield(p)","do return end"])))
        elif q<.70: o.append("p = %s"%v())
        elif q<.75: o.append("if %s < %s then return %s end"%(v(1),v(1),v(1)))
        elif q<.80: o.append("local w = {x = p, %s} p = w.x"%v(1))
        elif q<.84: o.append("table.insert(self.t, p)")
        elif names: o.append(c(["%s","p = %s","local w = %s self.n = w"])%call(names))
    q=r()
    if names and q<.35: o.append("return "+call(names))
    elif names and q<.42: o.append("return (%s)"%call(names))
    elif q<.75: o.append("return "+v())
    elif q<.80: o.append("return self")
    elif q<.84: o.append("return setmetatable({x = p, y = 1, n = 2, t = {}}, %s)"%c(["A","B"]))
    elif q<.87: o.append("return p, self.x")
    return " ".join(o)
o=["""local U, lines = 1, 0 G = 2
local function show(w) if type(w) == 'number' then return w ~= w and 'nan' or math.type(w) == 'float' and ('%%.10g'):format(w) .. 'f' or tostring(w) end return type(w) == 'string' and w or type(w) end
local function out(...) lines = lines + 1 if lines > 400 then return end local t = table.pack(...) for i = 1, t.n do t[i] = show(t[i]) end print(table.concat(t, ' ')) end
local function trace() out(debug.traceback('here')) for l = 1, 6 do local d = debug.getinfo(l, 'nSlt') if d then out(l, d.name, d.namewhat, d.currentline, d.istailcall and 'tail' or '', d.what) end end
  local i = 1 while true do local k, w = debug.getlocal(2, i) if not k then break end out(k, w) i = i + 1 end end
local function count(t) local n = 0 for k in pairs(t) do n = n + 1 end return n end
local A, B, C = {}, {}, {} A.__index = A B.__index = B setmetatable(B, A) C.__index = %s
local tweak"""%c(["C","function(t, k) return A[k] end","setmetatable({}, B)"])]
later=[]
for f in R.sample(FN,3)+R.sample(M,4):
    b=body(later)
    if f[0]=="f": o.append("%s function %s(self, p) %s end"%(c(["local",""]),f,b))
    else:
        o.append("function A:%s(p) %s end"%(f,b))
        if r()<.35: o.append("function B:%s(p) %s end"%(f,body(later)))
        if r()<.3: o.append("function C:%s(p) %s end"%(f,body(later)))
    later.append(f)
o.append("tweak = function(s) %s end"%c(["A.m1 = B.m2","A.m2 = function(s, p) return p end","setmetatable(s, B)","setmetatable(s, nil)","s.m1 = function() return 7 end","B.m3 = nil","A.__index = {}","f1 = function() return 5 end","rawset(B, 'm4', A.m1)","debug.setmetatable(s, C)"]))
def new(): return "setmetatable({x = %s, y = %s, n = 0, t = {1, 2}}, %s)"%(c("0 1 2.5".split()),c("1 3".split()),c("AABC"))
def use():
    q=r(); f=c(M+M+FN); a=c(["i","i","s","1","i * 0.5","i % 7"]); ob=c(["a","a","a","b","(i % 2 == 0 and a or b)","list[i % 3 + 1]"])
    k="%s:%s(%s)"%(ob,f,a) if f[0]=="m" else "%s(%s, %s)"%(f,ob,a)
    if q<.4: return "s = %s"%k
    if q<.6: return k
    if q<.7: return "local w = %s if type(w) == 'number' then s = w end"%k
    if q<.78: return "if i == %d then tweak(%s) end"%(R.randint(20,90),c("ab"))
    if q<.84: return "if i > %d then a = b end"%R.randint(30,90)
    if q<.88: return "a.%s = i"%c(F)
    if q<.92: return "s = type(s) == 'number' and s % 1000 or 0"
    return "local w = %s if type(w) == 'table' then a = w end"%k
o+=["local function run() local a, b, s = %s, %s, 0 local list = {a, b, %s}"%(new(),new(),new()),
 "for i = 1, %d do"%c([90,90,150]),"\n".join(use() for _ in range(R.randint(1,3))),"if i %% %d == 0 then out(i, s, a.x, a.y, a.n, U, G, #a.t) end"%c([1,10,30]),"end return s, a.x, b.x, count(a), count(b) end"]
o+=["for k = 1, 3 do out(k, xpcall(run, %s)) end"%c(["debug.traceback","function(m) trace() return m end"])]
o+=["local co = coroutine.wrap(function() return pcall(run) end) for k = 1, 9 do local ok, x, y, z = pcall(co) out(ok, x, y, z) if not ok then break end end","out(U, G, collectgarbage('count') > 0)"]
print("\n".join(o))
