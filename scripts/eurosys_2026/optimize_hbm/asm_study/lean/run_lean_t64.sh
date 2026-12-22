#!/usr/bin/env bash
# 64 threads (node 0: 32 cores x 2 hyperthreads, SMT on), table in HBM (node 2), fill 10: find throughput, core clock,
# package power, HBM bandwidth, branch mispredicts, per variant. Variants interleaved, REPS repetitions, cool-down between.
#   ./run_t64.sh [variant ...]          (default: D_scalar D_vcmp D_best; binaries from ../builds/<V>/dramhit)
# Window: perf intervals fully inside dramhit's 'find start' .. 'find end' (analyze_t64.py). Needs perf_event_paranoid <= 0.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; B=$HERE/../builds; mkdir -p $HERE/t64
VARIANTS=${@:-D_scalar D_vcmp D_best}; REPS=${REPS:-3}; COOL=${COOL:-30}
CPUS=$(cat /sys/devices/system/node/node0/cpulist)
CORE=cycles,ref-cycles,instructions,br_misp_retired.all_branches
UNC="power/energy-pkg/,$(python3 -c "import sys;sys.path.insert(0,'$HERE/../../bwgap');import runlib;print(runlib.hbm_events())")"
ARGS="--mode 11 --ht-type 3 --ht-size 536870912 --ht-fill 10 --num-threads 64 --numa-split 10 --np_cpu_node_msk 1 --np_mem_node_msk 4 --np_mem_local 0 --batch-len 64 --find_queue 128 --no-prefetch 0 --hw-pref 0 --insert-factor 100 --read-factor 400 --skew 0.01 --seed 1775762440565610239"
for c in $(seq 1 127); do [ -f /sys/devices/system/cpu/cpu$c/online ] && echo 1 | sudo -n tee /sys/devices/system/cpu/cpu$c/online > /dev/null; done
for r in $(seq 1 $REPS); do
  for V in $VARIANTS; do
    O=$HERE/t64/${V}_t64_r$r; mkdir -p $O; cd $O
    echo "$ARGS" > args.txt; md5sum $B/$V/dramhit > md5.txt
    sleep $COOL
    date +%s.%N > perf_t0.txt
    env KEY_PF_DIST=64 KEY_PF_HINT=t2 perf stat -x, -I 200 -C $CPUS -e $CORE -o core.csv -- \
      perf stat -x, -I 200 -a --per-socket -e $UNC -o unc.csv -- $B/$V/dramhit $ARGS > measure.log 2>&1
    rm -f dramhit.log
    python3 $HERE/../t64/analyze_t64.py $O
  done
done
