#!/bin/bash
# NOP-pad sweep (bw_roi_nop: -pad N single-byte nops instead of N dependent adds), prefetch-only, 1 core 1 thread,
# sibling hyperthread as is (SMT on). Same two runs per point as sweep_pad.sh. Logs: logs/nop_sw_{pfo,pfohint}_<hint>_p<pad>_1x1.*
D=$(dirname $(readlink -f $0)); cd $D; export BW_BIN=$D/bw_roi_nop
for h in t0 t1; do
  [ $h = t0 ] && SW=sw_prefetch_access.t0 || SW=sw_prefetch_access.t1_t2
  for p in $(seq 0 8 120); do
    BW_PFONLY=1 PAD=$p ./run_roi.sh $h 1 nop_sw_pfo_${h}_p${p}_1x1 >/dev/null 2>&1
    BW_PFONLY=1 PAD=$p CORE=cycles,ref-cycles,instructions,$SW,l2_rqsts.hwpf_miss,l2_rqsts.swpf_miss,l1d.replacement \
      ./run_roi.sh $h 1 nop_sw_pfohint_${h}_p${p}_1x1 >/dev/null 2>&1
    echo "done $h $p"
  done
done
