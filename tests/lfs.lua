-- The parts of LuaFileSystem that plain Lua can do with the shell. LUA_INIT loads this, so child processes have it too.
local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end
local function sh(cmd)
  -- The status is part of the output, as `close` does not return it in Lua 5.1.
  local p = io.popen(cmd .. " 2>/dev/null; echo \"|$?\""); local s, code = p:read("*a"):match("^(.*)|(%d+)\n$")
  p:close()
  return code == "0" and s or nil
end
local kinds = { ["regular file"] = "file", ["regular empty file"] = "file", ["symbolic link"] = "link" }
local function attributes(flags)
  return function(path, want)
    local s = sh("stat " .. flags .. "-c '%F|%s|%Y|%X|%Z|%a' " .. q(path))
    if not s then return nil, "cannot obtain information from file '" .. path .. "': No such file or directory", 2 end
    local kind, size, mod, acc, chg = s:match("(.-)|(%d+)|(%d+)|(%d+)|(%d+)|")
    local a = { mode = kinds[kind] or kind, size = tonumber(size), modification = tonumber(mod), access = tonumber(acc), change = tonumber(chg) }
    if type(want) == "string" then return a[want] end
    return a
  end
end
local function run(cmd) if sh(cmd) then return true end; return nil, cmd .. " failed" end
package.preload.lfs = function()
  return {
    _VERSION = "lfs.lua",
    attributes = attributes("-L "), symlinkattributes = attributes(""),
    currentdir = function() return (sh("pwd"):gsub("\n$", "")) end,
    dir = function(path)
      local s = sh("ls -a " .. q(path)); if not s then error("cannot open " .. path) end
      return s:gmatch("[^\n]+")
    end,
    mkdir = function(p) return run("mkdir " .. q(p)) end, rmdir = function(p) return run("rmdir " .. q(p)) end,
    touch = function(p) return run("touch " .. q(p)) end,
    link = function(a, b, soft) return run("ln " .. (soft and "-s " or "") .. q(a) .. " " .. q(b)) end,
    chdir = function() error("chdir needs a C module") end,
  }
end
