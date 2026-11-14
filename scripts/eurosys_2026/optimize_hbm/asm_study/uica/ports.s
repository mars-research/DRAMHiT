.intel_syntax noprefix
kaddb k4,k7,k7
kshiftlb k5,k7,0x1
kmovb r15d,k1
kmovb k4,r15d
kortestb k7,k7
andn ebx,esi,r11d
mov r12d,esi
and r12d,ecx
shl rbx,0x4
vpbroadcastq zmm0,QWORD PTR [r15]
vpcmpequq k7{k2},zmm15,zmm0
vpcmpequq k1{k2},zmm0,QWORD PTR [rcx]{1to8}
vpcompressq zmm3{k4}{z},zmm15
vpunpcklqdq xmm4,xmm3,xmm1
vmovdqu XMMWORD PTR [r9],xmm4
crc32 r15,rcx
