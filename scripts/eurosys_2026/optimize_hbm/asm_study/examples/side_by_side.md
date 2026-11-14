# S_base: find_batch hot loop, executions per find estimated two ways
(both scaled so that the whole function sums to the measured 44.27 find_batch instr/find)

| addr | instruction | PEBS samples | PEBS → per find | LBR → per find |
|---|---|---|---|---|
| 468a76 | `lea    rsi,[rax+0x80]` | 397 | 0.00 | 1.01 |
| 468a7d | `and    rsi,rdi` | 197 | 0.00 | 1.01 |
| 468a80 | `mov    ecx,r9d` | 26 | 0.00 | 1.01 |
| 468a83 | `and    ecx,DWORD PTR [r8+rsi*1+0x8]` | 2549339 | 2.99 | 1.01 |
| 468a88 | `lea    rsi,[r8+rax*1]` | 574 | 0.00 | 1.01 |
| 468a8c | `mov    r11,rcx` | 68 | 0.00 | 1.01 |
| 468a8f | `mov    ecx,DWORD PTR [rsi+0x8]` | 1428 | 0.00 | 1.01 |
| 468a92 | `mov    ebx,r9d` | 2721684 | 3.19 | 1.01 |
| 468a95 | `and    ebx,ecx` | 812 | 0.00 | 1.01 |
| 468a97 | `shl    rbx,0x4` | 1214 | 0.00 | 1.01 |
| 468a9b | `vmovdqa64 zmm8,ZMMWORD PTR [r10+rbx*1]` | 200890 | 0.24 | 1.01 |
| 468aa2 | `mov    rbx,QWORD PTR [rsi]` | 2753704 | 3.23 | 1.01 |
| 468aa5 | `shl    r11,0x4` | 395 | 0.00 | 1.01 |
| 468aa9 | `vpbroadcastq zmm9,rbx` | 1957 | 0.00 | 1.01 |
| 468aaf | `vpcmpequq k5{k4},zmm8,zmm9` | 66631 | 0.08 | 1.01 |
| 468ab6 | `add    rax,0x10` | 3818131 | 4.48 | 1.01 |
| 468aba | `prefetcht0 BYTE PTR [r10+r11*1]` | 4961023 | 5.82 | 1.01 |
| 468abf | `lea    r11,[r8+rdx*1]` | 88 | 0.00 | 1.01 |
| 468ac3 | `add    rdx,0x10` | 11912 | 0.01 | 1.01 |
| 468ac7 | `and    rax,rdi` | 1805514 | 2.12 | 1.01 |
| 468aca | `and    rdx,rdi` | 77912 | 0.09 | 1.01 |
| 468acd | `kortestb k5,k5` | 10100 | 0.01 | 1.01 |
| 468ad1 | `je     468a38` | 16453 | 0.02 | 1.01 |
| 468ad7 | `mov    esi,DWORD PTR [rsi+0xc]` | 2827757 | 3.32 | 1.01 |
| 468ada | `kshiftlb k7,k5,0x1` | 72138 | 0.08 | 1.01 |
| 468ae0 | `vpcompressq zmm0{k7}{z},zmm8` | 231365 | 0.27 | 1.01 |
| 468ae6 | `mov    DWORD PTR [r14],esi` | 2439526 | 2.86 | 1.01 |
| 468ae9 | `vmovq  QWORD PTR [r14+0x8],xmm0` | 139089 | 0.16 | 1.01 |
| 468aef | `add    r14,0x10` | 129 | 0.00 | 1.01 |
| 468af3 | `mov    rbx,QWORD PTR [r13+0x0]` | 17840 | 0.02 | 1.01 |
| 468af7 | `mov    r15,r12` | 1971863 | 2.31 | 1.01 |
| 468afa | `crc32  r15,rbx` | 95146 | 0.11 | 1.01 |
| 468b00 | `mov    ecx,r9d` | 85 | 0.00 | 1.01 |
| 468b03 | `vmovd  xmm13,r15d` | 29708 | 0.03 | 1.01 |
| 468b08 | `vpinsrd xmm14,xmm13,DWORD PTR [r13+0xc],0x1` | 2241163 | 2.63 | 1.01 |
| 468b0f | `and    ecx,r15d` | 141 | 0.00 | 1.01 |
| 468b12 | `shl    rcx,0x4` | 16153 | 0.02 | 1.01 |
| 468b16 | `add    r13,0x10` | 2755872 | 3.24 | 1.01 |
| 468b1a | `prefetcht2 BYTE PTR [r10+rcx*1]` | 869207 | 1.02 | 1.01 |
| 468b1f | `mov    QWORD PTR [r11],rbx` | 594 | 0.00 | 1.01 |
| 468b22 | `vmovq  QWORD PTR [r11+0x8],xmm14` | 6688 | 0.01 | 1.01 |
| 468b28 | `cmp    r13,QWORD PTR [rsp-0x8]` | 60673 | 0.07 | 1.01 |
| 468b2d | `jne    468a76` | 4131253 | 4.85 | 1.01 |

Loop sum: PEBS 43.32, LBR 43.31 per find. The loop is one basic-block chain with a single back edge (`jne` at the end, the `je` miss exit is cold at fill 10), so every instruction in it must execute the same number of times.
