#!/usr/bin/env bash
# 1 thread (cpu0), interleaved A/B of find_batch variants, SMT off and on (sibling idle), 4 programmable counters (no multiplexing).
#   [REPS=3] [FILL=10] ./run_lean_t1.sh <variant>...      binaries: ../builds/<V>/dramhit;  output: t1_f<fill>/<smt>_<V>_r<rep>/
# perf stat run = throughput, U, W, HBM GB/s (find phase only); rep 1 adds a perf record run for find_batch's cycle/instruction share.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; REPS=${REPS:-3}; FILL=${FILL:-10}; Q=${Q:-128}; OUTD=$HERE/${OUT:-t1_f$FILL}
CORE=cycles,instructions,ref-cycles,offcore_requests_outstanding.data_rd,offcore_requests.data_rd,xq.full_cycles,l1d_pend_miss.fb_full
UNC=$(python3 -c "import sys;sys.path.insert(0,'$HERE/../../bwgap');import runlib;print(runlib.hbm_events())")
trap 'echo 1 | sudo -n tee /sys/devices/system/cpu/cpu64/online >/dev/null' EXIT
A="--mode 11 --ht-type 3 --ht-size 536870912 --ht-fill $FILL --num-threads 1 --numa-split 10 --np_cpu_node_msk 1 --np_mem_node_msk 4 --np_mem_local 0 --batch-len 64 --find_queue $Q --no-prefetch 0 --hw-pref 0 --insert-factor 1 --read-factor ${RF:-10} --skew 0.01 --seed 1775762440565610239"
export KEY_PF_DIST=64 KEY_PF_HINT=t2
for smt in ${SMT:-smtoff smton}; do
  echo $([ $smt = smton ] && echo 1 || echo 0) | sudo -n tee /sys/devices/system/cpu/cpu64/online >/dev/null
  for r in $(seq 1 $REPS); do for V in "$@"; do
    O=$OUTD/${smt}_${V}_r$r; mkdir -p $O; cd $O; B=$HERE/../builds/$V/dramhit; echo "$A" > args.txt; md5sum $B > md5.txt
    date +%s.%N > perf_t0.txt
    perf stat -x, -I 200 -C 0 -e $CORE -o core.csv -- perf stat -x, -I 200 -a -e $UNC -o unc.csv -- $B $A > measure.log 2>&1
    if [ $r = 1 ]; then
      perf record -q -C 0 -e cycles,instructions -c 200003 -o perf.data -- $B $A > prof.log 2>&1
      perf script -i perf.data -F time,event,ip,sym 2>/dev/null | python3 $HERE/lean_share.py > share.json; rm -f perf.data
    fi
    rm -f dramhit.log
  done; done
done
python3 $HERE/lean_table.py $OUTD
