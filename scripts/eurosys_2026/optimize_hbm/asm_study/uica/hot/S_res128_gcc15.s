.intel_syntax noprefix
.text
lea    rsi,[rax+0x80]
mov    ecx,r11d
lea    r10,[r9+rax*1]
mov    ebx,r11d
and    rsi,rdi
mov    r14,QWORD PTR [r10]
add    rax,0x10
and    ecx,DWORD PTR [r9+rsi*1+0x8]
and    rax,rdi
shl    rcx,0x4
vpbroadcastq zmm15,r14
prefetcht0 BYTE PTR [r8+rcx*1]
mov    ecx,DWORD PTR [r10+0x8]
and    ebx,ecx
shl    rbx,0x4
vmovdqa64 zmm14,ZMMWORD PTR [r8+rbx*1]
lea    rbx,[r9+rdx*1]
add    rdx,0x10
and    rdx,rdi
vpcmpeqq k7{k6},zmm14,zmm15
kortestb k7,k7
je .Lout
vmovd  xmm4,DWORD PTR [r10+0xc]
kshiftlb k2,k7,0x1
mov    r10,QWORD PTR [rsp-0x18]
vpcompressq zmm2{k2}{z},zmm14
vpunpcklqdq xmm3,xmm4,xmm2
vmovdqu XMMWORD PTR [r10],xmm3
add    r10,0x10
mov    r14,QWORD PTR [r15+0x80]
mov    QWORD PTR [rsp-0x18],r10
mov    QWORD PTR [rsp-0x8],r14
mov    rsi,QWORD PTR [r13+0x0]
mov    r10d,r12d
mov    rcx,QWORD PTR [rsp-0x8]
add    r13,0x10
crc32  r10,rsi
vmovd  xmm5,r10d
and    rcx,r10
vpinsrd xmm6,xmm5,DWORD PTR [r13-0x4],0x1
shl    rcx,0x4
prefetcht2 BYTE PTR [r8+rcx*1]
mov    QWORD PTR [rbx],rsi
vmovq  QWORD PTR [rbx+0x8],xmm6
cmp    r13,QWORD PTR [rsp-0x10]
jne .Lout
.Lout:
