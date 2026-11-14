.intel_syntax noprefix
.text
vmovd  xmm12,DWORD PTR [rcx+0xc]
kaddb  k7,k6,k6
vpcompressq zmm11{k7}{z},zmm8
vpunpcklqdq xmm13,xmm12,xmm11
vmovdqu XMMWORD PTR [r9],xmm13
lea    r11,[r8+r14*1]
add    r9,0x10
lea    r12,[rax+0x180]
and    r12,r10
andn   ecx,esi,DWORD PTR [r8+r12*1+0x8]
shl    rcx,0x4
prefetcht0 BYTE PTR [rdi+rcx*1]
lea    rcx,[r8+rax*1]
add    rax,0x10
mov    ebx,DWORD PTR [rcx+0x8]
and    rax,r10
andn   r13d,esi,ebx
shl    r13,0x4
vmovdqa64 zmm0,ZMMWORD PTR [rdi+r13*1]
vpcmpequq k1{k2},zmm0,QWORD PTR [rcx]{1to8}
kmovb  r15d,k1
test   r15b,r15b
je .Lout
vmovd  xmm3,DWORD PTR [rcx+0xc]
kmovb  k4,r15d
kaddb  k5,k4,k4
vpcompressq zmm1{k5}{z},zmm0
vpunpcklqdq xmm4,xmm3,xmm1
vmovdqu XMMWORD PTR [r9],xmm4
add    r9,0x10
lea    rcx,[rax+0x180]
and    rcx,r10
andn   r13d,esi,DWORD PTR [r8+rcx*1+0x8]
shl    r13,0x4
lea    rcx,[r8+rax*1]
add    rax,0x10
mov    ebx,DWORD PTR [rcx+0x8]
and    rax,r10
andn   r12d,esi,ebx
shl    r12,0x4
prefetcht0 BYTE PTR [rdi+r13*1]
vmovdqa64 zmm6,ZMMWORD PTR [rdi+r12*1]
vpcmpequq k7{k2},zmm6,QWORD PTR [rcx]{1to8}
kmovb  r15d,k7
test   r15b,r15b
je .Lout
vmovd  xmm9,DWORD PTR [rcx+0xc]
kmovb  k6,r15d
kaddb  k4,k6,k6
vpcompressq zmm8{k4}{z},zmm6
vpunpcklqdq xmm10,xmm9,xmm8
vmovdqu XMMWORD PTR [r9],xmm10
add    r9,0x10
lea    rbx,[r8+rax*1]
lea    rcx,[rax+0x180]
add    rax,0x10
and    rcx,r10
mov    r12d,DWORD PTR [rbx+0x8]
andn   r13d,esi,DWORD PTR [r8+rcx*1+0x8]
shl    r13,0x4
andn   r15d,esi,r12d
shl    r15,0x4
and    rax,r10
vmovdqa64 zmm13,ZMMWORD PTR [rdi+r15*1]
prefetcht0 BYTE PTR [rdi+r13*1]
vpcmpequq k5{k2},zmm13,QWORD PTR [rbx]{1to8}
kmovb  ecx,k5
test   cl,cl
je .Lout
vmovd  xmm15,DWORD PTR [rbx+0xc]
kmovb  k0,ecx
kaddb  k6,k0,k0
vpcompressq zmm14{k6}{z},zmm13
vpunpcklqdq xmm0,xmm15,xmm14
vmovdqu XMMWORD PTR [r9],xmm0
add    r9,0x10
mov    ecx,0xffffffff
crc32  rcx,QWORD PTR [rdx]
andn   r13d,esi,ecx
shl    r13,0x4
prefetcht2 BYTE PTR [rdi+r13*1]
mov    r13d,0xffffffff
crc32  r13,QWORD PTR [rdx+0x10]
mov    r15d,0xffffffff
andn   ebx,esi,r13d
shl    rbx,0x4
prefetcht2 BYTE PTR [rdi+rbx*1]
mov    ebx,0xffffffff
crc32  rbx,QWORD PTR [rdx+0x20]
crc32  r15,QWORD PTR [rdx+0x30]
andn   r12d,esi,ebx
shl    r12,0x4
prefetcht2 BYTE PTR [rdi+r12*1]
andn   r12d,esi,r15d
shl    r12,0x4
prefetcht2 BYTE PTR [rdi+r12*1]
lea    r12,[r14+0x40]
vmovdqu64 zmm4,ZMMWORD PTR [rdx]
cmp    QWORD PTR [rsp],r12
jb .Lout
vmovdqu64 ZMMWORD PTR [r11],zmm4
mov    DWORD PTR [r11+0x8],ecx
mov    DWORD PTR [r8+r14*1+0x18],r13d
mov    DWORD PTR [r8+r14*1+0x28],ebx
mov    DWORD PTR [r8+r14*1+0x38],r15d
mov    r14,r12
add    rdx,0x40
and    r14,r10
cmp    QWORD PTR [rsp-0x18],rdx
je .Lout
lea    rcx,[rax+0x180]
and    rcx,r10
andn   r15d,esi,DWORD PTR [r8+rcx*1+0x8]
shl    r15,0x4
lea    rcx,[r8+rax*1]
add    rax,0x10
and    rax,r10
prefetcht0 BYTE PTR [rdi+r15*1]
mov    ebx,DWORD PTR [rcx+0x8]
andn   r11d,esi,ebx
shl    r11,0x4
vmovdqa64 zmm8,ZMMWORD PTR [rdi+r11*1]
vpcmpequq k6{k2},zmm8,QWORD PTR [rcx]{1to8}
kmovb  r13d,k6
test   r13b,r13b
jne .Lout
.Lout:
