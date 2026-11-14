.intel_syntax noprefix
.text
lea    r11,[rax+0x80]
and    r11,rdi
mov    ecx,r9d
and    ecx,DWORD PTR [r8+r11*1+0x8]
mov    r15,rcx
lea    rcx,[r8+rax*1]
mov    esi,DWORD PTR [rcx+0x8]
mov    r11d,r9d
and    r11d,esi
shl    r11,0x4
vmovdqa64 zmm8,ZMMWORD PTR [r10+r11*1]
shl    r15,0x4
add    rax,0x10
lea    r11,[r8+rdx*1]
add    rdx,0x10
and    rax,rdi
and    rdx,rdi
vpcmpequq k5{k4},zmm8,QWORD PTR [rcx]{1to8}
prefetcht0 BYTE PTR [r10+r15*1]
kortestb k5,k5
je .Lout
mov    r15d,DWORD PTR [rcx+0xc]
kshiftlb k7,k5,0x1
vpcompressq zmm0{k7}{z},zmm8
mov    DWORD PTR [r14],r15d
vmovq  QWORD PTR [r14+0x8],xmm0
add    r14,0x10
mov    rsi,QWORD PTR [r12]
mov    rcx,rbx
crc32  rcx,rsi
mov    r15d,r9d
vmovd  xmm12,ecx
vpinsrd xmm13,xmm12,DWORD PTR [r12+0xc],0x1
and    r15d,ecx
shl    r15,0x4
add    r12,0x10
prefetcht2 BYTE PTR [r10+r15*1]
mov    QWORD PTR [r11],rsi
vmovq  QWORD PTR [r11+0x8],xmm13
cmp    r12,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
