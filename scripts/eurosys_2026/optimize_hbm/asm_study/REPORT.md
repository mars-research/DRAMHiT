# asm_study — find_batch micro-optimizations: assembly, compilers, uiCA

Three tasks, each built on the previous one, on the Xeon Max 9462 HBM node (64 threads, table on HBM,
2.7 GHz, hardware prefetchers off, bwgap a24 protocol at fills 10/50/90):

1. **Variant table and claim verification** → [report-variants.md](report-variants.md)
2. **Newer compilers (gcc 15.3, clang 21.1.8 under nix)** → [report-compiler.md](report-compiler.md)
3. **uiCA (tools/uiCA, EMR model) vs the measurements** → [report-uica.md](report-uica.md)

## Task 1 — 10 variants, one PLAN.md technique each (gcc 11)

Two families: scalar (attempt10/qcs base) and deep vectorized (attempt11/dvk_rka base, 4882 Mfinds/s,
347 GB/s at fill 10). Each variant has its own `builds/<v>/find_batch.S`. `classify.py` splits it into 15
instruction classes, statically and per find (execution counts from LBR).

| PLAN.md claim | evidence in the assembly | measured | verdict |
|---|---|---|---|
| andn saves a register copy | without it: +3.8 `mov`/find (mask copies before `and`) | +4.6 instr/find, −0.8 % | **confirmed** (gcc 11) |
| byte-offset ("direct address") ring saves shifts | index ring: +3 `shl`/find, +2 `inc/and` | −0.7 % f10, **−5.7 % f90** | **confirmed** |
| `{1to8}` memory-broadcast compare saves an instruction | scalar: −1 load, −1 `vpbroadcastq`, −1 p5 uop/find | scalar +1.5 %; deep −1.1 % (`kmovb` round trip); deep with flag-output asm (`D_embflag`): −0.5 instr/find, throughput within noise | **confirmed scalar**; on deep the instruction is saved but it was not a bottleneck |
| 128-bit result store fails on scalar due to register pressure | output cursor spilled: +3 loads, +1 store/find | **−5.0 % f90** | **confirmed**, cause = spill |
| 128-bit result store works on deep | 64 B assembly costs +2.3 instr/find | D_res512 −0.9…−1.3 % | **confirmed** |
| kaddb reduces port-5 pressure | `kaddb` and `kshiftlb` are both 1 uop on p5 | p5/find 9.89 vs 9.87, Δ noise | **refuted** |

Measurement fix along the way: per-instruction PEBS samples clump on Golden Cove, because several instructions
retire per cycle and the sample is attributed to one of them. The breakdown is therefore based on LBR counts
(`profile_lbr.py`), which match the counter-measured instructions per find.

## Task 2 — newer compilers

| | gcc 11 | gcc 15 | clang 21 |
|---|---|---|---|
| best scalar (S_base) f10 / f90 | 4494 / 2684 | **4616 / 2749** | 4492 / 2727 |
| best deep f10 / f90 | **4882 / 2862** (D_best) | 4837 / 2875 (D_and) | 4703 / 2830 (D_and) |
| andn asm (D_best vs D_and) | helps +0.8 % | neutral | **hurts −2.9 % / −8.5 %** |
| intrinsic kshift vs C `<<1` | helps slightly | neutral (gcc emits `kshiftlb`) | helps +1.3 % |
| `{1to8}` on deep | −1.1 % | −1.0 % | neutral (no `kmovb` round trip) |
| byte-offset ring | +0.7…5.7 % | +4.0…5.8 % | +5.7…6.8 % |

- The **instruction-selection tricks** depend on the compiler. gcc 15 makes andn and kshift redundant. clang
  emits andn from plain C, and the hand-written andn is harmful under clang. Its `"rm"` constraint makes clang
  store the operand to the stack and reload it through `andn`'s memory form, adding 3 stores/find.
  Changing the constraint to `"r"` should fix it (not measured).
- The **data-layout choices** (byte-offset ring, deep vectorization, RES128 on deep) help under every compiler.
  No compiler derives them on its own.
- Static function size is misleading (gcc 15 is 1.5× and clang 0.5× gcc 11's size), but dynamic instructions per
  find differ by < 10 %.

## Task 3 — uiCA

uiCA in throughput mode (EMR model) on each build's LBR hot path, 30 builds:

- Hot-path instruction count vs measured: Spearman ρ = **+0.99**. Port-5 uops: ρ = +0.78. Cycles: ρ = +0.75.
- Absolute cycles: uiCA predicts **~0.6×** the measured find_batch cycles. The rest is memory stall, which an
  all-L1-hit model cannot see. Within one family (differences < 2 %) the ranking is weak (ρ ≈ 0.4).
- uiCA reproduces the main results: deep is cheaper than scalar per find, **kaddb = kshiftlb** on both EMR and
  SKX, and `{1to8}` removes about 1 p5 uop per find.
- Running it required two workarounds in our wrapper (`uica/uica.py`). One adds aliases so andn is recognized
  (XED and uops.info name its iform differently). The other works around a renamer crash in the fork's Golden
  Cove 0-uop path, which crashed 12 of 30 hot paths (mostly clang 21). Both fixes belong upstream in cpu_simulator.

## Files

| path | what |
|---|---|
| `build_variant.sh` | one fresh build per variant (+ `CXX_SET=gcc15/clang21`), extracts `find_batch.S` |
| `classify.py` | static / dynamic / hot-path instruction classes for a `.S` |
| `profile.py`, `profile_lbr.py` | PEBS (function share) and LBR (per-instruction execution counts) profiles |
| `run_measure.sh`, `make_table.py` | measurement driver; tables `tables/T1.*` (gcc 11), `tables/T2.*` (gcc 15 / clang 21) |
| `compilers/` | nix store links for gcc 15 / clang 21 (`fetch.sh`) |
| `uica/uica.py`, `uica/hotpath.py`, `uica/compare.py` | uiCA wrapper, hot-path extraction, comparison (`uica/compare.md`) |
| `builds/<v>/` | binary, `find_batch.S`, `find_batch.lines.S`, compile command, macros, profiles |

Source changes outside this folder: `CMakeLists.txt` (3 new toggles), `cas_kht.hpp` (the toggles,
`noinline` on the scalar `find_batch` overload), `kvtypes.hpp` (clang `_bit_scan_forward` shim),
`bwgap/run_stream.py` (a25 workloads).
