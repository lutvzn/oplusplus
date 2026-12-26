# Checks of the C implementation's insides that O++ does not share, removed before a run.
# Equal long strings are one object here, so `%p` shows one address for them.
s/^  assert(sd == s1 and getadd(sd) ~= a1)$//
s/^    assert(topointer(s1) ~= topointer(s2))$//
s/^  assert(r == s and string.format("%p", s) ~= string.format("%p", r))$//
# Hooks are not kept in a registry table.
s/^assert(getmetatable(debug.getregistry()._HOOKKEY).__mode == 'k')$//
# main.lua: needs the C interpreter's readline build.
s/^if release >= "5.5.1" then$/if false then/
# main.lua: loads a module written in C.
/^RUN("env LUA_CPATH='.\/libs\/?.so' lua -l lib2-v2/,/^checkout/d
# The number of a script in the background is read before what it prints, but came after it at times, in C Lua too.
s/'%s -e "%s" & echo \$!'/[[sh -c 'echo $$; exec %s -e "$0"' "%s" \&]]/
