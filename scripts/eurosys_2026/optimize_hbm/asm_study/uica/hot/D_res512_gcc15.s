.intel_syntax noprefix
.text
kaddb  k1,k6,k6
vpcompressq zmm2{k1}{z},zmm14
vmovd  xmm5,DWORD PTR [r12+0xc]
mov    r8d,0x1
vpunpcklqdq xmm3,xmm5,xmm2
vmovdqa xmm4,xmm3
vmovdqa64 zmm12,zmm4
lea    r15,[r14+rax*1]
lea    r13,[rax+0x180]
add    rax,0x10
mov    ebx,DWORD PTR [r15+0x8]
and    r13,r9
and    rax,r9
andn   r12d,esi,ebx
shl    r12,0x4
vmovdqa64 zmm6,ZMMWORD PTR [rdx+r12*1]
vpbroadcastq zmm7,QWORD PTR [r15]
vpcmpeqq k0{k2},zmm6,zmm7
andn   edi,esi,DWORD PTR [r14+r13*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
kortestb k0,k0
je .Lout
kaddb  k7,k0,k0
vpcompressq zmm10{k7}{z},zmm6
vmovd  xmm11,DWORD PTR [r15+0xc]
or     r8d,0x2
vpunpcklqdq xmm12,xmm11,xmm10
vshufi32x4 zmm4{k5},zmm12,zmm12,0x0
vmovdqa64 zmm12,zmm4
lea    r11,[r14+rax*1]
lea    rdi,[rax+0x180]
add    rax,0x10
mov    r13d,DWORD PTR [r11+0x8]
and    rdi,r9
and    rax,r9
andn   r12d,esi,r13d
shl    r12,0x4
vmovdqa64 zmm13,ZMMWORD PTR [rdx+r12*1]
vpbroadcastq zmm14,QWORD PTR [r11]
vpcmpeqq k1{k2},zmm13,zmm14
andn   r15d,esi,DWORD PTR [r14+rdi*1+0x8]
shl    r15,0x4
prefetcht0 BYTE PTR [rdx+r15*1]
kortestb k1,k1
je .Lout
kaddb  k6,k1,k1
vpcompressq zmm2{k6}{z},zmm13
vmovd  xmm1,DWORD PTR [r11+0xc]
or     r8d,0x4
vpunpcklqdq xmm5,xmm1,xmm2
vshufi32x4 zmm4{k4},zmm5,zmm5,0x0
vmovdqa64 zmm12,zmm4
lea    rbx,[r14+rax*1]
lea    r11,[rax+0x180]
add    rax,0x10
mov    r12d,DWORD PTR [rbx+0x8]
and    r11,r9
and    rax,r9
andn   r13d,esi,r12d
shl    r13,0x4
vmovdqa64 zmm3,ZMMWORD PTR [rdx+r13*1]
vpbroadcastq zmm6,QWORD PTR [rbx]
vpcmpeqq k7{k2},zmm3,zmm6
andn   edi,esi,DWORD PTR [r14+r11*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
lea    rdi,[r14+r10*1]
kortestb k7,k7
je .Lout
kaddb  k6,k7,k7
vpcompressq zmm9{k6}{z},zmm3
vmovd  xmm10,DWORD PTR [rbx+0xc]
or     r8d,0x8
vpunpcklqdq xmm11,xmm10,xmm9
vshufi32x4 zmm4{k3},zmm11,zmm11,0x0
vmovdqa64 zmm12,zmm4
cmp    r8d,0xf
jne .Lout
mov    r11,QWORD PTR [rsp]
vmovdqu64 ZMMWORD PTR [r11],zmm4
add    r11,0x40
mov    QWORD PTR [rsp],r11
mov    r13d,0xffffffff
mov    ebx,0xffffffff
mov    r8d,0xffffffff
vmovdqu64 zmm4,ZMMWORD PTR [rcx]
crc32  r13,QWORD PTR [rcx+0x10]
crc32  rbx,QWORD PTR [rcx]
crc32  r8,QWORD PTR [rcx+0x20]
andn   r15d,esi,r13d
shl    r15,0x4
prefetcht2 BYTE PTR [rdx+r15*1]
mov    r15d,0xffffffff
andn   r12d,esi,ebx
shl    r12,0x4
crc32  r15,QWORD PTR [rcx+0x30]
prefetcht2 BYTE PTR [rdx+r12*1]
andn   r12d,esi,r15d
shl    r12,0x4
prefetcht2 BYTE PTR [rdx+r12*1]
lea    r12,[r10+0x40]
andn   r11d,esi,r8d
shl    r11,0x4
prefetcht2 BYTE PTR [rdx+r11*1]
cmp    QWORD PTR [rsp-0x20],r12
jb .Lout
vmovdqu64 ZMMWORD PTR [rdi],zmm4
mov    DWORD PTR [rdi+0x8],ebx
mov    DWORD PTR [r14+r10*1+0x18],r13d
mov    DWORD PTR [r14+r10*1+0x28],r8d
mov    DWORD PTR [r14+r10*1+0x38],r15d
mov    r10,r12
add    rcx,0x40
and    r10,r9
cmp    QWORD PTR [rsp-0x28],rcx
je .Lout
lea    r12,[r14+rax*1]
lea    r13,[rax+0x180]
add    rax,0x10
mov    r8d,DWORD PTR [r12+0x8]
and    r13,r9
and    rax,r9
andn   ebx,esi,r8d
shl    rbx,0x4
vmovdqa64 zmm14,ZMMWORD PTR [rdx+rbx*1]
vpbroadcastq zmm15,QWORD PTR [r12]
vpcmpeqq k6{k2},zmm14,zmm15
andn   edi,esi,DWORD PTR [r14+r13*1+0x8]
shl    rdi,0x4
prefetcht0 BYTE PTR [rdx+rdi*1]
kortestb k6,k6
jne .Lout
.Lout:
