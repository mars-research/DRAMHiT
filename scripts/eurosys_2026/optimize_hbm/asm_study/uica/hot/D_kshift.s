.intel_syntax noprefix
.text
vmovd  xmm13,DWORD PTR [r13+0xc]
kshiftlb k6,k4,0x1
vpcompressq zmm12{k6}{z},zmm8
vpunpcklqdq xmm14,xmm13,xmm12
vmovdqu XMMWORD PTR [r9],xmm14
add    r9,0x10
lea    r15,[r8+rax*1]
mov    r11d,DWORD PTR [r15+0x8]
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm15,ZMMWORD PTR [rdi+rbx*1]
vpbroadcastq zmm0,QWORD PTR [r15]
vpcmpequq k7{k2},zmm15,zmm0
lea    r12,[rax+0x180]
add    rax,0x10
and    r12,r10
and    rax,r10
andn   ecx,esi,DWORD PTR [r8+r12*1+0x8]
shl    rcx,0x4
kortestb k7,k7
prefetcht0 BYTE PTR [rdi+rcx*1]
je .Lout
vmovd  xmm4,DWORD PTR [r15+0xc]
kshiftlb k4,k7,0x1
vpcompressq zmm3{k4}{z},zmm15
vpunpcklqdq xmm6,xmm4,xmm3
vmovdqu XMMWORD PTR [r9],xmm6
add    r9,0x10
lea    r12,[r8+rax*1]
mov    r11d,DWORD PTR [r12+0x8]
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm5,ZMMWORD PTR [rdi+rbx*1]
vpbroadcastq zmm8,QWORD PTR [r12]
vpcmpequq k0{k2},zmm5,zmm8
lea    r13,[rax+0x180]
add    rax,0x10
and    r13,r10
and    rax,r10
andn   ecx,esi,DWORD PTR [r8+r13*1+0x8]
shl    rcx,0x4
kortestb k0,k0
prefetcht0 BYTE PTR [rdi+rcx*1]
je .Lout
vmovd  xmm12,DWORD PTR [r12+0xc]
kshiftlb k6,k0,0x1
vpcompressq zmm11{k6}{z},zmm5
vpunpcklqdq xmm13,xmm12,xmm11
vmovdqu XMMWORD PTR [r9],xmm13
add    r9,0x10
lea    r11,[r8+rax*1]
mov    ebx,DWORD PTR [r11+0x8]
andn   r13d,esi,ebx
shl    r13,0x4
vmovdqa64 zmm14,ZMMWORD PTR [rdi+r13*1]
vpbroadcastq zmm15,QWORD PTR [r11]
vpcmpequq k7{k2},zmm14,zmm15
lea    r15,[rax+0x180]
add    rax,0x10
and    r15,r10
and    rax,r10
andn   ecx,esi,DWORD PTR [r8+r15*1+0x8]
shl    rcx,0x4
kortestb k7,k7
prefetcht0 BYTE PTR [rdi+rcx*1]
lea    rcx,[r8+r14*1]
je .Lout
vmovd  xmm3,DWORD PTR [r11+0xc]
kshiftlb k4,k7,0x1
vpcompressq zmm7{k4}{z},zmm14
vpunpcklqdq xmm4,xmm3,xmm7
vmovdqu XMMWORD PTR [r9],xmm4
add    r9,0x10
mov    r13d,0xffffffff
crc32  r13,QWORD PTR [rdx]
andn   r11d,esi,r13d
shl    r11,0x4
prefetcht2 BYTE PTR [rdi+r11*1]
mov    r11d,0xffffffff
crc32  r11,QWORD PTR [rdx+0x10]
mov    r15d,0xffffffff
andn   ebx,esi,r11d
shl    rbx,0x4
prefetcht2 BYTE PTR [rdi+rbx*1]
mov    ebx,0xffffffff
crc32  r15,QWORD PTR [rdx+0x20]
crc32  rbx,QWORD PTR [rdx+0x30]
andn   r12d,esi,r15d
shl    r12,0x4
prefetcht2 BYTE PTR [rdi+r12*1]
andn   r12d,esi,ebx
shl    r12,0x4
prefetcht2 BYTE PTR [rdi+r12*1]
lea    r12,[r14+0x40]
vmovdqu64 zmm6,ZMMWORD PTR [rdx]
cmp    QWORD PTR [rsp],r12
jb .Lout
vmovdqu64 ZMMWORD PTR [rcx],zmm6
mov    DWORD PTR [rcx+0x8],r13d
mov    DWORD PTR [r8+r14*1+0x18],r11d
mov    DWORD PTR [r8+r14*1+0x28],r15d
mov    DWORD PTR [r8+r14*1+0x38],ebx
mov    r14,r12
add    rdx,0x40
and    r14,r10
cmp    QWORD PTR [rsp-0x18],rdx
je .Lout
lea    r13,[r8+rax*1]
mov    r11d,DWORD PTR [r13+0x8]
andn   ebx,esi,r11d
shl    rbx,0x4
vmovdqa64 zmm8,ZMMWORD PTR [rdi+rbx*1]
vpbroadcastq zmm9,QWORD PTR [r13+0x0]
vpcmpequq k4{k2},zmm8,zmm9
lea    rcx,[rax+0x180]
add    rax,0x10
and    rcx,r10
and    rax,r10
andn   r15d,esi,DWORD PTR [r8+rcx*1+0x8]
shl    r15,0x4
kortestb k4,k4
prefetcht0 BYTE PTR [rdi+r15*1]
jne .Lout
.Lout:
