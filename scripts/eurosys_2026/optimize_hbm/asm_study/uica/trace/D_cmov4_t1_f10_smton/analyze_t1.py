#!/usr/bin/env python3
"""Find-phase ground truth for one run_t1.sh config dir -> ground_truth.json.
Window: perf intervals fully inside dramhit's 'find start' .. 'find end' log timestamps (perf_t0.txt = launch epoch).
Counts are perf-scaled (multiplexed core events); run % per event is reported."""
import csv, datetime, json, re, sys
from collections import defaultdict
from pathlib import Path

D = Path(sys.argv[1]); t0 = float((D / "perf_t0.txt").read_text())
log = (D / "measure.log").read_text()

def ts(pat):
    m = re.search(r"(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\.\d+) .*" + pat, log)
    return datetime.datetime.strptime(m.group(1), "%Y-%m-%d %H:%M:%S.%f").timestamp() - t0

fs, fe = ts("find start"), ts("find end")
m = re.search(r"global_find_cycle : (\d+), find_ops : (\d+), found : (\d+)", log)
dh = dict(zip(("global_find_cycle", "find_ops", "found"), map(int, m.groups())))
m = re.search(r"set_cycles : (\d+), get_cycles : (\d+), set_mops : (\d+), get_mops : (\d+)", log)
dh.update(zip(("set_cycles", "get_cycles", "set_mops", "get_mops"), map(int, m.groups())))

def load(name, iv=0.2):
    s, run, n = defaultdict(float), defaultdict(list), 0; ts_ = set()
    for row in csv.reader(l for l in open(D / name) if l.strip() and not l.startswith("#")):
        t = float(row[0])
        if not (fs <= t - iv and t <= fe):
            continue
        ev = re.sub(r"^uncore_hbm_\d+/|/$", "", row[3]) if row[3].startswith("uncore_hbm") else row[3]
        ev = re.sub(r".*name=([^/,]+).*", r"\1", ev)
        if row[1].startswith("<"):
            continue
        s[ev] += float(row[1]); run[ev].append(float(row[5] or 100)); ts_.add(t)
    return s, {k: round(sum(v) / len(v), 1) for k, v in run.items()}, len(ts_) * iv

c, crun, secs = load("core.csv"); u, _, usecs = load("unc.csv")
finds = dh["find_ops"] * secs / (fe - fs)          # finds inside the window (steady rate)
cyc = c["cycles"]
sh = json.loads((D / "find_batch_share.json").read_text()) if (D / "find_batch_share.json").exists() else None
gt = {
    "window_s": round(secs, 2), "find_phase_s": round(fe - fs, 2),
    "dramhit": dh,
    "Mfinds_per_s": round(dh["find_ops"] / (fe - fs) / 1e6, 1),
    "core_GHz": round(cyc / secs / 1e9, 3),
    "IPC": round(c["instructions"] / cyc, 3),
    # cycles_per_find = find_batch only (harness excluded), from the sampled cycle share (find_batch_share.json)
    "cycles_per_find": round(cyc / finds * sh["find_batch_cycle_share"], 2) if sh else None,
    "find_batch_cycle_share": sh["find_batch_cycle_share"] if sh else None,
    "instr_per_find": sh.get("find_batch_instr_per_find") if sh else None,
    "cycles_per_find_total": round(cyc / finds, 2), "instr_per_find_total": round(c["instructions"] / finds, 2),
    "HBM_rd_GBps": round(u["mem_rd"] * 32 / usecs / 1e9, 2), "HBM_wr_GBps": round(u["mem_wr"] * 32 / usecs / 1e9, 2),
    "HBM_rd_lines_per_find": round(u["mem_rd"] / 2 * secs / usecs / finds, 3),
    "HBM_wr_lines_per_find": round(u["mem_wr"] / 2 * secs / usecs / finds, 3),
    "fb_full_pct_cycles": round(100 * c["l1d_pend_miss.fb_full"] / cyc, 1),
    "xq_full_pct_cycles": round(100 * c["xq.full_cycles"] / cyc, 1),
    "demand_L1_miss_occupancy_avg (l1d_pend_miss.pending/cycles)": round(c["l1d_pend_miss.pending"] / cyc, 2),
    "offcore_rd_occupancy_avg (U)": round(c["offcore_requests_outstanding.data_rd"] / cyc, 2),
    "offcore_rd_latency_cycles (W)": round(c["offcore_requests_outstanding.data_rd"] / c["offcore_requests.data_rd"], 1),
    "per_find": {k: round(v / finds, 4) for k, v in sorted(c.items()) if k not in ("cycles", "instructions", "ref-cycles")},
    "raw_window_counts": {**{k: int(v) for k, v in c.items()}, **{"hbm_" + k: int(v) for k, v in u.items()}},
    "core_event_run_pct": crun,
    "notes": "1 thread on cpu0; core events cpu0 only, multiplexed (scaled by perf); HBM = all 32 uncore_hbm boxes, CAS counts x 32 B (64 B line = 2 CAS), "
             "includes other system traffic. sw_pref_miss = l2_rqsts.swpf_miss, hw_pref_miss = l2_rqsts.hwpf_miss "
             "(hw prefetchers off: --hw-pref 0 + prefetch_control_hbm.sh off).",
}
(D / "ground_truth.json").write_text(json.dumps(gt, indent=1))
print(D.name, {k: gt[k] for k in ("Mfinds_per_s", "cycles_per_find", "cycles_per_find_total", "core_GHz", "HBM_rd_GBps", "fb_full_pct_cycles", "xq_full_pct_cycles")},
      "swpf_miss/find", gt["per_find"].get("l2_rqsts.swpf_miss"), "hwpf_miss/find", gt["per_find"].get("l2_rqsts.hwpf_miss"))
