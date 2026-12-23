#!/bin/bash
# Every check: tests/run.sh LUA_SOURCE_DIR (a clone of https://github.com/lua/lua at febad3d2).
# Needs blood, clang and python3. Uses out/opp if it is there, so a PGO build gets tested too.
cd "$(dirname "$0")/.."; root=$PWD; src=$(realpath "${1:?usage: tests/run.sh LUA_SOURCE_DIR}"); bad=0
export W=$(mktemp -d) B=$root/out/opp; trap 'rm -rf "$W"' EXIT
mkdir -p out
[ -x out/opp ] || blood build cli -o out/opp || exit 1
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so || exit 1
cp -r "$src/testes" "$W/src"; (cd "$W/src" && sed -i -f "$root/tests/deviations.sed" *.lua)
one() { # each test gets its own copy, as they write files
  cp -r "$W/src" "$W/$1"; cd "$W/$1"
  case $1 in main) set -- main main.lua;; all) set -- all -e _U=true all.lua;; *) set -- "$1" -e "_port=true _soft=true _nomsg=true" "$1.lua";; esac
  name=$1; shift
  timeout 120 "$B" "$@" </dev/null >"$W/$name.log" 2>&1 && echo "pass $name" || { echo "FAIL $name"; tail -5 "$W/$name.log"; }
}
export -f one
(cd "$W/src"; ls *.lua) | sed 's/\.lua$//' | grep -v '^heavy$' | xargs -P 6 -I{} bash -c 'one {}' | sort > "$W/results"
grep -c ^pass "$W/results"; grep -v ^pass "$W/results" && bad=1
timeout 60 "$B" tests/jit.lua || bad=1
blood test lua || bad=1
clang -Wall -Wextra tests/cabi.c -o "$W/cabi" -Lout -lopp -Wl,-rpath,"$root/out" && "$W/cabi" || bad=1
python3 tests/cabi.py || bad=1
[ $bad = 0 ] && echo "all passed"; exit $bad
