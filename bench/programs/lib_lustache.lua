local l = require "lustache"
local v = { title = "List & more", items = {} } for i = 1, 200 do v.items[i] = { name = "item <" .. i .. ">", price = i, sale = i % 3 == 0 } end
local n = 0 for r = 1, 40 do n = n + #l:render("<h1>{{title}}</h1>{{#items}}<li>{{name}}: {{price}}{{#sale}} SALE{{/sale}}{{^sale}} -{{/sale}}</li>{{/items}}", v) end print(n)
