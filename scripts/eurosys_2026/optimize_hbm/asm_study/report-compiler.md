# Task 2 — Do the hand optimizations survive a newer compiler?

Same 10 variants as task 1, rebuilt with two newer compilers from nixpkgs (`compilers/fetch.sh`):

| set | compiler | notes |
|---|---|---|
| (task 1) | gcc 11.3 | dev-shell default, non-PIE link |
| `gcc15` | gcc 15.3.0 | PIE |
| `clang21` | clang 21.1.8 + LLVM 21 ar/ranlib/lld | PIE, LTO needs matching bintools; `-Wno-c++11-narrowing`; `_bit_scan_forward` shim in `kvtypes.hpp` |

Build: `CXX_SET=gcc15|clang21 ./build_variant.sh <v> _<set>`. Measured with the task-1 protocol at fills 10 and 90
(3 reps) plus port / top-down counters and LBR profiles at fill 10. Tables: [`tables/T2.md`](tables/T2.md), `T2.json`.

## 1. Throughput by compiler

Mfinds/s, fill 10 / fill 90:

| variant | gcc 11 | gcc 15 | clang 21 |
|---|---|---|---|
| S_base | 4494 / 2684 | **4616 / 2749** | 4492 / 2727 |
| S_idx | 4461 / 2531 | 4432 / 2589 | 4236 / 2542 |
| S_embcast | 4562 / 2707 | **4641 / 2727** | 4531 / 2746 |
| S_res128 | 4517 / 2550 | 4480 / 2667 | 4408 / 2691 |
| S_gprshift | 4479 / 2667 | 4637 / 2748 | 4433 / 2698 |
| D_best | **4882 / 2862** | 4829 / 2888 | 4570 / 2609 |
| D_kshift | 4841 / 2910 | 4836 / 2900 | 4571 / 2620 |
| D_and | 4841 / 2836 | 4837 / 2875 | **4703 / 2830** |
| D_embcast | 4828 / 2817 | 4779 / 2818 | 4569 / 2604 |
| D_res512 | 4836 / 2826 | 4799 / 2855 | 4471 / 2580 |

Each variant against its own family base under the same compiler (fill 10 / fill 90):

| variant | toggle | gcc 11 | gcc 15 | clang 21 |
|---|---|---|---|---|
| S_idx | ring by index | −0.7 / **−5.7 %** | −4.0 / −5.8 % | **−5.7 / −6.8 %** |
| S_embcast | `{1to8}` compare | +1.5 / +0.9 % | +0.5 / −0.8 % | +0.9 / +0.7 % |
| S_res128 | 16 B result store | +0.5 / −5.0 % | −2.9 / −3.0 % | −1.9 / −1.3 % |
| S_gprshift | mask shift in GPR | −0.3 / −0.6 % | +0.5 / 0.0 % | −1.3 / −1.1 % |
| D_kshift | kshiftlb not kaddb | −0.8 / +1.7 % | +0.1 / +0.4 % | 0.0 / +0.4 % |
| D_and | C `&` not andn asm | −0.8 / −0.9 % | +0.2 / −0.5 % | **+2.9 / +8.5 %** |
| D_embcast | `{1to8}` compare | −1.1 / −1.6 % | −1.0 / −2.4 % | 0.0 / −0.2 % |
| D_res512 | 64 B result assembly | −0.9 / −1.3 % | −0.6 / −1.1 % | −2.2 / −1.1 % |

## 2. Instruction count and breakdown

Static size of `find_batch` (whole function) and dynamic instructions per find (LBR, fill 10):

| variant | static g11 / g15 / cl21 | dynamic / find g11 / g15 / cl21 |
|---|---|---|
| S_base | 286 / 423 / 143 | 44.3 / 43.4 / 42.4 |
| S_res128 | 290 / 430 / 146 | 49.7 / 47.5 / 44.5 |
| D_best | 602 / 897 / 478 | 32.8 / 33.8 / 35.3 |
| D_and | 625 / 911 / 473 | 37.4 / 36.5 / 34.4 |
| D_res512 | 636 / 911 / 500 | 35.1 / 35.6 / 37.8 |

Static size says little about speed. gcc 15's function is about 50 % larger than gcc 11's (more unrolled
and duplicated paths: crc32 16→24, prefetch 18→24), yet its hot loop is the same length. clang's is about 2×
smaller and its hot path is about as long.

Dynamic class breakdown of the base builds (per find):

| build | ld | st | vld | vst | vec | kmask | bmi | shift | lea | alu | mov | total |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D_best gcc 11 | 1.36 | 1.38 | 3.28 | 1.25 | 3.08 | 2.08 | 3.04 | 3.19 | 2.67 | 5.31 | 1.50 | 32.76 |
| D_best gcc 15 | 1.91 | 1.91 | 3.28 | 1.24 | 3.03 | 2.05 | 3.03 | 3.19 | 2.66 | 5.37 | 1.47 | 33.75 |
| D_best clang 21 | 2.31 | **4.29** | 3.32 | 1.27 | 3.10 | 2.13 | 3.06 | 3.15 | 2.37 | 4.24 | 1.38 | 35.25 |
| D_and clang 21 | 2.33 | 1.25 | 3.34 | 1.28 | 3.12 | 2.15 | 0.01 | 3.17 | 2.38 | 7.33 | 3.43 | 34.44 |
| S_base gcc 11 | 4.26 | 2.24 | 1.01 | 2.02 | 5.07 | 2.04 | 0 | 3.10 | 3.06 | 11.21 | 5.18 | 44.27 |
| S_base gcc 15 | 4.27 | 2.25 | 1.01 | 2.02 | 5.05 | 2.04 | 0 | 3.12 | 3.10 | 11.22 | 4.20 | 43.41 |
| S_base clang 21 | 6.30 | 4.27 | 1.00 | 1.02 | 3.04 | 2.04 | 0 | 3.11 | 1.04 | 11.32 | 4.15 | 42.43 |

Stack references in `find_batch` (static, `[rsp…]` + `[rbp…]`; clang addresses its frame via `rbp`):

| build | gcc 11 | gcc 15 | clang 21 |
|---|---|---|---|
| S_base | 34 | 53 | 6 |
| S_res128 | 36 | 57 | 10 |
| D_best | 58 | 98 | 74 |
| D_and | 63 | 95 | 42 |

## 3. Technique by technique

### andn asm — the clearest compiler dependence

| compiler | what plain C `(h & bmask) << 4` compiles to | asm andn effect |
|---|---|---|
| gcc 11 | `mov r12d,esi; and r12d,ecx` (mask copy per use) | helps: −4.6 instr/find, +0.8 % |
| gcc 15 | still copies (`mov` 4.30/find in D_and vs 1.47 in D_best) | neutral: 0.2 % / −0.5 % |
| clang 21 | **emits `andn` itself** (it holds `~bmask` and uses BMI1) | **hurts: −2.9 % / −8.5 %** |

Why the asm hurts under clang: the asm declares its input as `"rm"(h)`. gcc picks the register form, but
clang always resolves `"rm"` to the memory form. It stores `h` to the frame and passes the stack slot:

```
mov    eax,DWORD PTR [r11+rax*1+0x8]
mov    DWORD PTR [rbp-0xa0],eax          ; store only to satisfy the "m" alternative
andn   eax,r15d,DWORD PTR [rbp-0xa0]     ; reload through the andn memory operand
```

That is +3.0 stores/find and the same number of reloads (st 4.29 in D_best_clang21 vs 1.25 in D_and_clang21),
32 extra stack references, and store-forwarding latency on the address path of every probe. Plain C under
clang has no copies and no spills, which makes D_and_clang21 the fastest clang deep build. A one-character
fix (`"r"(h)` instead of `"rm"(h)`) should remove the penalty; it was not measured here.

PLAN.md expected the andn trick might matter only because of the outdated compiler. That is half right:
gcc 15 makes it unnecessary (neutral), and clang 21 makes it harmful because of the asm constraint.

### value-mask shift (`_kshiftli_mask8` vs C `<< 1`)

- gcc 11: `kmovb ebx,k5; add ebx,ebx; kmovb k7,ebx`, slightly worse (−0.3 / −0.6 %).
- gcc 15: emits `kshiftlb k2,k7,0x1` from plain C; S_gprshift_gcc15 equals S_base_gcc15 (+0.5 / 0.0 %).
- clang 21: keeps the compare result in a GPR (`add dl,dl; kmovd k1,edx`), −1.3 / −1.1 %.

The intrinsic is needed for gcc 11 and clang 21; gcc 15 makes it redundant.

### `{1to8}` embedded-broadcast compare

- Scalar: wins or is neutral under every compiler (−1 load, −1 port-5 broadcast per find).
- Deep: gcc 11 and gcc 15 round-trip the asm `"=k"` mask through a GPR (`kmovb r,k; test; kmovb k,r`), −1 to −2.4 %.
  clang keeps it in a mask register (4 × `{1to8}` compares, 1 `vpbroadcastq`), so it is break-even (0.0 / −0.2 %).
  The deep loss comes from how gcc handles the asm mask output, not from the instruction.

### byte-offset ring

The shift savings hold under every compiler and the cost of turning them off grows with newer compilers:
−5.7 % / −6.8 % under clang. No compiler turns the index ring into byte offsets on its own.

### 128-bit result store

- Scalar: loses under every compiler (−1.3 % to −5.0 % at f90). Under gcc 15 the spill shrinks
  (ld 6.30 vs 7.33) and the loss is −3.0 %; clang has fewer spills and loses least (−1.3 %).
- Deep: RES128 wins under every compiler (D_res512 −0.6 % to −2.2 %).

### kaddb vs kshiftlb

Neutral under every compiler (|Δ| ≤ 0.8 % at f10). Same port, as in task 1.

## 4. Which compiler is best

- **Deep path: gcc 11 ≈ gcc 15 > clang 21.** clang's D_best is −6.4 % (f10) / −8.8 % (f90) vs gcc 11, almost
  entirely from the andn `"rm"` spill; its best deep build (D_and) is −3.7 % / −1.1 %. The remaining gap
  matches the extra scalar loads clang uses on the hot path (ld 2.33 vs 1.36/find).
- **Scalar path: gcc 15 is best** (S_base +2.7 % / +2.4 % vs gcc 11) with one fewer `mov` per find; clang ties gcc 11.
- No newer compiler made the main data-layout choices (byte-offset ring, deep vectorization, RES128 on deep)
  unnecessary. The newer compilers absorbed the instruction-selection tricks (andn on gcc 15/clang, kshift on
  gcc 15), and one of those tricks turned harmful under clang because of an asm constraint.
