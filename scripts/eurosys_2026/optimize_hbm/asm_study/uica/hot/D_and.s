.intel_syntax noprefix
.text
vmovd  xmm13,DWORD PTR [rcx+0xc]
kaddb  k6,k4,k4
vpcompressq zmm12{k6}{z},zmm8
vpunpcklqdq xmm14,xmm13,xmm12
vmovdqu XMMWORD PTR [r9],xmm14
add    r9,0x10
lea    rcx,[rax+0x180]
and    rcx,r10
lea    r15,[r8+rax*1]
mov    r11d,esi
and    r11d,DWORD PTR [r8+rcx*1+0x8]
mov    ecx,DWORD PTR [r15+0x8]
mov    r12d,esi
and    r12d,ecx
shl    r12,0x4
vmovdqa64 zmm15,ZMMWORD PTR [rdi+r12*1]
vpbroadcastq zmm0,QWORD PTR [r15]
vpcmpequq k7{k2},zmm15,zmm0
mov    rbx,r11
shl    rbx,0x4
add    rax,0x10
and    rax,r10
prefetcht0 BYTE PTR [rdi+rbx*1]
kortestb k7,k7
je .Lout
vmovd  xmm4,DWORD PTR [r15+0xc]
kaddb  k4,k7,k7
vpcompressq zmm3{k4}{z},zmm15
vpunpcklqdq xmm6,xmm4,xmm3
vmovdqu XMMWORD PTR [r9],xmm6
add    r9,0x10
lea    r15,[rax+0x180]
and    r15,r10
mov    ecx,esi
and    ecx,DWORD PTR [r8+r15*1+0x8]
lea    r15,[r8+rax*1]
mov    ebx,DWORD PTR [r15+0x8]
mov    r11d,esi
and    r11d,ebx
shl    r11,0x4
vmovdqa64 zmm5,ZMMWORD PTR [rdi+r11*1]
vpbroadcastq zmm8,QWORD PTR [r15]
vpcmpequq k0{k2},zmm5,zmm8
mov    r12,rcx
shl    r12,0x4
add    rax,0x10
and    rax,r10
prefetcht0 BYTE PTR [rdi+r12*1]
kortestb k0,k0
je .Lout
vmovd  xmm12,DWORD PTR [r15+0xc]
kaddb  k6,k0,k0
vpcompressq zmm11{k6}{z},zmm5
vpunpcklqdq xmm13,xmm12,xmm11
vmovdqu XMMWORD PTR [r9],xmm13
add    r9,0x10
lea    r15,[rax+0x180]
and    r15,r10
mov    ecx,esi
and    ecx,DWORD PTR [r8+r15*1+0x8]
lea    r15,[r8+rax*1]
mov    rbx,rcx
mov    ecx,DWORD PTR [r15+0x8]
mov    r11d,esi
and    r11d,ecx
shl    r11,0x4
vmovdqa64 zmm14,ZMMWORD PTR [rdi+r11*1]
vpbroadcastq zmm15,QWORD PTR [r15]
vpcmpequq k7{k2},zmm14,zmm15
shl    rbx,0x4
add    rax,0x10
and    rax,r10
lea    r11,[r8+r14*1]
prefetcht0 BYTE PTR [rdi+rbx*1]
kortestb k7,k7
je .Lout
vmovd  xmm3,DWORD PTR [r15+0xc]
kaddb  k4,k7,k7
vpcompressq zmm7{k4}{z},zmm14
vpunpcklqdq xmm4,xmm3,xmm7
vmovdqu XMMWORD PTR [r9],xmm4
add    r9,0x10
mov    rcx,r13
crc32  rcx,QWORD PTR [rdx]
mov    r15d,ecx
and    r15d,esi
shl    r15,0x4
mov    rbx,r13
prefetcht2 BYTE PTR [rdi+r15*1]
crc32  rbx,QWORD PTR [rdx+0x10]
mov    r12d,esi
mov    r15,r13
mov    QWORD PTR [rsp-0x10],rcx
and    r12d,ebx
crc32  r15,QWORD PTR [rdx+0x20]
mov    ecx,esi
shl    r12,0x4
and    ecx,r15d
shl    rcx,0x4
prefetcht2 BYTE PTR [rdi+r12*1]
mov    r12,r13
prefetcht2 BYTE PTR [rdi+rcx*1]
crc32  r12,QWORD PTR [rdx+0x30]
mov    ecx,esi
and    ecx,r12d
shl    rcx,0x4
prefetcht2 BYTE PTR [rdi+rcx*1]
lea    rcx,[r14+0x40]
mov    QWORD PTR [rsp],rcx
vmovdqu64 zmm6,ZMMWORD PTR [rdx]
cmp    QWORD PTR [rsp-0x28],rcx
jb .Lout
mov    ecx,DWORD PTR [rsp-0x10]
vmovdqu64 ZMMWORD PTR [r11],zmm6
mov    DWORD PTR [r11+0x8],ecx
mov    DWORD PTR [r8+r14*1+0x18],ebx
mov    DWORD PTR [r8+r14*1+0x28],r15d
mov    DWORD PTR [r8+r14*1+0x38],r12d
mov    r14,QWORD PTR [rsp]
add    rdx,0x40
and    r14,r10
cmp    QWORD PTR [rsp-0x30],rdx
je .Lout
lea    rcx,[rax+0x180]
and    rcx,r10
mov    r15d,esi
and    r15d,DWORD PTR [r8+rcx*1+0x8]
lea    rcx,[r8+rax*1]
mov    r11d,DWORD PTR [rcx+0x8]
mov    ebx,esi
and    ebx,r11d
shl    rbx,0x4
vmovdqa64 zmm8,ZMMWORD PTR [rdi+rbx*1]
vpbroadcastq zmm9,QWORD PTR [rcx]
vpcmpequq k4{k2},zmm8,zmm9
mov    r12,r15
shl    r12,0x4
add    rax,0x10
and    rax,r10
prefetcht0 BYTE PTR [rdi+r12*1]
kortestb k4,k4
jne .Lout
.Lout:
