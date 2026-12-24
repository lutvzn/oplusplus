-- Compiles the library code of the mode it runs in, for lua/ready.blood. See tests/ready.sh.
local jit = jit ~= nil
local text = io.open("lua/mode.blood"):read("*a")
local name, label = jit and "JIT_PRELUDE" or "PRELUDE", jit and "=[luajit]" or "=[lua51]"
local source = text:match("const " .. name .. ': str = r#"(.-)"#')
local code = string.dump(assert(loadstring(source, label)))
io.write("fn Vm.run_", name:lower(), "(mut vm: Vm) needs { Sys } fails { Throw } { vm.run_ready(b\"", (code:gsub(".", function(c)
  local b = c:byte()
  if b < 32 or b > 126 or c == '"' or c == "\\" or c == "$" then return ("\\x%02x"):format(b) end
end)), '", ', name, ', "', label, '")? }\n')
