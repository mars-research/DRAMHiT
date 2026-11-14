#!/usr/bin/env python3
"""What-if with the pool model (fit_pool.py): bigger core-side structures at 32 cores x 2 threads.

    whatif_pool.py [--cores 32] [--threads 2] [--ghz 2.51]

Each scenario is solved twice: uncore latency from the measured HBM load curve (1 thread per core; linear
extrapolation past 331 GB/s), solved as a fixed point with the simulated bandwidth; and with the latency fixed
at today's value (no extra memory-side queueing: an upper bound). Traces: bwt1/ and D_best sim_f10.
Writes whatif_pool.json.
"""
import argparse, json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import fit_pool as F

HERE = Path(__file__).resolve().parent
CURVE = [(52.0, 136.0), (101.0, 140.0), (192.0, 154.0), (331.0, 187.0)]   # socket GB/s -> uncore latency, ns
SCEN = {
    "today": {},
    "L2 miss queue x2 (56 -> 112 per core)": {"nL2Q": 112},
    "uncore slots x2 (46 -> 92 per core)": {"nCredit": 92},
    "per-thread slots x2 (40 -> 80)": {"nThreadSlots": 80},
    "uncore slots + L2 miss queue x2": {"nCredit": 92, "nL2Q": 112},
    "everything x2": {"nCredit": 92, "nL2Q": 112, "nThreadSlots": 80},
    "slot hold after data 150 -> 75 cycles": {"_creditHold": 75},
}
TRACES = {"bw_t1": HERE / "bwt1", "D_best": HERE.parent / "builds" / "D_best" / "sim_f10"}


def latency(gbs):
    c = CURVE
    if gbs <= c[0][0]:
        return c[0][1]
    for (x0, y0), (x1, y1) in zip(c, c[1:]):
        if gbs <= x1:
            return y0 + (y1 - y0) * (gbs - x0) / (x1 - x0)
    (x0, y0), (x1, y1) = c[-2], c[-1]
    return y1 + (y1 - y0) / (x1 - x0) * (gbs - x1)


def solve(trace, cores, thr, ghz, scen, lat_fixed=None):
    core = {k: v for k, v in scen.items() if not k.startswith("_")}
    base = {k[1:]: v for k, v in scen.items() if k.startswith("_")}
    gbs = 300.0
    for _ in range(1 if lat_fixed else 6):
        lat = lat_fixed or latency(gbs)
        r = F.sim(trace, thr, ghz, lat, core, base)
        new = r["lines_core"] * cores * 64 / 1e9
        if abs(new - gbs) < 2:
            gbs = new
            break
        gbs = 0.5 * gbs + 0.5 * new
    r["gbs"] = r["lines_core"] * cores * 64 / 1e9
    return r


ap = argparse.ArgumentParser()
ap.add_argument("--cores", type=int, default=32); ap.add_argument("--threads", type=int, default=2)
ap.add_argument("--ghz", type=float, default=2.51)
a = ap.parse_args()
with ThreadPoolExecutor(len(TRACES)) as ex:
    today = dict(zip(TRACES, ex.map(lambda t: solve(TRACES[t], a.cores, a.threads, a.ghz, {}), TRACES)))
jobs = [(t, s, m) for t in TRACES for s in SCEN for m in ("load", "fixed")]
with ThreadPoolExecutor(len(jobs)) as ex:
    res = dict(zip(jobs, ex.map(lambda j: solve(TRACES[j[0]], a.cores, a.threads, a.ghz, SCEN[j[1]],
                                                 None if j[2] == "load" else today[j[0]]["lat_ns"]), jobs)))
out = {}
print(f"{a.cores} cores x {a.threads} threads, {a.ghz} GHz")
for t in TRACES:
    b = res[(t, "today", "load")]["lines_core"]
    print(f"\n{t}")
    for s in SCEN:
        L, X = res[(t, s, "load")], res[(t, s, "fixed")]
        out[f"{t}|{s}"] = {"load": L, "fixed": X}
        print(f"  {s:42s} load curve: {L['lines_core']/1e6:4.0f} M/core ({L['lines_core']/b-1:+6.1%}) {L['gbs']:4.0f} GB/s at {L['lat_ns']:3.0f} ns"
              f"  | latency fixed: {X['lines_core']/b-1:+6.1%} {X['gbs']:4.0f} GB/s   in flight {L['inflight_core']:5.1f}")
(HERE / "whatif_pool.json").write_text(json.dumps(out, indent=1))
