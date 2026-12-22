#!/usr/bin/env python3
"""uiCA emulation-mode (execution-driven, Unicorn) input for D_scalar's hot loop: no trace, synthetic data.
  emu_state.py <dir>        (a run_t1.sh D_scalar dir: reads D_scalar_find_batch.bin, fn.txt)
Writes <dir>/emu/{D_scalar_loop.bin, emu_state.json}.

Why the loop and not the whole function: find_batch_best_scalar calls std::span helpers (not inlined into the
no-avx function) before the loop, and the emulator ends the program when execution leaves the code. So the code is
the function from the 4-find loop head (+0xd0 = 0x4692d0) to its end; the loop's exit path calls out and ends the
program. The loop exit is patched to jump to the end of the code (the program ends there; the epilogue
writes the table object and calls out). In the loop no instruction is RIP-relative, all jumps are relative and stay inside, and the loop head is 16 B
into a 64 B line (run uiCA with -alignmentOffset 16).

Registers at the loop head (from the asm): r12 table, r13 ring tail, r14 ring head, rax ~ring_bytes (wrap mask),
r15 bucket mask (HT_BUCKET_MASK), rbx result pointer, rbp argument pointer; stack: [rsp+8] steps_end,
[rsp+0x3c] not_found (dword), [rsp+0x10] / [rsp+0x48] spills.

Data = the measured run's configuration, statistically: --ht-size 536870912 (8 GiB, 4-slot 64 B buckets), fill 10
(0.4 keys per bucket), uniform keys, value = key, finds of present keys only (read-factor run), ring of 128 entries
full (127 finds in flight). Each looked-up key's bucket holds Poisson(0.4) other keys (cap 3) and the key at a
uniform position among them (insertion order). Buckets are never full here (P ~ 1e-3 at fill 10), so no re-probes.
Warm regions: the argument, result, ring and stack lines start in the caches. In the real program (and so in trace
mode, which replays the real addresses) the harness rewrites one 64-entry argument buffer before every call and the
results go to one reused buffer, so those lines are L1 hits; a flat emulated array cannot reuse addresses, and cold it
costs one demand miss to memory per 4-find step (32 cycles/find instead of ~12). Warm, they start in L1/L2 and become
L2 hits once the table stream evicts them from L1. The table starts cold."""
import json, random, sys
from pathlib import Path

D = Path(sys.argv[1]); E = D / "emu"; E.mkdir(exist_ok=True)
LOOP_OFF = 0xd0
code = (D / "D_scalar_find_batch.bin").read_bytes()
# loop exit (+0x38d: mov ebx,[rsp+0x3c]; mov r12,[rsp+0x30], 9 B) -> jmp to the end of the code + 4 B nop: the program
# falls off the end when the loop finishes (the epilogue writes the table object and calls out; never in the window)
EXIT_OFF = 0x38d
assert code[EXIT_OFF:EXIT_OFF + 9] == bytes.fromhex("8b5c243c4c8b642430"), code[EXIT_OFF:EXIT_OFF + 9].hex()
loop = bytearray(code[LOOP_OFF:])
x = EXIT_OFF - LOOP_OFF
loop[x:x + 9] = b"\xe9" + (len(loop) - (x + 5)).to_bytes(4, "little", signed=True) + bytes.fromhex("0f1f4000")
(E / "D_scalar_loop.bin").write_bytes(bytes(loop))

CAP = 536870912                  # slots
MASK = (CAP - 1) & ~3            # HT_BUCKET_MASK: slot index of a bucket's first slot
RING = 128; ENTRY = 16
NSTEPS = int(sys.argv[2]) if len(sys.argv) > 2 else 1120   # 4-find steps; the loop then exits and the program ends (see below)
rng = random.Random(1775762440565610239)

def crc32c(k, c=0xffffffff):     # crc32 r64 (SSE4.2), init 0xffffffff, no final xor (checked against the instruction)
    for b in k.to_bytes(8, "little"):
        c ^= b
        for _ in range(8):
            c = (c >> 1) ^ (0x82F63B78 if c & 1 else 0)
    return c

def poisson(lam):
    import math
    l, k, p = math.exp(-lam), 0, 1.0
    while True:
        p *= rng.random()
        if p <= l: return k
        k += 1

def key():
    return rng.getrandbits(64) | 1

ring_keys = [key() for _ in range(RING - 1)]
arg_keys = [key() for _ in range(NSTEPS * 4)]
buckets = {}
for k in ring_keys + arg_keys:
    b = (crc32c(k) & MASK)
    slots = buckets.setdefault(b, [])
    if not slots:
        others = [key() for _ in range(min(poisson(0.4), 3))]
        pos = rng.randint(0, len(others))
        slots.extend(others[:pos] + [k] + others[pos:])
    elif len(slots) < 4:
        slots.append(k)
    else:
        raise SystemExit("bucket overflow (re-probe not modelled)")

table_init = [{"kind": "values", "offset": b * 16, "elem": 8, "data": [x for k in slots for x in (k, k)]}
              for b, slots in sorted(buckets.items())]
ring = []
for i, k in enumerate(ring_keys):
    ring += [k, crc32c(k) | ((1000000 + i) << 32)]           # {key, hash (dword), key_id (dword)}
args = []
for i, k in enumerate(arg_keys):
    args += [k, i << 32]                                      # {key, reserved, id}
state = {
    "config": "XMAX_hbm",
    "registers": {"r12": "table", "r13": "ring", "r14": f"ring+{(RING - 1) * ENTRY:#x}",
                  "rax": f"{(~(RING * ENTRY)) & ((1 << 64) - 1):#x}", "r15": f"{MASK:#x}",
                  "rbx": "res", "rbp": "args", "rsp": "stk+0x800"},
    "memory": {      # warm order matters (memsys.warm touches regions in this order, L1 is LRU): args last but ring/stack
        "table": {"size": f"{CAP * 16 >> 30}G", "init": table_init},
        "res": {"size": f"{-(-NSTEPS * 64 // 4096) * 4}K", "warm": True},
        "args": {"size": f"{-(-NSTEPS * 64 // 4096) * 4}K", "warm": True,
                 "init": [{"kind": "values", "offset": 0, "elem": 8, "data": args}]},
        "ring": {"size": "4K", "warm": True, "init": [{"kind": "values", "offset": 0, "elem": 8, "data": ring}]},
        "stk": {"size": "4K", "warm": True, "init": [{"kind": "values", "offset": 0x808, "elem": 8, "data": [f"args+{NSTEPS * 64:#x}"]}]},
    },
    "run": {"loopHead": 0, "maxRounds": None, "maxInstructions": 10000000},
}
(E / "emu_state.json").write_text(json.dumps(state))
occ = [len(s) for s in buckets.values()]
print(E, f"{len(buckets)} buckets, keys/bucket mean {sum(occ) / len(occ):.2f}, code {len(code) - LOOP_OFF} B")
