# Task 3 — How well does uiCA (tools/uiCA = cpu_simulator) match the measurements?

## 1. Method

`tools/uiCA` is the `mars-research/cpu_simulator` fork of uiCA: uiCA plus a memory-system model and an EMR
(Emerald Rapids) target. The Xeon Max 9462 is Sapphire Rapids, with the same Golden Cove core as EMR, so `-arch EMR` is
the closest model. The fork's execution-driven `-state` mode runs the code in Unicorn, which has no AVX-512,
so it cannot run these kernels. The study uses uiCA's classic throughput mode on each build's measured hot path.

`uica/hotpath.py <build>`:
1. Takes every `find_batch` instruction executed ≥ 0.2× per find (LBR counts from task 1/2) in address order.
   At fill 10 this is the all-hit path: one find per pass for the scalar loop, one 4-find step per pass for deep.
2. Drops `jmp`s, keeps conditional branches retargeted past the block, so they are simulated as not-taken.
3. Assembles the block, runs `uica/uica.py -arch EMR`, and divides cycles and port uops per pass by finds per pass.

`uica/compare.py` puts the predictions next to the measurements (fill 10). Measured core cycles/find = thread
cycles/find ÷ 2 (two hyperthreads per core); the find_batch part is approximated by its instruction share.

### Fixes needed to run uiCA on this code (applied in the wrapper, submodule untouched)

1. **andn reported as unsupported.** XED names the iform `ANDN_VGPR32d_VGPR32d_VGPR32d`, uops.info's
   instructions.xml names it `ANDN_GPR32d_…`. Every andn was "X – Instruction not supported" and simulated
   as nothing. `uica/uica.py` adds `VGPR` aliases at load time.
2. **Renamer crash (`KeyError: 'R12'`) on 12 of 30 hot paths (8 of 10 clang 21 builds, 4 gcc 15 deep builds, no gcc 11 build).**
   The fork's Golden Cove rename-time execution path for 0-uop instructions (`add/lea reg, imm` executed at
   rename) aliases outputs to the source operand without updating `multiUseGPRDict`, and a later
   `multiUseGPRDict[prevRenOp].remove(key)` fails. The wrapper loads the uiCA source with that line guarded
   (`key in list and list.remove(key)`). This affects only the move-elimination slot accounting for that
   register. **This is a real bug in cpu_simulator worth fixing upstream.**
3. Output parsing: `Bottleneck:` / `Bottlenecks:`; the port total row is parsed by header column.

## 2. Results (EMR model, fill 10)

| build | Mfinds/s | meas core-cyc/find | ≈ find_batch part | uiCA cyc/find | uiCA ÷ meas | meas fb instr/find | uiCA hot instr/find | p5+p11 meas/uiCA | uiCA bottleneck |
|---|---|---|---|---|---|---|---|---|---|
| D_best | 4882 | 13.82 | 10.46 | 5.40 | 0.52 | 32.8 | 30.5 | 7.49 / 8.70 | Issue |
| D_kshift | 4841 | 13.86 | 10.49 | 5.38 | 0.51 | 32.6 | 30.4 | 7.47 / 8.67 | Issue |
| D_and | 4841 | 13.90 | 10.78 | 5.95 | 0.55 | 37.4 | 35.1 | 7.26 / 7.90 | Issue, LSD |
| D_embcast | 4828 | 13.95 | 10.61 | 5.75 | 0.54 | 33.4 | 31.2 | 8.16 / 9.15 | Ports |
| D_res512 | 4836 | 13.85 | 10.65 | 5.97 | 0.56 | 35.1 | 32.6 | 8.47 / 9.53 | Ports |
| D_best_gcc15 | 4829 | 13.83 | 10.58 | 5.71 | 0.54 | 33.7 | 31.4 | 8.12 / 8.56 | – |
| D_and_gcc15 | 4837 | 13.84 | 10.78 | 5.99 | 0.56 | 36.5 | 34.3 | 7.95 / 8.72 | LSD |
| D_best_clang21 | 4570 | 14.24 | 10.22 | 5.78 | 0.57 | 35.2 | 34.0 | 9.61 / 8.63 | Issue, LSD |
| D_and_clang21 | 4703 | 14.50 | 10.35 | 5.51 | 0.53 | 34.4 | 33.1 | 8.22 / 8.52 | Issue, LSD |
| D_res512_clang21 | 4471 | 14.65 | 10.75 | 6.33 | 0.59 | 37.8 | 36.5 | 11.26 / 10.81 | Ports |
| S_base | 4494 | 14.55 | 11.65 | 8.06 | 0.69 | 44.3 | 43.3 | 9.92 / 11.43 | LSD |
| S_embcast | 4562 | 14.30 | 11.35 | 7.98 | 0.70 | 42.2 | 41.2 | 9.07 / 9.82 | LSD |
| S_idx | 4461 | 15.43 | 12.72 | 9.05 | 0.71 | 49.6 | 48.7 | 11.19 / 12.44 | LSD |
| S_res128 | 4517 | 14.82 | 12.23 | 9.13 | 0.75 | 49.7 | 48.7 | 10.85 / 12.25 | LSD |
| S_gprshift | 4479 | 14.72 | 12.02 | 8.05 | 0.67 | 46.5 | 45.5 | 10.51 / 11.63 | LSD |
| S_base_gcc15 | 4616 | 14.29 | 11.56 | 8.12 | 0.70 | 43.4 | 42.4 | 9.86 / 11.36 | LSD |
| S_base_clang21 | 4492 | 15.15 | 11.43 | 7.13 | 0.62 | 42.4 | 42.0 | 9.00 / 9.31 | LSD |
| S_idx_clang21 | 4236 | 16.32 | 12.67 | 8.18 | 0.65 | 47.2 | 46.4 | 10.80 / 10.27 | LSD |

All 30 builds: [`uica/compare.md`](uica/compare.md); raw uiCA output: `uica/hot/<build>.EMR.uica.txt`.

Spearman rank correlation over the 30 builds:

| pair | ρ |
|---|---|
| uiCA hot instr/find vs measured find_batch instr/find | **+0.99** |
| uiCA p5+p11 uops/find vs measured (scaled) | +0.78 |
| uiCA cyc/find vs measured core cycles/find | +0.75 |
| uiCA cyc/find vs measured Mfinds/s | −0.76 |
| … within the scalar family only (15 builds) | −0.38 |
| … within the deep family only (15 builds) | −0.38 |

## 3. What uiCA gets right

- **Path length.** The hot path cut from the LBR profile covers 93–99 % of the measured find_batch instructions (deep 93–97 %, scalar 98–99 %),
  so the static hot path is the right input, and uiCA's per-find accounting lines up with the counters.
- **Deep vs scalar.** uiCA predicts deep at 5.4–6.3 cyc/find and scalar at 7.1–9.1. That gap is what puts
  every deep build ahead of every scalar build, and it explains the main result of PLAN.md's deep vectorization.
- **kaddb vs kshiftlb.** uiCA predicts identical cycles (5.40 vs 5.38) and identical port 5 (4.96 vs 4.94),
  like the measurement (9.89 vs 9.87 p5+p11/find, Δ in the noise). Under the SKX model as well:

  | build | SKX cyc/find | SKX p0 / p5 | EMR cyc/find | EMR p0 / p5 |
  |---|---|---|---|---|
  | D_best (kaddb) | 7.97 | 5.13 / 5.06 | 5.40 | 2.55 / 4.96 |
  | D_kshift (kshiftlb) | 7.95 | 5.12 / 5.05 | 5.38 | 2.54 / 4.94 |
  | D_and | 9.63 | 5.48 / 4.94 | 5.95 | 2.50 / 4.94 |
  | S_base | 11.08 | 5.04 / 7.05 | 8.06 | 2.87 / 7.05 |
  | S_gprshift | 11.63 | 6.65 / 7.08 | 8.05 | 4.04 / 7.08 |

  uops.info places both instructions on p5 on every Intel core it covers, so the kadd claim was never true on
  these cores. uiCA shows this in seconds where the measurement took hours.
- **Port-5 relief from `{1to8}` (scalar).** uiCA −1.0 p5/find (11.43 → 9.82 incl. p11) vs measured −0.97 (scaled −0.85).
- **Cost of D_and, D_res512, S_idx, S_res128.** uiCA puts each above its base in cycles (+0.55, +0.57, +1.0,
  +1.07 cyc/find), and these are the variants measured slower at fill 90.

## 4. What uiCA misses

- **Absolute time.** uiCA predicts 52–75 % of the measured find_batch cycles (median 0.60). It assumes every load
  hits L1 and the core never waits for memory. At fill 10 the deep build moves 347 GB/s from HBM. uiCA's number
  is the core-bound floor, and the gap to it is memory stall. uiCA also simulates a single thread, while the
  measurement shares each core between two hyperthreads.
- **Small differences.** Inside a family the ranking correlation is only −0.38. Most variants differ by
  < 2 % in throughput, below what a throughput model on an L1-hit path can resolve. Example: uiCA rates
  S_base_clang21 (7.13 cyc) faster than S_base_gcc15 (8.12), but the measurement shows the reverse
  (4492 vs 4616 Mfinds/s). clang's hot path has more loads, which cost more once they miss.
- **Store/reload through the stack.** For D_best_clang21 (the andn `"rm"` spill) uiCA predicts 5.78 cyc/find vs
  5.51 for D_and_clang21, the right direction but too small. It models store-to-load forwarding as fixed L1 latency,
  and the measured gap is 2.9 % at f10 and 8.5 % at f90.
- **Bottleneck labels** are about the core only (Issue / LSD / Ports), never memory.

## 5. Takeaways for "LLM as a compiler optimization pass" (PLAN.md)

- With LBR-derived hot paths, uiCA is a cheap filter for instruction-level rewrites. It counts uops and ports
  exactly, flags rewrites that cannot help (kadd), and confirms the ones that remove p5 or p0 uops (`{1to8}`).
- It cannot rank rewrites whose effect is through memory-level parallelism or latency under HBM load (RES128 spills,
  ring layout at fill 90). Those still need the hardware measurement, or the fork's memory model once `-state` can
  run AVX-512 code.
- The two wrapper fixes (andn iform alias, renamer KeyError) should go into cpu_simulator, since any BMI1 code or
  Golden Cove `add/lea reg,imm` pattern triggers them.
