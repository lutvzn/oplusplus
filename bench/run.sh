#!/bin/bash
# Best of 3 runs per script: bench/run.sh [opp binary] [reference lua binary]
cd "$(dirname "$0")"; B=${1:-../out/opp}; L=${2:-lua}
best() { local m=999999 i s e; for i in 1 2 3; do s=$(date +%s%N); "$@" >/tmp/opp.$$ 2>&1; e=$((($(date +%s%N)-s)/1000000)); [ $e -lt $m ] && m=$e; done; echo $m; }
for f in ${ONLY:-*.lua}; do
  b=$(best "$B" $f); ob=$(cat /tmp/opp.$$); l=$(best "$L" $f); ol=$(cat /tmp/opp.$$)
  [ "$ob" = "$ol" ] || echo "OUTPUT DIFFERS: $f"
  awk -v f=$f -v b=$b -v l=$l 'BEGIN{printf "%-13s opp %6d ms   lua %6d ms   speedup %.2fx\n",f,b,l,l/b}'
done; rm -f /tmp/opp.$$
