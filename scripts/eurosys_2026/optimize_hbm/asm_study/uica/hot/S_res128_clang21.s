.intel_syntax noprefix
.text
mov    rsi,r12
lea    rdx,[r12+0x80]
and    rdx,rcx
mov    edx,DWORD PTR [r10+rdx*1+0x8]
and    edx,r9d
shl    rdx,0x4
prefetcht0 BYTE PTR [r15+rdx*1]
mov    r8d,DWORD PTR [r10+r12*1+0x8]
mov    edx,r8d
and    edx,r9d
shl    rdx,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r15+rdx*1]
mov    rdx,QWORD PTR [r10+r12*1]
vpbroadcastq zmm1,rdx
vpcmpeqq k0{k1},zmm0,zmm1
add    r12,0x10
and    r12,rcx
kortestb k0,k0
jne .Lout
kshiftlb k2,k0,0x1
vpcompressq zmm0{k2}{z},zmm0
vmovd  xmm1,DWORD PTR [r10+rsi*1+0xc]
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [r14],xmm0
add    r14,0x10
mov    rdx,QWORD PTR [rbp-0x38]
mov    r13,QWORD PTR [rdx+0x80]
mov    rdx,QWORD PTR [rbx]
mov    esi,0xffffffff
crc32  rsi,rdx
mov    rdi,rsi
and    rdi,r13
shl    rdi,0x4
prefetcht2 BYTE PTR [r15+rdi*1]
mov    edi,DWORD PTR [rbx+0xc]
mov    QWORD PTR [r10+rax*1],rdx
mov    DWORD PTR [r10+rax*1+0x8],esi
mov    DWORD PTR [r10+rax*1+0xc],edi
add    rax,0x10
and    rax,rcx
add    rbx,0x10
cmp    rbx,r11
jne .Lout
.Lout:
