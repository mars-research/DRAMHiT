#!/usr/bin/env python3
"""Pad sweep (sweep_pad.sh): table + plot of the prefetch-only 1x1 metrics against pad, for t0 and t1.
Usage: an_sweep.py [logdir]   -> <logdir>/sweep_pad.csv, <logdir>/sweep_pad.png"""
import os, sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

L = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'logs')
PADS = range(0, 121, 8)

def rd(tag):
    d = {}
    try:
        for l in open(os.path.join(L, tag + '.core.perf')):
            s = l.split(',')
            if len(s) > 3 and s[0].isdigit():
                d[s[2]] = int(s[0])
    except FileNotFoundError:
        return None
    return d

rows = []
for h in ('t0', 't1'):
    sw = 'sw_prefetch_access.t0' if h == 't0' else 'sw_prefetch_access.t1_t2'
    for p in PADS:
        a, b = rd(f'sw_pfo_{h}_p{p}_1x1'), rd(f'sw_pfohint_{h}_p{p}_1x1')
        if not a or not b:
            continue
        c, L_, o = a['cycles'], a['offcore_requests.data_rd'], a['offcore_requests_outstanding.data_rd']
        n = b[sw]
        rows.append(dict(hint=h, pad=p, cyc_line=c / L_, U=o / c, W=o / L_,
                         p=b['l2_rqsts.hwpf_miss'] / n, swpf=b['l2_rqsts.swpf_miss'] / n,
                         sent=(b['l2_rqsts.hwpf_miss'] + b['l2_rqsts.swpf_miss']) / n,
                         fb_full=a['l1d_pend_miss.fb_full'] / c, xq_full=a['xq.full_cycles'] / c))

cols = ['hint', 'pad', 'cyc_line', 'U', 'W', 'p', 'swpf', 'sent', 'fb_full', 'xq_full']
with open(os.path.join(L, 'sweep_pad.csv'), 'w') as f:
    f.write(','.join(cols) + '\n')
    for r in rows:
        f.write(','.join(str(r[k]) if k in ('hint', 'pad') else f'{r[k]:.4f}' for k in cols) + '\n')
print(f"{'hint':4} {'pad':>3} {'cyc/ln':>6} {'U':>5} {'W':>4} {'p':>5} {'swpf':>5} {'sent':>5} {'fbfull':>6} {'xqfull':>6}")
for r in rows:
    print(f"{r['hint']:4} {r['pad']:3} {r['cyc_line']:6.1f} {r['U']:5.1f} {r['W']:4.0f} {r['p']:5.3f} "
          f"{r['swpf']:5.3f} {r['sent']:5.3f} {r['fb_full']:6.2f} {r['xq_full']:6.2f}")

# small multiples, one measure per panel, shared x = pad; t0 blue circles, t1 orange squares
STY = {'t0': dict(color='#2a78d6', marker='o'), 't1': dict(color='#eb6834', marker='s')}
PANELS = [('cyc_line', 'Cycles per line', None), ('U', 'U = mean outstanding reads', None),
          ('W', 'W = read latency (cycles)', None), ('p', 'p = overflow share (hwpf / prefetches)', (0, 1)),
          ('fb_full', 'FB-full cycle share', (0, 1)), ('xq_full', 'XQ-full cycle share', (0, 1))]
plt.rcParams.update({'font.size': 10, 'axes.edgecolor': '#c3c2b7', 'axes.labelcolor': '#3d3d3a',
                     'xtick.color': '#6b6a63', 'ytick.color': '#6b6a63'})
fig, axs = plt.subplots(2, 3, figsize=(14, 7.5), sharex=True)
for ax, (k, title, ylim) in zip(axs.flat, PANELS):
    for h in ('t0', 't1'):
        rs = [r for r in rows if r['hint'] == h]
        if rs:
            ax.plot([r['pad'] for r in rs], [r[k] for r in rs], lw=2, ms=6, label=f'prefetch{h}', **STY[h])
            last = rs[-1]
            ax.annotate(h, (last['pad'], last[k]), xytext=(6, 0), textcoords='offset points',
                        va='center', fontsize=9, color='#3d3d3a')
    ax.set_title(title, loc='left', fontsize=11, color='#1a1a19')
    if ylim:
        ax.set_ylim(*ylim)
    else:
        ax.set_ylim(bottom=0)
    ax.grid(axis='y', color='#e8e7e2', lw=0.8)
    ax.spines[['top', 'right']].set_visible(False)
    ax.set_xticks(list(PADS)[::2])
for ax in axs[1]:
    ax.set_xlabel('pad (dependent adds per prefetch)')
axs[0][0].legend(frameon=False, loc='upper left')
fig.suptitle('Prefetch-only loop on HBM, 1 core / 1 thread, hardware prefetchers off', x=0.01, ha='left',
             fontsize=12, color='#1a1a19')
fig.tight_layout()
out = os.path.join(L, 'sweep_pad.png')
fig.savefig(out, dpi=130, facecolor='white')
print('->', out)
