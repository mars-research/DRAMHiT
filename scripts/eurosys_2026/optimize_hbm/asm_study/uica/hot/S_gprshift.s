.intel_syntax noprefix
.text
lea    rsi,[rax+0x80]
and    rsi,rdi
mov    ecx,r9d
and    ecx,DWORD PTR [r8+rsi*1+0x8]
lea    rsi,[r8+rax*1]
mov    r11,rcx
mov    ecx,DWORD PTR [rsi+0x8]
mov    ebx,r9d
and    ebx,ecx
shl    rbx,0x4
vmovdqa64 zmm8,ZMMWORD PTR [r10+rbx*1]
mov    rbx,QWORD PTR [rsi]
shl    r11,0x4
vpbroadcastq zmm9,rbx
vpcmpequq k5{k4},zmm8,zmm9
add    rax,0x10
prefetcht0 BYTE PTR [r10+r11*1]
lea    r11,[r8+rdx*1]
add    rdx,0x10
and    rax,rdi
and    rdx,rdi
kortestb k5,k5
je .Lout
mov    esi,DWORD PTR [rsi+0xc]
kmovb  ebx,k5
add    ebx,ebx
kmovb  k7,ebx
vpcompressq zmm0{k7}{z},zmm8
mov    DWORD PTR [r14],esi
vmovq  QWORD PTR [r14+0x8],xmm0
add    r14,0x10
mov    r15,QWORD PTR [r13+0x0]
mov    rcx,r12
crc32  rcx,r15
mov    ebx,r9d
vmovd  xmm13,ecx
vpinsrd xmm14,xmm13,DWORD PTR [r13+0xc],0x1
and    ebx,ecx
shl    rbx,0x4
add    r13,0x10
prefetcht2 BYTE PTR [r10+rbx*1]
mov    QWORD PTR [r11],r15
vmovq  QWORD PTR [r11+0x8],xmm14
cmp    r13,QWORD PTR [rsp-0x8]
jne .Lout
.Lout:
