#!/usr/bin/env python3
"""uiCA predictions (uica/hot/<v>.<arch>.json) vs measurements (tables/T1.json, T2.json).

Measured per find, fill 10:  core-cyc/find = thread-cyc/find / 2 (2 hyperthreads per core);
find_batch share of it ~ fb_share (instruction share, PEBS). Ports measured are whole-program
uops_dispatched per find; scaled by fb_share for the find_batch estimate (an approximation).
Writes uica/compare.md and prints it.
"""
import json, statistics as st
from pathlib import Path
H = Path(__file__).resolve().parent; A = H.parent
meas = {}
for t in ("T1", "T2"):
    meas.update(json.loads((A / "tables" / f"{t}.json").read_text()))
def spearman(x, y):
    rk = lambda v: {i: r for r, i in enumerate(sorted(range(len(v)), key=lambda i: v[i]))}
    rx, ry = rk(x), rk(y); n = len(x)
    return 1 - 6 * sum((rx[i] - ry[i]) ** 2 for i in range(n)) / (n * (n * n - 1))
rows = []
for v, m in meas.items():
    j = H / "hot" / f"{v}.EMR.json"
    if not j.exists() or 10 not in {int(k) for k in m["fill"]}:
        continue
    u = json.loads(j.read_text()); f = m["fill"].get("10") or m["fill"][10]
    pf = m.get("ports_find", {}); sh = m["fb_share"]
    rows.append(dict(v=v, mops=f["mops"][0], core_cyc=f["cyc_find"][0] / 2, fb_core=f["cyc_find"][0] / 2 * sh,
                     fb_instr=m["fb_instr_find"], u_instr=u["instr_pass"] / u["finds_pass"], u_cyc=u["cyc_find"],
                     u_p5=u["ports_find"]["5"] + u["ports_find"].get("B", 0), m_p5=pf.get("p5", float("nan")) * sh,
                     u_p0=u["ports_find"]["0"], m_p0=pf.get("p0", float("nan")) * sh,
                     u_p1=u["ports_find"]["1"], m_p1=pf.get("p1", float("nan")) * sh,
                     u_p6=u["ports_find"]["6"], m_p6=pf.get("p6", float("nan")) * sh, bott=u["bottleneck"]))
L = ["| build | Mfinds/s | meas core-cyc/find | ≈ find_batch share | uiCA cyc/find | uiCA/meas fb | meas fb instr/find | uiCA hot instr/find | p0 m/u | p1 m/u | p5+p11 m/u | p6 m/u | uiCA bottleneck |",
     "|---" * 13 + "|"]
for r in sorted(rows, key=lambda r: (r["v"].split("_")[0], r["v"].split("_", 2)[-1] if r["v"].count("_") > 1 else "", r["v"])):
    L.append(f"| {r['v']} | {r['mops']:.0f} | {r['core_cyc']:.2f} | {r['fb_core']:.2f} | {r['u_cyc']:.2f} | {r['u_cyc']/r['fb_core']:.2f} | "
             f"{r['fb_instr']:.1f} | {r['u_instr']:.1f} | {r['m_p0']:.2f}/{r['u_p0']:.2f} | {r['m_p1']:.2f}/{r['u_p1']:.2f} | "
             f"{r['m_p5']:.2f}/{r['u_p5']:.2f} | {r['m_p6']:.2f}/{r['u_p6']:.2f} | {r['bott']} |")
def corr(a, b):
    x = [r[a] for r in rows]; y = [r[b] for r in rows]
    return spearman(x, y)
L += ["", f"n = {len(rows)} builds. Spearman rank correlation across builds:",
      f"- uiCA cyc/find vs measured core-cyc/find: {corr('u_cyc','core_cyc'):+.2f}",
      f"- uiCA cyc/find vs measured Mfinds/s: {corr('u_cyc','mops'):+.2f} (negative = uiCA ranks fast builds fast)",
      f"- uiCA hot instr/find vs measured find_batch instr/find: {corr('u_instr','fb_instr'):+.2f}",
      f"- uiCA p5+p11/find vs measured (scaled) p5+p11/find: {corr('u_p5','m_p5'):+.2f}",
      f"- median uiCA/measured find_batch cycles: {st.median(r['u_cyc']/r['fb_core'] for r in rows):.2f}"]
for fam in ("S_", "D_"):
    rs = [r for r in rows if r["v"].startswith(fam)]
    x = [r["u_cyc"] for r in rs]; y = [r["mops"] for r in rs]
    L.append(f"- {fam}* only (n={len(rs)}): uiCA cyc/find vs Mfinds/s {spearman(x, y):+.2f}")
(H / "compare.md").write_text("\n".join(L) + "\n"); print("\n".join(L))
