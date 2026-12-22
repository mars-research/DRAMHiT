#!/bin/bash
# r3.sh workload... : one process, counted with three perf scopes in turn (both siblings, cpu0 only, cpu64 only)
cd $(dirname $0); [ -x smt_counter ] || gcc -O2 -msse4.2 -pthread smt_counter.c -o smt_counter; O=offcore_requests_outstanding.data_rd; R=offcore_requests.data_rd
echo "### $*"
./smt_counter 12 "$@" > o.txt & sleep 1.8
one(){ sudo -n perf stat -x, -A -C $1 -e $2 -o p.txt sleep 1; awk -F, -v s="$3" '/^CPU/{sub(/ \[cpu\]/,"",$4);v[$1,$4]=$2;c[$1]=1} END{for(k in c){cy=v[k,"cycles"];o=v[k,"offcore_requests_outstanding.data_rd"];r=v[k,"offcore_requests.data_rd"];printf "  %-26s %-5s U=%-6.2f req=%-6.1f W=%.0f\n",s,k,o/cy,r/cy*2700,(r/cy>1e-4?o/r:0)}}' p.txt | sort; }
for i in 1 2; do one 0,64 cycles,$O,$R both; one 0 cycles,$O,$R only0; one 64 cycles,$O,$R only64; done
wait; grep -E "OUT|TIMED" o.txt
