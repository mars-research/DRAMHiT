# usage: table.py [tag suffix, e.g. _new]  -- new memsys model (build/pfo_t0_p*<tag>.mem.json) vs measured, prefetch-only t0, 1x1
# measured fb_full = l1d_pend_miss.fb_full / cycles (cycles some request waited for an FB) -> compared with the model's fb_wait
import json, sys
tag = sys.argv[1] if len(sys.argv) > 1 else '_new'
meas = {0: (11.1, 29.3, 325, .826, .93, .15), 16: (16.9, 19.1, 323, .730, .88, 0.0), 48: (22.2, 16.7, 371, .53, .65, None)}
print(f"{'':6s} | {'cyc/line':>13s} | {'U':>12s} | {'W':>11s} | {'p':>12s} | {'fb_full':>12s} | {'xq_full':>11s} | model: ROB full, H_d, H_o, k, H")
for p in (0, 16, 48):
    m = json.load(open(f'build/pfo_t0_p{p}{tag}.mem.json')); a = m['avg']; M = meas[p]
    xq = '-' if M[5] is None else f'{M[5]:.2f}'
    print(f"pad {p:2d} | {m['TP']:5.1f} vs {M[0]:5.1f} | {a['U']:4.1f} vs {M[1]:4.1f} | {a['W']:4.0f} vs {M[2]:4.0f} | "
          f"{a['pft0_p']:.2f} vs {M[3]:.2f} | {a['fb_wait_frac']:.2f} vs {M[4]:.2f} | {a['xq_full_frac']:.2f} vs {xq} | "
          f"{a['RBFull_frac']:.2f}, {a['pft0_H_d']:.0f}, {a['pft0_H_o']:.0f}, {a['pft0_k']:.0f}, {a['pft0_H']:.0f}")
