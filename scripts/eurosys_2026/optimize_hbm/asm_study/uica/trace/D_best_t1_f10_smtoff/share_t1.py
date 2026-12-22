#!/usr/bin/env python3
"""find_batch share of the find phase for one run_t1.sh config dir -> find_batch_share.json.
  share_t1.py <dir> <function>      (<function> = find_batch, or find_batch_best_scalar for D_scalar)
perf.data: perf record -C 0 -e cycles,instructions -c 200003 over a whole run (same args as the perf stat run).
Window = first..last sample in the find path (<function>, plus the find_batch wrapper that calls it); share = samples
in the find path / all samples in the window, per event.
instr per find: from the steptrace (<V>.trc, if present): instructions recorded / finds, finds = 4 x executions of the
hot loop's conditional back-edge (one per 4-find step, taken or not); state.json gives the loop head."""
import json, re, struct, subprocess, sys
from collections import Counter
from pathlib import Path

D, FN = Path(sys.argv[1]), sys.argv[2]
out = subprocess.run(["perf", "script", "-i", str(D / "perf.data"), "-F", "time,event,ip,sym"],
                     capture_output=True, text=True).stdout
samples = []
for l in out.splitlines():
    m = re.match(r"\s*([\d.]+):\s+(\S+?):?\s+(.*)$", l)
    if m:
        ev = m.group(2).rstrip(":").split("/")[0]
        samples.append((float(m.group(1)), ev, m.group(3)))
pat = re.compile(r"::(%s)\(" % "|".join({re.escape(FN), "find_batch"}))
infn = [t for t, _, s in samples if pat.search(s)]
t0, t1 = min(infn), max(infn)
tot, fnc = Counter(), Counter()
for t, ev, s in samples:
    if t0 <= t <= t1:
        tot[ev] += 1
        if pat.search(s): fnc[ev] += 1
rest = Counter(re.sub(r"\(.*", "", s)[-60:] for t, ev, s in samples if t0 <= t <= t1 and ev == "cycles" and not pat.search(s))
res = {
    "find_batch_cycle_share": round(fnc["cycles"] / tot["cycles"], 3),
    "find_batch_instr_share": round(fnc["instructions"] / tot["instructions"], 3),
    "method": f"perf record -C 0 -e cycles,instructions -c 200003 over the whole run (same args); window = first..last "
              f"sample in {FN} (+ find_batch wrapper) ({t1 - t0:.2f} s); {fnc['cycles']}/{tot['cycles']} cycle and "
              f"{fnc['instructions']}/{tot['instructions']} instruction samples in it. Top other symbols (cycle share): "
              + ", ".join(f"{k} {100 * v / tot['cycles']:.1f} %" for k, v in rest.most_common(3)),
}
st = json.loads((D / "state.json").read_text())
trc = D / st["trace"]["file"]
if trc.exists():
    fn_txt = (D / "fn.txt").read_text().split()
    lo = int(fn_txt[1], 16)
    head = lo + int(st["run"]["loopHead"])
    S = next(D.glob("*_find_batch.S")).read_text()
    # conditional jumps (not jmp) to the loop head
    jcc = {int(a, 16) for a, op, tgt in re.findall(r"^\s+([0-9a-f]+):\s+(j(?!mp)[a-z]+)\s+([0-9a-f]+)", S, re.M)
           if int(tgt, 16) == head}
    data = trc.read_bytes()
    REC = 17 * 8
    n = (len(data) - 32) // REC
    hdr = len(data) - n * REC     # header bytes before the records
    rips = struct.iter_unpack("<17Q", data[hdr:hdr + n * REC])
    steps = sum(1 for r in rips if r[0] in jcc)
    res["find_batch_instr_per_find"] = round(n / (4 * steps), 2)
    res["find_batch_instr_per_find_note"] = (f"from the steptrace: {n} instructions in {FN}, {steps} 4-find steps "
                                             f"(executions of the jcc to the loop head at +{st['run']['loopHead']})")
(D / "find_batch_share.json").write_text(json.dumps(res, indent=1))
print(D.name, {k: v for k, v in res.items() if "share" in k or k == "find_batch_instr_per_find"})
