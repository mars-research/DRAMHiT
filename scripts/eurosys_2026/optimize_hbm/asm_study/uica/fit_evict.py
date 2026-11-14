#!/usr/bin/env python3
"""Eviction model: no per-thread limit; one XQ per core shared by reads and the L2 victims they evict; one
abstract downstream buffer (D) per core.

    fit_evict.py [--grid] [--set k=v ...] [--json out.json]

Per core (split between hyperthreads for the simulated thread):
    L1 miss -> FB (16; refill 2 cycles) -> XQ entry (nXQ) -> D entry (nD) -> data back after L
    XQ entry: held by the read until the data is back, then by the line it evicts for Wx cycles (xqEvictHold),
              refilled 4.4 cycles after it frees.  D entry: held until Wd cycles (creditHold) after the data is back.
Ground truth (fit_pool.points()): lines/s per core, reads in flight per core (offcore_requests_outstanding),
time per read, xq.full_cycles, l1d_pend_miss.fb_full. Model xq.full = all nXQ entries held by reads + evictions.
"""
import argparse, itertools, json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import fit_pool as F

HERE = Path(__file__).resolve().parent
F.THREAD = {"nThreadSlots": 10 ** 6}                   # no per-thread limit


def run(params, names, P):
    core = {k: v for k, v in params.items() if k in ("nXQ", "nD", "nFB")}
    core = {{"nXQ": "nL2Q", "nD": "nCredit"}.get(k, k): v for k, v in core.items()}
    base = {"xqEvictHold": params.get("Wx", 0), "creditHold": params.get("Wd", 0)}
    td = HERE / "bwt1"
    with ThreadPoolExecutor(min(64, len(names))) as ex:
        return dict(zip(names, ex.map(lambda n: F.sim(td, P[n]["thr"], P[n]["ghz"], P[n]["L"], core, base), names)))


def score(res, P, names):
    e = {"rate": [], "inflight": [], "xq": [], "fb": []}
    for n in names:
        r, m = res[n], P[n]
        e["rate"].append(abs(r["lines_core"] / m["lines_core"] - 1) * 100)
        e["inflight"].append(abs(r["inflight_core"] / m["inflight_core"] - 1) * 100)
        e["xq"].append(abs(r["xqall"] - m["xq"]))
        e["fb"].append(abs(r["fbf"] - m["fbf"]))
    return {k: sum(v) / len(v) for k, v in e.items()}


def table(res, P, names):
    print(f"{'point':14s} {'memory':10s} {'lines/s/core M':>16s} {'reads in flight':>16s} {'time/read ns':>13s} {'xq.full %':>10s} {'fb_full %':>10s} {'XQ mean (rd+ev)':>16s}")
    for n in names:
        r, m = res[n], P[n]
        print(f"{n:14s} {m['mem']:10s} {r['lines_core']/1e6:5.0f} / {m['lines_core']/1e6:4.0f} {r['lines_core']/m['lines_core']-1:+5.1%}  "
              f"{r['inflight_core']:5.1f} / {m['inflight_core']:4.1f}  {r['tpm_ns']:5.0f} / {m['tpm_ns']:4.0f}  {r['xqall']:4.0f} / {m['xq']:3.0f}  "
              f"{r['fbf']:4.0f} / {m['fbf']:3.0f}   {r['xqall_mean']:5.1f}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--grid", action="store_true")
    ap.add_argument("--set", nargs="*", default=[])
    ap.add_argument("--json")
    a = ap.parse_args()
    P = F.points()
    names = sorted(P, key=lambda n: (P[n]["mem"], P[n]["thr"], P[n]["cores"], n))
    best = {"nXQ": 64, "nD": 36, "Wx": 60, "Wd": 0}
    for it in a.set:
        k, v = it.split("="); best[k] = float(v) if "." in v else int(v)
    if a.grid:
        out = []
        for nXQ, nD, Wx, Wd in itertools.product((56, 64, 72), (36, 46), (0, 60, 150), (0, 150)):
            p = {"nXQ": nXQ, "nD": nD, "Wx": Wx, "Wd": Wd}
            s = score(run(p, names, P), P, names)
            out.append((p, s)); print(p, {k: round(v, 1) for k, v in s.items()}, flush=True)
        (HERE / "fit_evict_grid.json").write_text(json.dumps(out, indent=1))
    else:
        res = run(best, names, P)
        print(best); table(res, P, names)
        s = score(res, P, names)
        print("mean abs error: rate %.1f %%, reads in flight %.1f %%, xq.full %.1f points, fb_full %.1f points" % (s["rate"], s["inflight"], s["xq"], s["fb"]))
        if a.json:
            Path(a.json).write_text(json.dumps({"params": best, "results": res, "score": s}, indent=1))
