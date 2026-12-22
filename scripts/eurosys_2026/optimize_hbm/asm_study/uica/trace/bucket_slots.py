#!/usr/bin/env python3
"""Bucket occupancy and key slot per find, from D_scalar's steptrace registers.
  bucket_slots.py <run dir>      (D_scalar_t1_f10_<smt>)
At each slot-0 jne of the 4 unrolled pops the 4 key slots of the bucket and the searched key are in registers
(assignment per copy, from D_scalar_find_batch.S). Occupancy = non-zero key slots; slot = index equal to the key."""
import math, struct, sys
from collections import Counter
from pathlib import Path
D = Path(sys.argv[1])
R = {n: i + 1 for i, n in enumerate("rax rbx rcx rdx rsi rdi rbp rsp r8 r9 r10 r11 r12 r13 r14 r15".split())}
# jne address: (k0, k1, k2, k3, key)   k3 of copy 0 is in rdi (loaded at 4692f9, spilled to [rsp+0x10] later)
COPIES = {0x469320: ("r9", "r10", "r11", "rdi", "rsi"), 0x469389: ("r8", "r10", "r11", "r13", "rdi"),
          0x4693f2: ("r8", "r10", "r11", "r13", "rdi"), 0x46945b: ("rdi", "r9", "r10", "r11", "rsi")}
data = (D / "D_scalar.trc").read_bytes(); n = (len(data) - 32) // 136
occ, slot, joint = Counter(), Counter(), Counter()
for r in struct.iter_unpack("<17Q", data[32:32 + n * 136]):
    regs = COPIES.get(r[0])
    if regs is None: continue
    ks = [r[R[x]] for x in regs[:4]]; key = r[R[regs[4]]]
    m = sum(k != 0 for k in ks); s = ks.index(key) if key in ks else -1
    occ[m] += 1; slot[s] += 1; joint[(m, s)] += 1
N = sum(occ.values())
lam = 0.4  # fill 10: 53.7 M keys / 134.2 M buckets
# Poisson model for the bucket of a looked-up key: others ~ Poisson(lam), key at a uniform position among m = others+1
pm = {m: math.exp(-lam) * lam ** (m - 1) / math.factorial(m - 1) for m in range(1, 4)}; pm[4] = 1 - sum(pm.values())
ps = {s: sum(pm[m] / m for m in range(s + 1, 5)) for s in range(4)}
print(f"{D.name}: {N} finds")
print("keys in the looked-up bucket:   " + "  ".join(f"{m}: {100 * occ[m] / N:5.1f} % (Poisson {100 * pm.get(m, 0):5.1f} %)" for m in range(1, 5)))
print("slot holding the searched key:  " + "  ".join(f"{s}: {100 * slot[s] / N:5.1f} % (Poisson {100 * ps[s]:5.1f} %)" for s in range(4)), f" not found: {slot[-1]}")
print("joint (keys in bucket, slot):   " + "  ".join(f"({m},{s}) {100 * c / N:.1f}%" for (m, s), c in sorted(joint.items())))
# per-bucket occupancy (not size-biased): P(bucket has m keys) ~ P_find(m) / m for m >= 1
w = {m: occ[m] / m for m in occ}; tot = sum(w.values())
print("occupied buckets by key count:  " + "  ".join(f"{m}: {100 * w[m] / tot:5.1f} %" for m in sorted(w)),
      f"  mean keys per occupied bucket {sum(m * w[m] for m in w) / tot:.3f} (Poisson {lam / (1 - math.exp(-lam)):.3f})")
