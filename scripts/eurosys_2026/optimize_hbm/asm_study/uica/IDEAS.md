# Timing-driven ideas for D_best's find_batch (deep path)

Evidence: `builds/D_best/sim_f10/uica.txt`, `builds/D_best/sim_f90/uica.txt` (native ptrace trace of one worker in the
real 64-thread run, replayed through uiCA + memsys `EMR_d760`, one thread, 16 fill buffers).

What the model says:
- Per find at fill 10: 1 `prefetcht2` to DRAM (push), 1 `prefetcht0` that finds the line in L2 (pop, 24 entries
  ahead), 7 demand loads, all L1 hits (latency 5). Fill 90 (mid find phase): 3 lines per find, same split.
- Fill buffers are full 98 % of cycles. Every prefetch waits 31-35 cycles for an FB; nothing else waits on a port
  (p5 dispatch waits 0-2 cycles). Other instructions wait ~100 cycles to retire behind the prefetches; ROB full 35 %.
- cycles/find = lines/find x (FB hold of t2 to DRAM, 122 fitted, + L2->L1 refill ~16) / 16 FBs = 8.63 (fill 10),
  25.9 (fill 90 at 3 lines/find). nFB 8 / 16 / 32 -> 17.2 / 8.63 / 6.6 cycles/find.
- All six task-1 deep variants simulate at 8.62-8.64 (measured 13.82-13.95 core cyc/find, all within noise).
  Measured is ~1.6x the simulated: one thread vs two hyperthreads sharing 16 FBs, DDR5-fitted hold times vs HBM.

The 10 ideas (model prediction in brackets):

1. **VAL_LOAD** - value from the cache line instead of the zmm: `kmovb; tzcnt; vpinsrq xmm, xmm, [bkt+lane*8+8], 1`
   instead of `kaddb; vpcompressq (2 p5); vpunpcklqdq (p5)`. The line is in L1 (it was just loaded), so the load
   needs no FB. [-3 p5 / +1 load +2 p0/p1 per hit: null in the FB-bound model; throughput-mode uiCA would predict
   a gain]
2. **NO_POP_T0** - drop the pop-time `prefetcht0` (24 ahead); the demand `vmovdqa64` refills L2->L1 itself.
   [same FB time per line (the refill needs an FB either way); removes 1 prefetch that blocks retirement while it
   waits for an FB, and 1 instr/find; the demand load then waits ~16 cycles for L2 -> small or null]
3. **PUSH_T0** - push with `prefetcht0` (DRAM -> L1 directly), drop the pop-time `prefetcht0`: one FB request per
   line instead of two. [model: t0 to DRAM holds the FB 172 cycles vs 122 + 16 for t2 + refill -> ~+25 % worse.
   This is the model's least certain parameter (fitted on DDR5; its pf_t2 test is off by -24 %). If on HBM a t2
   holds its FB until the data reaches L2, PUSH_T0 wins instead.]
4. **REPROBE_T0** - reprobes push back with `prefetcht0` instead of `prefetcht2`, keep the pop t0. [fill 90 only;
   same trade as 3 for the reprobed lines]
5. **POP_T1** - pop-time prefetch as `prefetcht1`: to a line already in L2 it needs no FB in the model, so the FB
   is only taken by the demand load. [same as 2 in FB time, keeps a cheap hint; null]
6. **SPREAD_PUSH_PF** - interleave the 4 push `prefetcht2` with the 4 pops instead of a burst of 4.
   [the model is throughput-bound on FBs, so the burst only shifts waits: null]
7. **BOUNDS_IN_REG** - `cmp [rsp],r12` / `cmp [rsp-0x18],rdx` reload loop bounds from the stack (0.17 SB forwards).
   [tiny, null]
8. **PF_DIST** - pop-time prefetch distance 24 -> 8/48. [a build flag; the line is already in L2 at both; null]
9. **KEYID_REG** - keep key_id/key from one 16 B ring load (`vmovdqa xmm,[entry]`) instead of 3 loads
   (`mov r11d,[e+8]`, `vpbroadcastq [e]`, `vmovd [e+0xc]`). [-2 L1 loads per find, +shuffles; null]
10. **ADJ_LINE_PF** (fill 90) - when a bucket is full, the reprobe line is the adjacent 64 B line; prefetch it at
    the first probe whenever the first line has <= 1 free slot (needs the line, i.e. at pop time - too late to
    help this probe, but saves the next pass through the 128-entry ring). [fewer passes, not fewer lines: null on
    FB time]

## Review (independent, Fable 5.2) - main corrections
- SMT does not explain the 1.6x gap (FBs are shared, so an FB-bound core delivers the same lines per core-cycle with
  one or two threads). Measured fb_full is 67 % (f10) / 56 % (f90), not 98 %: the hardware is not FB-saturated.
- The fill-90 trace window (3.0 lines/find) is not representative (measured 1.69); fill-90 sims are not comparable
  across builds until several windows are averaged.
- Idea 10 is wrong for this build: UNIFORM_HT_SUPPORT makes the reprobe line crc32(hash), not the adjacent line.
- Its top 3: NO_KEY_BIND=1 (bandwidth vs per-core bound), PUSH_T0 keeping the pop t0, NO_POP_T0.

## Results (bwgap/logs/asm_T3: 6 configs interleaved, fills 10/90, 3 reps; core cycles/find, median [min-max])

| variant | sim Δ f10 | HW f10 | HW Δ f10 | HW Δ f90 | HW fb_full f10 |
|---|---|---|---|---|---|
| D_best | - | 13.85 [13.85-13.92] | - | - (22.28) | 67 % |
| D_valload (idea 1) | -1.6 % | 14.38 [14.38-14.77] | **+3.9 %** | **+8.2 %** | 64 % |
| D_nopopt0 (idea 2) | +1.0 % | 14.77 [14.74-15.15] | **+6.7 %** | **+20.7 %** | 58 % |
| D_pusht0 (idea 3) | +24 % | 19.53 | **+41 %** | **+32 %** | 81 % |
| D_pusht0k (review B) | +22 % | 21.95 | **+58.5 %** | **+27 %** | 81 % |
| D_best, NO_KEY_BIND=1 (review A) | n/a | 13.61 | -1.7 % | -1.3 % | 67 % |

Diagnosis (perf stat, whole run, fill 10, D_best = 7.96e11 cycles, ~215 M finds):
- valload: +5.6 % instructions, +3.7 % cycles; mispredicts, machine clears, load blocks, load-bound cycles unchanged.
  Its cost tracks the extra hit-path instructions, which the 1-thread model absorbs in front-end slack.
- nopopt0: exe_activity.bound_on_loads +68 % (+1.48e11 cycles, more than the +5.4e10 cycle loss): the bucket load's
  L2 refill latency is exposed (much longer than the model's fixed 16 cycles under HBM load). Mispredict recovery
  +4.3e7 cycles only.
- NO_KEY_BIND: removing ~11 % of HBM lines gains 1.7 % -> per-core bound, not socket HBM bandwidth.

Model vs hardware: sign right for PUSH_T0 (t0 to DRAM holds its FB much longer than t2 + refill; magnitude 2x
under-predicted), wrong for VAL_LOAD and NO_POP_T0 (predicted null). No single config reproduces all four:
halved window + 24 FBs (fb_full 68 % like HW) still predicts valload -1.4 %, nopopt0 0 %; also halving the front
end (issue 3, DSB 4, retire 4) gets valload right (+7 %) but nopopt0 (-17 %) and pusht0 wrong.
Missing in the model: L2 latency under load, SMT front-end sharing, and HBM-calibrated FB hold times.

Answer to the register-vs-memory question: take the value from the zmm (vpcompressq). Reloading it from the
L1-resident line costs 3.9 % (f10) / 8.2 % (f90) on hardware. D_best stays the best of all variants tried.
