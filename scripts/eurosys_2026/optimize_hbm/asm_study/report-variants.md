# Task 1 — find_batch optimization variants: performance, instruction breakdown, assembly-level verification

Machine: Intel Xeon Max 9462 (Sapphire Rapids / Golden Cove), 64 threads on socket 0 (32 cores × 2 HT),
table on HBM (node 2), 2.7 GHz fixed, hardware prefetchers off (MSR 0x1a4 = 0x2f).
Workload: bwgap a24 protocol — `--mode 11 --ht-type 3 --ht-size 536870912`, queue 128 / batch 64,
`KEY_PF_DIST=64 KEY_PF_HINT=t2`, read factor `(4000+f/2)/f`; fills 10/50/90, 3 reps each.
Compiler: the dev shell's gcc 11.3.

Raw table: [`tables/T1.md`](tables/T1.md) / `tables/T1.json`. Per-variant assembly: `builds/<v>/find_batch.S`
(+ `find_batch.lines.S` with source lines). Classifier: [`classify.py`](classify.py).

## 1. Variants

Two families; each variant flips exactly one PLAN.md technique relative to the family base
(`build_variant.sh`, every toggle checked to be visible / absent in the preprocessed macros).

| family | variant | change vs base | PLAN.md technique tested |
|---|---|---|---|
| scalar (attempt10/qcs) | `S_base` | — | ring offsets + compress value + kshift |
| | `S_idx` | `CAS_FIND_RING_OFFSETS=OFF` | "direct address" queue (byte offsets, no shift) |
| | `S_embcast` | `CAS_FIND_EMBCAST=ON` | avx compare with `{1to8}` memory broadcast |
| | `S_res128` | `SCALAR_FIND_RES128=ON` (new) | 128-bit result store (claimed to fail on scalar) |
| | `S_gprshift` | `CAS_FIND_KSHIFT=OFF` | value-mask shift in a GPR instead of `kshiftlb` |
| deep (attempt11/dvk_rka) | `D_best` | — | deep 4-entry pop/push, RES128, KADD, andn asm |
| | `D_kshift` | `DEEP_FIND_KADD=OFF` | `kaddb` vs `kshiftlb` (port-5 claim) |
| | `D_and` | `DEEP_FIND_PLAIN_AND=ON` (new) | andn asm vs C `&` |
| | `D_embcast` | `DEEP_FIND_EMBCAST=ON` (new) | `{1to8}` compare on the deep path |
| | `D_res512` | `DEEP_FIND_RES128=OFF` | 128-bit result store (claimed to work on deep) |
| | `D_embflag` | `DEEP_FIND_EMBCAST=ON` + `-DDEEP_EMBCAST_FLAG` (follow-up) | `{1to8}` compare + `kortestb` in one asm, flag output |

Source changes for the study: three new CMake toggles (`DEEP_FIND_PLAIN_AND`, `DEEP_FIND_EMBCAST`,
`SCALAR_FIND_RES128`), and `__attribute__((noinline))` on the 16 B `find_batch` overload so the scalar find
loop is its own symbol (it was inlined into the harness). `D_best` is instruction-identical to attempt11/dvk_rka
and reproduces its throughput (4882 vs 4877 Mfinds/s in E47).

## 2. Main table (fill 10; fill 90 Δ in the last column)

| variant | Mfinds/s | Δ f10 | HBM GB/s | instr / find (all) | find_batch instr / find | uops issued / find | p5+p11 uops / find | thread-cyc / find | Δ f90 |
|---|---|---|---|---|---|---|---|---|---|
| S_base | 4494 | | 317.3 | 55.3 | 44.27 | 56.4 | 12.39 | 29.1 | |
| S_idx | 4461 | −0.7 % | 313.0 | 60.1 | 49.57 | 60.2 | 13.58 | 30.9 | **−5.7 %** |
| S_embcast | 4562 | +1.5 % | 324.3 | 53.2 | 42.23 | 55.5 | 11.42 | 28.6 | +0.9 % |
| S_res128 | 4517 | +0.5 % | 317.0 | 60.2 | 49.68 | 61.4 | 13.15 | 29.6 | **−5.0 %** |
| S_gprshift | 4479 | −0.3 % | 317.0 | 56.9 | 46.47 | 58.3 | 12.88 | 29.4 | −0.6 % |
| D_best | **4882** | | **347.0** | 43.3 | 32.76 | 44.9 | 9.89 | 27.6 | |
| D_kshift | 4841 | −0.8 % | 342.8 | 43.1 | 32.65 | 44.8 | 9.87 | 27.7 | +1.7 % |
| D_and | 4841 | −0.8 % | 343.8 | 48.2 | 37.40 | 49.8 | 9.37 | 27.8 | −0.9 % |
| D_embcast | 4828 | −1.1 % | 340.7 | 44.0 | 33.44 | 45.2 | 10.74 | 27.9 | −1.6 % |
| D_res512 | 4836 | −0.9 % | 342.4 | 45.7 | 35.09 | 47.5 | 11.01 | 27.7 | −1.3 % |
| D_embflag | 4811 | −1.5 % | 340.6 | 42.9 | 32.29 | 44.7 | 10.06 | 27.7 | −0.5 % |

Run-to-run spread (min–max of 3 reps) is about ±1 % at fill 10 and ±0.5–1 % at fill 90, so Δs under ~1 % are noise.
Fill 10 is close to the HBM limit for both families (deep ≈ 347 GB/s), so instruction savings mostly show up at
fill 90, where the probe chains are longer and the core does more work per HBM line.

## 3. Dynamic instruction breakdown (find_batch, per find, fill 10)

Execution counts come from LBR (branch records → exact counts per straight-line range), scaled to
the measured find_batch instructions per find. Classes: `ld/st` scalar memory moves, `vld/vst` vector, `pf`
prefetch, `vec` vector ALU, `kmask` mask-register ops, `bmi` andn, `mov` register copies, `alu` integer ALU,
`br` branches; `mem ld/st` counts every memory operand including folded ones.

| variant | ld | st | vld | vst | pf | vec | kmask | crc | bmi | shift | lea | alu | mov | br | mem ld | mem st | total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| S_base | 4.26 | 2.24 | 1.01 | 2.02 | 2.02 | 5.07 | 2.04 | 1.01 | 0 | 3.10 | 3.06 | 11.21 | 5.18 | 2.08 | 8.29 | 4.26 | 44.27 |
| S_idx | 4.28 | 2.28 | 1.01 | 2.03 | 2.03 | 5.09 | 2.05 | 1.01 | 0 | **6.11** | 1.04 | 13.31 | 7.24 | 2.09 | 8.34 | 4.31 | 49.57 |
| S_embcast | **3.25** | 2.22 | 1.01 | 2.02 | 2.01 | **4.06** | 2.03 | 1.01 | 0 | 3.10 | 3.06 | 11.20 | 5.20 | 2.08 | 8.28 | 4.24 | 42.23 |
| S_res128 | **7.33** | **3.29** | 2.03 | 2.03 | 2.03 | 6.12 | 2.05 | 1.01 | 0 | 3.12 | 3.09 | 11.28 | 4.22 | 2.09 | **12.40** | 5.32 | 49.68 |
| S_gprshift | 4.27 | 2.25 | 1.01 | 2.02 | 2.02 | 5.09 | **3.05** | 1.01 | 0 | 3.12 | 3.08 | **12.26** | 5.20 | 2.09 | 8.32 | 4.28 | 46.47 |
| D_best | 1.36 | 1.38 | 3.28 | 1.25 | 2.01 | 3.08 | 2.08 | 0.99 | 3.04 | 3.19 | 2.67 | 5.31 | 1.50 | 1.62 | 6.65 | 3.12 | 32.76 |
| D_kshift | 1.36 | 1.37 | 3.27 | 1.24 | 2.00 | 3.07 | 2.08 | 0.99 | 3.02 | 3.18 | 2.66 | 5.30 | 1.49 | 1.61 | 6.63 | 3.11 | 32.65 |
| D_and | 1.84 | 1.86 | 3.27 | 1.24 | 2.00 | 3.06 | 2.08 | 0.99 | **0.01** | 3.18 | 2.66 | **8.28** | **5.31** | 1.61 | 7.12 | 3.60 | 37.40 |
| D_embcast | 1.36 | 1.37 | **2.25** | 1.25 | 2.01 | 3.07 | **2.82** | 0.99 | 3.03 | 3.19 | 2.66 | **6.32** | 1.50 | 1.62 | 6.64 | 3.12 | 33.44 |
| D_res512 | 1.59 | 1.64 | 3.24 | **0.50** | 1.99 | **4.02** | 2.16 | 0.98 | 3.00 | 3.16 | 2.64 | 5.50 | **2.84** | 1.85 | 6.82 | 2.63 | 35.09 |
| D_embflag | 1.36 | 1.38 | **2.26** | 1.25 | 2.01 | 3.09 | 2.09 | 0.99 | 3.04 | 3.20 | 2.67 | 5.82 | 1.50 | 1.62 | 6.66 | 3.13 | 32.29 |

Hot-path size (instructions executed ≥ 0.2× per find): S_base 43 (one find per loop pass), D_best 123
(one 4-find step per pass = 30.75 / find).

Measurement note: the first version of these tables used PEBS `instructions:upp` samples per instruction.
On Golden Cove several instructions retire per cycle and the sample is attributed to one of them, so the
per-instruction counts clumped (e.g. 5.8/find on a single `prefetcht0` in a once-per-find loop) and the class
breakdown was wrong. `profile_lbr.py` replaces it with LBR range counts; every instruction of the scalar
loop now shows 1.01 executions/find, and the sum matches the counter-measured instructions per find.
PEBS is kept only for the function-level find_batch share (`addr_counts_pebs.json`).
Example outputs of both methods for S_base (side-by-side per-instruction table, raw `perf script` lines, one
decoded LBR sample) are in [`examples/`](examples/), regenerated by `perf_examples.py`.

## 4. Verifying the PLAN.md claims at the assembly level

Snippets are from the hot-path diffs (`classify.py --list-hot`, addresses dropped).

### 4.1 andn saves a register copy — **confirmed (gcc 11)**

`hoff(h) = (h & bmask) << 4`. `and` overwrites its destination, so with the mask held in `esi`
gcc 11 must copy it first. `andn dst, ~mask, h` has three operands and leaves both inputs intact:

```
D_best (andn asm)                     D_and (C &)
mov    r11d,[r15+0x8]                 mov    ecx,[r15+0x8]
andn   ebx,esi,r11d                   mov    r12d,esi        ; copy of the mask
shl    rbx,0x4                        and    r12d,ecx
                                      shl    r12,0x4
andn   ecx,esi,[r8+r12+0x8]           mov    r11d,esi        ; copy
                                      and    r11d,[r8+rcx+0x8]
                                      mov    rbx,r11         ; and a second copy before the shift
```

Dynamic: bmi −3.03, alu +2.97, **mov +3.81**, plus +0.48 ld / +0.48 st spill traffic → **+4.6 instr/find**
(+11 %), +4.9 uops/find. Throughput cost is small (−0.8 % / −0.9 %) because fill 10 is HBM-bound and the
extra `mov`s are mostly eliminated at rename. Task 2 shows the trick depends on the compiler.

### 4.2 Byte-offset ("direct address") ring saves shifts — **confirmed**

With index rings every ring access becomes index → byte offset → address, and the index wraps:

```
S_base (byte offsets)                 S_idx (indices)
lea    rsi,[rax+0x80]                 lea    edi,[rcx+0x80]
and    rsi,rdi                        and    edi,r8d
                                      shl    rdi,0x4         ; index -> offset
lea    rsi,[r8+rax]                   mov    eax,ecx
                                      shl    rax,0x4         ; index -> offset
                                      add    rax,r10
add    rax,0x10 ; and rax,rdi         inc ecx ; and ecx,r8d ; mov edx,esi ; shl rdx,4 ; add rdx,r10
```

Dynamic: **shift +3.01/find**, alu +2.1, mov +2.1, lea −2.0 → +5.3 instr/find. Cost: −0.7 % at fill 10,
**−3.7 % at fill 50 and −5.7 % at fill 90**, so the gain grows with the core work per find.

### 4.3 Embedded-broadcast compare saves an instruction and a register

**Scalar: confirmed.** `vpcmpeqq k, zmm, QWORD PTR [key]{1to8}` replaces `mov rbx,[rsi]; vpbroadcastq zmm9,rbx`:
ld −1.01, vec −1.01 → −2.0 instr/find, and measured **p5+p11 uops −0.97/find**. `vpbroadcastq zmm, r64` is a
port-5 uop; the embedded broadcast uses the load port instead. Result: +1.5 % (f10), +0.9 % (f90), the only
scalar variant that beats its base everywhere.

**Deep: not confirmed under gcc 11 (net loss).** The broadcast is gone (vld −1.03), but the compare mask
comes out of the `"=k"` asm output and gcc 11 moves it to a GPR to test it and back for `kaddb`:

```
vpcmpeqq k1, zmm15, QWORD PTR [...]{1to8}
kmovb  r15d, k1           ; to GPR
test   r15b, r15b
je     ...
kmovb  k4, r15d           ; back to a mask register
kaddb  k6, k4, k4
```

kmask +0.74, alu +1.01 → +0.68 instr/find, measured p5+p11 +0.85/find (GPR→k `kmovb` is a port-5 uop).
−1.1 % / −1.6 %. Under clang 21 the round trip disappears (task 2).

**Follow-up: `D_embflag` removes the round trip under gcc 11.** The round trip is a register-allocation
choice in the 4× unrolled loop, not something the asm forces: a small standalone loop with the same
`cmp_key_bcast` already gets `kortestb`. Putting the test inside the asm and returning ZF as a flag output
(`cmp_key_bcast_nz`, `"=@ccnz"`) leaves gcc nothing to test in a GPR:

```
vpcmpequq   k7{k1}, zmm14, QWORD PTR [r15]{1to8}
kortestb    k7, k7
je          ...
vmovd       xmm7, DWORD PTR [r15+0xc]
kaddb       k4, k7, k7     ; reads k7 directly
```

vs D_best per find: `vpbroadcastq` −1.02, and one of the four entries (the one ending the loop) gets
`setne` + `test` (+0.25 each), because gcc materializes the bool there → **−0.47 find_batch instr/find**
(32.29 vs 32.76), kmask back to D_best's 2.09, uops issued 44.7 vs 44.9. p5+p11 is 10.06 vs 9.89.

Throughput does not move beyond noise. Against the T1 D_best (measured days earlier): −1.5 % f10, −0.1 % f50,
−0.5 % f90. A same-session control, D_best / D_embcast / D_embflag interleaved, 3 reps
(`bwgap/logs/asm_T1ctl`), median [min–max] Mfinds/s:

| fill | D_best | D_embcast | D_embflag |
|---|---|---|---|
| 10 | 4762 [4638–4825] | 4771 [4608–4796] | 4831 [4710–4848] |
| 90 | 2901 [2874–2950] | 2854 [2838–2858] | 2811 [2805–2837] |

Fill 10 has a 4 % rep-to-rep spread that day and no order between the three. At fill 90 D_embflag is the
lowest of the three in the control but −0.5 % in T1, so its sign is not settled. The `{1to8}` gain on deep is
one load-port uop per find. D_best's broadcast was already the memory form (no port 5), so there was no port-5
uop to remove, unlike the scalar path. The asm fix is correct, but on this path the instruction it saves was
not a bottleneck.

### 4.4 128-bit result store: fails on scalar, works on deep — **confirmed, and the cause is register pressure**

**Scalar (`S_res128`).** One 16 B store replaces two scalar stores (value, id), but the scalar loop has no
free register left. The output cursor `r14` is evicted to the stack and an extra xmm temp is needed:

```
S_base                                S_res128
mov    esi,[rsi+0xc]                  mov    r8,[rsp-X]          ; reload output cursor (spilled)
vpcompressq zmm0{k7}{z},zmm8          vmovd  xmm13,[rsi+0xc]     ; key id into an xmm
mov    [r14],esi                      vpcompressq zmm12{k7}{z},zmm8
vmovq  [r14+0x8],xmm0                 vpunpcklqdq xmm14,xmm13,xmm12
add    r14,0x10                       vmovdqu [r8],xmm14
                                      add    r8,0x10
                                      mov    [rsp-X],rsi         ; spill
                                      mov    [rsp-X],r8          ; spill cursor back
                                      mov    r8,[rip+X]          ; reload a global the cursor's register held
```

ld +3.07, st +1.05, **mem ld 8.29 → 12.40/find** → +5.4 instr/find; −2.7 % at fill 50, **−5.0 % at fill 90**.

**Deep (`D_best` vs `D_res512`).** The deep loop builds 4 results at once. Without RES128 the 64 B result
assembly costs vec +0.94, mov +1.34, br +0.23 per find (+2.3 instr/find, +1.1 p5+p11 uops/find) and
D_res512 is slower at every fill (−0.9 / −1.2 / −1.3 %). The deep loop builds the 16 B results in vector
registers it already holds, so RES128 needs no extra GPR there.

### 4.5 kaddb reduces port-5 pressure — **refuted on this CPU**

`D_kshift` differs from `D_best` by exactly 4 × `kaddb k,k,k` → `kshiftlb k,k,1` in the whole function.
Measured p5+p11 uops/find: 9.89 vs 9.87; Δ −0.8 % at f10, +1.7 % at f90 (noise, in opposite directions).
uops.info gives both instructions as 1 uop on port 5, latency 4, on SKX, CLX, ICL and EMR. Every
mask shift/add/unpack is p5-only; only the mask logic ops, tests and `kmov k,k` run on port 0.
kaddb is therefore just a different spelling of the same shift and saves nothing.

(The earlier interim statement that uops.info lists KADDB on port 0 for SKX was a misreading and is withdrawn.)

### 4.6 Value-mask shift in a GPR (`S_gprshift`)

gcc 11 lowers the C `key_cmp << 1` with a mask round trip, `kmovb ebx,k5; add ebx,ebx; kmovb k7,ebx`, in
place of `kshiftlb k7,k5,1`: kmask +1.0, alu +1.0 → +2.2 instr/find, p5+p11 +0.5/find; −0.3 % / −0.6 %.
The hand-written `_kshiftli_mask8` wins slightly under gcc 11. gcc 15 emits `kshiftlb` by itself (task 2).

## 5. Summary for task 1

| claim (PLAN.md) | assembly evidence | measured effect | verdict |
|---|---|---|---|
| andn saves a register copy | 3.8 `mov`/find appear without it | +4.6 instr/find, −0.8…−1.3 % | confirmed (gcc 11) |
| byte-offset ring saves shifts | +3 `shl`/find without it | −0.7 % f10 … −5.7 % f90 without it | confirmed |
| `{1to8}` compare saves an instr + reg | −1 ld, −1 `vpbroadcastq`, −1 p5 uop/find (scalar) | +1.5 % scalar; −1.1 % deep (gcc 11 `kmovb` round trip); flag-output asm (D_embflag) fixes the round trip, −0.5 instr/find, throughput within noise | confirmed scalar; deep: instruction saved, not a bottleneck |
| 128-bit result fails on scalar (register pressure) | output cursor spilled, +3 loads/find | −5.0 % at f90 | confirmed, cause = spill |
| 128-bit result works on deep | 64 B assembly costs +2.3 instr/find | D_res512 −0.9…−1.3 % | confirmed |
| kadd reduces port-5 pressure | kaddb and kshiftlb are both p5 | p5 identical, Δ is noise | refuted |
