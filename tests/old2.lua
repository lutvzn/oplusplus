-- The same, where LuaJIT is not like Lua 5.1.
do goto a; ::a:: do goto a; print "no" ::a:: end goto b; do ::b:: ::c:: end ::b:: end
print(loadstring("::a:: ::a::")) print(type(loadstring("do ::a:: end ::a:: do ::a:: end goto a")))
print(string.format("%.3F %F %5.1F|", 1.5, 1/0, 2.25)) print(tostring(setmetatable({}, { __tostring = function() return {} end })) ~= nil)
local mt, what = {}
local function mm() local d = debug.getinfo(1) what = d.namewhat .. ":" .. d.name end
for _, k in ipairs { "__index", "__add", "__concat", "__eq", "__lt" } do mt[k] = mm end
local t, u = setmetatable({}, mt), setmetatable({}, mt)
local x = t.x print(what) x = t + t print(what) x = t .. t print(what) x = t == u print(what) x = t < u print(what)
local function e() error("e") end local function v() return e() end local function w() v() end print((select(2, xpcall(w, debug.traceback)):gsub("\n[^\n]*$", "")))
print((debug.traceback("x"):gsub("\n[^\n]*$", ""))) print(select(2, xpcall(function() module() end, debug.traceback)):match("[^\n]*\n[^\n]*\n[^\n]*"))
