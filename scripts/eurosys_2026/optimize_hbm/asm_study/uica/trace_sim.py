#!/usr/bin/env python3
"""uiCA execution-driven simulation of one build's find_batch from a native trace (tools/uiCA/ptrace/steptrace).

    trace_sim.py <build> [--fill 10] [--n 200000] [--skip 50000] [--retrace] [--config EMR_d760]

1. steptrace: run the a25 command (64 threads) and single-step one worker's find_batch on the real CPU
   -> builds/<v>/sim_f<fill>/fb.trc   (RIP + GPRs per executed find_batch instruction; reused unless --retrace)
2. find_batch's bytes from the binary -> fb.bin (uiCA -raw input); state.json ("trace" backend, loop head =
   most frequent backward-branch target in the trace)
3. uica.py -raw -arch EMR -state state.json -memJson mem.json -> uica.txt
4. summary.json: per find (finds = executed vpcompressq, i.e. hits; fill-10/90 lookups all hit), over the
   simulator's measured window: cycles, instructions, memory-model events; plus a check of the trace
   against the LBR profile (instructions/find, per-instruction execution-count correlation).
The first --skip traced instructions are dropped (start-up of the first call: empty queue).
"""
import argparse, bisect, json, re, struct, subprocess, sys
from collections import Counter
from pathlib import Path
HERE = Path(__file__).resolve().parent; AS = HERE.parent
sys.path.insert(0, str(AS.parent / "bwgap")); sys.path.insert(0, str(AS))
import runlib as r  # noqa: E402
from classify import parse  # noqa: E402
UICA = Path("/opt/DRAMHiT/tools/uiCA"); STEP = UICA / "ptrace" / "steptrace"
sys.path.insert(0, str(UICA))
from tracestate import readTrace  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("build"); ap.add_argument("--fill", type=int, default=10)
ap.add_argument("--n", type=int, default=200000); ap.add_argument("--skip", type=int, default=50000)
ap.add_argument("--retrace", action="store_true"); ap.add_argument("--after-ms", type=int, default=None); ap.add_argument("--config", default="EMR_d760")
a = ap.parse_args()
B = (AS / "builds" / a.build) if not Path(a.build).is_dir() else Path(a.build).resolve()
O = B / f"sim_f{a.fill}"; O.mkdir(exist_ok=True)
# trace the middle of the find phase, not its first lookups (keys are looked up in insertion order, so the first
# finds hit keys inserted into an almost empty table and never reprobe). Find phase: ~7.5 s at fill 90.
after = a.after_ms if a.after_ms is not None else {10: 2000, 50: 3000, 90: 3500}.get(a.fill, 3000)

# find_batch symbol (the FindArgument overload that the a25 find phase calls)
sym = next(l.split() for l in open(B / "syms.txt") if len(l.split()) == 4 and "find_batch" in l.split()[3]
           and "CASHashTable" in l.split()[3] and "12FindArgument" in l.split()[3])
lo, size = int(sym[0], 16), int(sym[1], 16)
pie = "DYN" in subprocess.run(["readelf", "-hW", str(B / "dramhit")], capture_output=True, text=True).stdout

# 1. trace
trc = O / "fb.trc"
if a.retrace or not trc.exists():
    f = a.fill
    cmd = r.dramhit_cmd(fill=f, read_factor=(4000 + f // 2) // f, find_queue=128, batch_len=64, binary=str(B / "dramhit"))
    log = subprocess.run(f"sudo env KEY_PF_DIST=64 KEY_PF_HINT=t2 {STEP} -o {trc} -lo {lo:#x} -size {size:#x} "
                         f"{'-pie ' if pie else ''}-after-ms {after} -n {a.n + a.skip} -- {cmd} 2>&1 | grep steptrace; sudo chown $USER {trc}",
                         shell=True, capture_output=True, text=True)
    print(log.stdout.strip())
rlo, _, n, data = readTrace(trc)
rips = [struct.unpack_from("<Q", data, j * 136)[0] - rlo for j in range(n)]

# 2. code bytes, loop head, state
elf = open(B / "dramhit", "rb").read()
for l in subprocess.run(["readelf", "-lW", str(B / "dramhit")], capture_output=True, text=True).stdout.splitlines():
    p = l.split()
    if p and p[0] == "LOAD" and int(p[2], 16) <= lo < int(p[2], 16) + int(p[4], 16):
        off = int(p[1], 16) + lo - int(p[2], 16)
        (O / "fb.bin").write_bytes(elf[off:off + size])
back = Counter(y for x, y in zip(rips[a.skip:], rips[a.skip + 1:]) if y < x)
head = back.most_common(1)[0][0]
(O / "state.json").write_text(json.dumps({"config": a.config, "trace": {"file": "fb.trc"},
                                          "run": {"loopHead": hex(head), "skipInstructions": a.skip}}, indent=1))

# 3. uiCA
res = subprocess.run([sys.executable, str(HERE / "uica.py"), str(O / "fb.bin"), "-raw", "-arch", "EMR",
                      "-alignmentOffset", str(lo % 64), "-state", str(O / "state.json"), "-memJson", str(O / "mem.json")],
                     capture_output=True, text=True, cwd=UICA)
(O / "uica_raw.txt").write_text(res.stdout + res.stderr)
if res.returncode:
    sys.exit(res.stderr[-2000:])
mem = json.loads((O / "mem.json").read_text())

# 4. per find, over the simulator's window (rounds w0..w1; a round starts at the loop head)
ins = parse(B / "find_batch.S"); addrs = [x[0] for x in ins]; text = {x[0] - lo: x[3] for x in ins}
hit_offs = {o for o, t in text.items() if t.startswith(("vpcompressq", "vpinsrq"))}   # one per hit
w0, w1 = mem["execution"]["window_rounds"]
rnd, seen, finds_w, instr_w, finds_all = 0, False, 0, 0, 0
for o in rips[a.skip:]:
    if o == head and seen:
        rnd += 1
    seen = True
    h = o in hit_offs
    finds_all += h
    if w0 <= rnd <= w1:
        finds_w += h; instr_w += 1
cyc_w = mem["TP"] * (w1 - w0 + 1)   # TP = cycles per round over rounds w0..w1
# LBR comparison: executions per instruction over the whole trace vs prof_f10/addr_counts.json
cnt = Counter(rips[a.skip:])
lbrf = B / "prof_f10" / "addr_counts.json"
lbr = {int(k, 16) - lo: v for k, v in json.loads(lbrf.read_text())["addr"].items()} \
    if (a.fill == 10 and lbrf.exists()) else {}
keys = sorted(k for k in set(cnt) | set(lbr) if cnt.get(k, 0) or lbr.get(k, 0))   # instructions executed in either
def ranks(v):   # average ranks for ties
    s = sorted(range(len(v)), key=lambda i: v[i]); rk = [0.0] * len(v); i = 0
    while i < len(s):
        j = i
        while j + 1 < len(s) and v[s[j + 1]] == v[s[i]]: j += 1
        for k in range(i, j + 1): rk[s[k]] = (i + j) / 2
        i = j + 1
    return rk
x, y = ranks([cnt.get(k, 0) for k in keys]), ranks([lbr.get(k, 0) for k in keys])
mx, my = sum(x) / len(x), sum(y) / len(y)
rho = (sum((p - mx) * (q - my) for p, q in zip(x, y)) / (sum((p - mx) ** 2 for p in x) * sum((q - my) ** 2 for q in y)) ** .5
       if lbr else None)
fbj = json.loads((B / "fb_instr_find.json").read_text()) if (B / "fb_instr_find.json").exists() else {"fb_instr_find": float("nan")}
S = {"build": B.name, "fill": a.fill, "config": a.config, "loop_head": hex(head), "after_ms": after,
     "trace": {"instructions": n - a.skip, "finds": finds_all, "instr_per_find": (n - a.skip) / max(1, finds_all),
               "lbr_instr_per_find": fbj["fb_instr_find"], "spearman_vs_lbr": rho},
     "window": {"rounds": [w0, w1], "finds": finds_w, "instructions": instr_w, "cycles": cyc_w},
     "per_find": {"cycles": cyc_w / max(1, finds_w), "instructions": instr_w / max(1, finds_w),
                  **{k: v * (w1 - w0 + 1) / max(1, finds_w) for k, v in mem["per_iter"].items()}},
     "avg": mem["avg"]}
S["instructions"] = mem["instructions"]
(O / "summary.json").write_text(json.dumps(S, indent=1))

# readable report -> uica.txt
fpf = 1 / max(1, finds_w)
byaddr = {x[0]: x for x in ins}      # objdump text by address (uiCA's own decode is matched by byte offset)
L = [f"{B.name}  fill {a.fill}  memory config {a.config}",
     f"trace: {n - a.skip} find_batch instructions of one worker thread ({finds_all} finds; first {a.skip} skipped)",
     f"window: rounds {w0}..{w1} (a round starts at loop head {lo + head:#x}), {finds_w} finds", "",
     "== per find ==",
     f"  cycles                 {S['per_find']['cycles']:8.2f}",
     f"  instructions           {S['per_find']['instructions']:8.2f}   (LBR profile: {fbj['fb_instr_find']:.2f})"]
for k in sorted(S["per_find"]):
    if k not in ("cycles", "instructions"):
        L.append(f"  {k:22s} {S['per_find'][k]:8.2f}")
L += ["", "== fraction of cycles / average wait (memory model) =="]
for k, v in sorted(S["avg"].items()):
    L.append(f"  {k:22s} {v:8.2f} {'of cycles' if k.endswith('_frac') else 'cycles'}")
L += ["", "== branches (per find) ==", f"  {'address':>8s}  {'instruction':52s} {'exec':>6s} {'taken':>6s}"]
for b in sorted(mem["execution"]["branches"], key=lambda b: b["offset"]):
    x = byaddr[lo + b["offset"]]
    L.append(f"  {x[0]:8x}  {x[3][:52]:52s} {b['executed'] * (finds_w / max(1, finds_all)) * fpf:6.2f} "
             f"{b['taken'] / max(1, b['executed']):6.1%}")
L += ["", "== hot instructions (executed >= 0.2 per find in the window), average cycles per uop ==",
      "  operands = issue -> inputs ready, dispatch = ready -> dispatched (port, or fill buffer for memory),",
      "  exec = dispatched -> done (incl. memory), retire = done -> retired; fbblk = cycles blocked for a fill buffer",
      f"  {'address':>8s}  {'instruction':44s} {'/find':>5s} {'oper':>5s} {'disp':>5s} {'exec':>5s} {'retire':>6s} {'fbblk':>5s}  ports / memory"]
for x in sorted(mem["instructions"], key=lambda x: x["offset"]):
    e = x["n"] * fpf
    if e < 0.2:
        continue
    ad, _, _, t = byaddr[lo + x["offset"]][:4]
    ports = " ".join(f"p{p}:{c:.2g}" for p, c in x["ports"].items())
    memx = " ".join(f"{l}:{c:.2g}" for l, c in x["mem"].items())
    L.append(f"  {ad:8x}  {t[:44]:44s} {e:5.2f} {x['wait_operands']:5.1f} {x['wait_dispatch']:5.1f} {x['exec']:5.1f} "
             f"{x['wait_retire']:6.1f} {x['fb_blocked']:5.1f}  {ports}{'  [' + memx + ']' if memx else ''}")
(O / "uica.txt").write_text("\n".join(L) + "\n")
print("\n".join(L[:30]))
