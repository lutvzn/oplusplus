-- C calling Lua, and calls of C functions that Windows has too. tests/callbacks.txt has what LuaJIT prints for this.
local ffi = require "ffi"
ffi.cdef [[ void qsort(void *base, size_t n, size_t size, int (*cmp)(const void *, const void *));
int sprintf(char *buf, const char *fmt, ...); void *malloc(size_t); void free(void *); double ldexp(double, int); int abs(int);
typedef struct { int x, y; } pt; typedef struct { double a[3]; } big; typedef double (*fd)(double, int, float, long long, double, int, float); ]]
local a = ffi.new("int[8]", { 5, 3, 9, 1, 7, 2, 8, 4 })
local calls = 0
local cmp = ffi.cast("int (*)(const void *, const void *)", function(x, y) calls = calls + 1 return ffi.cast("const int *", x)[0] - ffi.cast("const int *", y)[0] end)
ffi.C.qsort(a, 8, 4, cmp) local t = {} for i = 0, 7 do t[#t + 1] = a[i] end print(table.concat(t, ","), calls > 7)
for r = 1, 2000 do for i = 0, 7 do a[i] = (i * 5 + r) % 8 end ffi.C.qsort(a, 8, 4, cmp) for i = 0, 7 do assert(a[i] == i) end end
print(pcall(function() ffi.C.qsort(a, 8, 4, function() error("inside", 0) end) end))
local f = ffi.cast("fd", function(a, b, c, d, e, g, h) return a + b * 10 + c * 100 + tonumber(d) * 1000 + e * 1e4 + g * 1e5 + h * 1e6 end) print(f(1, 2, 3, 4, 5, 6, 7), f(.5, -1, 0, 0, 0, 0, 0))
local co = coroutine.wrap(function() for i = 1, 3 do ffi.C.qsort(a, 8, 4, cmp) coroutine.yield(a[i]) end end) print(co(), co(), co())
local buf = ffi.new("char[100]") ffi.C.sprintf(buf, "%d %s %.2f %g %d %g", ffi.new("int", 5), "str", 1.5, 2.25, ffi.new("int", 65), 1e5) print(ffi.string(buf))
local s = 0 for i = 1, 1e6 do s = s + ffi.C.abs(-i) + ffi.C.ldexp(i, 1) end print(s)
local P = ffi.metatype("pt", { __add = function(a, b) return ffi.new("pt", a.x + b.x, a.y + b.y) end, __index = { len = function(p) return p.x * p.x + p.y * p.y end } })
local p = P(1, 2) for i = 1, 1000 do p = p + P(1, 1) end print(p.x, p.y, p:len())
