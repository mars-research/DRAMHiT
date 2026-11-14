.intel_syntax noprefix
.text
mov    r13,rsi
lea    rdx,[rsi+0x80]
and    rdx,rcx
mov    edx,DWORD PTR [r10+rdx*1+0x8]
and    edx,r9d
shl    rdx,0x4
prefetcht0 BYTE PTR [r15+rdx*1]
mov    r12d,DWORD PTR [r10+rsi*1+0x8]
mov    edx,r12d
and    edx,r9d
shl    rdx,0x4
vmovdqa64 zmm0,ZMMWORD PTR [r15+rdx*1]
mov    r8,QWORD PTR [r10+rsi*1]
vpbroadcastq zmm1,r8
vpcmpeqq k0,zmm0,zmm1
kmovd  edx,k0
add    rsi,0x10
and    rsi,rcx
and    dl,0x55
jne .Lout
add    dl,dl
kmovd  k1,edx
vpcompressq zmm0{k1}{z},zmm0
vmovq  QWORD PTR [r14+0x8],xmm0
mov    edx,DWORD PTR [r10+r13*1+0xc]
mov    DWORD PTR [r14],edx
add    r14,0x10
mov    rdx,QWORD PTR [rbx]
mov    r8d,0xffffffff
crc32  r8,rdx
mov    r12,r8
and    r12,r9
shl    r12,0x4
prefetcht2 BYTE PTR [r15+r12*1]
mov    r12d,DWORD PTR [rbx+0xc]
mov    QWORD PTR [r10+rax*1],rdx
mov    DWORD PTR [r10+rax*1+0x8],r8d
mov    DWORD PTR [r10+rax*1+0xc],r12d
add    rax,0x10
and    rax,rcx
add    rbx,0x10
cmp    rbx,r11
jne .Lout
.Lout:
