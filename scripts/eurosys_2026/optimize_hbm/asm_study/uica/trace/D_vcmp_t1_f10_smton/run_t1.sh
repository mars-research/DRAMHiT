#!/usr/bin/env bash
# One find_batch variant, 1 thread (cpu0), fill 10, sibling cpu64 online-idle (smton) vs offline (smtoff).
# Per config: one perf stat run (core counters on cpu0 + HBM uncore, 200 ms intervals; find-phase window -> ground_truth.json
# by analyze_t1.py), one perf record run (find_batch cycle/instruction share -> find_batch_share.json by share_t1.py)
# and one steptrace run (skipped if <V>.trc exists). Needs kernel.perf_event_paranoid <= 0.
#   [V=D_best] [LOOPHEAD=224] ./run_t1.sh [config ...]     configs: f10_smton f10_smtoff (default both)
#   V=D_scalar LOOPHEAD=208 ./run_t1.sh                       (find_batch_best_scalar, DEEP_FIND_SCALAR)
# Inputs in $HERE/$V/: $V.dramhit, ${V}_find_batch.{bin,S}, fn.txt ("<function> <start> <size>", from build_variant.sh).
# NOTRACE=1 skips the steptrace run (control runs).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; V=${V:-D_best}; BIN=$HERE/$V/$V.dramhit
read FN LO SIZE < $HERE/$V/fn.txt
LOOPHEAD=${LOOPHEAD:-224}
STEP=/opt/DRAMHiT/tools/uiCA/build/steptrace
CORE=cycles,instructions,ref-cycles,l1d_pend_miss.fb_full,l1d_pend_miss.fb_full_periods,l1d_pend_miss.pending,l1d_pend_miss.pending_cycles,xq.full_cycles,offcore_requests_outstanding.data_rd,offcore_requests.data_rd,sw_prefetch_access.t0,sw_prefetch_access.t1_t2,sw_prefetch_access.prefetchw,l2_rqsts.swpf_miss,l2_rqsts.swpf_hit,l2_rqsts.hwpf_miss,l2_rqsts.all_hwpf,load_hit_prefetch.swpf,mem_load_retired.fb_hit,l1d.replacement,l2_lines_in.all
UNC=$(python3 -c "import sys;sys.path.insert(0,'$HERE/../../../bwgap');import runlib;print(runlib.hbm_events())")
trap 'echo 1 | sudo -n tee /sys/devices/system/cpu/cpu64/online >/dev/null' EXIT
for cfg in ${@:-f10_smton f10_smtoff}; do
  f=${cfg%%_*}; f=${f#f}; smt=${cfg#*_}
  echo $([ $smt = smton ] && echo 1 || echo 0) | sudo -n tee /sys/devices/system/cpu/cpu64/online >/dev/null
  rf=10
  O=$HERE/${V}_t1_$cfg; mkdir -p $O; cd $O
  cp $BIN $HERE/$V/${V}_find_batch.{bin,S} $HERE/$V/fn.txt $HERE/run_t1.sh $HERE/analyze_t1.py $HERE/share_t1.py .
  ARGS="--mode 11 --ht-type 3 --ht-size 536870912 --ht-fill $f --num-threads 1 --numa-split 10 --np_cpu_node_msk 1 --np_mem_node_msk 4 --np_mem_local 0 --batch-len 64 --find_queue 128 --no-prefetch 0 --hw-pref 0 --insert-factor 1 --read-factor $rf --skew 0.01 --seed 1775762440565610239"
  echo "$ARGS" > args.txt
  { echo "cpu64 online: $(cat /sys/devices/system/cpu/cpu64/online)"
    echo "cpu0 scaling_min_khz scaling_max_khz no_turbo: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_{min,max}_freq /sys/devices/system/cpu/intel_pstate/no_turbo | xargs)"
    grep HugePages_Total /proc/meminfo
    echo "MSR 0x1a4 (cpu0): $(sudo -n env PATH=$PATH rdmsr -p 0 0x1a4 2>/dev/null || echo '?')"
    echo "host: $(hostname -s), kernel $(uname -r)"; } > env.txt
  printf '{\n "config": "XMAX_hbm",\n "trace": {\n  "file": "%s.trc"\n },\n "run": {\n  "loopHead": %d,\n  "maxRounds": null,\n  "skipInstructions": 50000,\n  "maxInstructions": 200000\n }\n}' $V $LOOPHEAD > state.json
  date +%s.%N > perf_t0.txt
  env KEY_PF_DIST=64 KEY_PF_HINT=t2 perf stat -x, -I 200 -C 0 -e $CORE -o core.csv -- \
    perf stat -x, -I 200 -a -e $UNC -o unc.csv -- ./$V.dramhit $ARGS > measure.log 2>&1
  env KEY_PF_DIST=64 KEY_PF_HINT=t2 perf record -q -C 0 -e cycles,instructions -c 200003 -o perf.data -- ./$V.dramhit $ARGS > prof.log 2>&1
  [ -n "${NOTRACE:-}" ] || [ -s $V.trc ] || env KEY_PF_DIST=64 KEY_PF_HINT=t2 $STEP -o $V.trc -lo $LO -size $SIZE -n 1000000 -after-ms 1000 -- ./$V.dramhit $ARGS > run.log 2>&1
  rm -f dramhit.log
  python3 $HERE/share_t1.py $O $FN
  rm -f perf.data
  python3 $HERE/analyze_t1.py $O
done
