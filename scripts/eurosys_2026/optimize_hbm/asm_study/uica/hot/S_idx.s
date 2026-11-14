.intel_syntax noprefix
.text
lea    edi,[rcx+0x8]
and    edi,r8d
shl    rdi,0x4
mov    eax,r9d
and    eax,DWORD PTR [r10+rdi*1+0x8]
mov    rbx,rax
mov    eax,ecx
shl    rax,0x4
add    rax,r10
mov    edi,DWORD PTR [rax+0x8]
mov    edx,r9d
shl    rbx,0x4
and    edx,edi
shl    rdx,0x4
prefetcht0 BYTE PTR [r11+rbx*1]
mov    rbx,QWORD PTR [rax]
vmovdqa64 zmm8,ZMMWORD PTR [r11+rdx*1]
vpbroadcastq zmm9,rbx
vpcmpequq k5{k4},zmm8,zmm9
mov    edx,esi
inc    ecx
shl    rdx,0x4
inc    esi
and    ecx,r8d
add    rdx,r10
and    esi,r8d
kortestb k5,k5
je .Lout
mov    eax,DWORD PTR [rax+0xc]
kshiftlb k7,k5,0x1
vpcompressq zmm0{k7}{z},zmm8
mov    DWORD PTR [r14],eax
vmovq  QWORD PTR [r14+0x8],xmm0
add    r14,0x10
mov    rbx,QWORD PTR [r13+0x0]
mov    r15,r12
crc32  r15,rbx
mov    edi,r9d
vmovd  xmm13,r15d
vpinsrd xmm14,xmm13,DWORD PTR [r13+0xc],0x1
and    edi,r15d
shl    rdi,0x4
add    r13,0x10
prefetcht2 BYTE PTR [r11+rdi*1]
mov    QWORD PTR [rdx],rbx
vmovq  QWORD PTR [rdx+0x8],xmm14
cmp    r13,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
