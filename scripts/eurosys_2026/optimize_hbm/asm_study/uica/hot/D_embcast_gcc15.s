.intel_syntax noprefix
.text
lea    r13,[rax+0x180]
and    r13,r10
andn   edi,esi,DWORD PTR [r15+r13*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
lea    rdi,[r15+rax*1]
add    rax,0x10
mov    r11d,DWORD PTR [rdi+0x8]
and    rax,r10
andn   r12d,esi,r11d
shl    r12,0x4
vmovdqa64 zmm0,ZMMWORD PTR [rdx+r12*1]
vpcmpequq k6{k2},zmm0,QWORD PTR [rdi]{1to8}
kmovb  r12d,k6
test   r12b,r12b
je .Lout
kmovb  k3,r12d
vmovd  xmm2,DWORD PTR [rdi+0xc]
add    r9,0x10
kaddb  k4,k3,k3
vpcompressq zmm1{k4}{z},zmm0
vpunpcklqdq xmm7,xmm2,xmm1
vmovdqu XMMWORD PTR [r9-0x10],xmm7
lea    r13,[rax+0x180]
and    r13,r10
andn   edi,esi,DWORD PTR [r15+r13*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
lea    rdi,[r15+rax*1]
add    rax,0x10
mov    r11d,DWORD PTR [rdi+0x8]
and    rax,r10
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm5,ZMMWORD PTR [rdx+rbx*1]
vpcmpequq k1{k2},zmm5,QWORD PTR [rdi]{1to8}
kmovb  r12d,k1
test   r12b,r12b
je .Lout
kmovb  k0,r12d
vmovd  xmm8,DWORD PTR [rdi+0xc]
add    r9,0x10
kaddb  k3,k0,k0
vpcompressq zmm6{k3}{z},zmm5
vpunpcklqdq xmm9,xmm8,xmm6
vmovdqu XMMWORD PTR [r9-0x10],xmm9
lea    r13,[rax+0x180]
and    r13,r10
andn   edi,esi,DWORD PTR [r15+r13*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
lea    rdi,[r15+rax*1]
add    rax,0x10
mov    r11d,DWORD PTR [rdi+0x8]
and    rax,r10
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm12,ZMMWORD PTR [rdx+rbx*1]
vpcmpequq k4{k2},zmm12,QWORD PTR [rdi]{1to8}
kmovb  r12d,k4
test   r12b,r12b
je .Lout
kmovb  k7,r12d
vmovd  xmm14,DWORD PTR [rdi+0xc]
add    r9,0x10
kaddb  k3,k7,k7
vpcompressq zmm13{k3}{z},zmm12
vpunpcklqdq xmm15,xmm14,xmm13
vmovdqu XMMWORD PTR [r9-0x10],xmm15
lea    r13,[rax+0x180]
and    r13,r10
andn   edi,esi,DWORD PTR [r15+r13*1+0x8]
shl    rdi,0x4
lea    r13,[r15+rax*1]
add    rax,0x10
prefetcht0 BYTE PTR [rdx+rdi*1]
mov    r11d,DWORD PTR [r13+0x8]
and    rax,r10
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm2,ZMMWORD PTR [rdx+rbx*1]
vpcmpequq k0{k2},zmm2,QWORD PTR [r13+0x0]{1to8}
kmovb  r8d,k0
test   r8b,r8b
je .Lout
kmovb  k5,r8d
vmovd  xmm3,DWORD PTR [r13+0xc]
add    r9,0x10
kaddb  k7,k5,k5
vpcompressq zmm7{k7}{z},zmm2
vpunpcklqdq xmm4,xmm3,xmm7
vmovdqu XMMWORD PTR [r9-0x10],xmm4
mov    r12d,0xffffffff
mov    r8d,0xffffffff
mov    r13d,0xffffffff
vmovdqu64 zmm5,ZMMWORD PTR [rcx]
crc32  r12,QWORD PTR [rcx]
crc32  r8,QWORD PTR [rcx+0x20]
crc32  r13,QWORD PTR [rcx+0x10]
andn   edi,esi,r12d
shl    rdi,0x4
mov    QWORD PTR [rsp],r12
mov    r12d,0xffffffff
prefetcht2 BYTE PTR [rdx+rdi*1]
crc32  r12,QWORD PTR [rcx+0x30]
andn   ebx,esi,r8d
shl    rbx,0x4
prefetcht2 BYTE PTR [rdx+rbx*1]
lea    rbx,[r14+0x40]
andn   edi,esi,r12d
shl    rdi,0x4
andn   r11d,esi,r13d
shl    r11,0x4
prefetcht2 BYTE PTR [rdx+rdi*1]
prefetcht2 BYTE PTR [rdx+r11*1]
mov    QWORD PTR [rsp-0x8],r12
lea    r12,[r15+r14*1]
cmp    QWORD PTR [rsp-0x28],rbx
jb .Lout
mov    edi,DWORD PTR [rsp]
vmovdqu64 ZMMWORD PTR [r12],zmm5
mov    DWORD PTR [r12+0x8],edi
mov    r12d,DWORD PTR [rsp-0x8]
mov    DWORD PTR [r15+r14*1+0x18],r13d
mov    DWORD PTR [r15+r14*1+0x28],r8d
mov    DWORD PTR [r15+r14*1+0x38],r12d
and    rbx,r10
add    rcx,0x40
mov    r14,rbx
cmp    QWORD PTR [rsp-0x30],rcx
jne .Lout
.Lout:
