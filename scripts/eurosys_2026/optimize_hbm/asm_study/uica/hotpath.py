#!/usr/bin/env python3
"""Cut a build's measured hot path out of find_batch.S as a uiCA input, run uiCA, report per find.

    hotpath.py <build dir> [--hot 0.2] [--arch EMR] [--out <dir>]

Hot path = the instructions executed >= --hot times per find (PEBS weights from
<build>/prof_f10/addr_counts.json, scaled to the measured find_batch instructions per find), in address
order. At fill 10 that is the all-hit path: one find per pass for the scalar loop, one 4-find step per pass
for the deep loop. Unconditional jumps are dropped (the path is laid out in address order); conditional
branches stay, retargeted to a label after the block, so uiCA sees them as not-taken branches (as they
are on the hit path). uiCA then repeats the block (all loads L1 hits, one thread).

Finds per pass = 1 / median(executions per find over the hot instructions).
Writes <out>/<variant>.s, .o, .uica.txt and prints a json line with:
  instr_pass, finds_pass, tp_pass (uiCA cycles per pass), cyc_find, ports_find {port: uops per find},
  bottleneck, unsupported (instructions uiCA did not know).
"""
import argparse, json, re, statistics, subprocess, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
PY = "/opt/DRAMHiT/tools/uiCA/.venv/bin/python"
sys.path.insert(0, str(HERE.parent))
from classify import parse  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("build"); ap.add_argument("--hot", type=float, default=0.2)
ap.add_argument("--arch", default="EMR"); ap.add_argument("--out", default=str(HERE / "hot"))
ap.add_argument("--per-find", type=float, help="find_batch instr per find (default: from tables json)")
a = ap.parse_args()
B = Path(a.build); v = B.name; out = Path(a.out); out.mkdir(parents=True, exist_ok=True)
prof = json.loads((B / "prof_f10" / "addr_counts.json").read_text())
cnt = {int(k, 16): c for k, c in prof["addr"].items()}
ins = parse(B / "find_batch.S")
tot = sum(cnt.get(x[0], 0) for x in ins)
per_find = a.per_find
if per_find is None:
    per_find = json.loads((B / "fb_instr_find.json").read_text())["fb_instr_find"]
e = {x[0]: cnt.get(x[0], 0) * per_find / tot for x in ins}
hot = [x for x in ins if e[x[0]] >= a.hot]
lines = [".intel_syntax noprefix", ".text"]
n = 0
for (ad, mn, ops, t) in hot:
    if mn == "jmp":
        continue
    t = re.sub(r"\s*#.*$", "", t)
    if mn.startswith("j"):
        t = f"{mn} .Lout"
    lines.append(t); n += 1
lines.append(".Lout:")
s = out / f"{v}.s"; o = out / f"{v}.o"
s.write_text("\n".join(lines) + "\n")
subprocess.run(["as", str(s), "-o", str(o)], check=True)
txt = subprocess.run([PY, str(HERE / "uica.py"), str(o), "-arch", a.arch], capture_output=True, text=True).stdout
txt = re.sub(r"\x1b\]8;;.*?\x1b\\", "", txt)
(out / f"{v}.{a.arch}.uica.txt").write_text(txt)
tp = float(re.search(r"Throughput \(in cycles per iteration\): ([0-9.]+)", txt).group(1))
bott = re.search(r"Bottlenecks?: (.*)", txt).group(1).strip()
hdr = next(l for l in txt.splitlines() if "Port 0" in l)
tot_row = next(l for l in txt.splitlines() if l.rstrip().endswith("Total"))
# the port columns: positions of "Port X" in the header; value = the number under that header
ports = {}
for m in re.finditer(r"Port (\w)", hdr):
    seg = tot_row[m.start(): m.start() + 9].split("│")[0].strip()
    ports[m.group(1)] = float(seg) if seg else 0.0
fpp = 1 / statistics.median(e[x[0]] for x in hot)
unsup = [l.split("│")[-1].strip() for l in txt.splitlines() if "│   X   │" in l]
res = {"variant": v, "arch": a.arch, "instr_pass": n, "finds_pass": round(fpp, 3), "tp_pass": tp,
       "cyc_find": round(tp / fpp, 3), "ports_find": {p: round(u / fpp, 3) for p, u in ports.items()},
       "bottleneck": bott, "unsupported": unsup}
(out / f"{v}.{a.arch}.json").write_text(json.dumps(res, indent=1))
print(json.dumps(res))
