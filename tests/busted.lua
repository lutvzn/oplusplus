-- Runs one busted spec file without C modules: lua tests/busted.lua SPEC, with luassert and say in LUA_PATH.
-- lfs.lua has to be loaded first.
-- Results go to stdout, one line for each test; error messages go to stderr.
local luassert = require("luassert")
assert, spy, stub, mock, match = luassert, require("luassert.spy"), require("luassert.stub"), require("luassert.mock"), require("luassert.match")
package.preload.busted = function() return _G end
package.preload.luacov = function() return {} end
lfs = require("lfs")

-- Blocks are collected first, as hooks may come after the tests they are for.
local block = { name = "", hooks = {} }
local cleanups
function describe(name, body)
  local b = { name = block.name .. name .. " ", hooks = {}, up = block }
  block[#block + 1] = b
  local up = block; block = b
  local ok, e = xpcall(body, debug.traceback)
  block = up
  if not ok then b[#b + 1] = { name = b.name .. "(block)", test = function() error(e, 0) end } end
end
context, insulate, expose = describe, describe, describe
function it(name, test) block[#block + 1] = { name = block.name .. name, test = test } end
test, spec = it, it
function pending() end
function finally(f) cleanups[#cleanups + 1] = f end
for name, kind in pairs { before_each = "before", after_each = "after", setup = "first", lazy_setup = "first", strict_setup = "first",
  teardown = "last", lazy_teardown = "last", strict_teardown = "last" } do
  _G[name] = function(f) local h = block.hooks; h[kind] = h[kind] or {}; table.insert(h[kind], f) end
end

local function each(b, kind) for _, f in ipairs(b.hooks[kind] or {}) do f() end end
local function before(b) if b.up then before(b.up) end; each(b, "before") end
local function after(b) each(b, "after"); if b.up then after(b.up) end end
local function show(e) return type(e) == "table" and tostring(e.message or e) or debug.traceback(tostring(e), 2) end
local print, stderr = print, io.stderr
local function try(name, f)
  local ok, e = xpcall(f, show)
  if not ok then stderr:write(name, ": ", e, "\n") end
  return ok
end
local function go(b)
  local ready = try(b.name .. "setup", function() each(b, "first") end)
  for _, t in ipairs(b) do
    if t.hooks then go(t) else
      local state = luassert:snapshot(); cleanups = {}
      local ok = ready and try(t.name, function() before(b); if t.test then t.test() end end)
      for _, f in ipairs(cleanups) do ok = try(t.name, f) and ok end
      ok = try(t.name, function() after(b) end) and ok
      state:revert()
      print((ok and "ok " or "FAIL ") .. t.name:gsub("%s+", " "))
    end
  end
  try(b.name .. "teardown", function() each(b, "last") end)
end
local file = arg[1]
arg = { [0] = file, [-1] = arg[-1] }
local ok, e = xpcall(function() assert(loadfile(file))() end, debug.traceback)
if not ok then stderr:write(file, ": ", e, "\n"); print("FAIL " .. file) end
go(block)
