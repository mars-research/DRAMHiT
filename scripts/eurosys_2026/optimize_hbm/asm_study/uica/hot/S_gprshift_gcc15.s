.intel_syntax noprefix
.text
lea    r15,[rax+0x80]
mov    ecx,r9d
lea    r11,[r10+rax*1]
mov    ebx,r9d
and    r15,rdi
add    rax,0x10
and    ecx,DWORD PTR [r10+r15*1+0x8]
mov    r15,QWORD PTR [r11]
and    rax,rdi
shl    rcx,0x4
prefetcht0 BYTE PTR [r8+rcx*1]
mov    ecx,DWORD PTR [r11+0x8]
vpbroadcastq zmm15,r15
and    ebx,ecx
shl    rbx,0x4
vmovdqa64 zmm14,ZMMWORD PTR [r8+rbx*1]
lea    rbx,[r10+rdx*1]
add    rdx,0x10
and    rdx,rdi
vpcmpeqq k7{k6},zmm14,zmm15
kortestb k7,k7
je .Lout
mov    r11d,DWORD PTR [r11+0xc]
kshiftlb k2,k7,0x1
vpcompressq zmm0{k2}{z},zmm14
add    r14,0x10
vmovq  QWORD PTR [r14-0x8],xmm0
mov    DWORD PTR [r14-0x10],r11d
mov    rsi,QWORD PTR [r13+0x0]
mov    r15d,r12d
mov    ecx,r9d
add    r13,0x10
crc32  r15,rsi
vmovd  xmm2,r15d
and    ecx,r15d
vpinsrd xmm4,xmm2,DWORD PTR [r13-0x4],0x1
shl    rcx,0x4
prefetcht2 BYTE PTR [r8+rcx*1]
mov    QWORD PTR [rbx],rsi
vmovq  QWORD PTR [rbx+0x8],xmm4
cmp    r13,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
