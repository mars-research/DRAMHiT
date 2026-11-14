# Timing-model-driven optimization of `find_batch` — design and implementation plan

Status: design only. Nothing here is built or measured yet. Statements marked **[checked]** were verified by
reading the code or running uiCA on the existing `uica/hot/*.o`; statements marked **[assumed]** need a spike.

Scope: input = the `find_batch` assembly of a build (`builds/<v>/dramhit`, D_best first); output = a table of
CPU-internal timing statistics from the simulator (`tools/uiCA` = cpu_simulator fork), a list of rewrites
derived from them, and a hardware verdict for each rewrite.

---

## 0. Summary of the position taken

1. **The statistic that matters most is which bound is binding.** Tasks 1–3 showed that at fill 10 the loop
   issues ~3.3 of 6 uops per core cycle and that removing instructions moves throughput ≤ 1 %. A tool that
   only prints port pressure will keep proposing rewrites that cannot help. The first thing the pipeline must
   output, per build and fill, is a three-way decomposition: core bound, miss-handling bound (fill buffers /
   outstanding misses / prefetch timeliness), HBM supply bound, and the predicted headroom of each.
2. **Headroom is best measured by counterfactual simulations**, not by slot accounting alone: re-run the same
   trace with one constraint removed (all loads L1, unlimited fill buffers, perfect prefetch timing, issue
   width ∞, port 5 unconstrained, no SMT sibling). The speed-up of each run is an upper bound on what any
   rewrite of that class can gain. A class whose headroom is below the measurement noise is not tried.
3. **The memory model needs real addresses, so the input must be an execution trace**, not the LBR hot path.
   The trace comes from single-stepping one thread of a real run on this machine (AVX-512 runs natively).
   The LBR hot path stays as the cheap core-side input and as a cross-check of the trace.
4. **The 64-thread machine is not simulated.** The simulator models one core (later: two hyperthreads). HBM
   latency under load enters as a measured boundary condition (a latency-vs-load "supply curve"), and the
   prediction is the intersection of that curve with the simulated per-core demand curve.
5. **One artifact for everything.** A rewritten function is injected into a copy of the `dramhit` binary
   (in-place patch of the function bytes). The same binary is used for the functional check, the new trace,
   and the hardware A/B. All existing scripts (`profile_lbr.py`, `classify.py`, `run_measure.sh`) work on it
   unchanged.
6. **Honesty rule:** every candidate gets a logged simulator prediction before it is measured; the ledger of
   predicted vs measured Δ cycles/find decides whether the simulator is allowed to filter candidates.

What I think is realistic to expect: at 64 threads / fill 10 the gain available to asm-level rewrites is
small (a few percent at most) unless a rewrite changes lines per find or fill-buffer usage. The larger and
more measurable effects are at fill 50/90 and in runs that do not saturate HBM. The plan is built so that the
tool says this itself, with numbers, instead of us finding out by hardware runs.

---

## 1. Which statistics explain this loop

### 1.1 The loop as a pipeline (D_best hot path, `uica/hot/D_best.s`)

Per 4-find pass (123 instructions, 129 issued uops):

| stage | code | memory touched |
|---|---|---|
| S0 push | `crc32 r,[rdx+..]` ×4, `andn`, `shl`, `prefetcht2 [htb+off]` ×4, 64 B store of 4 entries + 3 hash stores | input args (sequential), find-queue ring (L1), table line → L2 |
| S1 pre-pop, 24 entries ahead of tail | `andn ecx,esi,[fq+tail+0x180+8]`, `shl`, `prefetcht0 [htb+off]` | ring (L1), table line L2 → L1 |
| S2 pop | `mov r11d,[e+8]`, `andn`, `shl`, `vmovdqa64 zmm,[htb+off]`, `vpbroadcastq zmm,[e]`, `vpcmpequq`, `kortestb`, `je` | ring (L1), table line (should be L1) |
| S3 result | `vmovd [e+0xc]`, `kaddb`, `vpcompressq`, `vpunpcklqdq`, `vmovdqu [r9]`, `add r9,16` | result buffer |

Distances: S0→S2 = queue length (128 finds), S1→S2 = 24 finds. At 27.6 thread-cycles/find these are ~3500 and
~660 thread-cycles. Loop-carried chains are short (`tail`: add+and per find; `r9`, `rdx`, `head`), so finds
are independent and the limit is not a dependency chain.

Measured (T1, D_best, fill 10): 27.6 thread-cyc/find, 1.108 HBM lines/find, 24.9 thread-cyc per HBM line,
`l1d_pend_miss.fb_full` 67 % of cycles, 347 GB/s. Thread-cycles per HBM line stay at 24.9–26.6 for fills
10/50/90 while cycles/find go 27.6 → 44.8. So throughput tracks the line rate, and the fill buffers are full
two thirds of the time.

### 1.2 Statistics, ranked by expected explanatory power

**A. Bound decomposition (the headline).** For each (build, fill):

- `T_core`: cycles/find with every load an L1 hit (what classic uiCA gives today, but on the executed trace
  and with the SMT-halved resources of §3.4).
- `T_sim`: cycles/find with the memory model.
- counterfactual runs (same trace, one switch each), reported as headroom `1 − T_cf / T_sim`:

  | switch | meaning | rewrite class it bounds |
  |---|---|---|
  | `allL1` | every access hits L1 | (gives `T_core`) |
  | `nFB=∞` | no fill-buffer limit | prefetch hint / count / placement, FB hold time |
  | `pfIdeal` | every software prefetch completes instantly | prefetch distance and placement |
  | `lat×0.9`, `lat×1.1` | HBM latency ±10 % | elasticity to memory latency (demand curve, §3.5) |
  | `issue=∞` | no rename width limit | uop-count reduction, fusion |
  | `p5free` | port-5-only uops may use any ALU port | port-5 relief |
  | `robInf` | ROB/RS/LB/SB unlimited | window stalls: late loads, store-buffer pressure |
  | `noFwd` | spill reloads cost 0 | register-pressure / spill removal |
  | `brIdeal` (phase 6) | no misprediction | branchless reprobe handling |

  These are configuration switches in `MemSystem` / `MicroArchConfig`, not model extensions, so they are cheap.

**B. Per-load memory behaviour, by static instruction.** For every load, prefetch and (later) store
instruction: executions/find, level mix (SB-forwarded / L1 / FB-merge / L2 / LLC / DRAM), mean and p95
latency, fill-buffer wait, L2-queue wait, DRAM-queue wait. The key rows are the S2 bucket load (should be
100 % L1; any FB-merge/L2/DRAM share is a late prefetch) and the two prefetches.

**C. Prefetch timeliness.** For every demand load of a table line: `slack = t(load dispatch) − t(line arrives
in L1)` from the last prefetch of that line (negative = late, the load waits `−slack`), plus the prefetch→use
distance in cycles and in finds. Distribution (p5/p50/p95), share late, share "prefetched then evicted
before use", share of prefetches that were redundant (line already in the target level or in flight). The
same for S0→S1 (`prefetcht0` finding the line already in L2, or still in flight from the `prefetcht2`).

**D. Miss-level parallelism and queue occupancy over time.** Fill-buffer occupancy histogram and
full-fraction, split by request type (ld / t0 / t2) as FB-cycles per find; outstanding L2 misses (L2Q)
histogram; DRAM-server queue wait. Mean outstanding table misses per thread = line rate × latency: if this
sits at the cap, only lines/find or latency can change throughput.

**E. Window occupancy and issue-stall reasons.** Per cycle: uops issued (0..6) and, when fewer than 6, why:
ROB full, RS full, load buffer full, store buffer full, IDQ empty (front end). As slots/find, in the same
categories as top-down. Plus **ROB-head blame**: for each static instruction, cycles/find during which it was
the oldest unfinished uop, and what it was waiting for (memory data, fill buffer, port, operand).

**F. Per-instruction scheduling slack** (core side): `dep_wait = readyForDispatch − issued`,
`port_wait = dispatched − readyForDispatch`, `exec = executed − dispatched`, `retire_wait = retired − executed`,
port actually used, uop source (MITE/DSB/LSD), issued vs decoded uops (un-lamination), eliminated moves.
`port_wait` per port is what "port pressure" should mean; the per-port uop counts uiCA prints today do not
show whether anything waited.

**G. Critical path per pass.** Backtrack from the last-retiring uop of a pass through, at each uop, the input
that became ready last (operand, memory data, fill-buffer grant, port grant, issue time). Report the path's
composition: cycles in miss latency, FB wait, port wait, ALU latency, waiting to be issued. This says whether
a pass is late because of one late line or because the core could not issue the next prefetch in time.

**H. Trace-only statistics (no timing model).** Instructions/find and executions per static instruction (must
equal the LBR counts), distinct new cache lines per find by region (table / ring / input / result / stack),
reprobe rate, per-branch taken rate, stack loads and stores per find (spills). These are exact and available
on day one.

**I. Front end.** Uop source per instruction, DSB/LSD eligibility, and the same with the SMT-halved IDQ: the
D_best pass has 129 uops; uiCA runs it from the LSD because `IDQWidth = 144` is the one-thread value
(`microArchConfigs.py:184`). With both hyperthreads active the per-thread IDQ is half that, so on the real
machine this loop cannot be in the LSD and the "LSD: 21.00" bound does not apply. **[checked in the config;
the halving itself is the documented Golden Cove behaviour, not measured here]**

**J. Branch misprediction** (not modelled today). At fill 10 bad speculation is 0.2 % of slots, so it can be
ignored there. At fill 90 the reprobe branches are data-dependent and this is probably a first-order term.
The LBR records carry a mispredict flag per branch, so per-branch mispredict rates can be measured for free
(§4, P3).

### 1.3 What uiCA already computes but does not print **[checked]**

| statistic | where it already exists | what is missing |
|---|---|---|
| per-uop `issued`, `readyForDispatch`, `dispatched`, `executed`, `retired`, `addedToIDQ`, `actualPort`, `eliminated` | `Uop`, `FusedUop`, `LaminatedUop` (`uiCA.py:48–100`); all instances kept in `FrontEnd.allGeneratedInstrInstances` | aggregation per static instruction. `-json` dumps them per cycle (classic mode only; 0.4 s for D_best) |
| ROB / RS / IDQ / IQ occupancy over time | derivable from the timestamps; `generateHTMLGraph` (`uiCA.py:1926`) does exactly this for the plot | numbers instead of a plot; load/store-buffer occupancy |
| `RBFull`, `RSFull`, `LBFull`, `SBFull`, `IQFull`, `IDQFull` per cycle | `perfEvents`, set in `FrontEnd.cycle` (`uiCA.py:485–510`) | only four window-average fractions are reported (`reportExecution`, `uiCA.py:2265`); no per-cycle reason for "issued < 6" |
| per-access level, FB wait, L2Q wait, latency, time | `MemSystem.events` (`memsys.py`, tuple appended in `access()`) | the tuple has no instruction index, no line, no region; `summary()` aggregates per kind only |
| fill-buffer occupancy intervals | `MemSystem.fbLog` (`SlotResource.log`) | only `fb_full_frac`; no histogram, no split by request type; `L2Q` and `BQ` have no log |
| loads blocked for want of a fill buffer | `Uop.memFirstTry`, `Scheduler.blockedLoads`, `MemSystem.blockedCycles` | per instruction |
| store-to-load forwarding | `MemSystem.noteForwarded` (level `SB` events); `Renamer.concreteStoreDict` | per instruction |
| loop-carried dependency bound and its edges | `generateLatencyGraph` / `computeMaximumLatencyForGraph` (`facile.py:140, 242`) | printed only as "Dependencies: x" when it binds; edges only via `-depGraph` |
| core bounds (predecoder, decoder, DSB, LSD, issue, ports) | `facile.py`, `printBottlenecks` (`uiCA.py:1769`) | classic mode only; none for memory |
| uop source per instruction | `instrI.source`, `lamUop.uopSource` | in the table already; not in `-state` output |

In `-state` mode `runSimulation` returns through `reportExecution` before the `-trace`, `-graph` and `-json`
outputs are written (`uiCA.py:2180`), so none of the per-uop data is available there today. **[checked]**

### 1.4 What needs a model change (concrete hooks)

| # | change | where | size |
|---|---|---|---|
| H1 | Trace-driven `Execution` (no Unicorn): same interface as `execstate.Execution` (`offsets`, `rounds()`, `regions`, `bases`, `nInstructions`, `reg()`) reading a recorded trace | new `tracestate.py`; selected in `runSimulation` (`uiCA.py:2133`) by a new `-exectrace` option; factor the effective-address table (`Execution.__init__`, the `eaInfo` loop) into a shared function | 150 lines |
| H2 | Memory events carry `(instr index, line, region, request type, fb start/release, l2q start/release, dram wait, prefetch slack)` | `MemSystem.access()`; region lookup from `bases`/`regions`; a `lineHist[line] = (t_prefetch, hint, t_arrive)` dict updated where `inflightL1`/`inflightL2` are set | 60 lines |
| H3 | Occupancy logs for the L2 queue, the bypass queue and the DRAM server | `SlotResource(log=…)` for `self.L2Q`, `self.BQ`; `dStart − qStart` in `relQ` | 15 lines |
| H4 | Issue-stall reason per cycle and uops issued per cycle | `FrontEnd.cycle` at the issue check (`uiCA.py:489`): record which of `reorderBuffer.isFull()`, `scheduler.isFull()`, `lsq.lbFull()`, `lsq.sbFull()` blocked, else `len(issueUops)` and whether the IDQ was empty | 15 lines |
| H5 | Statistics collector run after the simulation over `allGeneratedInstrInstances`, `perfEvents`, `memSys.events`; writes one JSON (`-statsJson`) in both classic and `-state`/trace mode | new `stats.py`; called from `runSimulation` (classic branch) and `reportExecution` (`uiCA.py:2265`) | 350 lines |
| H6 | Region-level assumption `"assume": "L1" \| "L2"` for regions whose prefetching happens outside the traced code (input arguments are prefetched by the harness, `KEY_PF_DIST=64`) | `MemSystem.access()` early return per region | 15 lines |
| H7 | Counterfactual switches: `allL1`, `nFB=inf` (exists as a number), `pfIdeal`, `latScale`, and in `MicroArchConfig`: `issueWidth`, `RBWidth`…, a `p5free` port remap in `computeUopProperties` | `memsys.py` config keys; `microArchConfigs.py` overrides from the command line (`-uarchSet k=v`) | 60 lines |
| H8 | SMT-halved configuration `EMR_SMT2` (ROB 256, LB 96, SB 57, IDQ 72, RS and issue width shared: see §3.4) and a memory preset for this machine (`SPR_9462_HBM`) | `microArchConfigs.py`, `memsys.PRESETS` | 30 lines + calibration |
| H9 | Stores that miss the cache (RFO through the same FB/L2Q stations) | `Scheduler.dispatchUops` store-address path → `MemSystem.access(kind='st')`; today "Stores are not modelled" | 80 lines; only if H-statistics show result/ring stores leave L1 |
| H10 | Branch misprediction: outcome is in the trace (`instrI.taken`); a small predictor (or measured per-branch rates) decides which instances mispredict; penalty = stop issuing younger uops until the branch executes + refill delay | `TraceRoundGenerator` (`uiCA.py:1565`) marks instances; `FrontEnd.cycle` stalls | 120 lines; phase 6 |
| H11 | Two hyperthreads in one simulation: two `FrontEnd`/`Renamer`/`ReorderBuffer`/`LoadStoreQueue` sets sharing one `Scheduler` and one `MemSystem`, issue alternating | `runSimulation`; `FrontEnd.cycle` split into issue and `scheduler.cycle` | 250 lines, invasive; phase 6, only if §3.4's approximation fails |

Everything in §1.2 E, F, G can be computed after the fact from the per-uop timestamps (H5); only H2–H4 need
code in the simulation loop. ROB-head blame after the fact: walk fused uops in retirement order; uop `u` is
blamed for `max(0, u.executed − max(prev.retired, u.issued))` cycles, with the reason taken from which of its
terms (`memReady`, `memFirstTry`, `dispatched − readyForDispatch`, operand ready) was last.

---

## 2. From statistics to transformations

### 2.1 Rules

Each rule is "statistic shows Y ⇒ try Z", with the counterfactual that bounds the gain. Rules fire only if that
headroom exceeds the noise floor (§2.3).

| # | statistic and condition | transformation | bounded by |
|---|---|---|---|
| R1 | S2 bucket load: FB-merge + L2 + DRAM share > 2 %, or prefetch slack p5 < 0 | prefetch earlier: larger `FIND_PF_DIST`, longer find queue, or S1 moved before S2 in the pass | `pfIdeal` |
| R2 | slack p50 > 3× HBM latency and "prefetched then evicted" > 0, or t0 lines occupy L1 long before use | shorter distance; fewer lines parked in L1 | `pfIdeal`, L1 eviction count |
| R3 | fill buffers full > 50 % of cycles and one request type holds most FB-cycles/find | change that request: other hint for S0 (t2 holds an FB longest in the fitted model), drop S1 and let the S2 load hit L2 if the load has ≥ 16 cycles of retire slack, or issue S0 only | `nFB=∞`; R3 also removes ~5 uops/find if S1 goes |
| R4 | loads/prefetches blocked at dispatch for want of an FB (`memFirstTry`) ahead of demand loads | order the pass so demand loads are older than the prefetches that compete for FBs (the scheduler serves the oldest ready uop per port) | `nFB=∞` |
| R5 | ROB-head blame concentrated on one instruction with reason "memory" | if it is the bucket load → R1. If it is another load (global reload such as `mov rdi,[rip+hashtable]`, an input-argument load, a ring load) → hoist it, keep it in a register, or prefetch it | `robInf`, `allL1` |
| R6 | stack loads/stores per find > 0 on the hot path (trace), or SB-forwarded loads per find > 0 | remove the spill: free a register (fold a loop bound into the induction variable, use the memory form of `andn`/`cmp`, drop a duplicated constant). D_best keeps two loop bounds on the stack (`cmp [rsp],r12`, `cmp [rsp-0x18],rdx`: 2 loads per pass) | `noFwd` |
| R7 | `T_core/T_sim` > 0.8 (core-bound operating point) and issue slots are the tight resource | reduce issued uops: keep memory operands micro-fused (the indexed `andn ecx,esi,[r8+r12+8]` is issued as 2 uops; a base-only address would be 1), merge the four `mov r,0xffffffff` crc seeds, macro-fuse compare+branch | `issue=∞` |
| R8 | `port_wait` on port 5 > 0.5 cycle per p5 uop and `p5free` headroom above noise | move work off port 5: value extraction by `kmovb`+`tzcnt`+scalar load from the line (already in L1) instead of `kaddb`+`vpcompressq`(2 uops)+`vpunpcklqdq`; memory-form broadcast instead of GPR broadcast | `p5free` |
| R9 | loop-carried dependency bound within 20 % of `T_core` (`computeMaximumLatencyForGraph`) | split the chain: compute the 4 tail offsets from one base (`lea [rax+0x10·k]`, mask in parallel) | dependency bound |
| R10 | steady-state uops from MITE, or DSB limit binding, with the SMT IDQ size | re-align the loop head, shorten encodings, change the unroll factor (4-find pass vs 2 or 8) | front-end counterfactual (`simpleFrontEnd`) |
| R11 | store buffer full > 0, or store-commit is on the critical path | merge stores (as RES128 and the 64 B push block already do): build the hash dwords into the pushed block instead of 3 extra stores | `robInf` |
| R12 | lines/find by region above the minimum (trace) | data layout / access order at source level; this is the only class that moves an HBM-bound operating point | lines/find × supply bound |
| R13 | per-branch mispredict rate × executions/find > 0.02 (fill 90 reprobe branches) | branchless handling: always-push with a compress of the unfinished entries, or `cmov` on the ring cursor | `brIdeal` |
| R14 | outstanding table misses per thread at the cap and `T_core/T_sim` < 0.6 | stop: report "memory-bound; core-side rewrites predicted ≤ x %"; only R3, R12 remain | — |

R14 is a rule on purpose. Applied to tasks 1–2 it should have predicted the null results (kadd, D_embflag,
andn on deep at fill 10) without a hardware run; reproducing those nulls is a validation target (§3.3).

### 2.2 LLM in the loop

Input to the model for one iteration (`loop/context.md`, generated):

1. The annotated listing: one line per hot instruction with executions/find, issued uops, ports, `port_wait`,
   ROB-head blame, and for memory operands the level mix, latency and slack (`annotate.py`).
2. The bound decomposition and counterfactual headroom table for fills 10 and 90.
3. The rules that fired, with the instruction addresses involved.
4. Constraints: registers live into and out of the edited region, the find-queue entry layout, which regions
   may not change at the asm tier, the size budget of the patch.
5. The ledger of earlier candidates: what was tried, predicted, measured (so `kaddb` is not proposed again).

Output: a patch against the reassemblable function (`fb.s`), or a source-level change behind a new toggle, plus
a one-line hypothesis ("removes 2 stack loads per pass; expected −0.3 cyc/find at fill 90, 0 at fill 10").

Two tiers of change:
- **asm tier**: edit `fb.s`, inject (§4, P4). Turnaround seconds. For instruction selection, ordering,
  register allocation, addressing modes, alignment.
- **source tier**: `cas_kht.hpp` behind a toggle + `build_variant.sh`. Turnaround minutes. For prefetch
  distance and hint, queue length, entry layout, unroll factor. A winning asm-tier change is ported to the
  source tier before it counts as a result, because the patched binary is not something to keep.

### 2.3 Keeping it honest

Gates, in order; a candidate stops at the first failure:

| gate | check |
|---|---|
| G0 | assembles; patch fits; registers and stack pointer at the exits equal the original's convention |
| G1 | functional: 1-thread run prints `found == find_ops`; the result checksum equals the baseline's (add a checksum print to the harness, source tier); the candidate's trace touches the same sequence of table lines as the baseline's for the same seed |
| G2 | simulator: paired comparison on the same key sequence (same seed, same window); predicted Δ cycles/find recorded in the ledger **before** any hardware run. The simulator is deterministic, so its "noise" is its model error: predictions with \|Δ\| < 1 % are labelled "indistinguishable" |
| G3 | hardware: baseline and candidate interleaved (ABAB…, ≥ 5 reps each, same session), metric = thread-cycles/find at fills 10/50/90; a difference counts only if it exceeds 2× the pooled min–max spread. T1's cycles/find spread is 0.6 % where Mfinds/s spread is 2–4 %, which is why the metric is cycles/find |
| G4 | ledger: `loop/ledger.jsonl` row with prediction, measurement, verdict |

Controls:
- **Identity injection**: the unmodified function, round-tripped through `fb2asm.py` and injected, must measure
  within noise of the original binary. Run once per build family and after any change to the injector.
- **Filter audit**: while the ledger has fewer than ~15 measured candidates, G2 does not filter; every candidate
  that passes G1 is measured. After that, the simulator may skip candidates it predicts as "indistinguishable"
  only if its ledger sign agreement on measured-significant candidates is ≥ 80 % and it has produced no false
  "no gain" on a candidate that measured > 2 % better. One in five filtered candidates is still measured.
- The 30 existing builds count as the first ledger entries (retrospective predictions, marked as such).

---

## 3. Validation and calibration

### 3.1 What is compared

Per (build, fill), simulator vs hardware, all per find and per thread:

| quantity | hardware source | simulator | status |
|---|---|---|---|
| find_batch instructions/find, per-instruction executions | LBR (`prof_f10/addr_counts.json`), `fb_instr_find.json` | trace (exact) | have (fill 10) |
| uops issued/find | `uops_issued.any` (set `td`) × find_batch share | H5 | have (fill 10) |
| uops per port | sets `ports_a` (have), `ports_b` (missing) | H5 | partly |
| find_batch cycles/find | thread-cyc/find × find_batch **cycle** share | `T_sim` | cycle share missing: the profiles kept only the instruction share. `cycles:u` sample share from the LBR run gives it |
| fill buffers full, fraction of cycles | `l1d_pend_miss.fb_full` (T1 `fbf`) | FB histogram | have |
| FB occupancy/find, cycles with a miss pending | `l1d_pend_miss.pending`, `.pending_cycles` (set `fb`) | FB log | to measure |
| outstanding L2 misses, latency per miss | `offcore_requests_outstanding.data_rd` / `offcore_requests.data_rd`, cmask variants as in `tests/results/counter_survey.md` | L2Q log (H3) | to measure |
| bucket-load level mix | `mem_load_retired.fb_hit`, `.l1_miss`, `.l2_miss`, `load_hit_prefetch.swpf` (set `swpf`) | H2 | to measure |
| per-load latency distribution | `mem_trans_retired.load_latency` sampling (by data address and IP; precise for loads, unlike the instruction PEBS that clumped) | H2 | to measure |
| software prefetches by type, L2 hits/misses | `sw_prefetch_access.*`, `l2_rqsts.swpf_miss/hit` (sets `swpf`, `l2`) | H2 | to measure |
| stall cycles | `cycle_activity.stalls_total`, `.stalls_l1d_miss`, `resource_stalls.sb` (set `stall`) | H4, ROB-head blame | to measure |
| slot split | `topdown.memory_bound_slots`, `.backend_bound_slots` (set `td`, have at fill 10) | H4 | have (fill 10) |
| forwarding blocks | `ld_blocks.store_forward` (set `fwd`) | not modelled (exact-address forwarding only) | check it is ~0 |
| mispredicts per branch | LBR mispredict flags | H10 | to extract |
| HBM latency under load | CHA TOR occupancy / inserts (`--cha-set lat`), RPQ occupancy (`hbmq`) | boundary condition | to measure for these builds |

Note there is no ROB-full / RS-full / load-buffer-full event on this core (counter survey), so E's categories
are validated only through `stalls_total`, `stalls_l1d_miss`, `resource_stalls.sb` and top-down.

### 3.2 Order of validation (each step isolates one source of error)

1. **Trace vs LBR** (no timing): instructions/find within 2 %; per-instruction execution counts ρ > 0.99.
   Failing this means the trace window or the 1-thread run is not representative.
2. **Core model on the trace, `allL1`**: uops/find within 3 % and per-port within 10 % of the counters at
   fill 10. Port numbers are thread-level counters and need no SMT model.
3. **Memory model on single-thread kernels on this machine**: re-run `tools/uiCA/tests` (`measure.py` with
   memory bound to the HBM node) to get `ground_truth_hbm.json`, fit the preset (`fit_fb.py`). Add kernels for
   the actual pattern: `pf_t2_t0_ld` (t2 at distance 128, t0 at 24, then the load) and a ring-buffered
   variant. The fork's current worst cases are exactly "prefetch then load of the same line" (pf_t2 −24 %,
   pf_t0 −16 %), which is DRAMHiT's pattern, so this step has to bring those under 10 % before anything else
   is believed. The fill-buffer-busy bypass (`fbBusyBypass`), which the counters support but which fits
   worse today, is the first thing to revisit.
4. **`find_batch`, one thread per core, HBM not saturated** (e.g. 8 and 16 threads on separate cores, sibling
   idle): this is the configuration the simulator models. Compare cycles/find and the §3.1 counters for
   D_best, S_base, D_and, S_idx, D_best_clang21 at fills 10 and 90.
5. **Two hyperthreads, HBM not saturated** (16 threads on 8 cores): validates the SMT treatment (§3.4).
6. **64 threads**: with the supply curve (§3.5).

Steps 4 and 5 are new measurements; they are where the model can actually be right or wrong on its own terms,
and where rewrites show larger effects than at the saturated point.

### 3.3 Acceptance thresholds

- Absolute: `T_sim` within ±10 % of measured find_batch cycles/find for the anchor builds at step 4, ±15 % at
  steps 5–6.
- Counters: fb_full fraction within 10 points; bucket-load L1-hit share within 5 points; FB occupancy and
  outstanding misses per find within 20 %.
- Ranking over the 30 builds at fill 10 (64 threads): Spearman ≥ 0.85 overall (classic uiCA: 0.75).
- Pairs with a measured difference above noise must get the right sign, at least 8 of these 10: deep vs
  scalar base (+8.6 % f10); S_idx vs S_base (−5.7 % f90); S_res128 vs S_base (−5.0 % f90); D_best_clang21 vs
  D_and_clang21 (−2.9 % f10, −8.5 % f90); D_res512 vs D_best (f90); S_idx_clang21 vs S_base_clang21;
  S_embcast vs S_base (+1.5 % f10); D_best_clang21 vs D_best; D_res512_clang21 vs D_best_clang21;
  S_base_gcc15 vs S_base.
- Pairs measured within noise must be predicted within ±1.5 %: D_kshift, D_embcast, D_embflag vs D_best at
  fill 10; D_and vs D_best under gcc 15.
- If the thresholds at step 4 are met but 6 is not, the simulator is used for explanation and for ranking in
  the unsaturated configuration, and 64-thread claims rest on hardware only.
- If step 4 fails, the tool is reduced to the trace statistics (H) plus the core floor, and no candidate is
  filtered by simulation.

### 3.4 Two hyperthreads per core

Shared between siblings: issue width, execution ports, the scheduler, fill buffers (16), the L2 miss queue.
Split per thread: ROB, load buffer, store buffer, IDQ.

First approximation, `EMR_SMT2` (H8): simulate one thread with the split structures halved (ROB 256, LB 96,
SB 57, IDQ 72), and the shared ones halved too (`nFB = 8`, `nL2Q = 24`, issue on alternate cycles, i.e. 3/cycle
average with a 6-wide burst every other cycle; ports unchanged). Halving shared resources assumes the two
siblings behave identically, which is true here (same code, same phase mix).

Where this is wrong: a shared pool of 16 with two bursty users behaves better than two pools of 8, and port
contention between siblings is not captured. Step 5 measures the error. If it is outside the thresholds, do
H11 (two front ends, one scheduler and one memory system, second thread fed the same trace shifted by half its
length).

### 3.5 64 threads and HBM contention: supply and demand

A single-core simulation cannot produce HBM latency under 64-thread load, and should not try. Instead:

- **Demand curve** (simulator): per-core line rate `X(L)` as a function of the memory latency `L`, from three
  runs (`lat×0.9`, `×1`, `×1.1` or a wider sweep). This also yields the elasticity `d ln T / d ln L`, itself a
  useful statistic (0 = core-bound, 1 = fully latency-bound).
- **Supply curve** (hardware): latency seen by an L2 miss as a function of total HBM line rate, `L(B)`, from
  CHA TOR occupancy / inserts over a thread-count sweep of D_best (8…64 threads, three fills). The bwgap
  experiments already have the `lat` and `hbmq` event sets (`runlib.CHA_SETS`); earlier experiments
  (`analyze_e40.py`) may already contain usable points.
- **Prediction**: the operating point is where `32 · X(L) = B` and `L = L(B)`. A rewrite shifts the demand
  curve; the supply curve stays. Near saturation the supply curve is steep, so a large shift in demand gives
  a small shift in throughput, which is the measured behaviour at fill 10.

This keeps the circularity out: the per-thread bandwidth share is not an input, the supply curve is, and it is
measured once, independent of the variant. The assumption to verify is that the supply curve does not depend
on the variant (same line size, same read-only access; should hold for finds).

What remains unmodelled: mesh/die-to-die congestion specific to a traffic pattern, clock variation (handled
by using cycles), and the insert phase.

---

## 4. Implementation plan

New code lives in `asm_study/topt/` (drivers, DRAMHiT side) and on a branch of the `tools/uiCA` submodule
(simulator changes). File names below are proposals.

### Phase 0 — groundwork (1 day)

- Move the two wrapper fixes out of `uica/uica.py` into the fork (andn `VGPR` aliases at instruction-data
  load; the renamer fix is already on `fix-rename-exec-alias`), so later code can import `uiCA` normally.
- `topt/README.md` is not needed; this file is the design.
- Deliverable: `uica/hotpath.py` output unchanged for the 30 builds with the wrapper patches removed.

### Phase 1 — core-side statistics from what exists (2–3 days) → milestone M1a

- `tools/uiCA/stats.py` (H5): `collect(instructions, frontEnd, perfEvents, memSys, window) -> dict`, and
  `-statsJson <file>` in `main()`. Works in classic mode first.
- `topt/annotate.py <stats.json> [--find-batch-S …]` → annotated listing (text) for people and for the LLM.
- `topt/stats_table.py <builds…>` → `tables/S1.json`, `tables/S1.md`.
- Run on the existing `uica/hot/<v>.o` (no new input needed).
- **M1a deliverable**: for all 30 builds, per instruction: issued uops, port, `dep_wait`, `port_wait`, source;
  per build: issue-slot use, port-5 wait, dependency bound, front-end source under `IDQWidth` 144 and 72.

`stats.json` schema (same in every mode):

```
{ "meta":   {build, fill, arch, mem_preset, mode: classic|trace, window: {finds, cycles}, switches: {...}},
  "bounds": {T_sim, T_core, counterfactual: {name: T}, elasticity_lat},
  "per_find": {instr, uops_issued, uops_port: {p: n}, lines: {region: n}, stack_ld, stack_st, fwd_ld},
  "slots":  {issued, rob_full, rs_full, lb_full, sb_full, fe_empty},            # fractions of issue slots
  "occupancy": {rob|rs|lb|sb|fb|l2q: {mean, p50, p95, full_frac, hist}, fb_by_type: {ld,t0,t2}},
  "instr":  [ {idx, addr, asm, exec_per_find, uops, ports, source, dep_wait, port_wait, retire_wait,
               rob_head_cycles_per_find, rob_head_reason: {mem,fb,port,dep},
               mem: {kind, region, level: {SB,L1,FB,L2,LLC,DRAM}, lat_mean, lat_p95, fb_wait, l2q_wait,
                     slack: {p5,p50,p95,late_frac}, redundant_frac}} ],
  "critical_path": {mem, fb_wait, port_wait, alu, issue_wait},                  # cycles per pass
  "branches": [ {idx, taken_frac, mispredict_frac} ] }
```

### Phase 2 — execution trace input (4–5 days) → milestone M1b

Input path decision: the memory statistics need per-instance addresses; the LBR hot path has none, and
inventing them would have to reproduce the hash→queue→prefetch→load correspondence, i.e. execute the code. So:
native trace for everything memory-related; LBR for cross-checking and for the M1a table.

- `topt/trace/fbtrace.py` (prototype with gdb's Python API, gdb 12.1 is in the dev shell) then
  `topt/trace/fbtrace.c` (ptrace) if stepping speed matters.
  - Starts `dramhit` as its child (ptrace scope is 1 on this node, so tracing a child needs no sudo; whether
    `dramhit` itself needs privileges for the HBM binding is to be checked **[assumed not]**).
  - Normal 64-thread command line. Finds are read-only after the insert phase, so the other threads can run
    free while one worker is stepped; the functional trace of the stepped thread is unaffected.
  - Breakpoint at the `find_batch` symbol (`syms.txt`), in one worker thread. Skip `--skip-calls` calls
    (default 64: the ring is in steady state after two), then single-step `--calls` whole calls (default 64
    calls = 4096 finds ≈ 135 k instructions for D_best at fill 10), recording per step the instruction
    offset and the 16 GPRs. The function has no calls and no jumps out of itself **[checked for D_best]**;
    the tracer asserts this and steps over anything else.
  - Effective addresses use GPRs only. The tracer refuses functions with VSIB (gather/scatter) operands.
    Masked vector memory operands are treated as full-width accesses.
  - Output `builds/<v>/trace_f<fill>/trace.bin` (records: `u32 offset, u64 gpr[16]`) and `trace.meta.json`
    (`md5` of the binary, symbol, start, size, calls, finds, seed, memory regions from `/proc/<pid>/maps`
    and from the values of `hashtable`, the ring base, the argument and result pointers; `loop_head` =
    target of the most-executed backward branch).
- `tools/uiCA/tracestate.py` (H1): `TraceExecution(metaPath, instructions)`; code bytes for uiCA come from the
  binary (`objcopy`/`dd` of `[start, start+size)`, passed with `-raw`). Regions and their assumptions
  (`table`: cold; `ring`, `stack`: warm; `input`, `result`: `assume` per H6) come from the meta file plus
  `topt/regions.json`.
- H2, H3, H4, H6 in the fork; H5 extended to trace mode.
- `topt/sim.py <build> --fill F [--switch k=v …]` → `builds/<v>/sim_f<F>/stats.json`; runs the counterfactual
  set in parallel processes.
- Tests in the fork: `tests/test_tracestate.py` — record a trace of an existing scalar kernel (`pf_t0`) with
  the tracer, simulate it through `-exectrace`, require the same result as `-state` with Unicorn.

**M1b deliverable (the first milestone of the request):**
`topt/run_stats.sh D_best` produces `builds/D_best/sim_f10/stats.json` and its row in `tables/S1.md`; then the
same for the 11 task-1 builds and the 20 task-2 builds, fills 10 and 90. Acceptance for M1b:
1. trace instructions/find within 2 % of `fb_instr_find.json` and per-instruction counts ρ > 0.99 vs LBR;
2. `allL1` uops/find within 3 % of the measured `uops_issued` share;
3. the table has, per build: `T_sim`, `T_core`, the counterfactual headrooms, FB full fraction, bucket-load
   level mix, prefetch slack p5/p50, lines/find by region, stack loads/find, top-3 ROB-head instructions.
At M1b the memory preset is still the d760 one with the latency replaced by a rough HBM number, so absolute
cycles are not yet meaningful; the milestone is the pipeline and the trace-exact columns.

Simulation cost: classic mode runs ~500 cycles in 0.4 s including start-up. Trace mode speed with the memory
model was not measured here (the fork's test objects are not built on this node) **[assumed ~3–10 k
cycles/s]**; 4096 finds ≈ 60–110 k core cycles, so roughly 10–40 s per run, times ~10 counterfactuals in
parallel.

### Phase 3 — calibration and validation (5–7 days, most of it machine time)

- `tools/uiCA/tests`: ground truth on this machine with memory on the HBM node; new kernels `pf_t2_t0_ld`,
  `pf_ring`; SMT pairs (two siblings running the same kernel). Preset `SPR_9462_HBM`; `EMR_SMT2`.
- `topt/measure_counters.sh`: the §3.1 "to measure" sets (`fb`, `swpf`, `stall`, `l2`, `ports_b`, `fwd`,
  CHA `lat`) for the anchor builds at fills 10/90 and the thread counts of §3.2; `profile_lbr.py` extended to
  keep the find_batch cycle share and per-branch mispredict counts (it currently deletes `lbr.data`).
- `topt/supply_curve.py` → `tables/supply_curve.json`.
- `topt/validate.py` → `uica/validate.md`: the §3.1 table per anchor, the §3.3 thresholds with pass/fail.
- Decision point: thresholds met at which step (§3.3) → what the simulator may be used for.

### Phase 4 — re-injection (3–4 days)

How `find_batch.S` exists today: `build_variant.sh` objdumps the symbol range of the linked `dramhit`. The
build is LTO (`-flto -fno-fat-lto-objects`), and the function is a link-time clone
(`…find_batch…constprop.0`, local symbol, 0xaef bytes in D_best) **[checked]**. So there is no compiler `.s`
of this function to edit: the per-TU compile emits bytecode, and the code is generated at link time. Getting
the link-time assembly out of gcc (`-save-temps` through the LTO wrapper) may work **[assumed, untested]** but
ties the tool to one compiler. The dev-shell gcc 11 binaries are non-PIE and the function references only
three globals RIP-relative, no calls, no outside jumps **[checked]**, which makes a binary-level route simple:

- `topt/inject/fb2asm.py <build>` → `builds/<v>/fb.s`: reassemblable source from `find_batch.S` + the bytes:
  local labels for every branch target, `.set` absolute symbols for the referenced globals, original
  alignment of the loop heads kept as `.p2align` directives. Round-trip test: assembling `fb.s` at the
  original address must reproduce the original bytes exactly.
- `topt/inject/inject.py <build> <fb.s> <new variant name>` → `builds/<name>/dramhit`:
  assemble and link `fb.s` at the function's original address (`ld -Ttext=<start>` with the `.set` symbols),
  `objcopy -O binary`, check `size ≤ original size + padding to the next symbol`, write the bytes over the
  function in a copy of the binary, fill the rest with `int3`. Then regenerate `find_batch.S`, `syms.txt`,
  `md5.txt` exactly as `build_variant.sh` does, and record `parent`, the patch and the hypothesis in
  `builds/<name>/candidate.json`. Because the symbol address and name do not change, `profile_lbr.py`,
  `classify.py`, `hotpath.py`, `run_measure.sh` and the tracer work on the new directory as they are.
- Fallback when the rewrite is larger than the original: an `LD_PRELOAD` library that holds the new function
  and writes a jump at the old entry in its constructor. Not built unless needed.
- PIE builds (gcc 15 / clang 21 from nix): rebuild them with `-no-pie` for asm-tier work, or use the source
  tier. Not handled by the injector.
- `topt/inject/check.py <build>`: G0 and G1 of §2.3 (run, `found == find_ops`, checksum, table-line sequence
  equal to the parent's trace).
- Source tier: unchanged, `build_variant.sh` with a new toggle; add a `-D` passthrough so prefetch distance,
  queue length and hints can be set per variant without editing the script.
- **Deliverables**: byte-exact round trip for all 11 gcc 11 builds; identity-injection control measured
  within noise for D_best and S_base; one known rewrite reproduced through the injector (apply D_kshift's
  4-instruction difference to D_best's `fb.s` and get D_kshift's bytes).

### Phase 5 — rules, loop, first campaign (4–6 days + machine time)

- `topt/rules.py <stats.json…>` → `findings.json`: the §2.1 rules with thresholds, each finding carrying the
  instruction indices, the statistic values and the bounding headroom.
- `topt/loop/context.py` → `context.md` (§2.2); `topt/loop/run_candidate.sh <parent> <fb.s|toggle>`: inject or
  build → check → trace → simulate (paired with the parent) → append the prediction to `ledger.jsonl` →
  (on request) `run_measure.sh` interleaved with the parent → append the measurement.
- `topt/loop/ledger.py` → `uica/ledger.md`: predicted vs measured, sign agreement, the filter audit.
- First campaign, in this order, because it starts where the statistics say there is room:
  1. retrospective: the 30 builds as ledger entries;
  2. source-tier prefetch schedule around D_best (distance, hint, S1 dropped) — cheap on hardware too, so it
     doubles as a test of the simulator's memory side;
  3. asm-tier rewrites that the rules produce for D_best at fill 90 and in the unsaturated configuration;
  4. the same for the best scalar and the gcc 15 / clang 21 deep builds (rebuilt non-PIE).

### Phase 6 — model extensions, only on evidence (each 3–5 days)

- H10 branch misprediction, if fill-90 predictions miss and LBR shows mispredicts on the reprobe branches.
- H9 store misses, if the trace shows result or ring stores leaving L1.
- H11 two-thread simulation, if step 5 of §3.2 fails with `EMR_SMT2`.
- Tracing the harness loop together with `find_batch` (two code ranges in one trace), if the find_batch cycle
  share turns out to vary between variants.

Total to a working loop (phases 0–5): roughly 4–5 working weeks, of which about one is machine time that can
run unattended.

---

## 5. Risks, open questions, and what not to build

### Risks

1. **The fork's memory model is weakest on our pattern.** Prefetch-then-load is its largest error (−16 %,
   −24 %), and the fill-buffer service times are fitted constants from a DDR5 machine, not mechanisms. The
   fill-buffer statistics (R3, R4) depend directly on them. Mitigation: §3.2 step 3 before trusting any FB
   number; treat FB-related findings as hypotheses for a cheap hardware test (prefetch schedule is a build
   flag).
2. **At 64 threads / fill 10 there may be nothing to find.** If the operating point is on the steep part of
   the HBM supply curve, the only levers are lines/find and whatever lets the same line rate cost fewer
   core cycles (which does not raise throughput, only frees the sibling). The plan's answer is to say so
   with numbers and to move attention to fill 50/90 and unsaturated runs; it is not a way around it.
3. **Whether fill 10 is bandwidth-bound or miss-queue-bound is not settled.** Per-core demand is one line per
   12.4 core cycles; with a loaded latency of ~300–600 cycles that is 24–48 outstanding misses per core, the
   same range as the core's own limit (≈ 25 outstanding L2 misses measured on d760, 48 nominal). The two
   explanations call for different rewrites (R12 vs R3). The supply curve and the outstanding-miss counters
   in phase 3 decide it.
4. **SMT approximation.** Halving shared pools may be off by more than the differences we want to resolve.
   Step 5 of §3.2 measures it; H11 is the costly fallback.
5. **Trace representativeness.** 4096 finds from one thread; fill-90 control flow varies more. Check by
   comparing two windows and by the LBR cross-check; lengthen the window if they differ by > 1 %.
6. **Harness effects outside the traced function.** Input-argument prefetching happens in the caller; H6
   assumes it is timely. If the input stream is in fact late, the simulator will not see it. The per-load
   latency sampling in phase 3 checks the `crc32 r,[rdx+..]` loads.
7. **Injection changes more than the edit.** Code alignment and DSB packing can move performance by a
   percent on their own. The identity control and keeping loop-head alignment are the guard; candidates
   whose only predicted effect is front-end should also be measured at two alignments.
8. **Functional equivalence is tested, not proven.** `found == find_ops`, a checksum and the table-line
   sequence catch wrong lookups; they do not catch a bug on a path the workload never takes (wrap-around of
   the ring at an odd phase, short final batch). Keep rewrites inside the hot region and leave cold paths
   byte-identical; run the repository's functional tests on a source-tier port before keeping anything.
9. **Unverified mechanics**: ptrace/gdb stepping of a thread inside a 64-thread `dramhit` bound to HBM;
   simulation speed in trace mode; memory use of keeping every uop of a 100 k-instruction trace
   (`allGeneratedInstrInstances` is never pruned); gcc LTO assembly extraction (only needed if the binary
   route is abandoned).
10. **Overfitting the simulator to 30 builds.** Parameters are fitted on the kernel tests (phase 3 step 3),
    never on the find_batch builds; the builds are validation only.

### Not worth doing

- Making Unicorn/QEMU execute AVX-512, or adding another emulator as the execution backend. The native trace
  is exact and cheap. (Intel SDE would be a fine second trace producer for machines without AVX-512, through
  the same trace format; not needed now.)
- Simulating 64 threads, the mesh or the HBM controllers. Boundary condition instead (§3.5).
- Further instruction-selection searches at fill 10 (kadd/kshift style), or a superoptimizer over the loop
  body. Measured null three times; R14 exists to stop this.
- Extending the HTML `-trace` and plotly `-graph` outputs to trace mode. The consumers are a table and an LLM;
  JSON is enough.
- Using `facile.py`'s analytic bounds for the memory side. They are core bounds; keep them as the
  cross-check of `T_core`.
- General binary rewriting (BOLT, DynamoRIO, e9patch) for injection. The function is self-contained and the
  binary non-PIE; an in-place patch is sufficient.
- Per-instruction PEBS on `instructions` for attribution (already shown to clump). Load-latency sampling is
  the exception and is used.
- A prefetch-distance search driven by the simulator. The hardware sweep is a build flag and minutes of
  machine time; the simulator's role there is to explain the optimum, and that sweep is a validation set.
