.intel_syntax noprefix
.text
mov    r10,r8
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
vmovdqa64 zmm1,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm2,QWORD PTR [r11+rcx*1]
vpcmpeqq k0{k4},zmm1,zmm2
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm2,DWORD PTR [r11+rcx*1+0xc]
vpcompressq zmm1{k5}{z},zmm1
vpunpcklqdq xmm1,xmm2,xmm1
mov    r8d,0x1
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
vmovdqa64 zmm2,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm3,QWORD PTR [r11+rax*1]
vpcmpeqq k0{k1},zmm2,zmm3
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm3,DWORD PTR [r11+rax*1+0xc]
vpcompressq zmm2{k5}{z},zmm2
vpunpcklqdq xmm2,xmm3,xmm2
vinserti128 ymm2,ymm0,xmm2,0x1
mov    al,0xc
kmovd  k5,eax
vinserti64x4 zmm1{k5},zmm0,ymm2,0x0
or     r8d,0x2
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
vmovdqa64 zmm2,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm3,QWORD PTR [r11+rcx*1]
vpcmpeqq k0{k2},zmm2,zmm3
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm3,DWORD PTR [r11+rcx*1+0xc]
vpcompressq zmm2{k5}{z},zmm2
vpermt2q zmm3,zmm0,zmm2
mov    cl,0x30
kmovd  k5,ecx
vmovdqa64 zmm1{k5},zmm3
or     r8d,0x4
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
vmovdqa64 zmm2,ZMMWORD PTR [r13+rdi*1+0x0]
vpbroadcastq zmm3,QWORD PTR [r11+rax*1]
vpcmpeqq k0{k3},zmm2,zmm3
kortestb k0,k0
jne .Lout
kaddb  k5,k0,k0
vmovd  xmm3,DWORD PTR [r11+rax*1+0xc]
vpcompressq zmm2{k5}{z},zmm2
vpermt2q zmm3,zmm0,zmm2
mov    al,0xc0
kmovd  k5,eax
vmovdqa64 zmm1{k5},zmm3
or     r8d,0x8
cmp    r8d,0xf
jne .Lout
vmovdqu64 ZMMWORD PTR [rsi],zmm1
add    rsi,0x40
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
mov    r12d,0xffffffff
crc32  r12,QWORD PTR [rbx+0x30]
mov    DWORD PTR [rbp-0x74],r12d
andn   r8d,r15d,DWORD PTR [rbp-0x74]
shl    r8,0x4
prefetcht2 BYTE PTR [r13+r8*1+0x0]
vmovdqu64 zmm1,ZMMWORD PTR [rbx]
lea    r8,[r10+0x40]
cmp    r8,r9
ja .Lout
vmovdqu64 ZMMWORD PTR [r11+r10*1],zmm1
mov    DWORD PTR [r11+r10*1+0x8],eax
mov    DWORD PTR [r11+r10*1+0x18],edx
mov    DWORD PTR [r11+r10*1+0x28],edi
mov    DWORD PTR [r11+r10*1+0x38],r12d
and    r8,r14
add    rbx,0x40
cmp    rbx,QWORD PTR [rbp-0x40]
jne .Lout
.Lout:
