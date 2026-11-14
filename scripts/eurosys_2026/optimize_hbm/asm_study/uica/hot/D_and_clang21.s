.intel_syntax noprefix
.text
mov    r10,r12
lea    rax,[rcx+0x180]
and    rax,r15
mov    eax,DWORD PTR [r14+rax*1+0x8]
and    eax,r11d
shl    rax,0x4
prefetcht0 BYTE PTR [r13+rax*1+0x0]
lea    rax,[rcx+0x10]
and    rax,r15
mov    edx,DWORD PTR [r14+rcx*1+0x8]
mov    edi,edx
and    edi,r11d
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r14+rcx*1]
vpcmpeqq k0{k4},zmm0,zmm1
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm1,DWORD PTR [r14+rcx*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rcx,[rax+0x180]
and    rcx,r15
mov    ecx,DWORD PTR [r14+rcx*1+0x8]
and    ecx,r11d
shl    rcx,0x4
prefetcht0 BYTE PTR [r13+rcx*1+0x0]
lea    rcx,[rax+0x10]
and    rcx,r15
mov    edx,DWORD PTR [r14+rax*1+0x8]
mov    edi,edx
and    edi,r11d
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r14+rax*1]
vpcmpeqq k0{k1},zmm0,zmm1
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm1,DWORD PTR [r14+rax*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rax,[rcx+0x180]
and    rax,r15
mov    eax,DWORD PTR [r14+rax*1+0x8]
and    eax,r11d
shl    rax,0x4
prefetcht0 BYTE PTR [r13+rax*1+0x0]
lea    rax,[rcx+0x10]
and    rax,r15
mov    edx,DWORD PTR [r14+rcx*1+0x8]
mov    edi,edx
and    edi,r11d
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r14+rcx*1]
vpcmpeqq k0{k2},zmm0,zmm1
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm1,DWORD PTR [r14+rcx*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rcx,[rax+0x180]
and    rcx,r15
mov    ecx,DWORD PTR [r14+rcx*1+0x8]
and    ecx,r11d
shl    rcx,0x4
prefetcht0 BYTE PTR [r13+rcx*1+0x0]
lea    rcx,[rax+0x10]
and    rcx,r15
mov    edx,DWORD PTR [r14+rax*1+0x8]
mov    edi,edx
and    edi,r11d
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r14+rax*1]
vpcmpeqq k0{k3},zmm0,zmm1
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm1,DWORD PTR [r14+rax*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
mov    eax,0xffffffff
crc32  rax,QWORD PTR [rbx]
mov    rdx,rax
and    rdx,r11
shl    rdx,0x4
prefetcht2 BYTE PTR [r13+rdx*1+0x0]
mov    edx,0xffffffff
crc32  rdx,QWORD PTR [rbx+0x10]
mov    rdi,rdx
and    rdi,r11
shl    rdi,0x4
prefetcht2 BYTE PTR [r13+rdi*1+0x0]
mov    edi,0xffffffff
crc32  rdi,QWORD PTR [rbx+0x20]
mov    r8,rdi
and    r8,r11
shl    r8,0x4
prefetcht2 BYTE PTR [r13+r8*1+0x0]
mov    r8d,0xffffffff
crc32  r8,QWORD PTR [rbx+0x30]
mov    r12,r8
and    r12,r11
shl    r12,0x4
prefetcht2 BYTE PTR [r13+r12*1+0x0]
vmovdqu64 zmm0,ZMMWORD PTR [rbx]
lea    r12,[r10+0x40]
cmp    r12,r9
ja .Lout
vmovdqu64 ZMMWORD PTR [r14+r10*1],zmm0
mov    DWORD PTR [r14+r10*1+0x8],eax
mov    DWORD PTR [r14+r10*1+0x18],edx
mov    DWORD PTR [r14+r10*1+0x28],edi
mov    DWORD PTR [r14+r10*1+0x38],r8d
and    r12,r15
add    rbx,0x40
cmp    rbx,QWORD PTR [rbp-0x40]
jne .Lout
.Lout:
