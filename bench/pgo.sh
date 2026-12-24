#!/bin/bash
# Profile-guided build of the command-line tool: writes out/opp. Needs clang with compiler-rt, llvm-profdata and blood.
set -e
cd "$(dirname "$0")/.."; P=$PWD/out/prof; export BLOOD_CPU=x86-64-v2; rm -rf "$P"; mkdir -p "$P"
blood build cli --export-rt --opt 3 --pgo generate="$P" -o out/opp-gen
ls bench/*.lua | LLVM_PROFILE_FILE="$P/%p.profraw" xargs -P 4 -n 1 out/opp-gen >/dev/null
llvm-profdata merge -o out/opp.profdata "$P"/*.profraw
blood build cli --export-rt --opt 3 --pgo use=out/opp.profdata -o out/opp
rm -rf "$P" out/opp-gen
