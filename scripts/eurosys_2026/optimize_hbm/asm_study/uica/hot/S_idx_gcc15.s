.intel_syntax noprefix
.text
lea    edi,[rcx+0x8]
mov    edx,r11d
mov    eax,r11d
and    edi,r8d
shl    rdi,0x4
and    edx,DWORD PTR [r9+rdi*1+0x8]
mov    edi,esi
inc    esi
shl    rdx,0x4
shl    rdi,0x4
and    esi,r8d
prefetcht0 BYTE PTR [r10+rdx*1]
mov    edx,ecx
inc    ecx
add    rdi,r9
shl    rdx,0x4
and    ecx,r8d
add    rdx,r9
mov    ebx,DWORD PTR [rdx+0x8]
mov    r15,QWORD PTR [rdx]
and    eax,ebx
vpbroadcastq zmm15,r15
shl    rax,0x4
vmovdqa64 zmm14,ZMMWORD PTR [r10+rax*1]
vpcmpeqq k7{k6},zmm14,zmm15
kortestb k7,k7
je .Lout
mov    edx,DWORD PTR [rdx+0xc]
kshiftlb k2,k7,0x1
vpcompressq zmm0{k2}{z},zmm14
add    r14,0x10
vmovq  QWORD PTR [r14-0x8],xmm0
mov    DWORD PTR [r14-0x10],edx
mov    rax,QWORD PTR [r13+0x0]
mov    r15d,r12d
mov    ebx,r11d
add    r13,0x10
crc32  r15,rax
vmovd  xmm2,r15d
and    ebx,r15d
vpinsrd xmm4,xmm2,DWORD PTR [r13-0x4],0x1
shl    rbx,0x4
prefetcht2 BYTE PTR [r10+rbx*1]
mov    QWORD PTR [rdi],rax
vmovq  QWORD PTR [rdi+0x8],xmm4
cmp    r13,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
