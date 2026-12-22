#!/usr/bin/env python3
"""lean_table.py <dir>: median [min-max] per (smt, variant) over reps; whole find phase, plus find_batch's part via share.json"""
import csv, datetime, json, re, statistics as st, sys
from collections import defaultdict
from pathlib import Path
R = defaultdict(list); share = {}
def one(D):
    t0 = float((D / "perf_t0.txt").read_text()); log = (D / "measure.log").read_text()
    ts = lambda p: datetime.datetime.strptime(re.search(r"(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\.\d+) .*" + p, log)[1], "%Y-%m-%d %H:%M:%S.%f").timestamp() - t0
    fs, fe = ts("find start"), ts("find end")
    ops, found = map(int, re.search(r"find_ops : (\d+), found : (\d+)", log).groups()); assert ops == found, D
    def load(n):
        s, T, mux = defaultdict(float), set(), 100.
        for r in csv.reader(l for l in open(D / n) if l.strip() and l[0] != "#"):
            t = float(r[0])
            if fs <= t - .2 and t <= fe and not r[1].startswith("<"):
                e = re.sub(r"^uncore_hbm_\d+/|/$", "", r[3]); e = re.sub(r".*name=([^/,]+).*", r"\1", e)
                s[e] += float(r[1]); T.add(t); mux = min(mux, float(r[5] or 100))
        return s, len(T) * .2, mux
    c, sec, mux = load("core.csv"); u, us, _ = load("unc.csv"); f = ops * sec / (fe - fs); cy = c["cycles"]
    o, q = c["offcore_requests_outstanding.data_rd"], c["offcore_requests.data_rd"]
    return dict(Mops=ops / (fe - fs) / 1e6, cyc=cy / f, ins=c["instructions"] / f, U=o / cy, W=o / q, rd=q / f, GBs=u["mem_rd"] * 32 / us / 1e9,
                GHz=cy / sec / 1e9, xq=100 * c["xq.full_cycles"] / cy, fb=100 * c["l1d_pend_miss.fb_full"] / cy, mux=mux)
for D in sorted(Path(sys.argv[1]).iterdir()):
    m = re.match(r"(smt\w+?)_(.*)_r\d+$", D.name)
    if not m or not (D / "measure.log").exists(): continue
    R[m[1], m[2]].append(one(D))
    if (D / "share.json").exists(): share[m[1], m[2]] = json.loads((D / "share.json").read_text())
print("| SMT | variant | Mfinds/s [min-max] | cyc/find total | fb cyc/find | instr/find total | fb instr/find | U | W | U' | HBM GB/s | reads/find | XQ full % | FB full % |\n" + "|---" * 14 + "|")
for (s, v), x in R.items():
    g = lambda k: st.median(y[k] for y in x); h = share.get((s, v), {"cycles": float("nan"), "instructions": float("nan")})
    print(f"| {s} | {v} | {g('Mops'):.1f} [{min(y['Mops'] for y in x):.1f}-{max(y['Mops'] for y in x):.1f}] | {g('cyc'):.2f} | {g('cyc')*h['cycles']:.2f} | {g('ins'):.1f} | "
          f"{g('ins')*h['instructions']:.1f} | {g('U'):.2f} | {g('W'):.0f} | {g('GBs')/64*g('W')/g('GHz'):.1f} | {g('GBs'):.2f} | {g('rd'):.3f} | {g('xq'):.0f} | {g('fb'):.0f} |" + ("" if min(y['mux'] for y in x) >= 99 else " MUX"))
