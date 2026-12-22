#!/usr/bin/env python3
"""Find-phase numbers for one run_t64.sh dir -> result.json.
Core counters summed over node 0's cpus; core GHz = 2.7 x cycles / ref-cycles (ref-cycles tick at 2.7 GHz).
Package power: socket 0 (S0) energy-pkg; HBM: all 32 uncore_hbm boxes (socket 0's HBM is node 2), CAS x 32 B."""
import csv, datetime, json, re, sys
from collections import defaultdict
from pathlib import Path

D = Path(sys.argv[1]); t0 = float((D / "perf_t0.txt").read_text()); log = (D / "measure.log").read_text()
def ts(p):
    m = re.search(r"(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\.\d+) .*" + p, log)
    return datetime.datetime.strptime(m.group(1), "%Y-%m-%d %H:%M:%S.%f").timestamp() - t0
fs, fe = ts("find start"), ts("find end")
m = re.search(r"set_cycles : (\d+), get_cycles : (\d+), set_mops : (\d+), get_mops : (\d+)", log)
dh = dict(zip(("set_cycles", "get_cycles", "set_mops", "get_mops"), map(int, m.groups())))
m = re.search(r"find_ops : (\d+), found : (\d+)", log); dh.update(find_ops=int(m.group(1)), found=int(m.group(2)))

def load(name, iv=0.2):
    s, n = defaultdict(float), set()
    for r in csv.reader(l for l in open(D / name) if l.strip() and not l.startswith("#")):
        t = float(r[0])
        if not (fs <= t - iv and t <= fe):
            continue
        if r[1].startswith("S"):                 # --per-socket: time, socket, ncpus, value, unit, event, ...
            sock, val, ev = r[1], r[3], r[5]
        else:
            sock, val, ev = "", r[1], r[3]
        if val.startswith("<"):
            continue
        ev = re.sub(r"^uncore_hbm_\d+/|/$", "", ev); ev = re.sub(r".*name=([^/,]+).*", r"\1", ev)
        s[(sock, ev)] += float(val); n.add(t)
    return s, len(n) * iv
c, secs = load("core.csv"); u, usecs = load("unc.csv")
C = lambda e: c[("", e)]
finds = dh["find_ops"] * secs / (fe - fs)
hbm_rd = sum(v for (s, e), v in u.items() if e == "mem_rd")
res = {
    "window_s": round(secs, 2), "find_phase_s": round(fe - fs, 2), "dramhit": dh,
    "find_Mops": round(dh["find_ops"] / (fe - fs) / 1e6, 1),
    "core_GHz": round(2.7 * C("cycles") / C("ref-cycles"), 3),
    "cycles_per_find_per_thread": round(C("cycles") / finds, 2),
    "instr_per_find": round(C("instructions") / finds, 2),
    "mispredicts_per_find": round(C("br_misp_retired.all_branches") / finds, 3),
    "IPC": round(C("instructions") / C("cycles"), 3),
    "pkg0_W": round(u[("S0", "power/energy-pkg")] / usecs, 1) if ("S0", "power/energy-pkg") in u else None,
    "pkg_W_all": {s: round(v / usecs, 1) for (s, e), v in u.items() if "energy-pkg" in e},
    "HBM_rd_GBps": round(hbm_rd * 32 / usecs / 1e9, 1),
    "HBM_rd_lines_per_find": round(hbm_rd / 2 * secs / usecs / finds, 3),
}
(D / "result.json").write_text(json.dumps(res, indent=1))
print(D.name, {k: res[k] for k in ("find_Mops", "core_GHz", "cycles_per_find_per_thread", "mispredicts_per_find", "pkg0_W", "HBM_rd_GBps")},
      "get_mops", dh["get_mops"])
