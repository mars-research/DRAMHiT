.intel_syntax noprefix
.text
kshiftlb k2,k7,0x1
vpcompressq zmm2{k2}{z},zmm14
vmovd  xmm7,DWORD PTR [r9+0xc]
add    r8,0x10
vpunpcklqdq xmm3,xmm7,xmm2
vmovdqu XMMWORD PTR [r8-0x10],xmm3
lea    r13,[rsi+rax*1]
lea    rcx,[rax+0x180]
add    rax,0x10
mov    edi,DWORD PTR [r13+0x8]
and    rcx,r14
and    rax,r14
andn   r11d,r12d,edi
shl    r11,0x4
vmovdqa64 zmm4,ZMMWORD PTR [rdx+r11*1]
vpbroadcastq zmm5,QWORD PTR [r13+0x0]
vpcmpeqq k0{k6},zmm4,zmm5
andn   r9d,r12d,DWORD PTR [rsi+rcx*1+0x8]
shl    r9,0x4
prefetcht0 BYTE PTR [rdx+r9*1]
kortestb k0,k0
je .Lout
kshiftlb k4,k0,0x1
vpcompressq zmm9{k4}{z},zmm4
vmovd  xmm10,DWORD PTR [r13+0xc]
add    r8,0x10
vpunpcklqdq xmm11,xmm10,xmm9
vmovdqu XMMWORD PTR [r8-0x10],xmm11
lea    rbx,[rsi+rax*1]
lea    r13,[rax+0x180]
add    rax,0x10
mov    edi,DWORD PTR [rbx+0x8]
and    r13,r14
and    rax,r14
andn   r11d,r12d,edi
shl    r11,0x4
vmovdqa64 zmm12,ZMMWORD PTR [rdx+r11*1]
vpbroadcastq zmm13,QWORD PTR [rbx]
vpcmpeqq k5{k6},zmm12,zmm13
andn   ecx,r12d,DWORD PTR [rsi+r13*1+0x8]
shl    rcx,0x4
prefetcht0 BYTE PTR [rdx+rcx*1]
kortestb k5,k5
je .Lout
kshiftlb k1,k5,0x1
vpcompressq zmm1{k1}{z},zmm12
vmovd  xmm0,DWORD PTR [rbx+0xc]
add    r8,0x10
vpunpcklqdq xmm2,xmm0,xmm1
vmovdqu XMMWORD PTR [r8-0x10],xmm2
lea    rdi,[rsi+rax*1]
lea    rcx,[rax+0x180]
add    rax,0x10
mov    r11d,DWORD PTR [rdi+0x8]
and    rcx,r14
and    rax,r14
andn   r9d,r12d,r11d
shl    r9,0x4
vmovdqa64 zmm7,ZMMWORD PTR [rdx+r9*1]
vpbroadcastq zmm3,QWORD PTR [rdi]
vpcmpeqq k2{k6},zmm7,zmm3
andn   ebx,r12d,DWORD PTR [rsi+rcx*1+0x8]
shl    rbx,0x4
lea    rcx,[rsi+r10*1]
prefetcht0 BYTE PTR [rdx+rbx*1]
kortestb k2,k2
je .Lout
kshiftlb k3,k2,0x1
vpcompressq zmm6{k3}{z},zmm7
vmovd  xmm8,DWORD PTR [rdi+0xc]
add    r8,0x10
vpunpcklqdq xmm9,xmm8,xmm6
vmovdqu XMMWORD PTR [r8-0x10],xmm9
mov    r9d,0xffffffff
mov    r11d,0xffffffff
vmovdqu64 zmm10,ZMMWORD PTR [r15]
crc32  r9,QWORD PTR [r15+0x10]
crc32  r11,QWORD PTR [r15]
andn   r13d,r12d,r9d
shl    r13,0x4
andn   edi,r12d,r11d
shl    rdi,0x4
prefetcht2 BYTE PTR [rdx+rdi*1]
mov    QWORD PTR [rsp-0x10],r9
mov    r9d,0xffffffff
prefetcht2 BYTE PTR [rdx+r13*1]
mov    QWORD PTR [rsp-0x8],r11
crc32  r9,QWORD PTR [r15+0x20]
mov    r11d,0xffffffff
andn   ebx,r12d,r9d
shl    rbx,0x4
prefetcht2 BYTE PTR [rdx+rbx*1]
lea    rbx,[r10+0x40]
crc32  r11,QWORD PTR [r15+0x30]
andn   edi,r12d,r11d
shl    rdi,0x4
prefetcht2 BYTE PTR [rdx+rdi*1]
cmp    QWORD PTR [rsp-0x30],rbx
jb .Lout
mov    r13d,DWORD PTR [rsp-0x8]
vmovdqu64 ZMMWORD PTR [rcx],zmm10
mov    DWORD PTR [rcx+0x8],r13d
mov    ecx,DWORD PTR [rsp-0x10]
mov    DWORD PTR [rsi+r10*1+0x28],r9d
mov    DWORD PTR [rsi+r10*1+0x18],ecx
mov    DWORD PTR [rsi+r10*1+0x38],r11d
and    rbx,r14
add    r15,0x40
mov    r10,rbx
cmp    QWORD PTR [rsp-0x38],r15
je .Lout
lea    r9,[rsi+rax*1]
lea    r13,[rax+0x180]
add    rax,0x10
mov    ebx,DWORD PTR [r9+0x8]
and    r13,r14
and    rax,r14
andn   edi,r12d,ebx
shl    rdi,0x4
vmovdqa64 zmm14,ZMMWORD PTR [rdx+rdi*1]
vpbroadcastq zmm15,QWORD PTR [r9]
vpcmpeqq k7{k6},zmm14,zmm15
andn   ecx,r12d,DWORD PTR [rsi+r13*1+0x8]
shl    rcx,0x4
prefetcht0 BYTE PTR [rdx+rcx*1]
kortestb k7,k7
jne .Lout
.Lout:
