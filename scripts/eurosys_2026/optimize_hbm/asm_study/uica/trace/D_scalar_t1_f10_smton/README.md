# D_scalar find_batch, 1 thread (cpu0), fill 10, SMT on: native trace + ground truth for uiCA

D_scalar = D_best (find_batch_d_best, DEEP_VECTORIZATION, attempt11/dvk_rka) rewritten with scalar loads, compares and
stores: `-DDEEP_FIND_SCALAR=ON` (DRAMHiT master 3974b959 "dsa_find", `find_batch_best_scalar`, `target("no-avx")`).
Built with `asm_study/build_variant.sh D_scalar`, gcc 11.3 (nix `.#build` shell). Sibling cpu64 online (idle, C-states off: it spins in POLL).
Measured 2026-12-17 on node0 (Xeon Max 9462), 2.7 GHz fixed, turbo off, C-states off,
hw prefetchers off (MSR 0x1a4 = 0x2f), table in HBM (node 2, 8 x 1 GiB pages). tools/uiCA at 6abdd9b.

The traced function is `find_batch_best_scalar` (noinline), not `find_batch` (now a 1-call wrapper).

| file | what |
|---|---|
| `D_scalar.dramhit` | the traced / measured binary (non-PIE) |
| `D_scalar_find_batch.bin` | raw bytes of `find_batch_best_scalar`, 0x469200 + 0xad4 (uiCA `-raw` input) |
| `D_scalar_find_batch.S` | its disassembly (670 instr) |
| `fn.txt` | function, start, size |
| `D_scalar.trc` | steptrace: 1,000,000 instructions (RIP + 16 GPRs each), 1000 ms after the first entry (find phase) |
| `state.json` | uiCA `-state`: trace backend, loopHead 208 (0xd0 = 0x4692d0, the 4-find loop), skip 50k, max 200k |
| `core.csv`, `unc.csv`, `perf_t0.txt`, `measure.log` | perf stat run (cpu0 core events + 32 HBM boxes, 200 ms intervals) |
| `ground_truth.json` | find-phase window of that run (`analyze_t1.py`) |
| `find_batch_share.json` | find_batch share of cycles/instructions (perf record, `share_t1.py`), instr/find from the trace |
| `control_D_best_*.json` | the same measurement of D_best, same machine and session (no trace) |
| `run_t1.sh`, `analyze_t1.py`, `share_t1.py`, `args.txt`, `env.txt`, `run.log`, `prof.log` | scripts, arguments, machine state, logs |

Command: `V=D_scalar LOOPHEAD=208 ./run_t1.sh f10_smton` (asm_study/uica/trace).

| per find | D_scalar | D_best (control) |
|---|---|---|
| cycles, find_batch only (cycle share x total) | **20.58** (24.33 x 0.846) | **14.79** (17.89 x 0.827) |
| find_batch instructions | 44.28 | 32.07 (archived trace) |
| Mfinds/s | 112.1 | 152.6 |
| fb_full / xq_full, % cycles | 42.8 / 0.1 | 59.4 / 3.5 |
| offcore reads in flight (U) / latency (W) | 16.58 / 351.3 | 22.79 / 354.6 |
| HBM read lines | 1.132 | 1.129 |

Notes:
- Not fully scalar: `target("no-avx")` still allows SSE, and gcc merged the dword {hash, key_id} stores of the re-queue
  and push into `movd` + `pinsrd` + `movq [m], xmm` (legacy SSE, 9 pinsrd in the function). The loads, compares and
  result stores are scalar.
- The span helpers (data/size/begin) are not inlined into the no-avx function (~6 out-of-range calls per find_batch call, outside the loop;
  they are the extra "returns" in run.log and are not in the trace).
- A uiCA round (passes through loopHead) is a 4-find step, plus a re-entry for each k=0 re-probe (rare at fill 10).
- Correctness: unittests/find_batch_test.cpp (every {id, value} checked, fills 10/50/90/99, absent keys, a ragged batch) passes
  for D_scalar and D_best; found == find_ops in this run.
