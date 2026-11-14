.intel_syntax noprefix
.text
lea    edx,[rcx+0x8]
and    edx,esi
shl    rdx,0x4
mov    edx,DWORD PTR [r15+rdx*1+0x8]
and    edx,r9d
shl    rdx,0x4
prefetcht0 BYTE PTR [r14+rdx*1]
mov    r8d,ecx
shl    r8,0x4
lea    r12,[r15+r8*1]
mov    edx,DWORD PTR [r15+r8*1+0x8]
mov    r13d,edx
and    r13d,r9d
shl    r13,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r14+r13*1]
mov    r8,QWORD PTR [r15+r8*1]
vpbroadcastq zmm1,r8
vpcmpeqq k0{k1},zmm0,zmm1
inc    ecx
mov    r13d,eax
and    ecx,esi
kortestb k0,k0
jne .Lout
kshiftlb k2,k0,0x1
vpcompressq zmm0{k2}{z},zmm0
vmovq  QWORD PTR [r11+0x8],xmm0
mov    edx,DWORD PTR [r12+0xc]
mov    DWORD PTR [r11],edx
add    r11,0x10
mov    rdx,QWORD PTR [rbx]
mov    edi,0xffffffff
crc32  rdi,rdx
mov    r8,rdi
and    r8,r9
shl    r8,0x4
prefetcht2 BYTE PTR [r14+r8*1]
shl    r13,0x4
mov    r8d,DWORD PTR [rbx+0xc]
mov    QWORD PTR [r15+r13*1],rdx
mov    DWORD PTR [r15+r13*1+0x8],edi
mov    DWORD PTR [r15+r13*1+0xc],r8d
inc    eax
and    eax,esi
add    rbx,0x10
cmp    rbx,r10
jne .Lout
.Lout:
