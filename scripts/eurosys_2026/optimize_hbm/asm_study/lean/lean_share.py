#!/usr/bin/env python3
"""stdin: perf script -F time,event,ip,sym -> {find_batch cycle share, instruction share} between its first and last sample"""
import json, re, sys
S = []
for l in sys.stdin:
    m = re.match(r"\s*([\d.]+):\s+(\S+?):?\s+(.*)$", l)
    if m: S.append((float(m[1]), m[2].split("/")[0].rstrip(":"), "::find_batch" in m[3]))
t = [x[0] for x in S if x[2]]; a, b = min(t), max(t)
print(json.dumps({e: sum(x[2] for x in S if x[1] == e and a <= x[0] <= b) / sum(1 for x in S if x[1] == e and a <= x[0] <= b)
                  for e in ("cycles", "instructions")}))
