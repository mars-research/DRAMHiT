#!/usr/bin/env python3
"""Per-branch outcome statistics from a steptrace, and the mispredicts two simple predictors would make on them.
  branch_trace.py <run dir>       (a run_t1.sh dir: <V>.trc, <V>_find_batch.S, fn.txt)
For every conditional branch in the traced function: executions, taken %, and mispredicts per 1000 finds of
  - bimodal: per-branch 2-bit saturating counter
  - gshare: 2-bit counters indexed by pc ^ 16-bit global history of the function's conditional branches
(Real predictors (TAGE-like) are better than both on patterns, but no predictor beats a branch whose outcome is random:
for a branch taken with probability p independently, the floor is min(p, 1-p) mispredicts per execution.)
Finds = 4 x executions of the loop's back-edge jcc (as share_t1.py)."""
import json, re, struct, sys
from collections import defaultdict
from pathlib import Path

D = Path(sys.argv[1]); st = json.loads((D / "state.json").read_text())
fn, lo, size = (D / "fn.txt").read_text().split(); lo, size = int(lo, 16), int(size, 16)
S = next(D.glob("*_find_batch.S")).read_text()
ins = {}  # addr -> (len, mnemonic, operands)
for a, rest in re.findall(r"^\s+([0-9a-f]+):\s+(.*)$", S, re.M):
    ins[int(a, 16)] = rest.split("<")[0].strip()
addrs = sorted(ins); nxt = {a: b for a, b in zip(addrs, addrs[1:])}; nxt[addrs[-1]] = lo + size
jcc = {a for a, t in ins.items() if re.match(r"j(?!mp)[a-z]+\s", t)}
head = lo + int(st["run"]["loopHead"])
backedge = {a for a in jcc if int(ins[a].split()[-1], 16) == head}

data = (D / st["trace"]["file"]).read_bytes(); n = (len(data) - 32) // 136
rips = [r[0] for r in struct.iter_unpack("<17Q", data[32:32 + n * 136])]
ex, tk = defaultdict(int), defaultdict(int)
bim, gsh = defaultdict(lambda: 2), defaultdict(lambda: 2)
mb, mg = defaultdict(int), defaultdict(int); hist = 0; steps = 0
for i in range(n - 1):
    a = rips[i]
    if a not in jcc:
        continue
    t = rips[i + 1] != nxt[a]          # next recorded instruction is not the fall-through
    ex[a] += 1; tk[a] += t; steps += a in backedge
    for tab, miss, key in ((bim, mb, a), (gsh, mg, (a ^ (hist * 0x9E37)) & 0xFFFF)):
        if (tab[key] >= 2) != t: miss[a] += 1
        tab[key] = min(3, tab[key] + 1) if t else max(0, tab[key] - 1)
    hist = ((hist << 1) | t) & 0xFFFF
finds = 4 * steps
rows = sorted(ex, key=lambda a: -mg[a])
print(f"{D.name}: {n} instructions, {finds} finds; mispredicts per 1000 finds (bimodal / gshare / random floor)")
print(f"{'addr':>8} {'+off':>6} {'branch':34s} {'exec/find':>9} {'taken%':>7} {'bimodal':>8} {'gshare':>7} {'floor':>6}")
tb = tg = tf = 0
for a in rows:
    p = tk[a] / ex[a]; fl = min(p, 1 - p) * ex[a]
    tb += mb[a]; tg += mg[a]; tf += fl
    if ex[a] / finds < 0.005: continue
    print(f"{a:8x} {a - lo:+6x} {ins[a][:34]:34s} {ex[a] / finds:9.3f} {100 * p:7.1f} {1000 * mb[a] / finds:8.1f} {1000 * mg[a] / finds:7.1f} {1000 * fl / finds:6.1f}")
print(f"{'total':>16} {'':34s} {'':9s} {'':7s} {1000 * tb / finds:8.1f} {1000 * tg / finds:7.1f} {1000 * tf / finds:6.1f}")
