# D_best find_batch, 1 thread, fill 10: uiCA trace mode vs measurement (2026-12-14)

Model: tools/uiCA `415ff18`, memsys preset `XMAX_hbm` (default = best, BPRQ), `-arch EMR`, trace backend
(`state.json`: loopHead 224, skip 50k, 200k simulated instructions = 1559 rounds, measured window = last 779).
Sibling offline → uiCA without `-smt`; sibling online (idle) → `-smt`.
Measured: `ground_truth.json` (find phase, 2.7 GHz fixed, turbo off, prefetchers off MSR 0x1a4 = 0x2f).
One round = one deep step = 4 finds (128.3 instr/round = 32.07 find_batch instr/find, the same in the trace).

The trace covers only find_batch: measured cycles/find include the harness (43.4 instr/find total, 74 % in
find_batch). The "find_batch share" row scales the measured cycles by that instruction share (as report-uica.md).

| per find unless noted | sim, SMT off | meas, SMT off | sim, SMT on | meas, SMT on |
|---|---|---|---|---|
| cycles (find_batch share of measured) | **10.37** | **10.52** (total 14.24) | **11.25** | **13.37** (total 18.09) |
| fb_full, % cycles | 75.9 | 69.5 | 66.7 | 59.3 |
| xq_full, % cycles | 25.1 | 42.5 | 5.5 | 4.1 |
| XQ / offcore reads in flight (sim U, meas offcore_requests_outstanding.data_rd / cycles) | 32.5 | 29.4 | 30.1 | 22.9 |
| read latency, cycles (sim W, meas outstanding / offcore_requests.data_rd) | 337.6 | 363.8 | 339.0 | 359.7 |
| prefetcht0 | 1.00 | 1.02 | 1.00 | 1.02 |
| prefetcht1/t2 | 1.00 | 1.15 | 1.00 | 1.15 |
| t2 prefetch L2 misses (sim pft2_MEM*; meas l2_rqsts.swpf_miss) | 1.00 | 0.43 | 1.00 | 0.59 |
| l2_rqsts.swpf_hit | – | 1.00 | – | 1.01 |
| l2_rqsts.hwpf_miss | 0 | 0.72 | 0 | 0.56 |
| L2 fills (l2_lines_in.all) / L1 fills (l1d.replacement) | ~1.0 | 1.15 / 1.15 | ~1.0 | 1.15 / 1.15 |
| HBM read lines (uncore, whole system; CAS / 2) | 1.00 | 1.12 | 1.00 | 1.13 |

Reading:
- **SMT off: cycles within 1.4 %**, latency within 7 %, reads in flight within 11 %. fb_full is 6 points high,
  xq_full 17 points low (25 vs 42.5 %).
- **SMT on: cycles 16 % low** (11.25 vs 13.37). The model predicts +8 % from SMT-off → on; the machine shows +27 %.
  The measured drop in reads in flight (29.4 → 22.9) is not reproduced (32.5 → 30.1). xq_full matches (5.5 vs 4.1).
  So the idle-sibling penalty is mostly something `-smt` (halved ROB / LB / SB / IDQ) does not capture.
- **L2 / HBM accounting differs.** Every t2 prefetch misses L2 in the model (1.0/find); measured swpf_miss is only
  0.43–0.59 and hwpf_miss 0.56–0.72 with all prefetchers that can be disabled off (sum ~1.15 = L2 fills/find = HBM read lines/find). Likely the
  hardware counts part of the t2 misses as hwpf (or a non-disableable prefetcher merges with them); not resolved.
  HBM read lines/find (1.12-1.13) match L2 fills (1.15): no unexplained HBM traffic. (An earlier version of this
  file showed 2.2: CAS counts were taken as 64 B; on this HBM a CAS is 32 B, a line is 2 CAS.)

Notes:
- C-states were off (constant_freq.sh), so the idle sibling never halts and the core stays partitioned, as in
  uiCA's own SMT-on truth (environment.md).
- uiCA exits 1 after the run: `reportExecution` (src/uiCA.py:2408) formats the list `pft0_lat_list` as a number.
  The simulation and `-memJson` are complete; only the text report's last block is cut.
- ground_truth.json "demand_L1_miss_occupancy_avg" is l1d_pend_miss.pending (demand loads only), not FB occupancy.
- Files: `D_best_t1_f10_<smt>/{state.json, sim_uica.txt, sim_mem.json, sim_err.txt}`.
