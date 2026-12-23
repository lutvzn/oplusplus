import random,sys
R=random.Random(int(sys.argv[1])); r=R.random; c=R.choice
# Random but always-terminating programs; every statement may fail, so functions run under pcall.
KEYS=["x","y","zz","n"]; 
class G:
    def __init__(s): s.v=["a","b"]; s.d=0; s.n=0; s.fs=[]
    def lit(s): return c(["0","1","-1","2","3","7","1.5","-0.5","2.0","0.0","1e300","100","255","65536","2^53","math.maxinteger","math.mininteger","'s'","'10'","nil","true","false","0/0","1/0","-1/0","{}","{1,2,3}","{x=1,y=2.5}"]) if r()<.75 else str(R.randint(-300,300))
    def var(s): return c(s.v)
    def e(s,k=0):
        if k>3 or r()<.25: return s.var() if r()<.7 else s.lit()
        q=r()
        if q<.42: return "(%s %s %s)"%(s.e(k+1),c("+ - * + - * / // % & | ~ << >> ^".split()),s.e(k+1))
        if q<.44: return "(M %s %s)"%(c(["==","~="]),c([s.e(k+1),"id(true)","id(false)"]))
        if q<.52: return "(%s %s %s)"%(s.e(k+1),c("== ~= < <= > >=".split()),s.e(k+1))
        if q<.60: return "(%s %s %s)"%(s.e(k+1),c(["and","or"]),s.e(k+1))
        if q<.66: return "%s(%s)"%(c(["-","not ","~","len","len"]),s.e(k+1))
        if q<.74: return "T.%s"%c(KEYS)
        if q<.80: return "T[%s]"%s.e(k+1)
        if q<.84: return "O:%s(%s)"%(c(["get","set","add"]),s.e(k+1))
        if q<.88: return "O.%s"%c(KEYS)
        if q<.905: return "math.%s(%s)"%(c(["sqrt","floor","ceil","abs"]),s.e(k+1))
        if q<.915: return "math.%s(%s, %s)"%(c(["max","min"]),s.e(k+1),s.e(k+1))
        if q<.920: return "(tostring(%s)):byte(%s)"%(s.e(k+2),s.e(k+2))
        if q<.925: return "(select(%s, ...))"%c(["'#'","1","2","3",s.e(k+1)])
        if q<.930: return "(select(2, pcall(%s, %s)))"%(c(s.fs+["id","math.sqrt"]),s.e(k+1))
        if q<.934: return "table.remove(L)"
        if q<.94: return "id(%s)"%s.e(k+1)
        if s.fs: return "%s(%s)"%(c(s.fs),", ".join(s.e(k+1) for _ in range(R.randint(0,4))))
        return "{%s}"%", ".join(s.e(k+2) for _ in range(R.randint(0,4)))
    def new(s): s.n+=1; return "v%d"%s.n
    def block(s,ind,k):
        sv=list(s.v); out=[]
        for _ in range(R.randint(1,5)): out+=s.st(ind,k)
        s.v=sv; return out
    def st(s,I,k):
        q=r(); p="  "*I
        if q<.25: e=s.e(); v=s.new(); s.v.append(v); return [p+"local %s = %s"%(v,e)]
        if q<.45: return [p+"%s = %s"%(s.var(),s.e())]
        if q<.52: return [p+"T.%s = %s"%(c(KEYS),s.e())]
        if q<.58: return [p+"T[%s] = %s"%(s.e(1),s.e(1))]
        if q<.61: return [p+"O.%s = %s"%(c(KEYS),s.e())]
        if r()<.08: return [p+c(["table.insert(L, %s)"%s.e(1),"out(...)","local t_ = {...} out(#t_ >= 0, t_[1])","do local x_, y_ = ... out(x_, y_) end","out(select('#', ...))","out(pcall(id, %s, %s))"%(s.e(1),s.e(1)),"M = setmetatable({v = %s}, MT)"%s.e(1),"out(M + %s, M == O, M < %s, M[%s])"%(s.e(1),s.e(1),s.e(1)),"M.%s = %s"%(c(KEYS),s.e(1)),"out((M .. 'q'), -M, #M)","out(M(%s))"%s.e(1)])]
        if k>2: return [p+"out(%s)"%s.e()]
        if q<.70: return [p+"if %s then"%s.e()]+s.block(I+1,k+1)+([p+"else"]+s.block(I+1,k+1) if r()<.5 else [])+[p+"end"]
        if q<.84:
            v=s.new(); a,b,t=c([("1",str(R.randint(1,9)),"1"),(str(R.randint(1,9)),"1","-1"),("1",str(R.randint(1,30)),str(R.randint(1,5))),("1.0",str(R.randint(1,6)),"0.5"),(s.var(),s.var(),c(["1","2","-3","0.25"])),("math.maxinteger-2","math.maxinteger","1"),("math.mininteger+2","math.mininteger","-1")])
            g="g%d"%s.n
            h=[p+"local %s = 0 for %s = %s, %s, %s do %s = %s + 1 if %s > 12 then break end"%(g,v,a,b,t,g,g,g)]
            s.v.append(v); s.ro=v; body=s.block(I+1,k+1); s.v.remove(v)
            import re
            body=[re.sub(r"^(\s*)%s = "%v,r"\1_ = ",x) for x in body]
            return h+body+[p+"end"]
        if q<.89: return [p+(c(["do local x_ = {} for k_, v_ in pairs(T) do x_[#x_ + 1] = s_(k_) .. s_(v_) end table.sort(x_) out(table.concat(x_, ',')) end","for k_, v_ in ipairs(T) do out(k_, v_) VV = v_ end"]).replace("VV",s.var()))]
        if q<.94:
            v=s.new(); u=s.var(); s.v.append(v)
            return [p+"local %s = 0 local function f_%s(p) %s = %s + 1 %s = p return %s end f_%s(%s) f_%s(%s)"%(v,v,v,v,u,v,v,s.e(1),v,s.e(1))]
        return [p+"out(%s, %s)"%(s.e(),s.e())]
g=G(); L=['''local log, cnt = {}, 0
local function s_(v) local t = math.type(v) or type(v) if t == "float" then return v ~= v and "nan" or string.format("%a", v) elseif t == "table" or t == "function" then return t end return tostring(v) end
local function out(...) cnt = cnt + 1 if cnt < 3000 then for i = 1, select("#", ...) do log[#log + 1] = s_((select(i, ...))) end end end
local function len(t) local n = #t if type(t) == 'table' then return (n == 0 or t[n] ~= nil) and t[n + 1] == nil end return n end
local function id(...) return ... end
local T, O, L, M
local MT = {} MT.__index = function(t, k) return k end MT.__add = function(a, b) return 1, 2 end MT.__eq = function() return cnt % 2 == 0 end
MT.__lt = function(a, b) return cnt % 3 == 0 end MT.__unm = function() end MT.__len = function() return "len" end MT.__concat = function() return 5 end
MT.__call = function(self, a, ...) return a, ... end MT.__newindex = function(t, k, v) rawset(t, k, v) cnt = cnt + 1 end
local C = {} C.__index = C function C:get(k) return self.x end function C:set(v) self.y = v return self end function C:add(v) return self.x + v end
local depth = 0
local _''']
for i in range(R.randint(1,4)):
    g.v=["a","b","c"]; n="f%d"%i
    L.append("local %s = function(a, b, c, ...)"%n); L.append("  depth = depth + 1 if depth > 20 then depth = depth - 1 return 1 end")
    for _ in range(R.randint(2,8)): L+=g.st(1,0)
    L.append("  depth = depth - 1"); L.append("  "+c(["return %s"%g.e(),"return %s, %s"%(g.e(),g.e()),"return %s(%s)"%("id",g.e()),"return M(%s)"%g.e(),""])); L.append("end"); g.fs.append(n)
for i in range(R.randint(1,3)):
    f=c(g.fs); args=", ".join(g.lit() for _ in range(R.randint(0,6)))
    L.append('''T, O = {5, 6, 7, x = 3, y = 2.5}, setmetatable({x = 4}, C) L, M = {1, 2.5, 'z'}, setmetatable({v = 1}, MT) for i = 1, 45 do _ = M == O end
for i = 1, %d do depth = 0 local r = table.pack(pcall(%s, %s)) out(r[1], r[2], r[3]) if type(T) == "table" then out(T.x, T.y, T[1], T[4], len(T)) end out(O.x, O.y) end'''%(c([3,60,90]),f,args or "i"))
L.append('print(table.concat(log, " "))'); print("\n".join(L))
