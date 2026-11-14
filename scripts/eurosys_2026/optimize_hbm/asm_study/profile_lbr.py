#!/usr/bin/env python3
"""LBR execution counts for one build's find_batch -> per-instruction execution weights.

    profile_lbr.py <build dir> [--fill 10] [--period 2000003]

Why not PEBS instructions:upp alone: on Golden Cove many instructions retire per cycle and the
sample lands on one of them, so per-instruction PEBS counts clump (e.g. 5.8/find on one prefetch in
a loop that runs once per find). LBR gives exact control flow instead: for consecutive branch
records (b_k, b_{k+1}) every instruction in [to_k, from_{k+1}] executed exactly once.

Runs the a25 command under `perf record -e cycles:u -b -c <period>`, keeps the steady find window
(first/last sample inside find_batch +-0.5 s), counts executions of every find_batch instruction,
and writes <build>/prof_f<fill>/addr_counts.json with
  addr     {hex: executions}  (relative; only ratios matter)
  fb_share find_batch share of retired instructions, kept from the PEBS profile (function-level
           shares are not affected by the clumping); the PEBS file is kept as addr_counts_pebs.json.
"""
import argparse, bisect, json, re, subprocess, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bwgap")); sys.path.insert(0, str(HERE))
import runlib as r  # noqa: E402
from classify import parse  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("build"); ap.add_argument("--fill", type=int, default=10)
ap.add_argument("--period", type=int, default=2000003)
a = ap.parse_args()
B = Path(a.build).resolve(); P = B / f"prof_f{a.fill}"; P.mkdir(exist_ok=True)
f = a.fill
ins = parse(B / "find_batch.S")
addrs = [x[0] for x in ins]
lo, hi = addrs[0], addrs[-1]
cmd = "env KEY_PF_DIST=64 KEY_PF_HINT=t2 " + r.dramhit_cmd(fill=f, read_factor=(4000 + f // 2) // f, find_queue=128,
                                                          batch_len=64, binary=str(B / "dramhit"))
data = P / "lbr.data"
if not data.exists():   # a kept lbr.data (from a failed parse) is reused
    out = subprocess.run(f"sudo perf record -q -e cycles:u -b -c {a.period} -o {data} -- {cmd}",
                         shell=True, capture_output=True, text=True)
    (P / "run_lbr.txt").write_text(out.stdout + out.stderr)
    m = re.search(r"find_ops : (\d+), found : (\d+)", out.stdout)
    assert m and m.group(1) == m.group(2), "found != find_ops"
    subprocess.run(f"sudo chown $USER {data}", shell=True, check=True)
# load base (PIE builds: gcc 15 / clang 21 from nix; the dev-shell gcc 11 links non-PIE -> base 0):
# runtime ip - (symbol address + offset), from samples resolved to a symbol in syms.txt
symaddr = {}
for l in open(B / "syms.txt"):
    q = l.split()
    if len(q) == 4:
        symaddr[q[3]] = int(q[0], 16)
bases = Counter()
sp = subprocess.Popen(["perf", "script", "-i", str(data), "-F", "ip,sym,symoff", "--no-demangle"], stdout=subprocess.PIPE, text=True)
for n, l in enumerate(sp.stdout):
    mm = re.match(r"\s*([0-9a-f]+)\s+(\S+)\+0x([0-9a-f]+)", l)
    if mm and mm.group(2) in symaddr:
        bases[int(mm.group(1), 16) - symaddr[mm.group(2)] - int(mm.group(3), 16)] += 1
    if n > 20000:
        break
sp.kill()
base = bases.most_common(1)[0][0]
proc = subprocess.Popen(["perf", "script", "-i", str(data), "-F", "time,ip,brstack"], stdout=subprocess.PIPE, text=True)
rows = []
for line in proc.stdout:
    p = line.split()
    if len(p) < 2:
        continue
    t = float(p[0].rstrip(":")); ip = int(p[1], 16) - base
    br = [tuple(int(x, 16) - base for x in e.split("/")[:2]) for e in p[2:] if e.count("/") >= 2]
    rows.append((t, ip, br))
proc.wait()
fbt = [t for t, ip, _ in rows if lo <= ip <= hi]
t0, t1 = fbt[0] + 0.5, fbt[-1] - 0.5
cnt = Counter(); nrange = 0; bad = 0
for t, ip, br in rows:
    if not (t0 <= t <= t1):
        continue
    br = br[::-1]                      # oldest first
    for (f0, to0), (f1, _) in zip(br, br[1:]):
        if not (lo <= to0 <= f1 <= hi):
            continue
        i, j = bisect.bisect_left(addrs, to0), bisect.bisect_right(addrs, f1)
        if j - i > 400:                # not a straight-line range (stale/odd record)
            bad += 1; continue
        nrange += 1
        for k in range(i, j):
            cnt[addrs[k]] += 1
pebs = P / "addr_counts.json"
old = json.loads(pebs.read_text()) if pebs.exists() else {}
if old.get("source") != "lbr" and pebs.exists():
    pebs.rename(P / "addr_counts_pebs.json")
fbs = json.loads((P / "addr_counts_pebs.json").read_text())["fb_share"] if (P / "addr_counts_pebs.json").exists() else None
res = {"source": "lbr", "load_base": hex(base), "period": a.period, "window_s": [t0, t1], "samples": sum(t0 <= t <= t1 for t, _, _ in rows),
       "ranges": nrange, "bad_ranges": bad, "fb_share": fbs,
       "addr": {f"{k:x}": v for k, v in sorted(cnt.items())}}
(P / "addr_counts.json").write_text(json.dumps(res, indent=1))
data.unlink()
print(f"{B.name}: {res['samples']} LBR samples, {nrange} find_batch ranges, fb_share {fbs}")
