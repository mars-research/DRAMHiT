#!/usr/bin/env python3
"""Variant table: performance (run_stream logs) + instruction counts and class breakdown (classify.py).

    make_table.py <tag> <variant>... [--base S_base D_best] [--out tables/<tag>]

Reads bwgap/logs/asm_<tag>/a25_<v>_f<fill>_r*      (default counters: Mops, HBM GB/s, instr, cycles)
      bwgap/logs/asm_<tag>_ports_a/a25_<v>_f10_r*  (uops dispatched per port)
      bwgap/logs/asm_<tag>_td/a25_<v>_f10_r*       (uops issued, bad speculation)
      builds/<v>/find_batch.S, builds/<v>/prof_f10/addr_counts.json
Writes <out>.md (tables) and <out>.json (everything). All values: median over reps of per-rep medians of
the steady find-phase 100 ms intervals (bwgap/analyze_e34.per_rep).
"""
import argparse, json, statistics as st, subprocess, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bwgap"))
import runlib as r  # noqa: E402
from analyze_e34 import COLS, per_rep  # noqa: E402
M = st.median
CL = ["ld", "st", "vld", "vst", "pf", "vec", "kmask", "crc", "bmi", "shift", "lea", "alu", "mov", "br", "other"]


def reps(tag, v, f, cols):
    ds = sorted((r.HERE / "logs" / tag).glob(f"a25_{v}_f{f}_r*"))
    return [per_rep(d, cols) for d in ds if (d / "combined.log").exists()]


def agg(rs, k):
    xs = [x[k] for x in rs if k in x]
    return (M(xs), min(xs), max(xs)) if xs else None


def classify(v, per_find=None):
    b = HERE / "builds" / v
    cmd = [sys.executable, str(HERE / "classify.py"), str(b / "find_batch.S")]
    prof = b / "prof_f10" / "addr_counts.json"
    if prof.exists() and per_find:
        cmd += ["--counts", str(prof), "--per-find", str(per_find)]
    return json.loads(subprocess.run(cmd, capture_output=True, text=True, check=True).stdout), \
        (json.loads(prof.read_text()) if prof.exists() else None)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("tag"); ap.add_argument("variants", nargs="+")
    ap.add_argument("--fills", nargs="+", type=int, default=[10, 50, 90])
    ap.add_argument("--out")
    a = ap.parse_args()
    out = Path(a.out) if a.out else HERE / "tables" / a.tag
    out.parent.mkdir(exist_ok=True)
    res = {}
    for v in a.variants:
        R = res[v] = {"fill": {}}
        for f in a.fills:
            rs = reps(f"asm_{a.tag}", v, f, COLS["base"])
            if rs:
                R["fill"][f] = {k: agg(rs, k) for k in ("mops", "bw", "ghz", "instr_find", "cyc_find", "cyc_line", "lpf", "ipc", "fbf")}
                R["fill"][f]["n"] = len(rs)
        pa = reps(f"asm_{a.tag}_ports_a", v, 10, COLS["ports_a"])
        td = reps(f"asm_{a.tag}_td", v, 10, COLS["td"])
        if pa:   # per core cycle -> per find: x core/cycle * (thread cycles per find / 2 threads per core)
            R["ports_find"] = {p: M([x[p] * x["cyc_find"] / 2 for x in pa]) for p in ("p0", "p1", "p5", "p6")}
            R["ports_core"] = {p: M([x[p] for x in pa]) for p in ("p0", "p1", "p5", "p6")}
        if td:
            R["uops_find"] = M([x["uops_find"] for x in td]); R["badspec_pct"] = M([x["bs"] for x in td])
        i10 = R["fill"].get(10, {}).get("instr_find")
        prof = (HERE / "builds" / v / "prof_f10" / "addr_counts.json")
        share = json.loads(prof.read_text())["fb_share"] if prof.exists() else None
        R["fb_share"] = share
        R["fb_instr_find"] = i10[0] * share if (i10 and share) else None
        if R["fb_instr_find"]:   # for uica/hotpath.py
            (HERE / "builds" / v / "fb_instr_find.json").write_text(json.dumps(
                {"fb_instr_find": R["fb_instr_find"], "instr_find": i10[0], "fb_share": share}))
        R["cls"], _ = classify(v, R["fb_instr_find"])
    (out.with_suffix(".json")).write_text(json.dumps(res, indent=1))

    L = []
    f3 = lambda t, n=0: "–" if not t else f"{t[0]:.{n}f}"
    rg = lambda t, n=0: "–" if not t else f"{t[0]:.{n}f} [{t[1]:.{n}f}–{t[2]:.{n}f}]"
    for fam, base in (("S_", "S_base"), ("D_", "D_best")):
        vs = [v for v in a.variants if v.startswith(fam)]
        if not vs:
            continue
        L += [f"\n### {'scalar' if fam == 'S_' else 'deep'} family (base `{base}`)\n",
              "| variant | fill | finds/s (M) [min–max] | Δ vs base | HBM GB/s | core GHz | instr / find | thread-cyc / find | thread-cyc / HBM line |",
              "|---|---|---|---|---|---|---|---|---|"]
        for f in a.fills:
            b = res.get(base, {}).get("fill", {}).get(f)
            for v in vs:
                x = res[v]["fill"].get(f)
                if not x:
                    continue
                d = "" if v == base or not b else f"{100 * (x['mops'][0] / b['mops'][0] - 1):+.1f} %"
                L.append(f"| {v} | {f} | {rg(x['mops'])} | {d} | {f3(x['bw'], 1)} | {f3(x['ghz'], 3)} | "
                         f"{f3(x['instr_find'], 1)} | {f3(x['cyc_find'], 1)} | {f3(x['cyc_line'], 1)} |")
        L += ["\n**Instructions** (static = whole `find_batch.S`; hot = instructions executed ≥ 0.2× per find; "
              "dynamic = PEBS-weighted find_batch instructions per find at fill 10)\n",
              "| variant | static | hot static | find_batch instr/find | uops issued/find | bad-spec % | p0 / find | p1 / find | p5+p11 / find | p6 / find |",
              "|---|---|---|---|---|---|---|---|---|---|"]
        for v in vs:
            R, c = res[v], res[v]["cls"]
            pf = R.get("ports_find", {})
            L.append(f"| {v} | {c['static_total']} | {c.get('hot_static_total', '–')} | "
                     f"{R['fb_instr_find']:.2f} | " if R["fb_instr_find"] else f"| {v} | {c['static_total']} | – | – | ")
            L[-1] += (f"{R.get('uops_find', float('nan')):.1f} | {R.get('badspec_pct', float('nan')):.2f} | "
                      + " | ".join(f"{pf.get(p, float('nan')):.2f}" for p in ("p0", "p1", "p5", "p6")) + " |")
        L += ["\n**Dynamic breakdown, find_batch instructions per find (fill 10)**\n",
              "| variant | " + " | ".join(CL) + " | mem ld | mem st | total |", "|---" * (len(CL) + 4) + "|"]
        for v in vs:
            d = res[v]["cls"].get("dynamic_per_find")
            if d:
                L.append(f"| {v} | " + " | ".join(f"{d[k]:.2f}" for k in CL) +
                         f" | {d['mem_ld']:.2f} | {d['mem_st']:.2f} | {res[v]['cls']['dynamic_total']:.2f} |")
        L += ["\n**Hot-path static breakdown (instructions on the path executed ≥ 0.2× per find)**\n",
              "| variant | " + " | ".join(CL) + " | mem ld | mem st |", "|---" * (len(CL) + 3) + "|"]
        for v in vs:
            d = res[v]["cls"].get("hot_static")
            if d:
                L.append(f"| {v} | " + " | ".join(str(d[k]) for k in CL) + f" | {d['mem_ld']:.0f} | {d['mem_st']:.0f} |")
    txt = "\n".join(L)
    out.with_suffix(".md").write_text(txt + "\n")
    print(txt)


if __name__ == "__main__":
    main()
