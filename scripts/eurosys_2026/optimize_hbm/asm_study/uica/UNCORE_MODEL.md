# uiCA uncore model: what limits a core, and what bigger structures would buy

**Current model: the pool model (section 1). The credit model (section 2) is superseded; kept for the record.**

## 1. Pool model (memsys preset `XMAX_hbm_pool`, uiCA f49932a; `fit_pool.py`, `whatif_pool.py`)

### Tests that decided it
- Memory latency (`bwgap/logs/mlp_lat/lat.json`): bw_t1 at 4/8 cores x 1/2 threads on HBM local, DDR local,
  DDR remote, HBM remote (node 3 needed 2048 x 2 MB hugepages, reserved for the run and set back to 0).
  The 2-thread rate per core falls with latency (237 -> 122 M lines/s at 8 cores), so there is no fixed rate cap;
  rate x latency rises from 31 to 39, so there is no fixed count of 34 either. rate = N / (L + c) fits all of them
  (and the 16/32-core calibration) within 2.3 %: N ~ 46 per core (2 threads), ~40 per thread (1 thread), c ~ 57 ns.
- Core clock (`mlp_clk/clk.json`, 8 cores at 2.0 / 2.2 / 2.7 GHz, HBM local and DDR remote): c is constant in
  core cycles (135-168), not in ns (57 -> 78 ns at the lower clock), so the extra hold is core-side.
  2-thread xq.full follows 1 - 4.4/T (T = core cycles between departures): 52 / 55 / 62 % vs 48 / 54 / 62 % measured.

### Model (per core; one thread simulated, per-core values split between hyperthreads)

    L1 miss -> fill buffer (16; a freed one takes its next request 2 cycles later)
            -> per-thread slot (40 per thread, not split; held until 150 cycles after the data is back)
            -> L2 miss queue entry (56; what offcore_requests_outstanding counts; refills 4.4 cycles after it frees)
            -> uncore slot (46; held until 150 cycles after the data is back)
            -> data back after the uncore latency L (measured 1-thread time per miss at that load)

- 1 thread: the per-thread slots (40) bind before the queue, so nothing waits in the counted queue and in flight
  = rate x L (27-33, as measured).
- 2 threads: the core's 46 uncore slots bind; ~20 requests wait in the L2 miss queue, which stays near its 56.

### Fit (28 points, `fit_pool.py`)
Rate: mean error 1.9 % (1 thread 1.9 %, 2 threads 1.9 %), max 4.4 %. In flight: within ~1 per core except 16x2/32x2
(55 vs 52). Time per miss: within 5 %. 2-thread queue full: 58-80 % vs 48-71 %.
fb_full with the 2-cycle fill-buffer refill (uiCA 0b8e2cc): local memory 64-74 % vs 62-68 %, but remote
79-87 % vs 62-72 % (without the refill gap: 93-98 % everywhere). Rates do not change with it (fill buffers do not
limit the rate). Not matched: 1-thread xq.full (0 % vs 8-37 %); fb_full rising with latency (flat on hardware).

### What-if (32 cores x 2 threads, 2.51 GHz; `whatif_pool.json`)

| scenario | latency from load curve | latency fixed (upper bound) |
|---|---|---|
| today | 371 GB/s (measured 374) | |
| L2 miss queue x2 (56 -> 112), "double the XQ" | **-0.4 %** | -0.6 % |
| per-thread slots x2 (40 -> 80) | -0.3 % | -0.3 % |
| uncore slots x2 (46 -> 92) | **+35 %** (500 GB/s) | +56 % |
| uncore slots + L2 miss queue x2 | +48 % (550 GB/s) | +73 % |
| all three x2 | +64 % (607 GB/s) | +101 % |
| slot hold after data 150 -> 75 cycles | +9 % (404 GB/s) | +13 % |

D_best (fill-10 trace) gives the same numbers within 0.5 %.

Caveats: what the 150-cycle hold is, and where the 46 slots live, is not known (46 is close to Golden Cove's
reported 48 L2 misses); latency past 374 GB/s is extrapolated; with more slots the queue (56) binds next.

## 2. Superseded: credit model (`XMAX_hbm`, `fit_uncore.py`, `whatif_uncore.py`)

## Measurements (bw_t1, random `prefetcht1` 64 lines ahead + demand load; HBM node 2; prefetchers off)

perf slice: counters are enabled 1 s after the start barrier and disabled when the first worker leaves its
loop (`perf stat -D -1 --control fifo:...`; scratch copy of bandwidth.c with `PERF_CTL`/`BW_CPUS`). Both
hyperthreads counted, per-core values; 2 reps, spread <= 3 %. `bwgap/logs/mlp_calib/calib.json`.

| cores x thr | GB/s | lines/s/core | in flight/core | time/miss | xq.full | fb_full |
|---|---|---|---|---|---|---|
| 8x1 | 101 | 196 M | 27.7 | 141 ns | 18 % | 62 % |
| 8x2 | 119 | 232 M | 54.4 | 234 ns | 62 % | 67 % |
| 16x1 | 192 | 187 M | 28.9 | 154 ns | 22 % | 63 % |
| 16x2 | 220 | 215 M | 51.6 | 241 ns | 65 % | 67 % |
| 32x1 | 331 | 162 M | 30.2 | 187 ns | 30 % | 62 % |
| 32x2 | 374 | 182 M | 51.6 | 283 ns | 66 % | 66 % |

Reading:
- 2 threads per core: (rate) x (1-thread latency at the same core count) = 32.7 / 33.1 / 34.0. A core can
  have ~33-34 reads out in the uncore; the rest (~20) wait inside the core, +77-97 ns each, while the
  uncore latency is unchanged (8x1 vs 8x2: nearly the same socket load).
- Per hardware thread, the in-flight count is 26-30 in every configuration (1 or 2 threads per core).
  Its distribution is not a hard cap (1 thread: > 32 outstanding for 43 % of cycles; >= 48 for 0.1 %).
- The adjacent-line prefetcher (MSR 0x1a4 bit 1) and all hardware prefetchers add no traffic for random
  access (1.00 HBM bytes per useful byte); the L2 streamer on sequential reads stops at the same
  ~185 M lines/s per core (`bwgap/logs/mlp_adj*`, `mlp_seq`).

## Model (tools/uiCA memsys.py, `uncoreModel: "credits"`, preset `XMAX_hbm`)

    L1 miss -> fill buffer (16 per core) -> L2 miss tracker entry (29 per thread, incl. requests waiting)
            -> wait for an uncore credit (34 per core; the "XQ wait") -> data back after the uncore latency
A `prefetcht1` releases its fill buffer when the L2 has taken it. Uncore latency = measured 1-thread time
per miss vs socket GB/s (141 / 154 / 187 ns at 101 / 192 / 331 GB/s), linear extrapolation, solved as a
fixed point with the simulated rate. 2 threads per core: per-core resources halved for the simulated thread,
and the back end halved (ROB 256, LB 96, SB 57, IDQ 72, issue 3, retire 4).

Fit (`fit_uncore.py`, bw_t1 trace `bwt1/`): lines/s per core within +4.4 / +2.1 / +1.1 / -1.2 / -2.4 / -4.4 %
(8x1 ... 32x2), mean 2.6 %. Not matched: xq.full is 0 % (1 thread) / 100 % (2 threads) in the model vs
18-30 % / 63-66 %; fb_full 94-98 % vs 62-67 %; with 2 threads, in flight 58 vs 52-54 and time per miss
+5-18 %. The model gets the rates from a structure that is only roughly right.

Check on D_best (no refit, fill-10 trace): 174 M lines/s per core vs 168 M measured (+3.6 %; the trace has
no harness key stream). The model makes D_best and bw_t1 equal (both credit-bound); measured D_best is 8 %
lower in lines, which the model does not explain.

## What-if (32 cores x 2 threads; `whatif_uncore.py` -> `whatif_uncore.json`)

| scenario | latency from load curve | latency fixed at today's 196 ns (upper bound) |
|---|---|---|
| today | 357 GB/s | 361 GB/s |
| 2x waiting room: per-thread miss limit 29 -> 58 ("double the XQ") | **+0 %** | +0 % |
| 2x uncore credits: 34 -> 68 per core | **+44 %** (517 GB/s, 231 ns) | +72 % (615 GB/s) |
| both | +60 % (571 GB/s, 244 ns) | +102 % (722 GB/s) |

D_best gives the same percentages (+0 / +44 / +60 % with the load curve).

- A bigger queue *inside* the core does nothing: with two threads the waiting room is already larger than
  the credits, so requests just wait longer.
- What would pay is more requests outstanding *in the uncore* per core: +44 % if latency keeps rising as it
  does up to 331 GB/s, up to +72 % if it does not.

Caveats: the credit count is inferred (rate x latency), not read from a document; the per-thread limit is an
effective parameter whose mechanism is unknown; the latency past 374 GB/s is an extrapolation (HBM's own
limit is not in the curve, so the load-curve column can still be optimistic near it).
