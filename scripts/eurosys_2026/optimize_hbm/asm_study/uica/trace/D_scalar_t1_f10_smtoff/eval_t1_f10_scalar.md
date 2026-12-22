# D_scalar find_batch, 1 thread, fill 10: uiCA trace mode and emulation mode vs measurement (2026-12-17)

D_scalar = D_best with scalar loads/compares/stores (`-DDEEP_FIND_SCALAR=ON`, `find_batch_best_scalar`). Model: tools/uiCA
`6abdd9b`, memsys preset `XMAX_hbm`, `-arch EMR`. Sibling offline → no `-smt`; sibling online (idle) → `-smt`.
Measured: `D_scalar_t1_f10_<smt>/ground_truth.json` (`run_t1.sh`, 2.7 GHz fixed, turbo off, prefetchers off).
One round = one 4-find step (trace: 178.7 instr/round incl. per-call prologue/epilogue; emulation: 173.1, loop only).

- **Trace mode**: the steptrace of the real run (`state.json`: loopHead 208, skip 50k, 200k instr), whole function, alignment 0.
  `uiCA.py D_scalar_find_batch.bin -raw -arch EMR -state state.json -memJson sim_mem.json [-smt]`
- **Emulation mode** (Unicorn, no trace; `emu_state.py`, files in `D_scalar_t1_f10_<smt>/emu/`): the code from the loop head
  (+0xd0) to the function end, loop exit patched to jump to the code end; `-alignmentOffset 16` (the loop head is 16 B into
  its line). Synthetic data with the run's statistics: 8 GiB table, fill 10 (looked-up key's bucket holds Poisson(0.4)
  other keys, key at a uniform slot), 128-entry ring full, 1160 steps. The table starts cold; argument / result / ring /
  stack regions are `warm` (see below).
  `uiCA.py D_scalar_loop.bin -raw -arch EMR -alignmentOffset 16 -state emu_state.json -memJson sim_mem.json [-smt]`

| per find unless noted | sim trace, SMT off | sim emulation, SMT off | measured, SMT off | sim trace, SMT on | sim emulation, SMT on | measured, SMT on |
|---|---|---|---|---|---|---|
| cycles (find_batch; measured = total x cycle share) | **12.21** | **11.49** | **16.86** | **13.78** | **13.21** | **20.58** |
| measured total x share | – | – | 19.98 x 0.844 | – | – | 24.33 x 0.846 |
| fb_full, % cycles | 71.5 | 64.3 | 52.6 | 70.2 | 60.7 | 42.8 |
| xq_full, % cycles | 0.2 | 4.9 | 2.0 | 0.0 | 0.0 | 0.1 |
| offcore reads in flight (sim U, meas outstanding/cycles) | 27.4 | 29.4 | 20.3 | 24.5 | 25.5 | 16.6 |
| read latency, cycles (sim W, meas outstanding/reads) | 336.3 | 338.5 | 353.1 | 338.3 | 338.4 | 351.3 |
| ROB full, % cycles (sim only) | 39.5 | 37.6 | – | 46.7 | 46.2 | – |
| prefetcht0 | 1.00 | 1.00 | 1.06 | 1.00 | 1.00 | 1.05 |
| prefetcht1/t2 | 1.00 | 1.00 | 1.16 | 1.00 | 1.00 | 1.16 |
| homeless L2 misses / all prefetches, % | 28.3 | 31.4 | 22.9 | 24.5 | 27.2 | 16.9 |
| direct (FB) L2 misses / all prefetches, % | 21.7 | 18.6 | 28.8 | 25.5 | 22.8 | 35.1 |

Reading:
- **Both modes agree with each other and are 28-36 % low.** SMT off: trace 12.21, emulation 11.49, measured 16.86 cycles/find
  (−28 % / −32 %). SMT on: 13.78 / 13.21 vs 20.58 (−33 % / −36 %). For D_best the trace mode was 13 % low (10.37 vs 11.93).
- **Branch mispredictions are the main missing cost.** The key compare is an if/else chain over the 4 slots: when the key is
  not in slot 0 (21 % of finds in the trace, 18 % in the synthetic data) the branch is data-dependent. Measured (SMT off,
  `perf record -e br_misp_retired.all_branches -c 2003`): 117 M mispredicts in find_batch_best_scalar over 537 M finds =
  **0.22 per find**; D_best ≈ 0.0006 (mask compare, no data branch). uiCA does not model misprediction (reports/CHANGES.md).
  At ~17-20 cycles each that is ~4 cycles/find: 12.2 + ~4 ≈ 16-16.6 vs 16.86 measured, SMT off.
- The machine is less memory-bound than the model: reads in flight 20.3 vs 27-29, fb_full 53 vs 64-72 %. Consistent with
  mispredict recovery (wrong-path work, front-end refill) taking cycles in which no new prefetches issue.
- SMT on: the remaining gap after ~4 cycles of mispredicts (~3 cycles) is the idle-sibling penalty the model already misses for
  D_best (+8 % modelled vs +27 % measured there; here +13 % vs +22 %).
- Prefetches 1.06 / 1.16 measured include the harness's key prefetches (KEY_PF_HINT=t2) and re-probes.

Emulation notes:
- Whole function cannot be emulated: the prologue calls std::span helpers (not inlined into the no-avx function) and the
  emulator ends the program when execution leaves the code. Hence the loop-only code.
- `maxInstructions` cannot end the run: execstate gives the last record a next-offset inside the code and uiCA's front end
  then crashes (IndexError in DSB.cycle; tracestate rewrites that offset to the code end, execstate does not). The run ends
  instead by the loop finishing (steps_end) and jumping to the code end.
- With the argument / result arrays cold, emulation gives 32 cycles/find (one demand miss to memory per step: a flat array
  never reuses addresses, while the harness reuses one 1 KiB argument buffer and one result buffer, L1-hot in the real run
  and so in trace mode). Warm, the argument line is an L2 hit (ld_L2 = 1, ~6 ld_FB per round) instead of L1: the remaining
  emulation-vs-trace difference, together with the synthetic slot distribution (18 vs 21 % not-in-slot-0).
- uiCA exits 1 after both runs (the known `pft0_lat_list` format error in reportExecution); results and -memJson are complete.

## Where the scalar-vs-vector gap comes from (measured, SMT off, 2026-12-18)

`perf stat -I 200 -C 0` over the find phase, D_scalar and D_best, same args; whole cpu0 (find_batch + harness), so cycles
are totals (19.95 / 14.04), not the find_batch share. Top-down slot shares x cycles/find = cycles/find per category:

| per find | D_scalar | D_best | delta |
|---|---|---|---|
| cycles | 19.95 | 14.04 | +5.91 |
| instructions | 56.44 | 43.44 | +13.0 |
| branches | 3.88 | 3.65 | +0.23 |
| **mispredicted branches** | **0.249** | 0.001 | |
| int_misc.recovery_cycles + clear_resteer_cycles | 1.23 + 0.55 | 0 + 0 | |
| retiring (top-down) | 9.08 | 7.19 | +1.89 |
| bad speculation (= topdown-br-mispredict) | 5.49 | 0.01 | +5.47 |
| front-end bound | 1.66 | 0.22 | +1.43 |
| back-end bound | 3.89 | 6.58 | −2.69 |

- Same number of branches; the difference is predictability. D_best tests a 4-slot compare mask (`kortestb; je`): nonzero
  for every present key, always the same direction. D_scalar tests `key == slot 0` (`cmp; jne`), false whenever the key
  sits in slot 1-3 (21 % of finds, at random), so no predictor can do better than ~21 % wrong: 0.25 mispredicts/find.
- Cost: 5.5 cycles/find of slots are lost to wrong-path work and recovery (22 per mispredict), +1.4 front-end refill, but
  2.7 of that would have been spent stalled on memory anyway (back-end bound drops): net ~4.2 cycles/find.
  The other +1.9 is the extra instructions (13 per find), retiring.
- The model gets the instruction part (trace mode D_scalar − D_best = 12.21 − 10.37 = +1.84, vs +1.89 retiring) and
  misses the mispredict part (~4.2 whole cpu, ~3.7 in find_batch at 89 % of mispredict samples): 12.21 + 3.7 ≈ 15.9 vs
  16.86; the rest is the ~1.5 cycles the model is also low on D_best (10.37 vs 11.93).
