.intel_syntax noprefix
.text
kaddb  k2,k7,k7
vpcompressq zmm2{k2}{z},zmm14
vmovd  xmm7,DWORD PTR [r14+0xc]
add    r8,0x10
vpunpcklqdq xmm3,xmm7,xmm2
vmovdqu XMMWORD PTR [r8-0x10],xmm3
lea    r13,[rsi+rax*1]
mov    r10d,ecx
lea    rdi,[rax+0x180]
mov    r14d,ecx
mov    r11d,DWORD PTR [r13+0x8]
and    rdi,r9
add    rax,0x10
and    r14d,DWORD PTR [rsi+rdi*1+0x8]
and    rax,r9
and    r10d,r11d
mov    rbx,r14
shl    r10,0x4
shl    rbx,0x4
vmovdqa64 zmm4,ZMMWORD PTR [rdx+r10*1]
prefetcht0 BYTE PTR [rdx+rbx*1]
vpbroadcastq zmm5,QWORD PTR [r13+0x0]
vpcmpeqq k0{k6},zmm4,zmm5
kortestb k0,k0
je .Lout
kaddb  k4,k0,k0
vpcompressq zmm9{k4}{z},zmm4
vmovd  xmm10,DWORD PTR [r13+0xc]
add    r8,0x10
vpunpcklqdq xmm11,xmm10,xmm9
vmovdqu XMMWORD PTR [r8-0x10],xmm11
lea    rbx,[rsi+rax*1]
mov    r10d,ecx
lea    r13,[rax+0x180]
mov    edi,ecx
mov    r11d,DWORD PTR [rbx+0x8]
and    r13,r9
add    rax,0x10
vpbroadcastq zmm13,QWORD PTR [rbx]
and    r10d,r11d
and    edi,DWORD PTR [rsi+r13*1+0x8]
and    rax,r9
shl    r10,0x4
shl    rdi,0x4
vmovdqa64 zmm12,ZMMWORD PTR [rdx+r10*1]
prefetcht0 BYTE PTR [rdx+rdi*1]
vpcmpeqq k5{k6},zmm12,zmm13
kortestb k5,k5
je .Lout
kaddb  k1,k5,k5
vpcompressq zmm1{k1}{z},zmm12
vmovd  xmm0,DWORD PTR [rbx+0xc]
add    r8,0x10
vpunpcklqdq xmm2,xmm0,xmm1
vmovdqu XMMWORD PTR [r8-0x10],xmm2
lea    r14,[rsi+rax*1]
mov    r10d,ecx
lea    rdi,[rax+0x180]
mov    ebx,ecx
mov    r11d,DWORD PTR [r14+0x8]
and    rdi,r9
add    rax,0x10
lea    r13,[rsi+r12*1]
vpbroadcastq zmm3,QWORD PTR [r14]
and    r10d,r11d
and    ebx,DWORD PTR [rsi+rdi*1+0x8]
and    rax,r9
shl    r10,0x4
shl    rbx,0x4
vmovdqa64 zmm7,ZMMWORD PTR [rdx+r10*1]
prefetcht0 BYTE PTR [rdx+rbx*1]
vpcmpeqq k2{k6},zmm7,zmm3
kortestb k2,k2
je .Lout
kaddb  k3,k2,k2
vpcompressq zmm6{k3}{z},zmm7
vmovd  xmm8,DWORD PTR [r14+0xc]
add    r8,0x10
vpunpcklqdq xmm9,xmm8,xmm6
vmovdqu XMMWORD PTR [r8-0x10],xmm9
mov    r11d,0xffffffff
mov    edi,0xffffffff
mov    r14d,ecx
mov    r10d,0xffffffff
crc32  r11,QWORD PTR [r15+0x10]
crc32  rdi,QWORD PTR [r15]
crc32  r10,QWORD PTR [r15+0x20]
mov    ebx,ecx
and    r14d,r11d
mov    QWORD PTR [rsp-0x10],rdi
and    edi,ecx
and    ebx,r10d
shl    r14,0x4
shl    rdi,0x4
vmovdqu64 zmm10,ZMMWORD PTR [r15]
prefetcht2 BYTE PTR [rdx+r14*1]
mov    r14d,0xffffffff
prefetcht2 BYTE PTR [rdx+rdi*1]
mov    edi,ecx
shl    rbx,0x4
crc32  r14,QWORD PTR [r15+0x30]
prefetcht2 BYTE PTR [rdx+rbx*1]
lea    rbx,[r12+0x40]
and    edi,r14d
shl    rdi,0x4
prefetcht2 BYTE PTR [rdx+rdi*1]
mov    QWORD PTR [rsp-0x8],rbx
cmp    QWORD PTR [rsp-0x30],rbx
jb .Lout
mov    edi,DWORD PTR [rsp-0x10]
vmovdqu64 ZMMWORD PTR [r13+0x0],zmm10
mov    DWORD PTR [r13+0x8],edi
mov    DWORD PTR [rsi+r12*1+0x18],r11d
mov    DWORD PTR [rsi+r12*1+0x28],r10d
mov    DWORD PTR [rsi+r12*1+0x38],r14d
mov    r12,QWORD PTR [rsp-0x8]
add    r15,0x40
and    r12,r9
cmp    QWORD PTR [rsp-0x38],r15
je .Lout
lea    r14,[rsi+rax*1]
mov    r11d,ecx
lea    r10,[rax+0x180]
mov    edi,ecx
mov    ebx,DWORD PTR [r14+0x8]
and    r10,r9
add    rax,0x10
vpbroadcastq zmm15,QWORD PTR [r14]
and    r11d,ebx
and    edi,DWORD PTR [rsi+r10*1+0x8]
and    rax,r9
shl    r11,0x4
shl    rdi,0x4
vmovdqa64 zmm14,ZMMWORD PTR [rdx+r11*1]
prefetcht0 BYTE PTR [rdx+rdi*1]
vpcmpeqq k7{k6},zmm14,zmm15
kortestb k7,k7
jne .Lout
.Lout:
