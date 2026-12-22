# 64 threads (node 0, SMT on), fill 10, table in HBM: D_scalar vs D_vcmp vs D_best (2026-12-18)

`run_t64.sh` (3 reps, interleaved, 30 s cool-down; mean, min-max). Find phase only. Machine pinned at 2.7 GHz, turbo off,
C-states off, prefetchers off; package power limit PL1 = 350 W. D_vcmp = D_scalar with the bucket compare as one zmm load
+ vpcmpuq (`-DDEEP_FIND_SCALAR_VCMP=ON`). Every run: found == find_ops (21.47 G).

| | D_scalar | D_vcmp | D_best |
|---|---|---|---|
| find throughput, M finds/s | 4054 (4019-4082) | 4335 (4278-4447) | **4752** (4642-4881) |
| vs D_best | −14.7 % | −8.8 % | |
| core clock, GHz (2.7 x cycles/ref-cycles) | **2.228** (2.198-2.246) | 2.112 (2.094-2.136) | 2.065 (2.010-2.104) |
| finds per core-clock cycle (M finds/s / MHz) | 1.82 | 2.05 | 2.30 |
| socket 0 package power, W | 351.1 | 352.1 | 350.8 |
| HBM read, GB/s | 283.8 | 305.3 | 331.0 |
| HBM read lines per find | 1.09 | 1.10 | 1.09 |
| mispredicted branches per find (node 0 cpus) | 0.435 | 0.001 | 0.008 |

1 thread (cpu0, sibling offline), same binaries (`asm_study/uica/trace/<V>_t1_f10_smtoff`): 136.6 / 169.8 / 194.5 M finds/s
(−30 % / −13 % vs D_best) at 2.73 GHz for all three; 56.4 / 57.7 / 43.4 instructions per find.

- All three hit the 350 W limit, so the clock is set by power. The scalar code draws less power per cycle and gets +0.16 GHz
  (+8 %) over D_best; the zmm compare alone (D_vcmp) costs most of that (−0.12 GHz vs D_scalar).
- The clock advantage does not make up for 21 % fewer finds per cycle: D_scalar is still 15 % slower (30 % at 1 thread).
- D_vcmp removes the mispredicts (0.435 -> 0.001) at the same instruction count as D_scalar: +7 % throughput at 64 threads
  despite the lower clock, +24 % at 1 thread.
- Per-find cycle and instruction totals are not reported: with C-states off, threads that finish early spin in the idle
  POLL loop inside the window and inflate them (98 instructions/find for D_scalar here vs 56 at 1 thread).

## D_cmov (branch-free cmov slot select, no AVX), rerun of all four, 3 reps interleaved (2026-12-19)

| variant | Mfinds/s | GHz | instr/find | IPC | mispredicts/find | HBM GB/s |
|---|---|---|---|---|---|---|
| D_scalar | 3967 | 2.186 | 95.8 | 1.58 | 0.426 | 278 |
| D_cmov | 3918 | 2.259 | 128.9 | 1.99 | 0.007 | 275 |
| D_vcmp | 4368 | 2.124 | 100.6 | 1.84 | 0.001 | 308 |
| D_best | 4750 | 2.074 | 74.9 | 1.53 | 0.008 | 331 |

1 thread (cpu0, cycles/find in find_batch / total): SMT off D_cmov 16.36 / 19.00 (D_scalar 16.86 / 19.98),
SMT on 20.94 / 24.21 (20.58 / 24.33). Instructions per find (total, 1t): 74.2 vs 56.4. cmov removes the
mispredicts, but executes the whole compare/select chain on every find (+18 instructions/find), and that costs as
much as the mispredicts did.

## D_cmov4 (sentinel cmov chain) and D_lp (no buckets), 3 reps interleaved with D_scalar and D_best (2026-12-19)
(D_cmov and D_vcmp rows from the previous run; the D_scalar/D_best dirs now hold this run)

| variant | Mfinds/s | GHz | instr/find | IPC | mispredicts/find | HBM GB/s | HBM lines/find |
|---|---|---|---|---|---|---|---|
| D_scalar | 3937 | 2.167 | 98.3 | 1.59 | 0.437 | 277 | 1.098 |
| D_cmov4 | 4049 | 2.204 | 118.0 | 1.95 | 0.001 | 284 | 1.094 |
| D_lp | 4447 | 2.154 | 88.3 | 1.66 | 0.169 | 316 | 1.109 |
| D_best | 4800 | 2.072 | 75.7 | 1.56 | 0.008 | 334 | 1.089 |

1 thread, cycles/find in find_batch, SMT off / on: D_cmov4 15.32 / 19.44, D_lp 13.51 / 17.37
(D_scalar 16.86 / 20.58, D_vcmp 13.75 / 17.62, D_best 11.77 / 14.79).
The 64-thread per-find counters are ~1.75x the 1-thread ones for every variant (the window counts more than the find
loop), so compare them between variants, not with the 1-thread numbers.
