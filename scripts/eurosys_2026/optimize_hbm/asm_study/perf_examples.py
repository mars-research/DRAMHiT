#!/usr/bin/env python3
"""Example outputs for the two profilers (profile.py = PEBS, profile_lbr.py = LBR), for S_base.

    perf_examples.py [--build builds/S_base] [--no-record]

Writes examples/:
  side_by_side.md   S_base hot loop, per instruction: PEBS samples -> per-find estimate vs LBR per find
                    (from the saved prof_f10/addr_counts_pebs.json and addr_counts.json; no run needed)
  pebs_script.txt   raw `perf script -F time,ip,sym` lines (one per PEBS sample)       } fresh short
  lbr_script.txt    raw `perf script -F time,ip,brstack` for one sample (32 branches)  } recordings
  lbr_decoded.txt   that sample decoded: each [to_k .. from_k+1] range and the instructions it covers
"""
import argparse, bisect, json, re, subprocess, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bwgap")); sys.path.insert(0, str(HERE))
import runlib as r  # noqa: E402
from classify import parse  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("--build", default=str(HERE / "builds" / "S_base")); ap.add_argument("--no-record", action="store_true")
a = ap.parse_args()
B = Path(a.build).resolve(); OUT = HERE / "examples"; OUT.mkdir(exist_ok=True)
ins = parse(B / "find_batch.S"); addrs = [x[0] for x in ins]; text = {x[0]: x[3] for x in ins}
lo, hi = addrs[0], addrs[-1]

# ---- 1. side by side from the saved profiles -------------------------------------------------
P = B / "prof_f10"
pe = {int(k, 16): v for k, v in json.loads((P / "addr_counts_pebs.json").read_text())["addr"].items()}
lb = {int(k, 16): v for k, v in json.loads((P / "addr_counts.json").read_text())["addr"].items()}
per_find = json.loads((B / "fb_instr_find.json").read_text())["fb_instr_find"]
sp, sl = sum(pe.values()), sum(lb.values())
ep = {k: v * per_find / sp for k, v in pe.items()}; el = {k: v * per_find / sl for k, v in lb.items()}
hot = [x for x in addrs if el.get(x, 0) >= 0.2]
L = [f"# {B.name}: find_batch hot loop, executions per find estimated two ways",
     f"(both scaled so that the whole function sums to the measured {per_find:.2f} find_batch instr/find)", "",
     "| addr | instruction | PEBS samples | PEBS → per find | LBR → per find |", "|---|---|---|---|---|"]
for x in hot:
    L.append(f"| {x:x} | `{text[x]}` | {pe.get(x, 0)} | {ep.get(x, 0):.2f} | {el.get(x, 0):.2f} |")
L += ["", f"Loop sum: PEBS {sum(ep.get(x, 0) for x in hot):.2f}, LBR {sum(el.get(x, 0) for x in hot):.2f} per find. "
      f"The loop is one basic-block chain with a single back edge (`jne` at the end, the `je` miss exit is cold "
      f"at fill 10), so every instruction in it must execute the same number of times."]
(OUT / "side_by_side.md").write_text("\n".join(L) + "\n")
print("\n".join(L))
if a.no_record:
    sys.exit()

# ---- 2. fresh short recordings ----------------------------------------------------------------
f = 10
cmd = "env KEY_PF_DIST=64 KEY_PF_HINT=t2 " + r.dramhit_cmd(fill=f, read_factor=(4000 + f // 2) // f, find_queue=128,
                                                          batch_len=64, binary=str(B / "dramhit"))
for name, ev in (("pebs", "-e instructions:upp -c 2000003"), ("lbr", "-e cycles:u -b -c 2000003")):
    d = OUT / f"{name}.data"
    subprocess.run(f"sudo perf record -q {ev} -o {d} -- {cmd} > /dev/null 2>&1", shell=True, check=True)
    subprocess.run(f"sudo chown $USER {d}", shell=True, check=True)
    (OUT / f"{name}_record_cmd.txt").write_text(f"sudo perf record -q {ev} -o {d.name} -- <a25 S_base fill 10 command>\n")

# PEBS: one line per sample = time, precise IP, symbol. Keep 40 lines from inside find_batch.
txt = subprocess.run(["perf", "script", "-i", str(OUT / "pebs.data"), "-F", "time,ip,sym"], capture_output=True, text=True).stdout
keep = [l for l in txt.splitlines() if "find_batch" in l][20000:20040]
(OUT / "pebs_script.txt").write_text("# perf script -F time,ip,sym  (instructions:upp, 1 sample per 2000003 retired instr)\n"
                                     + "\n".join(keep) + "\n")
# LBR: one line per sample = time, ip, then 32 from/to/flags entries (newest first). Take one inside the loop.
proc = subprocess.Popen(["perf", "script", "-i", str(OUT / "lbr.data"), "-F", "time,ip,brstack"], stdout=subprocess.PIPE, text=True)
pick = None; n = 0
for line in proc.stdout:
    p = line.split()
    if len(p) > 3 and lo <= int(p[1], 16) <= hi:
        n += 1
        if n == 5000:
            pick = line.rstrip(); break
proc.kill()
(OUT / "lbr_script.txt").write_text("# perf script -F time,ip,brstack  (cycles:u -b; entries are FROM/TO/MISPRED-or-PRED/IN_TX/ABORT/CYCLES/TYPE/-,"
                                    " newest first)\n"
                                    + " ".join(pick.split()[:2]) + "\n" + "\n".join("  " + e for e in pick.split()[2:]) + "\n")
p = pick.split(); br = [tuple(int(x, 16) for x in e.split("/")[:2]) for e in p[2:] if e.count("/") >= 2][::-1]
D = [f"# one LBR sample (t={p[0]}) decoded, oldest branch first.",
     "# Between branch k (lands at TO_k) and branch k+1 (leaves at FROM_k+1) the CPU ran straight-line code,",
     "# so every instruction in [TO_k, FROM_k+1] executed exactly once. profile_lbr.py adds 1 to each of them.", ""]
shown = {}
for k, ((f0, t0), (f1, _)) in enumerate(zip(br, br[1:])):
    i, j = bisect.bisect_left(addrs, t0), bisect.bisect_right(addrs, f1)
    inside = lo <= t0 <= f1 <= hi
    D.append(f"range {k:2d}: {t0:x} .. {f1:x}  " + (f"({j - i} find_batch instructions, +1 each)" if inside
             else "(outside find_batch: harness code, not counted)"))
    if inside and not shown.get(t0):
        shown[t0] = 1
        D += [f"      {addrs[m]:x}  {text[addrs[m]]}" for m in range(i, j)]
(OUT / "lbr_decoded.txt").write_text("\n".join(D) + "\n")
for d in ("pebs.data", "lbr.data"):
    (OUT / d).unlink()
print(f"wrote {OUT}/")
