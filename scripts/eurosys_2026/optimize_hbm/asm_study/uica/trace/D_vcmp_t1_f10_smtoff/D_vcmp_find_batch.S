0000000000468d80 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>:
  468d80:	push   rbp
  468d81:	mov    r8,rsi
  468d84:	mov    r11,rdx
  468d87:	mov    rbp,rsp
  468d8a:	push   r15
  468d8c:	mov    rsi,rdx
  468d8f:	shl    r11,0x4
  468d93:	push   r14
  468d95:	push   r13
  468d97:	push   r12
  468d99:	mov    r12,rcx
  468d9c:	push   rbx
  468d9d:	lea    rbx,[r8+r11*1]
  468da1:	and    rsp,0xffffffffffffffc0
  468da5:	sub    rsp,0x8
  468da9:	mov    QWORD PTR [rsp],rcx
  468dad:	mov    QWORD PTR [rsp-0x28],rbx
  468db2:	mov    r10d,DWORD PTR [rdi+0xc0]
  468db9:	mov    eax,DWORD PTR [rdi+0xc4]
  468dbf:	mov    r14d,DWORD PTR [rdi+0x78]
  468dc3:	mov    r9d,DWORD PTR [rdi+0x6c]
  468dc7:	mov    edx,r10d
  468dca:	sub    edx,eax
  468dcc:	and    edx,r14d
  468dcf:	lea    ecx,[r9-0x1]
  468dd3:	cmp    edx,ecx
  468dd5:	jb     46979f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa1f>
  468ddb:	and    rsi,0xfffffffffffffffc
  468ddf:	shl    rsi,0x4
  468de3:	mov    rdx,QWORD PTR [rdi+0xa0]
  468dea:	mov    r13,QWORD PTR [r12+0x8]
  468def:	mov    rcx,r8
  468df2:	mov    rbx,rsi
  468df5:	mov    r8d,r9d
  468df8:	shl    rax,0x4
  468dfc:	shl    r10,0x4
  468e00:	add    rbx,rcx
  468e03:	lea    r9,[rdx+rax*1]
  468e07:	mov    QWORD PTR [rsp-0x8],r13
  468e0c:	mov    QWORD PTR [rsp-0x30],rsi
  468e11:	mov    rax,QWORD PTR [rip+0x2bdd8]        # 494bf0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  468e18:	mov    r12,QWORD PTR [rdi+0x80]
  468e1f:	shl    r8,0x4
  468e23:	lea    r15,[rdx+r10*1]
  468e27:	cmp    rcx,rbx
  468e2a:	je     469a43 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xcc3>
  468e30:	mov    DWORD PTR [rsp-0x20],0x0
  468e38:	mov    DWORD PTR [rsp-0x34],r14d
  468e3d:	mov    QWORD PTR [rsp-0x40],rdx
  468e42:	mov    QWORD PTR [rsp-0x48],rdi
  468e47:	mov    r10d,0x55
  468e4d:	not    r8
  468e50:	mov    rsi,r13
  468e53:	vpxor  xmm8,xmm8,xmm8
  468e58:	mov    rdi,rbx
  468e5b:	kmovb  k4,r10d
  468e60:	lea    r14,[r9+0x180]
  468e67:	and    r14,r8
  468e6a:	mov    r11d,DWORD PTR [r9+0x8]
  468e6e:	mov    edx,r12d
  468e71:	and    edx,DWORD PTR [r14+0x8]
  468e75:	mov    r14,r12
  468e78:	and    r14,r11
  468e7b:	shl    r14,0x4
  468e7f:	add    r14,rax
  468e82:	mov    r10,QWORD PTR [r9]
  468e85:	vmovdqa64 zmm11,ZMMWORD PTR [r14]
  468e8b:	vpbroadcastq zmm7,r10
  468e91:	vpcmpequq k6{k4},zmm11,zmm7
  468e98:	mov    r13,rdx
  468e9b:	shl    r13,0x4
  468e9f:	lea    rdx,[r9+0x10]
  468ea3:	and    rdx,r8
  468ea6:	prefetcht0 BYTE PTR [rax+r13*1]
  468eab:	kortestb k6,k6
  468eaf:	je     4696e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x960>
  468eb5:	mov    ebx,DWORD PTR [r9+0xc]
  468eb9:	xor    r9d,r9d
  468ebc:	mov    QWORD PTR [rsi],rbx
  468ebf:	kmovb  r13d,k6
  468ec3:	tzcnt  r9d,r13d
  468ec8:	inc    r9d
  468ecb:	movsxd r11,r9d
  468ece:	mov    r14,QWORD PTR [r14+r11*8]
  468ed2:	add    rsi,0x10
  468ed6:	mov    QWORD PTR [rsi-0x8],r14
  468eda:	mov    r11d,DWORD PTR [rdx+0x8]
  468ede:	mov    r14,r12
  468ee1:	and    r14,r11
  468ee4:	lea    r10,[rdx+0x180]
  468eeb:	and    r10,r8
  468eee:	shl    r14,0x4
  468ef2:	mov    r9d,r12d
  468ef5:	and    r9d,DWORD PTR [r10+0x8]
  468ef9:	add    r14,rax
  468efc:	mov    r10,QWORD PTR [rdx]
  468eff:	vmovdqa64 zmm2,ZMMWORD PTR [r14]
  468f05:	vpbroadcastq zmm13,r10
  468f0b:	vpcmpequq k1{k4},zmm2,zmm13
  468f12:	mov    rbx,r9
  468f15:	shl    rbx,0x4
  468f19:	lea    r9,[rdx+0x10]
  468f1d:	and    r9,r8
  468f20:	prefetcht0 BYTE PTR [rax+rbx*1]
  468f24:	kortestb k1,k1
  468f28:	je     469620 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8a0>
  468f2e:	mov    ebx,DWORD PTR [rdx+0xc]
  468f31:	xor    r11d,r11d
  468f34:	mov    QWORD PTR [rsi],rbx
  468f37:	kmovb  r13d,k1
  468f3b:	tzcnt  r11d,r13d
  468f40:	inc    r11d
  468f43:	movsxd r10,r11d
  468f46:	mov    r14,QWORD PTR [r14+r10*8]
  468f4a:	add    rsi,0x10
  468f4e:	mov    QWORD PTR [rsi-0x8],r14
  468f52:	mov    r11d,DWORD PTR [r9+0x8]
  468f56:	mov    r14,r12
  468f59:	and    r14,r11
  468f5c:	shl    r14,0x4
  468f60:	add    r14,rax
  468f63:	mov    r10,QWORD PTR [r9]
  468f66:	vmovdqa64 zmm5,ZMMWORD PTR [r14]
  468f6c:	lea    rdx,[r9+0x180]
  468f73:	vpbroadcastq zmm1,r10
  468f79:	and    rdx,r8
  468f7c:	vpcmpequq k0{k4},zmm5,zmm1
  468f83:	mov    ebx,r12d
  468f86:	and    ebx,DWORD PTR [rdx+0x8]
  468f89:	shl    rbx,0x4
  468f8d:	lea    rdx,[r9+0x10]
  468f91:	and    rdx,r8
  468f94:	prefetcht0 BYTE PTR [rax+rbx*1]
  468f98:	kortestb k0,k0
  468f9c:	je     469560 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7e0>
  468fa2:	mov    ebx,DWORD PTR [r9+0xc]
  468fa6:	xor    r11d,r11d
  468fa9:	mov    QWORD PTR [rsi],rbx
  468fac:	kmovb  r13d,k0
  468fb0:	tzcnt  r11d,r13d
  468fb5:	inc    r11d
  468fb8:	movsxd r10,r11d
  468fbb:	mov    r14,QWORD PTR [r14+r10*8]
  468fbf:	add    rsi,0x10
  468fc3:	mov    QWORD PTR [rsi-0x8],r14
  468fc7:	mov    r13d,DWORD PTR [rdx+0x8]
  468fcb:	lea    r9,[rdx+0x180]
  468fd2:	and    r9,r8
  468fd5:	mov    ebx,r12d
  468fd8:	mov    r10,r12
  468fdb:	and    ebx,DWORD PTR [r9+0x8]
  468fdf:	and    r10,r13
  468fe2:	shl    rbx,0x4
  468fe6:	shl    r10,0x4
  468fea:	add    r10,rax
  468fed:	prefetcht0 BYTE PTR [rax+rbx*1]
  468ff1:	mov    rbx,QWORD PTR [rdx]
  468ff4:	vmovdqa64 zmm11,ZMMWORD PTR [r10]
  468ffa:	vpbroadcastq zmm7,rbx
  469000:	vpcmpequq k5{k4},zmm11,zmm7
  469007:	lea    r9,[rdx+0x10]
  46900b:	mov    r11,r15
  46900e:	and    r9,r8
  469011:	and    r11,r8
  469014:	kortestb k5,k5
  469018:	je     4692e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x560>
  46901e:	mov    r14d,DWORD PTR [rdx+0xc]
  469022:	xor    ebx,ebx
  469024:	mov    QWORD PTR [rsi],r14
  469027:	kmovb  r13d,k5
  46902b:	tzcnt  ebx,r13d
  469030:	inc    ebx
  469032:	movsxd rdx,ebx
  469035:	mov    r10,QWORD PTR [r10+rdx*8]
  469039:	add    rsi,0x10
  46903d:	mov    QWORD PTR [rsi-0x8],r10
  469041:	mov    r13,QWORD PTR [rcx]
  469044:	mov    ebx,0xffffffff
  469049:	crc32  rbx,r13
  46904f:	mov    rdx,r12
  469052:	and    rdx,rbx
  469055:	movabs r14,0xffffffff0
  46905f:	shl    rdx,0x4
  469063:	and    rdx,r14
  469066:	prefetcht2 BYTE PTR [rax+rdx*1]
  46906a:	mov    QWORD PTR [r11],r13
  46906d:	vmovd  xmm13,ebx
  469071:	vpinsrd xmm14,xmm13,DWORD PTR [rcx+0xc],0x1
  469078:	mov    r10,QWORD PTR [rcx+0x10]
  46907c:	vmovq  QWORD PTR [r11+0x8],xmm14
  469082:	mov    r11d,0xffffffff
  469088:	crc32  r11,r10
  46908e:	mov    r13,r12
  469091:	and    r13,r11
  469094:	lea    rbx,[r15+0x10]
  469098:	shl    r13,0x4
  46909c:	and    r13,r14
  46909f:	and    rbx,r8
  4690a2:	prefetcht2 BYTE PTR [rax+r13*1]
  4690a7:	mov    QWORD PTR [rbx],r10
  4690aa:	vmovd  xmm15,r11d
  4690af:	mov    r11d,0xffffffff
  4690b5:	mov    r10,QWORD PTR [rcx+0x20]
  4690b9:	mov    rdx,r12
  4690bc:	crc32  r11,r10
  4690c2:	and    rdx,r11
  4690c5:	vpinsrd xmm2,xmm15,DWORD PTR [rcx+0x1c],0x1
  4690cc:	lea    r13,[r15+0x20]
  4690d0:	shl    rdx,0x4
  4690d4:	and    rdx,r14
  4690d7:	and    r13,r8
  4690da:	vmovq  QWORD PTR [rbx+0x8],xmm2
  4690df:	prefetcht2 BYTE PTR [rax+rdx*1]
  4690e3:	mov    QWORD PTR [r13+0x0],r10
  4690e7:	vmovd  xmm0,r11d
  4690ec:	mov    r10d,0xffffffff
  4690f2:	mov    rbx,QWORD PTR [rcx+0x30]
  4690f6:	vpinsrd xmm1,xmm0,DWORD PTR [rcx+0x2c],0x1
  4690fd:	crc32  r10,rbx
  469103:	mov    r11,r12
  469106:	and    r11,r10
  469109:	vmovq  QWORD PTR [r13+0x8],xmm1
  46910f:	shl    r11,0x4
  469113:	vmovd  xmm3,r10d
  469118:	vpinsrd xmm4,xmm3,DWORD PTR [rcx+0x3c],0x1
  46911f:	and    r11,r14
  469122:	lea    r14,[r15+0x30]
  469126:	and    r14,r8
  469129:	add    r15,0x40
  46912d:	add    rcx,0x40
  469131:	prefetcht2 BYTE PTR [rax+r11*1]
  469136:	and    r15,r8
  469139:	mov    QWORD PTR [r14],rbx
  46913c:	vmovq  QWORD PTR [r14+0x8],xmm4
  469142:	cmp    rdi,rcx
  469145:	jne    468e60 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xe0>
  46914b:	mov    r14d,DWORD PTR [rsp-0x34]
  469150:	mov    rdx,QWORD PTR [rsp-0x40]
  469155:	mov    rdi,QWORD PTR [rsp-0x48]
  46915a:	mov    r11d,DWORD PTR [rsp-0x20]
  46915f:	mov    r8,QWORD PTR [rsp-0x30]
  469164:	sub    r15,rdx
  469167:	sub    r9,rdx
  46916a:	sar    r15,0x4
  46916e:	sar    r9,0x4
  469172:	mov    r12,QWORD PTR [rsp]
  469176:	vmovd  xmm8,r15d
  46917b:	sar    r8,0x4
  46917f:	vpinsrd xmm5,xmm8,r9d,0x1
  469185:	sub    r8,r11
  469188:	vmovq  QWORD PTR [rdi+0xc0],xmm5
  469190:	mov    esi,r9d
  469193:	mov    DWORD PTR [r12],r8d
  469197:	cmp    rcx,QWORD PTR [rsp-0x28]
  46919c:	je     469548 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7c8>
  4691a2:	mov    r13,QWORD PTR [rdi+0x88]
  4691a9:	mov    r11,QWORD PTR [rdi+0x80]
  4691b0:	dec    r13
  4691b3:	mov    QWORD PTR [rsp-0x20],r11
  4691b8:	mov    QWORD PTR [rsp-0x30],r13
  4691bd:	movzx  r15d,BYTE PTR [rip+0x2b93b]        # 494b00 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE18empty_slot_exists_E>
  4691c5:	mov    rbx,QWORD PTR [rip+0x2b93c]        # 494b08 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE11empty_slot_E>
  4691cc:	mov    r12,QWORD PTR [rdi+0x60]
  4691d0:	mov    r9d,0x55
  4691d6:	vpxor  xmm6,xmm6,xmm6
  4691da:	kmovb  k4,r9d
  4691df:	nop
  4691e0:	lea    r10d,[rsi+0x18]
  4691e4:	and    r10d,r14d
  4691e7:	shl    r10,0x4
  4691eb:	mov    r8d,r11d
  4691ee:	and    r8d,DWORD PTR [rdx+r10*1+0x8]
  4691f3:	mov    r9,r8
  4691f6:	mov    r8d,esi
  4691f9:	shl    r8,0x4
  4691fd:	add    r8,rdx
  469200:	mov    r13,QWORD PTR [r8]
  469203:	shl    r9,0x4
  469207:	prefetcht0 BYTE PTR [rax+r9*1]
  46920c:	cmp    r13,QWORD PTR [rdi+0x90]
  469213:	jne    4693a0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x620>
  469219:	test   r15b,r15b
  46921c:	je     469243 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4c3>
  46921e:	mov    r9,QWORD PTR [rsp]
  469222:	mov    r8d,DWORD PTR [r8+0xc]
  469226:	mov    r10d,DWORD PTR [r9]
  469229:	mov    r13,r10
  46922c:	shl    r10,0x4
  469230:	add    r10,QWORD PTR [rsp-0x8]
  469235:	mov    DWORD PTR [r10],r8d
  469238:	mov    QWORD PTR [r10+0x8],rbx
  46923c:	lea    r10d,[r13+0x1]
  469240:	mov    DWORD PTR [r9],r10d
  469243:	inc    esi
  469245:	and    esi,r14d
  469248:	mov    DWORD PTR [rdi+0xc4],esi
  46924e:	test   rbx,rbx
  469251:	jne    4691e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x460>
  469253:	cmp    r12,0x4
  469257:	je     4694a3 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x723>
  46925d:	nop    DWORD PTR [rax]
  469260:	cmp    r12,0x8
  469264:	je     469528 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7a8>
  46926a:	vmovd  xmm13,DWORD PTR [rsp-0x18]
  469270:	mov    r9,QWORD PTR [rcx]
  469273:	mov    r10d,DWORD PTR [rdi+0xc0]
  46927a:	mov    r8,QWORD PTR [rsp-0x30]
  46927f:	mov    rsi,r10
  469282:	and    r8,QWORD PTR [rsp-0x18]
  469287:	vpinsrd xmm15,xmm13,DWORD PTR [rcx+0xc],0x1
  46928e:	and    r8,0xfffffffffffffffc
  469292:	shl    r10,0x4
  469296:	inc    esi
  469298:	add    r10,rdx
  46929b:	shl    r8,0x4
  46929f:	and    esi,r14d
  4692a2:	add    rcx,0x10
  4692a6:	prefetcht2 BYTE PTR [rax+r8*1]
  4692ab:	mov    QWORD PTR [r10],r9
  4692ae:	vmovq  QWORD PTR [r10+0x8],xmm15
  4692b4:	mov    DWORD PTR [rdi+0xc0],esi
  4692ba:	cmp    rcx,QWORD PTR [rsp-0x28]
  4692bf:	je     469548 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7c8>
  4692c5:	mov    esi,DWORD PTR [rdi+0xc4]
  4692cb:	jmp    4691e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x460>
  4692d0:	mov    rdx,r9
  4692d3:	mov    r9,r14
  4692d6:	cs nop WORD PTR [rax+rax*1+0x0]
  4692e0:	vpcmpequq k3{k4},zmm11,zmm8
  4692e7:	mov    r10,r15
  4692ea:	lea    r15,[r15+0x10]
  4692ee:	and    r15,r8
  4692f1:	kortestb k3,k3
  4692f5:	jne    469aa4 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd24>
  4692fb:	mov    r14d,0xffffffff
  469301:	crc32  r14,r13
  469307:	mov    r11,r12
  46930a:	and    r11,r14
  46930d:	vmovd  xmm9,r14d
  469312:	vpinsrd xmm10,xmm9,DWORD PTR [rdx+0xc],0x1
  469319:	shl    r11,0x4
  46931d:	movabs r13,0xffffffff0
  469327:	and    r11,r13
  46932a:	prefetcht2 BYTE PTR [rax+r11*1]
  46932f:	vmovq  QWORD PTR [r10+0x8],xmm10
  469335:	mov    r13d,DWORD PTR [r9+0x8]
  469339:	lea    rdx,[r9+0x180]
  469340:	mov    QWORD PTR [r10],rbx
  469343:	and    rdx,r8
  469346:	mov    ebx,r12d
  469349:	mov    r10,r12
  46934c:	and    ebx,DWORD PTR [rdx+0x8]
  46934f:	and    r10,r13
  469352:	shl    rbx,0x4
  469356:	shl    r10,0x4
  46935a:	add    r10,rax
  46935d:	prefetcht0 BYTE PTR [rax+rbx*1]
  469361:	mov    rbx,QWORD PTR [r9]
  469364:	vmovdqa64 zmm11,ZMMWORD PTR [r10]
  46936a:	vpbroadcastq zmm12,rbx
  469370:	vpcmpequq k5{k4},zmm11,zmm12
  469377:	lea    r14,[r9+0x10]
  46937b:	and    r14,r8
  46937e:	kortestb k5,k5
  469382:	je     4692d0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x550>
  469388:	mov    rdx,r9
  46938b:	mov    r11,r15
  46938e:	mov    r9,r14
  469391:	jmp    46901e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x29e>
  469396:	cs nop WORD PTR [rax+rax*1+0x0]
  4693a0:	mov    r9d,DWORD PTR [r8+0x8]
  4693a4:	mov    r10d,r11d
  4693a7:	and    r10d,r9d
  4693aa:	shl    r10,0x4
  4693ae:	add    r10,rax
  4693b1:	vmovdqa64 zmm7,ZMMWORD PTR [r10]
  4693b7:	vpbroadcastq zmm9,r13
  4693bd:	vpcmpequq k6{k4},zmm7,zmm9
  4693c4:	kortestb k6,k6
  4693c8:	jne    469450 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x6d0>
  4693ce:	vpcmpequq k7{k4},zmm7,zmm6
  4693d5:	kortestb k7,k7
  4693d9:	jne    4694d0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x750>
  4693df:	mov    r10d,r9d
  4693e2:	cmp    r12,0x4
  4693e6:	je     4694e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x760>
  4693ec:	cmp    r12,0x8
  4693f0:	je     469508 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x788>
  4693f6:	vmovd  xmm10,DWORD PTR [rsp-0x10]
  4693fc:	mov    r10d,DWORD PTR [rdi+0xc0]
  469403:	mov    r9,QWORD PTR [rsp-0x20]
  469408:	vpinsrd xmm12,xmm10,DWORD PTR [r8+0xc],0x1
  46940f:	mov    r8,r10
  469412:	and    r9,QWORD PTR [rsp-0x10]
  469417:	shl    r10,0x4
  46941b:	inc    r8d
  46941e:	inc    esi
  469420:	add    r10,rdx
  469423:	shl    r9,0x4
  469427:	and    r8d,r14d
  46942a:	and    esi,r14d
  46942d:	prefetcht2 BYTE PTR [rax+r9*1]
  469432:	mov    QWORD PTR [r10],r13
  469435:	vmovq  QWORD PTR [r10+0x8],xmm12
  46943b:	mov    DWORD PTR [rdi+0xc0],r8d
  469442:	mov    DWORD PTR [rdi+0xc4],esi
  469448:	jmp    4691e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x460>
  46944d:	nop    DWORD PTR [rax]
  469450:	mov    r13,QWORD PTR [rsp]
  469454:	mov    r8d,DWORD PTR [r8+0xc]
  469458:	mov    r13d,DWORD PTR [r13+0x0]
  46945c:	inc    esi
  46945e:	mov    r9,r13
  469461:	shl    r13,0x4
  469465:	add    r13,QWORD PTR [rsp-0x8]
  46946a:	mov    DWORD PTR [r13+0x0],r8d
  46946e:	kmovb  r8d,k6
  469472:	tzcnt  r8d,r8d
  469477:	inc    r8d
  46947a:	movsxd r8,r8d
  46947d:	mov    r10,QWORD PTR [r10+r8*8]
  469481:	and    esi,r14d
  469484:	mov    QWORD PTR [r13+0x8],r10
  469488:	lea    r13d,[r9+0x1]
  46948c:	mov    r9,QWORD PTR [rsp]
  469490:	mov    DWORD PTR [r9],r13d
  469493:	mov    DWORD PTR [rdi+0xc4],esi
  469499:	cmp    r12,0x4
  46949d:	jne    469260 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4e0>
  4694a3:	mov    r13d,0xffffffff
  4694a9:	crc32  r13d,DWORD PTR [rcx]
  4694af:	vmovd  xmm14,r13d
  4694b4:	mov    r9,QWORD PTR [rcx]
  4694b7:	vmovdqa xmm13,xmm14
  4694bc:	vmovq  QWORD PTR [rsp-0x18],xmm14
  4694c2:	jmp    469273 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4f3>
  4694c7:	nop    WORD PTR [rax+rax*1+0x0]
  4694d0:	inc    esi
  4694d2:	and    esi,r14d
  4694d5:	mov    DWORD PTR [rdi+0xc4],esi
  4694db:	jmp    469253 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4d3>
  4694e0:	mov    r10d,0xffffffff
  4694e6:	crc32  r10d,r9d
  4694ec:	vmovd  xmm11,r10d
  4694f1:	vmovdqa xmm10,xmm11
  4694f6:	vmovq  QWORD PTR [rsp-0x10],xmm11
  4694fc:	jmp    4693fc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x67c>
  469501:	nop    DWORD PTR [rax+0x0]
  469508:	mov    r9d,0xffffffff
  46950e:	crc32  r9,r10
  469514:	mov    QWORD PTR [rsp-0x10],r9
  469519:	vmovd  xmm10,r9d
  46951e:	jmp    4693fc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x67c>
  469523:	nop    DWORD PTR [rax+rax*1+0x0]
  469528:	mov    r9,QWORD PTR [rcx]
  46952b:	mov    esi,0xffffffff
  469530:	crc32  rsi,r9
  469536:	mov    QWORD PTR [rsp-0x18],rsi
  46953b:	vmovd  xmm13,esi
  46953f:	jmp    469273 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4f3>
  469544:	nop    DWORD PTR [rax+0x0]
  469548:	vzeroupper 
  46954b:	lea    rsp,[rbp-0x28]
  46954f:	pop    rbx
  469550:	pop    r12
  469552:	pop    r13
  469554:	pop    r14
  469556:	pop    r15
  469558:	pop    rbp
  469559:	ret    
  46955a:	nop    WORD PTR [rax+rax*1+0x0]
  469560:	mov    QWORD PTR [rsp-0x50],rcx
  469565:	vpcmpequq k2{k4},zmm5,zmm8
  46956c:	lea    r14,[rdx+0x180]
  469573:	mov    rbx,rdx
  469576:	mov    r13,r15
  469579:	lea    rdx,[rdx+0x10]
  46957d:	lea    r15,[r15+0x10]
  469581:	and    r14,r8
  469584:	and    rdx,r8
  469587:	and    r15,r8
  46958a:	kortestb k2,k2
  46958e:	jne    469a7c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xcfc>
  469594:	mov    ecx,0xffffffff
  469599:	crc32  rcx,r11
  46959f:	mov    r11,rcx
  4695a2:	vmovq  xmm3,rcx
  4695a7:	and    r11,r12
  4695aa:	vpinsrd xmm4,xmm3,DWORD PTR [r9+0xc],0x1
  4695b1:	shl    r11,0x4
  4695b5:	movabs rcx,0xffffffff0
  4695bf:	and    r11,rcx
  4695c2:	prefetcht2 BYTE PTR [rax+r11*1]
  4695c7:	vmovq  QWORD PTR [r13+0x8],xmm4
  4695cd:	mov    r11d,DWORD PTR [rbx+0x8]
  4695d1:	mov    r9d,r12d
  4695d4:	and    r9d,DWORD PTR [r14+0x8]
  4695d8:	mov    QWORD PTR [r13+0x0],r10
  4695dc:	mov    r14,r12
  4695df:	and    r14,r11
  4695e2:	shl    r14,0x4
  4695e6:	add    r14,rax
  4695e9:	mov    r10,QWORD PTR [rbx]
  4695ec:	vmovdqa64 zmm5,ZMMWORD PTR [r14]
  4695f2:	vpbroadcastq zmm6,r10
  4695f8:	vpcmpequq k0{k4},zmm5,zmm6
  4695ff:	shl    r9,0x4
  469603:	prefetcht0 BYTE PTR [rax+r9*1]
  469608:	kortestb k0,k0
  46960c:	je     469a74 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xcf4>
  469612:	mov    rcx,QWORD PTR [rsp-0x50]
  469617:	mov    r9,rbx
  46961a:	jmp    468fa2 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x222>
  46961f:	nop
  469620:	mov    QWORD PTR [rsp-0x50],rcx
  469625:	vpcmpequq k7{k4},zmm2,zmm8
  46962c:	lea    r14,[r9+0x180]
  469633:	mov    rbx,r9
  469636:	mov    r13,r15
  469639:	lea    r9,[r9+0x10]
  46963d:	lea    r15,[r15+0x10]
  469641:	and    r14,r8
  469644:	and    r9,r8
  469647:	and    r15,r8
  46964a:	kortestb k7,k7
  46964e:	jne    469a90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd10>
  469654:	mov    ecx,0xffffffff
  469659:	crc32  rcx,r11
  46965f:	mov    r11,rcx
  469662:	vmovq  xmm14,rcx
  469667:	and    r11,r12
  46966a:	vpinsrd xmm15,xmm14,DWORD PTR [rdx+0xc],0x1
  469671:	shl    r11,0x4
  469675:	movabs rcx,0xffffffff0
  46967f:	and    r11,rcx
  469682:	prefetcht2 BYTE PTR [rax+r11*1]
  469687:	vmovq  QWORD PTR [r13+0x8],xmm15
  46968d:	mov    r11d,DWORD PTR [rbx+0x8]
  469691:	mov    edx,r12d
  469694:	and    edx,DWORD PTR [r14+0x8]
  469698:	mov    QWORD PTR [r13+0x0],r10
  46969c:	mov    r14,r12
  46969f:	and    r14,r11
  4696a2:	shl    r14,0x4
  4696a6:	add    r14,rax
  4696a9:	mov    r10,QWORD PTR [rbx]
  4696ac:	vmovdqa64 zmm2,ZMMWORD PTR [r14]
  4696b2:	vpbroadcastq zmm0,r10
  4696b8:	vpcmpequq k1{k4},zmm2,zmm0
  4696bf:	shl    rdx,0x4
  4696c3:	prefetcht0 BYTE PTR [rax+rdx*1]
  4696c7:	kortestb k1,k1
  4696cb:	je     469a6c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xcec>
  4696d1:	mov    rcx,QWORD PTR [rsp-0x50]
  4696d6:	mov    rdx,rbx
  4696d9:	jmp    468f2e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1ae>
  4696de:	xchg   ax,ax
  4696e0:	mov    QWORD PTR [rsp-0x50],rcx
  4696e5:	vpcmpequq k5{k4},zmm11,zmm8
  4696ec:	lea    r14,[rdx+0x180]
  4696f3:	mov    rbx,rdx
  4696f6:	mov    r13,r15
  4696f9:	lea    rdx,[rdx+0x10]
  4696fd:	lea    r15,[r15+0x10]
  469701:	and    r14,r8
  469704:	and    rdx,r8
  469707:	and    r15,r8
  46970a:	kortestb k5,k5
  46970e:	jne    469ab6 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd36>
  469714:	mov    ecx,0xffffffff
  469719:	crc32  rcx,r11
  46971f:	mov    r11,rcx
  469722:	vmovq  xmm9,rcx
  469727:	and    r11,r12
  46972a:	vpinsrd xmm10,xmm9,DWORD PTR [r9+0xc],0x1
  469731:	shl    r11,0x4
  469735:	movabs rcx,0xffffffff0
  46973f:	and    r11,rcx
  469742:	prefetcht2 BYTE PTR [rax+r11*1]
  469747:	vmovq  QWORD PTR [r13+0x8],xmm10
  46974d:	mov    r11d,DWORD PTR [rbx+0x8]
  469751:	mov    r9d,r12d
  469754:	and    r9d,DWORD PTR [r14+0x8]
  469758:	mov    QWORD PTR [r13+0x0],r10
  46975c:	mov    r14,r12
  46975f:	and    r14,r11
  469762:	shl    r14,0x4
  469766:	add    r14,rax
  469769:	mov    r10,QWORD PTR [rbx]
  46976c:	vmovdqa64 zmm11,ZMMWORD PTR [r14]
  469772:	vpbroadcastq zmm12,r10
  469778:	vpcmpequq k6{k4},zmm11,zmm12
  46977f:	shl    r9,0x4
  469783:	prefetcht0 BYTE PTR [rax+r9*1]
  469788:	kortestb k6,k6
  46978c:	je     469a64 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xce4>
  469792:	mov    rcx,QWORD PTR [rsp-0x50]
  469797:	mov    r9,rbx
  46979a:	jmp    468eb5 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x135>
  46979f:	cmp    r8,QWORD PTR [rsp-0x28]
  4697a4:	je     46954b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7cb>
  4697aa:	mov    rbx,r12
  4697ad:	mov    r12,QWORD PTR [rip+0x2b354]        # 494b08 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE11empty_slot_E>
  4697b4:	movzx  esi,BYTE PTR [rip+0x2b345]        # 494b00 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE18empty_slot_exists_E>
  4697bb:	mov    QWORD PTR [rsp-0x10],r12
  4697c0:	mov    r12,QWORD PTR [rdi+0x88]
  4697c7:	mov    r11,QWORD PTR [rdi+0x60]
  4697cb:	dec    r12
  4697ce:	mov    ecx,0x55
  4697d3:	mov    QWORD PTR [rsp-0x18],r12
  4697d8:	mov    QWORD PTR [rsp-0x8],r11
  4697dd:	mov    r13,QWORD PTR [rip+0x2b40c]        # 494bf0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  4697e4:	mov    r9,QWORD PTR [rdi+0xa0]
  4697eb:	mov    edx,r10d
  4697ee:	vpxor  xmm2,xmm2,xmm2
  4697f2:	mov    r12,r15
  4697f5:	kmovb  k1,ecx
  4697f9:	kmovb  k2,esi
  4697fd:	jmp    46986f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xaef>
  4697ff:	cmp    QWORD PTR [rsp-0x8],0x8
  469805:	jne    469813 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa93>
  469807:	mov    r12d,0xffffffff
  46980d:	crc32  r12,QWORD PTR [r8]
  469813:	vmovd  xmm5,r12d
  469818:	mov    r11,QWORD PTR [rsp-0x18]
  46981d:	mov    edx,r10d
  469820:	and    r11,r12
  469823:	vpinsrd xmm6,xmm5,DWORD PTR [r8+0xc],0x1
  46982a:	mov    rsi,QWORD PTR [r8]
  46982d:	and    r11,0xfffffffffffffffc
  469831:	shl    rdx,0x4
  469835:	add    rdx,r9
  469838:	shl    r11,0x4
  46983c:	prefetcht2 BYTE PTR [r13+r11*1+0x0]
  469842:	mov    QWORD PTR [rdx],rsi
  469845:	vmovq  QWORD PTR [rdx+0x8],xmm6
  46984a:	lea    edx,[r10+0x1]
  46984e:	and    edx,r14d
  469851:	add    r8,0x10
  469855:	mov    DWORD PTR [rdi+0xc0],edx
  46985b:	cmp    QWORD PTR [rsp-0x28],r8
  469860:	je     469548 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7c8>
  469866:	mov    eax,DWORD PTR [rdi+0xc4]
  46986c:	mov    r10d,edx
  46986f:	sub    edx,eax
  469871:	and    edx,r14d
  469874:	cmp    r14d,edx
  469877:	jbe    46989d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xb1d>
  469879:	cmp    QWORD PTR [rsp-0x8],0x4
  46987f:	jne    4697ff <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa7f>
  469885:	mov    eax,0xffffffff
  46988a:	crc32  eax,DWORD PTR [r8]
  469890:	mov    r12d,eax
  469893:	vmovq  xmm5,r12
  469898:	jmp    469818 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa98>
  46989d:	mov    r11,QWORD PTR [rdi+0x80]
  4698a4:	mov    QWORD PTR [rsp],r11
  4698a8:	nop    DWORD PTR [rax+rax*1+0x0]
  4698b0:	lea    r15d,[rax+0x18]
  4698b4:	and    r15d,r14d
  4698b7:	shl    r15,0x4
  4698bb:	mov    edx,r11d
  4698be:	and    edx,DWORD PTR [r9+r15*1+0x8]
  4698c3:	mov    rsi,rdx
  4698c6:	mov    edx,eax
  4698c8:	shl    rdx,0x4
  4698cc:	shl    rsi,0x4
  4698d0:	add    rdx,r9
  4698d3:	prefetcht0 BYTE PTR [r13+rsi*1+0x0]
  4698d9:	mov    rsi,QWORD PTR [rdx]
  4698dc:	cmp    rsi,QWORD PTR [rdi+0x90]
  4698e3:	jne    469930 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xbb0>
  4698e5:	kortestb k2,k2
  4698e9:	je     46990f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xb8f>
  4698eb:	mov    r15d,DWORD PTR [rbx]
  4698ee:	mov    edx,DWORD PTR [rdx+0xc]
  4698f1:	mov    rsi,r15
  4698f4:	mov    rcx,QWORD PTR [rsp-0x10]
  4698f9:	shl    r15,0x4
  4698fd:	add    r15,QWORD PTR [rbx+0x8]
  469901:	mov    DWORD PTR [r15],edx
  469904:	mov    QWORD PTR [r15+0x8],rcx
  469908:	lea    r15d,[rsi+0x1]
  46990c:	mov    DWORD PTR [rbx],r15d
  46990f:	inc    eax
  469911:	and    eax,r14d
  469914:	cmp    QWORD PTR [rsp-0x10],0x0
  46991a:	mov    DWORD PTR [rdi+0xc4],eax
  469920:	jne    4698b0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xb30>
  469922:	jmp    469879 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xaf9>
  469927:	nop    WORD PTR [rax+rax*1+0x0]
  469930:	mov    r15d,DWORD PTR [rdx+0x8]
  469934:	mov    ecx,r11d
  469937:	and    ecx,r15d
  46993a:	shl    rcx,0x4
  46993e:	add    rcx,r13
  469941:	vmovdqa64 zmm0,ZMMWORD PTR [rcx]
  469947:	vpbroadcastq zmm1,rsi
  46994d:	vpcmpequq k0{k1},zmm0,zmm1
  469954:	kortestb k0,k0
  469958:	jne    4699d7 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xc57>
  46995a:	vpcmpequq k3{k1},zmm0,zmm2
  469961:	kortestb k3,k3
  469965:	jne    469a1b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xc9b>
  46996b:	cmp    QWORD PTR [rsp-0x8],0x4
  469971:	mov    ecx,r15d
  469974:	je     469a2b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xcab>
  46997a:	cmp    QWORD PTR [rsp-0x8],0x8
  469980:	je     469a4b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xccb>
  469986:	mov    ecx,DWORD PTR [rsp-0x20]
  46998a:	mov    r15,QWORD PTR [rsp]
  46998e:	vmovd  xmm3,ecx
  469992:	vpinsrd xmm4,xmm3,DWORD PTR [rdx+0xc],0x1
  469999:	mov    edx,r10d
  46999c:	and    r15,QWORD PTR [rsp-0x20]
  4699a1:	shl    rdx,0x4
  4699a5:	inc    r10d
  4699a8:	inc    eax
  4699aa:	add    rdx,r9
  4699ad:	shl    r15,0x4
  4699b1:	and    r10d,r14d
  4699b4:	and    eax,r14d
  4699b7:	prefetcht2 BYTE PTR [r13+r15*1+0x0]
  4699bd:	mov    QWORD PTR [rdx],rsi
  4699c0:	vmovq  QWORD PTR [rdx+0x8],xmm4
  4699c5:	mov    DWORD PTR [rdi+0xc0],r10d
  4699cc:	mov    DWORD PTR [rdi+0xc4],eax
  4699d2:	jmp    4698b0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xb30>
  4699d7:	mov    esi,DWORD PTR [rbx]
  4699d9:	mov    r15d,DWORD PTR [rdx+0xc]
  4699dd:	mov    r11,rsi
  4699e0:	shl    rsi,0x4
  4699e4:	add    rsi,QWORD PTR [rbx+0x8]
  4699e8:	mov    DWORD PTR [rsi],r15d
  4699eb:	xor    r15d,r15d
  4699ee:	kmovb  edx,k0
  4699f2:	tzcnt  r15d,edx
  4699f7:	inc    r15d
  4699fa:	movsxd rdx,r15d
  4699fd:	mov    rcx,QWORD PTR [rcx+rdx*8]
  469a01:	inc    eax
  469a03:	inc    r11d
  469a06:	and    eax,r14d
  469a09:	mov    QWORD PTR [rsi+0x8],rcx
  469a0d:	mov    DWORD PTR [rbx],r11d
  469a10:	mov    DWORD PTR [rdi+0xc4],eax
  469a16:	jmp    469879 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xaf9>
  469a1b:	inc    eax
  469a1d:	and    eax,r14d
  469a20:	mov    DWORD PTR [rdi+0xc4],eax
  469a26:	jmp    469879 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xaf9>
  469a2b:	mov    ecx,0xffffffff
  469a30:	crc32  ecx,r15d
  469a36:	mov    r15d,ecx
  469a39:	mov    QWORD PTR [rsp-0x20],r15
  469a3e:	jmp    46998a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xc0a>
  469a43:	xor    r11d,r11d
  469a46:	jmp    46915f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x3df>
  469a4b:	mov    r15d,0xffffffff
  469a51:	crc32  r15,rcx
  469a57:	mov    QWORD PTR [rsp-0x20],r15
  469a5c:	mov    ecx,r15d
  469a5f:	jmp    46998a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xc0a>
  469a64:	mov    r9,rbx
  469a67:	jmp    4696e5 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x965>
  469a6c:	mov    rdx,rbx
  469a6f:	jmp    469625 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8a5>
  469a74:	mov    r9,rbx
  469a77:	jmp    469565 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7e5>
  469a7c:	inc    DWORD PTR [rsp-0x20]
  469a80:	mov    rcx,QWORD PTR [rsp-0x50]
  469a85:	mov    rdx,rbx
  469a88:	mov    r15,r13
  469a8b:	jmp    468fc7 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x247>
  469a90:	inc    DWORD PTR [rsp-0x20]
  469a94:	mov    rcx,QWORD PTR [rsp-0x50]
  469a99:	mov    r9,rbx
  469a9c:	mov    r15,r13
  469a9f:	jmp    468f52 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1d2>
  469aa4:	mov    r11,r10
  469aa7:	inc    DWORD PTR [rsp-0x20]
  469aab:	and    r11,r8
  469aae:	mov    r15,r10
  469ab1:	jmp    469041 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x2c1>
  469ab6:	inc    DWORD PTR [rsp-0x20]
  469aba:	mov    rcx,QWORD PTR [rsp-0x50]
  469abf:	mov    rdx,rbx
  469ac2:	mov    r15,r13
  469ac5:	jmp    468eda <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x15a>
