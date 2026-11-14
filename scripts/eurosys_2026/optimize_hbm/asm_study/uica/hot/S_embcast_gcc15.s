.intel_syntax noprefix
.text
lea    rsi,[rax+0x80]
mov    ecx,r9d
mov    r14d,r9d
and    rsi,rdi
and    ecx,DWORD PTR [r10+rsi*1+0x8]
shl    rcx,0x4
prefetcht0 BYTE PTR [r8+rcx*1]
lea    rcx,[r10+rax*1]
add    rax,0x10
mov    r11d,DWORD PTR [rcx+0x8]
and    rax,rdi
and    r14d,r11d
shl    r14,0x4
vmovdqa64 zmm14,ZMMWORD PTR [r8+r14*1]
lea    r14,[r10+rdx*1]
add    rdx,0x10
and    rdx,rdi
vpcmpequq k7{k6},zmm14,QWORD PTR [rcx]{1to8}
kortestb k7,k7
je .Lout
mov    esi,DWORD PTR [rcx+0xc]
kshiftlb k2,k7,0x1
vpcompressq zmm0{k2}{z},zmm14
add    r13,0x10
vmovq  QWORD PTR [r13-0x8],xmm0
mov    DWORD PTR [r13-0x10],esi
mov    r11d,ebx
mov    ecx,r9d
mov    rsi,QWORD PTR [r12]
add    r12,0x10
crc32  r11,QWORD PTR [r12-0x10]
vmovd  xmm1,r11d
and    ecx,r11d
vpinsrd xmm2,xmm1,DWORD PTR [r12-0x4],0x1
shl    rcx,0x4
prefetcht2 BYTE PTR [r8+rcx*1]
mov    QWORD PTR [r14],rsi
vmovq  QWORD PTR [r14+0x8],xmm2
cmp    r12,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
