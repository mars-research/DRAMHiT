#!/usr/bin/env python3
"""What-if: larger core-side request queues, with the uiCA uncore credit model fitted by fit_uncore.py.

    whatif_uncore.py [--cores 32] [--threads 2] [--ghz 2.51]

Traces: bwt1/ (the bw_t1 loop) and ../builds/D_best/sim_f10/ (D_best's find_batch, fill 10). Each scenario is
solved twice: uncore latency from the measured load curve (extrapolated linearly past 331 GB/s), and fixed at
today's value (no extra memory-side queueing: an upper bound on the gain).
Writes whatif_uncore.json and prints the table.
"""
import argparse, json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import fit_uncore as F

HERE = Path(__file__).resolve().parent
SCEN = {
    "today": {},
    "miss limit per thread x2 (29 -> 58)": {"nL2Q": 58},
    "uncore credits x2 (34 -> 68 per core)": {"nCredit": 68},
    "both x2": {"nL2Q": 58, "nCredit": 68},
}
TRACES = {"bw_t1": HERE / "bwt1", "D_best": HERE.parent / "builds" / "D_best" / "sim_f10"}

ap = argparse.ArgumentParser()
ap.add_argument("--cores", type=int, default=32); ap.add_argument("--threads", type=int, default=2)
ap.add_argument("--ghz", type=float, default=2.51)
a = ap.parse_args()

jobs = [(t, s, mode) for t in TRACES for s in SCEN for mode in ("load", "fixed")]
today_lat = {}


def run(job):
    t, s, mode = job
    fixed = None
    if mode == "fixed":
        fixed = F.latency(F.solve(TRACES[t], a.cores, a.threads, a.ghz, {}, {})["gbs"])
    r = F.solve(TRACES[t], a.cores, a.threads, a.ghz, SCEN[s], {}, lat_fixed=fixed)
    return job, r


with ThreadPoolExecutor(len(jobs)) as ex:
    res = dict(ex.map(run, jobs))
out = {}
print(f"{a.cores} cores x {a.threads} threads, {a.ghz} GHz core clock. lines/s per core and socket GB/s (table lines only)")
for t in TRACES:
    base = res[(t, "today", "load")]["lines_core"]
    print(f"\n{t}")
    for s in SCEN:
        L, X = res[(t, s, "load")], res[(t, s, "fixed")]
        out[f"{t}|{s}"] = {"load": L, "fixed": X}
        print(f"  {s:40s} latency from load curve: {L['lines_core']/1e6:4.0f} M ({L['lines_core']/base-1:+5.1%}) "
              f"{L['gbs']:4.0f} GB/s at {L['lat_ns']:3.0f} ns   | latency fixed: {X['lines_core']/1e6:4.0f} M ({X['lines_core']/base-1:+5.1%}) "
              f"{X['gbs']:4.0f} GB/s")
(HERE / "whatif_uncore.json").write_text(json.dumps(out, indent=1))
