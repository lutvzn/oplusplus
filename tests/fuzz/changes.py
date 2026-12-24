# Loops whose variables, fields, objects and methods become something else on the way, mostly inside a branch.
import random,sys
R=random.Random(int(sys.argv[1])); c=R.choice; r=R.random
V=["a","b","x","y","n"]; O=["o","q"]; F=["v","w"]; M=["get","put","mix"]
def at(): return R.randint(2,95)
def num(): return c(["0","1","2","7","-3","0.5","2.0","-0.0","1e15","2^53","1/0","0/0","math.maxinteger","math.mininteger","i","i + 0.0","i / 2"])
def odd(): return c(["'5'"]*6+["setmetatable({}, N)"]*4+["'x'","nil","true","false","{}","o","print"]) # the last seven mostly end in an error
def leaf():
    return c(V+V+["i","i","u","t[i]","t[1]","t.k","l[i % 4 + 1]","%s.%s"%(c(O),c(F)),"%s.%s"%(c(O),c(F)),num()])
def e(k=0):
    q=r()
    if k>2 or q<.3: return leaf()
    if q<.66: return "(%s %s %s)"%(e(k+1),c("+ - * + - * + / + -".split()),e(k+1))
    if q<.68: return "(i %s %s)"%(c("& | ~ << >>".split()),c(["i","3","1"]))
    if q<.70: return "(%s %s %s)"%(e(k+1),c(["//","%"]),c(["3","7","2.5","-4","n"]))
    if q<.74: return "- %s"%leaf()
    if q<.80: return "math.%s(%s)"%(c("floor abs sin ceil abs floor".split()),e(k+1))
    if q<.84: return "math.%s(%s, %s)"%(c(["max","min"]),e(k+1),leaf())
    if q<.90: return "(%s and %s or %s)"%(cond(1),leaf(),leaf())
    if q<.96: return "%s:%s(%s)"%(c(O),c(M),leaf())
    return "%s(%s)"%(c(["f","g"]),leaf())
def cond(k=0):
    q=r()
    if q<.35: return "i %s %d"%(c(["==",">","<",">=","~="]),at())
    if q<.5: return "i %% %d == %d"%(R.randint(2,9),R.randint(0,2))
    if q<.62: return c(V+["o == q","not "+c(V),"%s.%s"%(c(O),c(F)),"x == %s"%c(["nil","false","0","y"])])
    return "%s %s %s"%(leaf(),c("< <= == ~= > >=".split()),leaf() if k else e(2))
def change(): # what makes a guess of the compiler wrong
    q=r()
    if q<.36: return "%s = %s"%(c(V),num())
    if q<.46: return "%s = %s"%(c(V),odd())
    if q<.54: return "%s.%s = %s"%(c(O),c(F),c([num(),num(),odd()]))
    if q<.60: return "t[%s] = %s"%(c(["i","1","i + 1","'k'"]),c([num(),odd()]))
    if q<.68: return c(["o = q","q = o","o, q = q, o","o = new(B)","q = new(A)","o = new(C)"])
    if q<.76: return "setmetatable(%s, %s)"%(c(O),c("ABC"))
    if q<.84: return "%s.%s = %s"%(c("ABB"),c(M),c(["function(s, p) return p end","function(s) s.v = 2.5 return s.w end","A.get","nil","B.mix"]))
    if q<.88: return "%s.%s = function() return %s end"%(c(O),c(M),num())
    if q<.92: return c(["f = g","g = f","f = function(p) return p end","g = math.abs","u = u + 0.5","u = 'u'"])
    if q<.95: return "rawset(%s, '%s', nil)"%(c(O),c(F))
    return c(["x, y = y, x","a, b, n = b, n, a","t = {4, 5.5, 6}","l = t","n = x","math.floor = math.ceil"])
def st(d=0):
    q=r()
    if q<.30: return "%s = %s"%(c(V),e())
    if q<.52: return "if %s then %s end"%(cond(),"\n".join(c([change,change,lambda:st(d+1)])() for _ in range(R.randint(1,2)))) if d<3 else change()
    if q<.62: return "if %s then %s else %s end"%(cond(),c([change,lambda:st(d+1)])(),st(d+1)) if d<3 else change()
    if q<.68: return "%s.%s = %s"%(c(O),c(F),e(1))
    if q<.72: return "t[%s] = %s"%(c(["i","i % 5","'k'"]),e(1))
    if q<.77: return "%s:%s(%s)"%(c(O),c(M),e(2))
    if q<.81: return "u = %s"%e(2)
    if q<.85: return "%s = type(%s) == 'number' and %s %% 1000 or 1"%((lambda v:(v,v,v))(c(V)))
    if q<.88: return "local %s = %s"%(c(V),e(1))
    if q<.90: return "if %s then break end"%("i == %d"%at())
    if q<.92 and d<2: return "for j = 1, %d do\n%s\n%s\nend"%(c([3,12,50]),st(d+1),c(["n = j","x = j + 0.5","y = %s"%leaf()]))
    if q<.94: return "h = function() return %s, %s end"%(c(V),c(V))
    if q<.96: return "x, y = h()"
    return change()
def plain(): # a small loop over a few numbers or objects: the compiler does most with these
    kind=r(); names=R.sample(V,R.randint(2,3)); x=lambda:c(names)
    k=lambda:c(["1","2","0.5","2.5","1.0","3.75","-1"])
    def val():
        q=r()
        if q<.25: return x()
        if q<.35: return k()
        if q<.5: return c(["i","i + 0.0","i - 1.0","i * 0.5"])
        return "%s %s %s"%(c([x(),x(),"i",k()]),c("+ - * + - /".split()),c([x(),x(),"i",k()]))
    def call(): return "%s:%s(%s)"%(c(O),c(M[:2]),c(["i",x()]))
    def one(d=0):
        q=r()
        if kind<.55:
            if q<.6: return "%s = %s"%(x(),val())
            if q<.63: return "f(%s)"%x()
        elif kind<.85:
            if q<.35: return "local s = %s"%call()
            if q<.6: return "%s = %s"%(x(),call())
            if q<.7: return "%s.%s = %s"%(c(O),c(F),val())
        elif q<.6: return "%s = %s"%(c([x(),"t[%s]"%c(["i","1"]),"t.k","u"]),c([val(),"t[i]","t.k","u",c(["o.v","q.w"])]))
        if d or q>.95: return "%s = %s"%(x(),c([val(),k(),"'5'","nil"]) if kind>.3 else k())
        when="i %s %d"%(c([">",">","==","<"]),c([at(),at(),200])) # 200: a branch that never runs
        if kind>=.55: return "if %s then %s end"%(when,c(["o = q","q = o","o = q","setmetatable(o, %s)"%c("AB"),"o.%s = nil"%c(F),"%s.%s = function(s, p) return p end"%(c("AB"),c(M[:2])),one(1)]))
        return "if %s then %s end"%(when,c([one(1),one(1)+" "+one(1),"f(i)","f(i)"]))+(" "+one(1) if r()<.2 else "")
    b="\n".join(one() for _ in range(R.randint(2,5)))
    if r()<.2: b+="\nif i % 10 == 0 then out(i, "+", ".join(names)+") end"
    return "for i = 1, %d do\n%s\nend"%(c([90,100,150]),b)
PLAIN=r()<.6
def loop():
    if PLAIN: return plain()
    head,tail=c([("for i = 1, 100 do","end")]*4+[("for i = 100, 1, -1 do","end"),("for i = 1.0, 100 do","end"),("for i = 1, 100, 3 do","end"),
        ("for i, z in ipairs(big) do","end"),("for i in pairs(big) do","end"),
        ("local i = 0 while i < 100 do i = i + 1","end"),("local i = 0 repeat i = i + 1","until i >= 100")])
    b=[st() for _ in range(R.randint(2,7))]
    b.insert(R.randint(0,len(b)),"if i %% %d == %d then out(i, %s) end"%(c([9,20,33]),c([0,1]),", ".join(R.sample(V+["o.v","o.w","q.v","u","t[1]","t.k"],5))))
    b.insert(R.randint(0,len(b)),"if i == %d then %s end"%(at(),change()))
    return head+"\n"+"\n".join(b)+"\n"+tail
def meth():
    return c(["return s.%s"%c(F),"s.v = p return s.w or 1","s.%s = s.%s + 1 return s"%(c(F),c(F)),"if p == %d then s.v = %s end return s.v"%(at(),num()),
      "return s.v + p","if p == %d then return %s end return p"%(at(),odd()),"local k = s.v s.v = s.w s.w = k return k or 0","return s:%s(p)"%"last","U = U + 1 return U"])
o=["""local U, lines, fl, u = 0, 0, math.floor, 1
local function show(v) if v ~= v then return 'nan' end if type(v) == 'number' then return math.type(v) == 'float' and ('%.14g'):format(v) .. 'f' or tostring(v) end return type(v) == 'string' and v:sub(1, 30) or type(v) == 'boolean' and tostring(v) or type(v) end
local function out(...) lines = lines + 1 if lines > 600 then return end local p = table.pack(...) for i = 1, p.n do p[i] = show(p[i]) end print(table.concat(p, ' ')) end
local big = {} for i = 1, 100 do big[i] = i end
local A, B, C, N = {}, {}, {}, {__add = function(p, q) return 3 end, __lt = function() return true end, __index = function() return 1.5 end}
A.__index = A B.__index = B setmetatable(B, A) C.__index = function(s, k) return A[k] end A.last = function(s, p) return p end
local function new(m) return setmetatable({v = 1, w = 2.5}, m) end"""]
if r()<.75: o.append("""do -- everything can be calculated with and compared, so that no error ends the loops
  local m = {__index = function(v, k) return k == 'last' and A.last or k == 'get' and function() return 4 end or k == 'put' and function(s, p) return p end or k == 'mix' and function() return 0.5 end or nil end,
    __newindex = function() end, __call = function(v, p) return p end, __unm = function() return -1 end, __lt = function(p, q) return type(p) < type(q) end, __le = function(p, q) return type(p) <= type(q) end}
  for k, w in pairs {add = 1, sub = 2, mul = 3, div = 4.5, mod = 5, idiv = 6, band = 7, bor = 8, bxor = 9, shl = 10, shr = 11} do m['__' .. k] = function() return w end end
  debug.setmetatable(nil, m) debug.setmetatable(true, m) debug.setmetatable(print, m) debug.setmetatable(1, {__index = m.__index, __newindex = m.__newindex, __call = m.__call})
  local sm = getmetatable('') for k, w in pairs(m) do sm[k] = w end
  for _, t in pairs {A, B, C, N} do for k, w in pairs(m) do if k ~= '__index' and k ~= '__newindex' then t[k] = w end end end
end""")
for m in M:
    o.append("function A.%s(s, p) %s end"%(m,meth()))
    if r()<.6: o.append("function B.%s(s, p) %s end"%(m,meth()))
saved="local AA, BB = {%s}, {%s}"%(", ".join("A.%s"%m for m in M),", ".join("rawget(B, '%s') or false"%m for m in M)); o.append(saved)
for k in range(2):
    o+=["local function run%d(a, b, x) local y, n, h = %s, %s, function() return 1, 2 end local o, q, t, l = new(%s), new(%s), {1, 2, 3.5, 4}, {1, 2, 3, 4}"%(k,c(["0","1.5","a"]),c(["0","1","b"]),c("ABC"),c("AB")),
        "local f, g = function(p) return %s end, function(p) return %s end"%(c(["p","p + 1","u","-p"]),c(["p * 2","p // 1","1.5","y"])),
        loop(),loop() if r()<.4 else "","return a, b, x, y, n, o.v, o.w, q.v, q.w, t[3], t[1], t.k, u end"]
    for _ in range(3):
        o+=["out(%d, pcall(run%d, %s, %s, %s))"%(k,k,c(["1","2.5","0","'3'"]),c(["1","0.5","7","nil"]),c(["1","-1.5","0"])),
            "u, math.floor = 1, fl A.get, A.put, A.mix = AA[1], AA[2], AA[3] B.get, B.put, B.mix = BB[1] or nil, BB[2] or nil, BB[3] or nil"]
o.append("out(U, u)")
print("\n".join(o))
