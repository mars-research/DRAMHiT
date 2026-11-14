#!/usr/bin/env python3
"""uiCA pool model (memsys preset XMAX_hbm_pool) against every bw_t1 measurement.

    fit_pool.py [--set key=value ...] [--json out.json] [--only m2_8x2 ...]

Model, per core (one hardware thread simulated; per-core values split between hyperthreads):
    L1 miss -> fill buffer (nFB 16) -> L2 miss queue entry (nL2Q 56; counted by offcore_requests_outstanding;
    a freed entry takes the next request l2qRefill cycles later) -> uncore slot (nCredit 46 per core, at most
    nThreadSlots 40 per thread, taken before the L2 miss queue entry) -> data back after the uncore latency L -> the slot stays taken for another
    creditHold core cycles.
L for each point = the measured time per miss with one thread per core at the same memory, core count and core
clock (no extra waiting there, so it is the uncore latency at that load).

Data: bwgap/logs/mlp_lat/lat.json (HBM/DDR local/remote, 4 and 8 cores, 2.69 GHz), mlp_calib/calib.json
(HBM local 8/16/32 cores), mlp_clk/clk.json (8 cores, HBM local and DDR remote, 2.0 / 2.2 / 2.69 GHz).
"""
import argparse, json, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
UICA = Path("/opt/DRAMHiT/tools/uiCA")
LOGS = HERE.parents[1] / "bwgap" / "logs"
CORE = {"nFB": 16, "nCredit": 46, "nL2Q": 56}          # per core, split between hyperthreads
THREAD = {"nThreadSlots": 40}                          # per hardware thread, not split
REFILL = 4.4                                            # L2 miss queue refill, core cycles; x threads for the half-size queue
FB_REFILL = 2.0                                         # fill buffer refill, core cycles; x threads likewise
BASE = {"preset": "XMAX_hbm_pool", "creditHold": 150, "l2Pipe": 16, "fbHoldT2": "l2q"}
SMT_FRONT = {"RBWidth": 256, "LBWidth": 96, "SBWidth": 57, "IDQWidth": 72, "issueWidth": 3, "retireWidth": 4}
MEM = {"m0": "DDR local", "m1": "DDR remote", "m2": "HBM local", "m3": "HBM remote"}


def points():
    """-> {name: {"thr", "cores", "ghz", "L" (ns), measured...}}"""
    P = {}
    lat = json.loads((LOGS / "mlp_lat" / "lat.json").read_text())
    for k, v in lat.items():
        m, cfg = k.split("_"); n, s = map(int, cfg.split("x"))
        P[k] = dict(v, thr=s, cores=n, L=lat[f"{m}_{n}x1"]["tpm_ns"], mem=MEM[m])
    cal = json.loads((LOGS / "mlp_calib" / "calib.json").read_text())
    for n in (16, 32):
        for s in (1, 2):
            P[f"m2_{n}x{s}"] = dict(cal[f"{n}x{s}"], thr=s, cores=n, L=cal[f"{n}x1"]["tpm_ns"], mem=MEM["m2"])
    clk = json.loads((LOGS / "mlp_clk" / "clk.json").read_text())
    for k, v in clk.items():
        f, m, cfg = k.split("_")
        if f == "f2700000":
            continue                                    # same as mlp_lat
        n, s = map(int, cfg.split("x"))
        P[f"{m}_{cfg}@{v['ghz']:.1f}"] = dict(v, thr=s, cores=n, L=clk[f"{f}_{m}_8x1"]["tpm_ns"], mem=MEM[m])
    return P


def per_thread(thr, core_over):
    core = {**CORE, **{k: v for k, v in core_over.items() if k in CORE}}
    per = {k: max(1, round(v / thr)) for k, v in core.items()}
    per.update({k: v for k, v in {**THREAD, **core_over}.items() if k in THREAD})
    per["l2qRefill"] = core_over.get("refill", REFILL) * thr
    per["fbRefill"] = core_over.get("fbrefill", FB_REFILL) * thr
    return per


def sim(trace_dir, thr, ghz, lat_ns, core_over=None, base_over=None):
    core_over, base_over = core_over or {}, base_over or {}
    meta = json.loads((trace_dir / "meta.json").read_text())
    cfg = {**BASE, **base_over, **per_thread(thr, core_over), "uncoreLatNs": lat_ns, "coreGHz": ghz}
    st = {"config": cfg, "trace": {"file": str(trace_dir / meta["trc"])},
          "run": {"loopHead": meta["loopHead"], "skipInstructions": meta["skip"]}}
    with tempfile.TemporaryDirectory() as d:
        sp, mp = Path(d) / "s.json", Path(d) / "m.json"
        sp.write_text(json.dumps(st))
        env = dict(os.environ)
        if thr == 2:
            env["UICA_OVERRIDE"] = json.dumps(SMT_FRONT)
        r = subprocess.run([sys.executable, str(HERE / "uica.py"), str(trace_dir / meta["bin"]), "-raw", "-arch", "EMR",
                            "-alignmentOffset", str(meta["align"]), "-state", str(sp), "-memJson", str(mp)],
                           capture_output=True, text=True, cwd=UICA, env=env)
        if r.returncode:
            raise RuntimeError(r.stderr[-1500:])
        m = json.loads(mp.read_text())
    cyc_line = m["TP"] / meta["lines_per_iter"]
    a = m["avg"]
    return {"lines_core": thr * ghz * 1e9 / cyc_line, "inflight_core": thr * a.get("l2q_mean", 0),
            "tpm_ns": a.get("l2q_time", 0) / ghz, "xq": 100 * a.get("l2q_full_frac", 0), "xqall": 100 * a.get("xqall_full_frac", 0), "xqall_mean": thr * a.get("xqall_mean", 0), "fbf": 100 * a["fb_full_frac"],
            "cyc_line": cyc_line, "lat_ns": lat_ns}


def parse_set(items):
    core, base = {}, {}
    for it in items or []:
        k, v = it.split("=", 1)
        try:
            v = json.loads(v)
        except json.JSONDecodeError:
            pass
        (core if (k in CORE or k in THREAD or k in ("refill", "fbrefill")) else base)[k] = v
    return core, base


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--set", nargs="*", help="key=value: nFB/nCredit/nL2Q per core, nCredit_cap per thread, else memsys config")
    ap.add_argument("--only", nargs="*")
    ap.add_argument("--json")
    a = ap.parse_args()
    core_over, base_over = parse_set(a.set)
    P = points()
    names = [n for n in sorted(P, key=lambda n: (P[n]["mem"], P[n]["thr"], P[n]["cores"], n)) if not a.only or n in a.only]
    td = HERE / "bwt1"
    with ThreadPoolExecutor(min(32, len(names))) as ex:
        res = dict(zip(names, ex.map(lambda n: sim(td, P[n]["thr"], P[n]["ghz"], P[n]["L"], core_over, base_over), names)))
    print(f"per core {CORE}, per thread {THREAD}, refill {REFILL} x thr, {core_over}, {dict(BASE, **base_over)}")
    print(f"{'point':14s} {'memory':10s} {'lines/s/core M':>16s} {'in flight/core':>15s} {'time/miss ns':>13s} {'L2Q full %':>11s} {'fb full %':>10s}   (model / measured)")
    err = {1: [], 2: []}
    for n in names:
        r, m = res[n], P[n]
        e = r["lines_core"] / m["lines_core"] - 1; err[m["thr"]].append(e)
        print(f"{n:14s} {m['mem']:10s} {r['lines_core']/1e6:5.0f} / {m['lines_core']/1e6:4.0f} {e:+5.1%}  {r['inflight_core']:5.1f} / {m['inflight_core']:4.1f}  "
              f"{r['tpm_ns']:5.0f} / {m['tpm_ns']:4.0f}  {r['xq']:5.0f} / {m['xq']:3.0f}  {r['fbf']:4.0f} / {m['fbf']:3.0f}")
    allerr = err[1] + err[2]
    print(f"mean |rate error| {sum(map(abs, allerr))/len(allerr):.1%} (1T {sum(map(abs, err[1]))/max(1,len(err[1])):.1%}, "
          f"2T {sum(map(abs, err[2]))/max(1,len(err[2])):.1%}), max {max(map(abs, allerr)):.1%}")
    if a.json:
        Path(a.json).write_text(json.dumps({"core": CORE, "thread": THREAD, "refill": REFILL, "over": core_over, "base": dict(BASE, **base_over),
                                            "results": res, "measured": {n: P[n] for n in names}}, indent=1))
