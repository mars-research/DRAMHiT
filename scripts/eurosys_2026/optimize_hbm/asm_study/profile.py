#!/usr/bin/env python3
"""PEBS instruction profile of one build's find phase -> per-instruction execution weights.

    profile.py <build dir> [--fill 10] [--period 20011]

Runs the a25 command (fill 10, queue 128 / batch 64) under
    perf record -e instructions:upp -c <period>
(every <period>-th retired user instruction is sampled with its precise IP), keeps the steady find
phase = [first find_batch sample + 0.5 s, last find_batch sample - 0.5 s], and writes
<build>/prof_f<fill>/addr_counts.json: {"addr": {hex: samples in find_batch},
"fb_share": find_batch samples / all samples in the window}. Per-instruction weights are
proportional to execution counts (PEBS, no sampling skid for instructions:upp).
"""
import argparse, json, re, subprocess, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bwgap"))
import runlib as r

ap = argparse.ArgumentParser()
ap.add_argument("build"); ap.add_argument("--fill", type=int, default=10); ap.add_argument("--period", type=int, default=20011)
a = ap.parse_args()
B = Path(a.build).resolve(); P = B / f"prof_f{a.fill}"; P.mkdir(exist_ok=True)
f = a.fill
cmd = "env KEY_PF_DIST=64 KEY_PF_HINT=t2 " + r.dramhit_cmd(fill=f, read_factor=(4000 + f // 2) // f, find_queue=128,
                                                          batch_len=64, binary=str(B / "dramhit"))
data = P / "perf.data"
out = subprocess.run(f"sudo perf record -q -e instructions:upp -c {a.period} -o {data} -- {cmd}",
                     shell=True, capture_output=True, text=True)
(P / "run.txt").write_text(out.stdout + out.stderr)
m = re.search(r"find_ops : (\d+), found : (\d+)", out.stdout)
assert m and m.group(1) == m.group(2), "found != find_ops"
subprocess.run(f"sudo chown $USER {data}", shell=True, check=True)
txt = subprocess.run(["perf", "script", "-i", str(data), "-F", "time,ip,sym"], capture_output=True, text=True).stdout
rows = []
for line in txt.splitlines():
    p = line.split()
    if len(p) < 3:
        continue
    rows.append((float(p[0].rstrip(":")), int(p[1], 16), " ".join(p[2:])))
fb = [t for t, _, s in rows if "find_batch" in s]
t0, t1 = fb[0] + 0.5, fb[-1] - 0.5
win = [(ip, s) for t, ip, s in rows if t0 <= t <= t1]
fbc = Counter(ip for ip, s in win if "find_batch" in s)
syms = Counter(re.sub(r"\(.*", "", s)[-60:] for _, s in win)
res = {"period": a.period, "window_s": [t0, t1], "samples": len(win), "fb_samples": sum(fbc.values()),
       "fb_share": sum(fbc.values()) / len(win), "top_syms": syms.most_common(5),
       "addr": {f"{k:x}": v for k, v in sorted(fbc.items())}}
(P / "addr_counts.json").write_text(json.dumps(res, indent=1))
data.unlink()
print(f"{B.name}: {len(win)} samples in window, find_batch share {res['fb_share']:.3f}")
