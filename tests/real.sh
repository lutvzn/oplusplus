#!/bin/bash
# Real Lua projects: tests/real.sh LUA OPP..., with a reference lua and one or more builds of O++ (absolute paths).
# Runs the projects' own tests with each and compares the results, test by test. Needs git, and the network the first time.
# The number is how many tests the reference has to pass: a check that the tests still run at all.
projects='
penlight     lunarmodules/Penlight   edd8e20557d220dcd6b6fe18d2529150a010073b  820 lua/?.lua;lua/?/init.lua
luacheck     lunarmodules/luacheck   2f764bdcabe8b7c19deadf0e9bb2adc19df1a4c5  445 src/?.lua;src/?/init.lua
luassert     lunarmodules/luassert   a1c4902b0528d90f04214e2f334a01c2fb747bce  200 src/?.lua
say          lunarmodules/say        06484f676e170e822a4b3ff936f8ab15b7541178  8 src/?.lua;src/?/init.lua
tl           teal-language/tl        28b9e8148adf3aaec029c753c96034adcfd86c6b  1860 ?.lua;?/init.lua
argparse     luarocks/argparse       a5ab54f8161f9f508b058411f64c2c72d974733b  190 src/?.lua
moses        Yonaba/Moses            6fe8d76d50a22d85fe064aaa80390b72381befed  365 ?.lua
middleclass  kikito/middleclass      359f0e2742f51ca77801b513ec91eb9029de8de4  120 ?.lua
inspect      kikito/inspect.lua      a8ca3120dfec48801036eaeff9335ab7a096dd24  49 ?.lua
semver       kikito/semver.lua       a4b708ba243208d46e575da870af969dca46a94d  53 ?.lua
lustache     Olivine-Labs/lustache   bbe1915d7354d55db4ed4abd3419d8709b8acf77  77 src/?.lua
fennel       bakpakin/Fennel         d370f8d14236c346ae65c18e1bf3921652b6bbee  145 ?.lua
rxlua        bjornbytes/RxLua        16edbf9feee4b3cc93b68b1b3b21cc5912fab5db  318 ?.lua
lume         rxi/lume                98847e7812cf28d3d64b289b03fad71dc704547d  262 ?.lua
json         rxi/json.lua            dbf4b2dd2eb7c23be2773c89eb059dadd6436f94  13 ?.lua
serpent      pkulchenko/serpent      139fc18263bc5ffecc1729147891f1eb383046bf  1 ../src/?.lua
'
[ $# -ge 2 ] || { echo "usage: tests/real.sh LUA OPP..."; exit 2; }
root=$(cd "$(dirname "$0")/.."; pwd); cache=$root/out/real; export root W=$(mktemp -d); trap '[ -n "$KEEP" ] && mv "$W" "$KEEP"; rm -rf "$W"' EXIT
mkdir -p "$cache"; projects=$(grep . <<<"$projects")
get() {
  d=$cache/$1; [ "$(git -C "$d" rev-parse HEAD 2>/dev/null)" = "$3" ] && return
  git init -q "$d" && git -C "$d" fetch -q --depth 1 "https://github.com/$2" "$3" && git -C "$d" checkout -q FETCH_HEAD
}
while read -r p; do get $p & done <<<"$projects"; wait

one() { # interpreter's number, project, path, name, command
  w=$W/$1; cd "$w/$2" || exit; f=$W/$1.out/$2.$(tr / _ <<<"$4"); export TMPDIR=$f.tmp; mkdir "$TMPDIR"
  PATH=$w/bin:$PATH LUA_INIT="@$root/tests/lfs.lua" LUA_PATH="$3;./?.lua;$w/penlight/lua/?.lua;$w/argparse/src/?.lua;$w/say/src/?.lua;$w/say/src/?/init.lua;$w/lib/?.lua;$w/lib/?/init.lua" NO_COLOR=1 \
    timeout 180 bash -c "$5" </dev/null >"$f" 2>"$f.err"; echo "exit $?" >>"$f"
  # Places, addresses, times, the version text, bytecode and lists in the order of `pairs` may differ.
  sed -i -E "s|$W/[0-9]+/|W/|g; s/0x[0-9a-f]+/0x/g; s/^(Lua 5\.5\.[0-9]+) .*/\1/; s/approximately [0-9]+ second/approximately N second/; /CPU time used$/d; /LuaU|^line: /d" "$f"
  # Some specs make their tests in the order of `pairs`.
  [[ $4 = run ]] || sort -o "$f" "$f"
}
export -f one
n=0
for b in "$@"; do
  mkdir -p "$W/$n/bin" "$W/$n/lib" "$W/$n.out"; ln -s "$b" "$W/$n/bin/lua"; ln -s ../luassert/src "$W/$n/lib/luassert"
  while read -r p _; do cp -r "$cache/$p" "$W/$n/$p" || exit 1; done <<<"$projects"
  # Its temporary files are named after the time, so tests that run side by side need their own directories.
  sed -i 's|or "/tmp"|or os.getenv("TMPDIR")|' "$W/$n/tl/spec/util.lua"
  while read -r p _ _ _ path; do
    case $p in
      fennel) set -- 'run=make -s fennel fennel.lua test/faith.lua LUA=lua && cat fennel.lua test/faith.lua && lua test/init.lua';;
      rxlua) set -- 'run=lua tests/runner.lua';;
      lume|json) set -- 'run=cd test && lua test.lua';;
      serpent) set -- 'run=cd t && lua test.lua';;
      *) set --; for s in $(cd "$cache/$p"; git ls-files spec | grep '_spec\.lua$' | grep -vE '^spec/(projects|rock)'); do set -- "$@" "$s=lua '$root/tests/busted.lua' $s"; done;;
    esac
    for t; do printf '%s\0' $n $p "$path" "${t%%=*}" "${t#*=}"; done
  done <<<"$projects"
  n=$((n + 1))
done >"$W/jobs"
xargs -0 -P 6 -n 5 bash -c 'one "$@"' _ <"$W/jobs"

bad=0
while read -r p _ _ min _; do
  cd "$W/0.out"; good=$(cat $p.* 2>/dev/null | grep -aoE '[0-9]+ passed' | grep -oE '[0-9]+')
  [ -n "$good" ] || good=$(cat $p.* 2>/dev/null | grep -aciE '^ok |pass')
  echo "$p: $good"
  [ "$good" -ge "$min" ] || { echo "  FAIL: expected at least $min"; bad=1; }
  for ((i = 1; i < n; i++)); do
    for f in $p.*; do
      [ -d $f ] || [[ $f = *.err ]] || cmp -s "$f" "../$i.out/$f" || { bad=1; echo "  DIFFERENT $f with interpreter $i"; diff -a "$f" "../$i.out/$f" | head -6 | cut -c1-200; head -c 600 "../$i.out/$f.err"; }
    done
  done
done <<<"$projects"
[ $bad = 0 ] && echo "real projects: all results are the same as the reference's"; exit $bad
