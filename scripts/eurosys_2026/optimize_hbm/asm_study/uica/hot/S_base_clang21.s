.intel_syntax noprefix
.text
mov    r13,rsi
add    rsi,0x80
and    rsi,rcx
mov    esi,DWORD PTR [r10+rsi*1+0x8]
and    esi,r9d
shl    rsi,0x4
prefetcht0 BYTE PTR [r15+rsi*1]
mov    r12d,DWORD PTR [r10+r13*1+0x8]
mov    esi,r12d
and    esi,r9d
shl    rsi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r15+rsi*1]
mov    r8,QWORD PTR [r10+r13*1]
vpbroadcastq zmm1,r8
vpcmpeqq k0{k1},zmm0,zmm1
lea    rsi,[r13+0x10]
and    rsi,rcx
kortestb k0,k0
jne .Lout
kshiftlb k2,k0,0x1
vpcompressq zmm0{k2}{z},zmm0
vmovq  QWORD PTR [r14+0x8],xmm0
mov    r8d,DWORD PTR [r10+r13*1+0xc]
mov    DWORD PTR [r14],r8d
add    r14,0x10
mov    rdx,QWORD PTR [rbx]
mov    r8d,0xffffffff
crc32  r8,rdx
mov    r12,r8
and    r12,r9
shl    r12,0x4
prefetcht2 BYTE PTR [r15+r12*1]
mov    r12d,DWORD PTR [rbx+0xc]
mov    QWORD PTR [r10+rax*1],rdx
mov    DWORD PTR [r10+rax*1+0x8],r8d
mov    DWORD PTR [r10+rax*1+0xc],r12d
add    rax,0x10
and    rax,rcx
add    rbx,0x10
cmp    rbx,r11
jne .Lout
.Lout:
