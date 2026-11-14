#!/usr/bin/env python3
"""uiCA uncore credit model (memsys uncoreModel="credits") against the measured bw_t1 calibration table.

    fit_uncore.py [--set key=value ...] [--configs 8x1 8x2 ...] [--trace bwt1] [--json out.json]

For each configuration (cores x hyperthreads per core) one hardware thread is simulated from a native trace
(bwt1/: the bw_t1 loop, steptrace). Per-core resources are split between the hyperthreads (per-thread value =
core value / threads); with 2 threads the per-thread back end is halved too (ROB, load/store buffers, IDQ,
issue/retire width). The uncore latency depends on the socket's bandwidth: piecewise-linear in the measured
1-thread-per-core points (time per miss vs GB/s; little in-core waiting there), extrapolated with the last
slope. It is solved as a fixed point: simulated rate -> socket GB/s -> latency -> simulate again.

Measured (bwgap/logs/mlp_calib/calib.json; perf slice, both hyperthreads): lines/s per core, in flight per core,
time per miss, xq.full_cycles and l1d_pend_miss.fb_full fractions.
"""
import argparse, json, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
UICA = Path("/opt/DRAMHiT/tools/uiCA")
CALIB = HERE.parents[1] / "bwgap" / "logs" / "mlp_calib" / "calib.json"
LAT_CURVE = [(101.0, 141.0), (192.0, 154.0), (331.0, 187.0)]   # 1T/core: socket GB/s -> time per miss (ns)

# per core; split between hyperthreads
CORE = {"nFB": 16, "nCredit": 34, "nXQ": 16}
# per hardware thread, not split: outstanding L2 misses one thread can have (incl. those waiting for a credit).
# Effective value: the measured per-thread count sits at 26-30 in every configuration (1 or 2 threads per core),
# but its distribution is not a hard cap (> 32 for 43 % of cycles with 1 thread), so the mechanism is not known.
THREAD = {"nL2Q": 29}
BASE = {"preset": "XMAX_hbm", "l2Pipe": 16, "fbHoldT2": "l2q", "fbAfterDepart": 0}
SMT_FRONT = {"RBWidth": 256, "LBWidth": 96, "SBWidth": 57, "IDQWidth": 72, "issueWidth": 3, "retireWidth": 4}


def latency(gbs, curve=None, scale=1.0):
    c = curve or LAT_CURVE
    if gbs <= c[0][0]:
        return c[0][1] * scale
    for (x0, y0), (x1, y1) in zip(c, c[1:]):
        if gbs <= x1:
            return (y0 + (y1 - y0) * (gbs - x0) / (x1 - x0)) * scale
    (x0, y0), (x1, y1) = c[-2], c[-1]
    return (y1 + (y1 - y0) / (x1 - x0) * (gbs - x1)) * scale


def trace_meta(trace_dir):
    """<trace_dir>/meta.json: {"bin", "trc", "align" (code start % 64), "loopHead", "skip", "lines_per_iter"}"""
    return json.loads((trace_dir / "meta.json").read_text())


def sim_once(trace_dir, cores, thr, ghz, lat_ns, core_over, base_over):
    meta = trace_meta(trace_dir)
    per = {k: max(1, round(v / thr)) for k, v in {**CORE, **{k: v for k, v in core_over.items() if k in CORE}}.items()}
    per.update({k: v for k, v in {**THREAD, **core_over}.items() if k in THREAD})
    cfg = {**BASE, **base_over, **per, "uncoreLatNs": lat_ns, "coreGHz": ghz}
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
    cyc_line = m["TP"] / meta["lines_per_iter"]                  # cycles per line, one thread
    a = m["avg"]
    return {"lines_core": thr * ghz * 1e9 / cyc_line, "inflight_core": thr * a.get("l2q_mean", 0),
            "tpm_ns": a.get("l2q_time", 0) / ghz, "xq": 100 * a.get("xq_full_frac", 0), "fbf": 100 * a["fb_full_frac"],
            "cyc_line": cyc_line, "lat_ns": lat_ns}


def solve(trace_dir, cores, thr, ghz, core_over, base_over, lat_scale=1.0, iters=4, lat_fixed=None):
    """lat_fixed: uncore latency in ns, not load dependent (no fixed point)"""
    gbs = 150.0 * cores / 8           # start
    for _ in range(1 if lat_fixed else iters):
        lat = lat_fixed if lat_fixed else latency(gbs, scale=lat_scale)
        r = sim_once(trace_dir, cores, thr, ghz, lat, core_over, base_over)
        new = r["lines_core"] * cores * 64 / 1e9
        if abs(new - gbs) < 2:
            gbs = new
            break
        gbs = 0.5 * gbs + 0.5 * new
    r["gbs"] = r["lines_core"] * cores * 64 / 1e9
    return r


def parse_set(items):
    core, base = {}, {}
    for it in items or []:
        k, v = it.split("=", 1)
        try:
            v = json.loads(v)
        except json.JSONDecodeError:
            pass
        (core if (k in CORE or k in THREAD) else base)[k] = v
    return core, base


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--set", nargs="*", help="model parameter overrides, key=value (per-core for nFB/nL2Q/nCredit/nXQ)")
    ap.add_argument("--configs", nargs="*", default=["8x1", "8x2", "16x1", "16x2", "32x1", "32x2"])
    ap.add_argument("--trace", default="bwt1")
    ap.add_argument("--lat-scale", type=float, default=1.0)
    ap.add_argument("--json")
    a = ap.parse_args()
    meas = json.loads(CALIB.read_text())
    core_over, base_over = parse_set(a.set)
    td = HERE / a.trace

    def run(cfg):
        n, s = map(int, cfg.split("x"))
        return cfg, solve(td, n, s, meas[cfg]["ghz"], core_over, base_over, a.lat_scale)
    with ThreadPoolExecutor(len(a.configs)) as ex:
        res = dict(ex.map(run, a.configs))
    err = []
    print(f"params: per core {CORE}, per thread {THREAD}, overrides {core_over}  {dict(BASE, **base_over)}")
    print(f"{'cfg':5s} {'lines/s/core M':>16s} {'in flight/core':>15s} {'time/miss ns':>13s} {'xq full %':>10s} {'fb full %':>10s}   (model / measured)")
    for cfg in a.configs:
        r, m = res[cfg], meas[cfg]
        err.append(r["lines_core"] / m["lines_core"] - 1)
        print(f"{cfg:5s} {r['lines_core']/1e6:6.0f} / {m['lines_core']/1e6:4.0f} {err[-1]:+5.1%}  {r['inflight_core']:5.1f} / {m['inflight_core']:4.1f}  "
              f"{r['tpm_ns']:5.0f} / {m['tpm_ns']:4.0f}  {r['xq']:4.0f} / {m['xq']:3.0f}  {r['fbf']:4.0f} / {m['fbf']:3.0f}   (uncore lat {r['lat_ns']:.0f} ns)")
    print(f"mean |rate error| {sum(abs(e) for e in err) / len(err):.1%}")
    if a.json:
        Path(a.json).write_text(json.dumps({"params": {"core": CORE, "thread": THREAD, "over": core_over, "base": dict(BASE, **base_over)},
                                            "results": res, "mean_abs_err": sum(abs(e) for e in err) / len(err)}, indent=1))
