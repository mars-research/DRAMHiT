.intel_syntax noprefix
.text
lea    r10,[rax+0x80]
and    r10,rdi
mov    ecx,r11d
and    ecx,DWORD PTR [r9+r10*1+0x8]
lea    rsi,[r9+rax*1]
mov    rbx,rcx
mov    ecx,DWORD PTR [rsi+0x8]
mov    r14d,r11d
shl    rbx,0x4
and    r14d,ecx
shl    r14,0x4
prefetcht0 BYTE PTR [r8+rbx*1]
mov    rbx,QWORD PTR [rsi]
vmovdqa64 zmm8,ZMMWORD PTR [r8+r14*1]
vpbroadcastq zmm9,rbx
vpcmpequq k5{k4},zmm8,zmm9
add    rax,0x10
lea    r10,[r9+rdx*1]
add    rdx,0x10
and    rax,rdi
and    rdx,rdi
kortestb k5,k5
je .Lout
mov    r8,QWORD PTR [rsp-0x18]
vmovd  xmm13,DWORD PTR [rsi+0xc]
kshiftlb k7,k5,0x1
vpcompressq zmm12{k7}{z},zmm8
vpunpcklqdq xmm14,xmm13,xmm12
vmovdqu XMMWORD PTR [r8],xmm14
mov    rsi,QWORD PTR [r15+0x80]
add    r8,0x10
mov    QWORD PTR [rsp-0x8],rsi
mov    QWORD PTR [rsp-0x18],r8
mov    r8,QWORD PTR [rip+0x290bc]
mov    rbx,QWORD PTR [r13+0x0]
mov    r14,r12
crc32  r14,rbx
mov    ecx,DWORD PTR [rsp-0x8]
vmovd  xmm15,r14d
vpinsrd xmm2,xmm15,DWORD PTR [r13+0xc],0x1
and    ecx,r14d
shl    rcx,0x4
add    r13,0x10
prefetcht2 BYTE PTR [r8+rcx*1]
mov    QWORD PTR [r10],rbx
vmovq  QWORD PTR [r10+0x8],xmm2
cmp    r13,QWORD PTR [rsp-0x10]
jne .Lout
.Lout:
