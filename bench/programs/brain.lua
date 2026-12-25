local src = "++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++."
local jump, st, code = {}, {}, {} for i = 1, #src do code[i] = src:sub(i, i) if code[i] == "[" then st[#st + 1] = i elseif code[i] == "]" then local o = table.remove(st) jump[o] = i jump[i] = o end end
local last for r = 1, 3000 do local m, p, i, out = {}, 1, 1, {}
  while i <= #code do local c = code[i]
    if c == ">" then p = p + 1 elseif c == "<" then p = p - 1 elseif c == "+" then m[p] = ((m[p] or 0) + 1) % 256 elseif c == "-" then m[p] = ((m[p] or 0) - 1) % 256
    elseif c == "." then out[#out + 1] = string.char(m[p]) elseif c == "[" then if (m[p] or 0) == 0 then i = jump[i] end elseif (m[p] or 0) ~= 0 then i = jump[i] end i = i + 1 end
  last = table.concat(out) end io.write(last)
