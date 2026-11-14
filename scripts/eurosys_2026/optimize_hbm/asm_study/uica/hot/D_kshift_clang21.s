.intel_syntax noprefix
.text
mov    r10,r12
lea    rax,[rcx+0x180]
and    rax,r14
mov    eax,DWORD PTR [r11+rax*1+0x8]
mov    DWORD PTR [rbp-0xa0],eax
andn   eax,r15d,DWORD PTR [rbp-0xa0]
shl    rax,0x4
prefetcht0 BYTE PTR [r13+rax*1+0x0]
lea    rax,[rcx+0x10]
mov    edx,DWORD PTR [r11+rcx*1+0x8]
mov    DWORD PTR [rbp-0x9c],edx
and    rax,r14
andn   edi,r15d,DWORD PTR [rbp-0x9c]
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r11+rcx*1]
vpcmpeqq k0{k4},zmm0,zmm1
kortestb k0,k0
jne .Lout
kshiftlb k5,k0,0x1
vmovd  xmm1,DWORD PTR [r11+rcx*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rcx,[rax+0x180]
and    rcx,r14
mov    ecx,DWORD PTR [r11+rcx*1+0x8]
mov    DWORD PTR [rbp-0x98],ecx
andn   ecx,r15d,DWORD PTR [rbp-0x98]
shl    rcx,0x4
prefetcht0 BYTE PTR [r13+rcx*1+0x0]
lea    rcx,[rax+0x10]
mov    edx,DWORD PTR [r11+rax*1+0x8]
mov    DWORD PTR [rbp-0x94],edx
and    rcx,r14
andn   edi,r15d,DWORD PTR [rbp-0x94]
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r11+rax*1]
vpcmpeqq k0{k1},zmm0,zmm1
kortestb k0,k0
jne .Lout
kshiftlb k5,k0,0x1
vmovd  xmm1,DWORD PTR [r11+rax*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rax,[rcx+0x180]
and    rax,r14
mov    eax,DWORD PTR [r11+rax*1+0x8]
mov    DWORD PTR [rbp-0x90],eax
andn   eax,r15d,DWORD PTR [rbp-0x90]
shl    rax,0x4
prefetcht0 BYTE PTR [r13+rax*1+0x0]
lea    rax,[rcx+0x10]
mov    edx,DWORD PTR [r11+rcx*1+0x8]
mov    DWORD PTR [rbp-0x8c],edx
and    rax,r14
andn   edi,r15d,DWORD PTR [rbp-0x8c]
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r11+rcx*1]
vpcmpeqq k0{k2},zmm0,zmm1
kortestb k0,k0
jne .Lout
kshiftlb k5,k0,0x1
vmovd  xmm1,DWORD PTR [r11+rcx*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
lea    rcx,[rax+0x180]
and    rcx,r14
mov    ecx,DWORD PTR [r11+rcx*1+0x8]
mov    DWORD PTR [rbp-0x88],ecx
andn   ecx,r15d,DWORD PTR [rbp-0x88]
shl    rcx,0x4
prefetcht0 BYTE PTR [r13+rcx*1+0x0]
lea    rcx,[rax+0x10]
mov    edx,DWORD PTR [r11+rax*1+0x8]
mov    DWORD PTR [rbp-0x84],edx
and    rcx,r14
andn   edi,r15d,DWORD PTR [rbp-0x84]
shl    rdi,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm1,QWORD PTR [r11+rax*1]
vpcmpeqq k0{k3},zmm0,zmm1
kortestb k0,k0
jne .Lout
kshiftlb k5,k0,0x1
vmovd  xmm1,DWORD PTR [r11+rax*1+0xc]
vpcompressq zmm0{k5}{z},zmm0
vpunpcklqdq xmm0,xmm1,xmm0
vmovdqu XMMWORD PTR [rsi],xmm0
add    rsi,0x10
mov    eax,0xffffffff
crc32  rax,QWORD PTR [rbx]
mov    DWORD PTR [rbp-0x80],eax
andn   edx,r15d,DWORD PTR [rbp-0x80]
shl    rdx,0x4
prefetcht2 BYTE PTR [r13+rdx*1+0x0]
mov    edx,0xffffffff
crc32  rdx,QWORD PTR [rbx+0x10]
mov    DWORD PTR [rbp-0x7c],edx
andn   edi,r15d,DWORD PTR [rbp-0x7c]
shl    rdi,0x4
prefetcht2 BYTE PTR [r13+rdi*1+0x0]
mov    edi,0xffffffff
crc32  rdi,QWORD PTR [rbx+0x20]
mov    DWORD PTR [rbp-0x78],edi
andn   r8d,r15d,DWORD PTR [rbp-0x78]
shl    r8,0x4
prefetcht2 BYTE PTR [r13+r8*1+0x0]
mov    r8d,0xffffffff
crc32  r8,QWORD PTR [rbx+0x30]
mov    DWORD PTR [rbp-0x74],r8d
andn   r12d,r15d,DWORD PTR [rbp-0x74]
shl    r12,0x4
prefetcht2 BYTE PTR [r13+r12*1+0x0]
vmovdqu64 zmm0,ZMMWORD PTR [rbx]
lea    r12,[r10+0x40]
cmp    r12,r9
ja .Lout
vmovdqu64 ZMMWORD PTR [r11+r10*1],zmm0
mov    DWORD PTR [r11+r10*1+0x8],eax
mov    DWORD PTR [r11+r10*1+0x18],edx
mov    DWORD PTR [r11+r10*1+0x28],edi
mov    DWORD PTR [r11+r10*1+0x38],r8d
and    r12,r14
add    rbx,0x40
cmp    rbx,QWORD PTR [rbp-0x40]
jne .Lout
.Lout:
