0000000000469d30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>:
  469d30:	push   r15
  469d32:	mov    r11,rcx
  469d35:	mov    r9,rsi
  469d38:	push   r14
  469d3a:	mov    r14,rdi
  469d3d:	push   r13
  469d3f:	push   r12
  469d41:	push   rbp
  469d42:	push   rbx
  469d43:	sub    rsp,0x58
  469d47:	mov    QWORD PTR [rsp+0x8],rcx
  469d4c:	mov    ecx,DWORD PTR [rdi+0xc0]
  469d52:	mov    QWORD PTR [rsp+0x38],rdx
  469d57:	mov    edx,DWORD PTR [rdi+0xc4]
  469d5d:	mov    ebx,DWORD PTR [rdi+0x78]
  469d60:	mov    QWORD PTR [rsp+0x20],rsi
  469d65:	mov    QWORD PTR [rsp+0x30],rsi
  469d6a:	mov    eax,DWORD PTR [rdi+0x6c]
  469d6d:	mov    esi,ecx
  469d6f:	sub    esi,edx
  469d71:	and    esi,ebx
  469d73:	lea    edi,[rax-0x1]
  469d76:	cmp    esi,edi
  469d78:	jb     46a4e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7b0>
  469d7e:	mov    r8,QWORD PTR [r14+0xa0]
  469d85:	mov    r10,QWORD PTR [r14+0x88]
  469d8c:	mov    ebx,ecx
  469d8e:	shl    rdx,0x4
  469d92:	add    rdx,r8
  469d95:	shl    rax,0x4
  469d99:	mov    rdi,r9
  469d9c:	shl    rbx,0x4
  469da0:	add    rbx,r8
  469da3:	mov    QWORD PTR [rsp+0x18],r8
  469da8:	mov    QWORD PTR [rsp+0x10],rdx
  469dad:	mov    rbp,QWORD PTR [r11+0x8]
  469db1:	lea    r13,[r10-0x1]
  469db5:	mov    r12,rax
  469db8:	call   4743c0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  469dbd:	lea    rdi,[rsp+0x30]
  469dc2:	mov    QWORD PTR [rsp],rax
  469dc6:	mov    QWORD PTR [rsp+0x28],rdi
  469dcb:	call   433340 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  469dd0:	and    rax,0xfffffffffffffffc
  469dd4:	mov    r8,QWORD PTR [rsp]
  469dd8:	shl    rax,0x4
  469ddc:	add    rax,r8
  469ddf:	cmp    r8,rax
  469de2:	mov    QWORD PTR [rsp],rax
  469de6:	mov    r15,QWORD PTR [rip+0x28dfb]        # 492be8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  469ded:	mov    rdx,QWORD PTR [rsp+0x10]
  469df2:	je     46a55a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x82a>
  469df8:	mov    DWORD PTR [rsp+0x10],0x0
  469e00:	mov    rax,r12
  469e03:	not    rax
  469e06:	mov    r9d,0xffffffff
  469e0c:	movabs rdi,0xffffffff0
  469e16:	cs nop WORD PTR [rax+rax*1+0x0]
  469e20:	lea    r11,[rdx+0x180]
  469e27:	and    r11,rax
  469e2a:	mov    ecx,r13d
  469e2d:	and    ecx,DWORD PTR [r11+0x8]
  469e31:	mov    rsi,rcx
  469e34:	shl    rsi,0x4
  469e38:	mov    r10d,DWORD PTR [rdx+0x8]
  469e3c:	prefetcht0 BYTE PTR [r15+rsi*1]
  469e41:	mov    rsi,r13
  469e44:	and    rsi,r10
  469e47:	lea    rcx,[rdx+0x10]
  469e4b:	shl    rsi,0x4
  469e4f:	mov    r11,QWORD PTR [rdx]
  469e52:	and    rcx,rax
  469e55:	add    rsi,r15
  469e58:	mov    r12,QWORD PTR [rsi]
  469e5b:	cmp    r11,r12
  469e5e:	jne    46a440 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x710>
  469e64:	mov    edx,DWORD PTR [rdx+0xc]
  469e67:	add    rbp,0x10
  469e6b:	mov    QWORD PTR [rbp-0x10],rdx
  469e6f:	mov    rsi,QWORD PTR [rsi+0x8]
  469e73:	mov    QWORD PTR [rbp-0x8],rsi
  469e77:	mov    r10d,DWORD PTR [rcx+0x8]
  469e7b:	lea    r11,[rcx+0x180]
  469e82:	and    r11,rax
  469e85:	mov    edx,r13d
  469e88:	mov    rsi,r13
  469e8b:	and    edx,DWORD PTR [r11+0x8]
  469e8f:	and    rsi,r10
  469e92:	mov    r12,rdx
  469e95:	shl    rsi,0x4
  469e99:	lea    rdx,[rcx+0x10]
  469e9d:	mov    r11,QWORD PTR [rcx]
  469ea0:	shl    r12,0x4
  469ea4:	and    rdx,rax
  469ea7:	add    rsi,r15
  469eaa:	prefetcht0 BYTE PTR [r15+r12*1]
  469eaf:	mov    r12,QWORD PTR [rsi]
  469eb2:	cmp    r11,r12
  469eb5:	jne    46a3e0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x6b0>
  469ebb:	mov    r11d,DWORD PTR [rcx+0xc]
  469ebf:	add    rbp,0x10
  469ec3:	mov    QWORD PTR [rbp-0x10],r11
  469ec7:	mov    rsi,QWORD PTR [rsi+0x8]
  469ecb:	mov    QWORD PTR [rbp-0x8],rsi
  469ecf:	lea    r12,[rdx+0x180]
  469ed6:	and    r12,rax
  469ed9:	mov    ecx,r13d
  469edc:	and    ecx,DWORD PTR [r12+0x8]
  469ee1:	mov    r10,rcx
  469ee4:	shl    r10,0x4
  469ee8:	prefetcht0 BYTE PTR [r15+r10*1]
  469eed:	mov    r10d,DWORD PTR [rdx+0x8]
  469ef1:	mov    rsi,r13
  469ef4:	and    rsi,r10
  469ef7:	lea    rcx,[rdx+0x10]
  469efb:	shl    rsi,0x4
  469eff:	mov    r11,QWORD PTR [rdx]
  469f02:	and    rcx,rax
  469f05:	add    rsi,r15
  469f08:	mov    r12,QWORD PTR [rsi]
  469f0b:	cmp    r11,r12
  469f0e:	jne    46a380 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x650>
  469f14:	mov    r11d,DWORD PTR [rdx+0xc]
  469f18:	add    rbp,0x10
  469f1c:	mov    QWORD PTR [rbp-0x10],r11
  469f20:	mov    rsi,QWORD PTR [rsi+0x8]
  469f24:	mov    QWORD PTR [rbp-0x8],rsi
  469f28:	lea    r12,[rcx+0x180]
  469f2f:	and    r12,rax
  469f32:	mov    edx,r13d
  469f35:	and    edx,DWORD PTR [r12+0x8]
  469f3a:	mov    r10,rdx
  469f3d:	shl    r10,0x4
  469f41:	prefetcht0 BYTE PTR [r15+r10*1]
  469f46:	mov    r10d,DWORD PTR [rcx+0x8]
  469f4a:	mov    rsi,r13
  469f4d:	and    rsi,r10
  469f50:	lea    rdx,[rcx+0x10]
  469f54:	shl    rsi,0x4
  469f58:	mov    r11,QWORD PTR [rcx]
  469f5b:	and    rdx,rax
  469f5e:	add    rsi,r15
  469f61:	mov    r12,QWORD PTR [rsi]
  469f64:	cmp    r11,r12
  469f67:	jne    46a328 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5f8>
  469f6d:	mov    r11d,DWORD PTR [rcx+0xc]
  469f71:	add    rbp,0x10
  469f75:	mov    QWORD PTR [rbp-0x10],r11
  469f79:	mov    rsi,QWORD PTR [rsi+0x8]
  469f7d:	mov    QWORD PTR [rbp-0x8],rsi
  469f81:	mov    r12,QWORD PTR [r8]
  469f84:	mov    r10,r9
  469f87:	crc32  r10,r12
  469f8d:	mov    rcx,r13
  469f90:	and    rcx,r10
  469f93:	mov    r11,rbx
  469f96:	shl    rcx,0x4
  469f9a:	and    r11,rax
  469f9d:	and    rcx,rdi
  469fa0:	prefetcht2 BYTE PTR [r15+rcx*1]
  469fa5:	mov    QWORD PTR [r11],r12
  469fa8:	mov    rsi,r9
  469fab:	movd   xmm4,r10d
  469fb0:	mov    r12,QWORD PTR [r8+0x10]
  469fb4:	mov    r10,r13
  469fb7:	crc32  rsi,r12
  469fbd:	and    r10,rsi
  469fc0:	pinsrd xmm4,DWORD PTR [r8+0xc],0x1
  469fc8:	lea    rcx,[rbx+0x10]
  469fcc:	shl    r10,0x4
  469fd0:	and    rcx,rax
  469fd3:	and    r10,rdi
  469fd6:	movq   QWORD PTR [r11+0x8],xmm4
  469fdc:	prefetcht2 BYTE PTR [r15+r10*1]
  469fe1:	mov    QWORD PTR [rcx],r12
  469fe4:	mov    r12,r9
  469fe7:	movd   xmm5,esi
  469feb:	mov    r11,QWORD PTR [r8+0x20]
  469fef:	mov    rsi,r13
  469ff2:	crc32  r12,r11
  469ff8:	and    rsi,r12
  469ffb:	pinsrd xmm5,DWORD PTR [r8+0x1c],0x1
  46a003:	lea    r10,[rbx+0x20]
  46a007:	shl    rsi,0x4
  46a00b:	and    rsi,rdi
  46a00e:	and    r10,rax
  46a011:	movq   QWORD PTR [rcx+0x8],xmm5
  46a016:	prefetcht2 BYTE PTR [r15+rsi*1]
  46a01b:	mov    QWORD PTR [r10],r11
  46a01e:	movd   xmm6,r12d
  46a023:	pinsrd xmm6,DWORD PTR [r8+0x2c],0x1
  46a02b:	mov    r11,QWORD PTR [r8+0x30]
  46a02f:	mov    r12,r9
  46a032:	crc32  r12,r11
  46a038:	mov    rcx,r13
  46a03b:	movq   QWORD PTR [r10+0x8],xmm6
  46a041:	and    rcx,r12
  46a044:	movd   xmm7,r12d
  46a049:	pinsrd xmm7,DWORD PTR [r8+0x3c],0x1
  46a051:	lea    rsi,[rbx+0x30]
  46a055:	shl    rcx,0x4
  46a059:	and    rsi,rax
  46a05c:	and    rcx,rdi
  46a05f:	add    rbx,0x40
  46a063:	add    r8,0x40
  46a067:	prefetcht2 BYTE PTR [r15+rcx*1]
  46a06c:	and    rbx,rax
  46a06f:	mov    QWORD PTR [rsi],r11
  46a072:	movq   QWORD PTR [rsi+0x8],xmm7
  46a077:	cmp    QWORD PTR [rsp],r8
  46a07b:	jne    469e20 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xf0>
  46a081:	mov    ebp,DWORD PTR [rsp+0x10]
  46a085:	mov    rax,QWORD PTR [rsp+0x18]
  46a08a:	mov    QWORD PTR [rsp+0x10],r8
  46a08f:	sub    rbx,rax
  46a092:	sar    rbx,0x4
  46a096:	sub    rdx,rax
  46a099:	sar    rdx,0x4
  46a09d:	movd   xmm8,ebx
  46a0a2:	mov    rbx,QWORD PTR [rsp+0x20]
  46a0a7:	pinsrd xmm8,edx,0x1
  46a0ae:	movq   QWORD PTR [r14+0xc0],xmm8
  46a0b7:	mov    rdi,rbx
  46a0ba:	call   4743c0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  46a0bf:	mov    r8,QWORD PTR [rsp]
  46a0c3:	mov    rdi,QWORD PTR [rsp+0x8]
  46a0c8:	sub    r8,rax
  46a0cb:	sar    r8,0x4
  46a0cf:	sub    r8,rbp
  46a0d2:	mov    DWORD PTR [rdi],r8d
  46a0d5:	mov    rdi,rbx
  46a0d8:	call   4743c0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  46a0dd:	mov    rdi,QWORD PTR [rsp+0x28]
  46a0e2:	mov    r15,rax
  46a0e5:	call   433340 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  46a0ea:	shl    rax,0x4
  46a0ee:	mov    r9,QWORD PTR [rsp+0x10]
  46a0f3:	add    r15,rax
  46a0f6:	cmp    r15,r9
  46a0f9:	je     46a315 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5e5>
  46a0ff:	mov    rbp,r15
  46a102:	sub    rbp,r9
  46a105:	sub    rbp,0x10
  46a109:	shr    rbp,0x4
  46a10d:	inc    rbp
  46a110:	and    ebp,0x7
  46a113:	je     46a234 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x504>
  46a119:	cmp    rbp,0x1
  46a11d:	je     46a206 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4d6>
  46a123:	cmp    rbp,0x2
  46a127:	je     46a1e1 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4b1>
  46a12d:	cmp    rbp,0x3
  46a131:	je     46a1bc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x48c>
  46a137:	cmp    rbp,0x4
  46a13b:	je     46a197 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x467>
  46a13d:	cmp    rbp,0x5
  46a141:	je     46a172 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x442>
  46a143:	cmp    rbp,0x6
  46a147:	jne    46a4b6 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x786>
  46a14d:	mov    rsi,QWORD PTR [rsp+0x8]
  46a152:	mov    rdi,r14
  46a155:	mov    QWORD PTR [rsp],r9
  46a159:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a15e:	mov    rsi,QWORD PTR [rsp]
  46a162:	mov    rdi,r14
  46a165:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a16a:	mov    r9,QWORD PTR [rsp]
  46a16e:	add    r9,0x10
  46a172:	mov    rsi,QWORD PTR [rsp+0x8]
  46a177:	mov    rdi,r14
  46a17a:	mov    QWORD PTR [rsp],r9
  46a17e:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a183:	mov    rsi,QWORD PTR [rsp]
  46a187:	mov    rdi,r14
  46a18a:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a18f:	mov    r9,QWORD PTR [rsp]
  46a193:	add    r9,0x10
  46a197:	mov    rsi,QWORD PTR [rsp+0x8]
  46a19c:	mov    rdi,r14
  46a19f:	mov    QWORD PTR [rsp],r9
  46a1a3:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1a8:	mov    rsi,QWORD PTR [rsp]
  46a1ac:	mov    rdi,r14
  46a1af:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1b4:	mov    r9,QWORD PTR [rsp]
  46a1b8:	add    r9,0x10
  46a1bc:	mov    rsi,QWORD PTR [rsp+0x8]
  46a1c1:	mov    rdi,r14
  46a1c4:	mov    QWORD PTR [rsp],r9
  46a1c8:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1cd:	mov    rsi,QWORD PTR [rsp]
  46a1d1:	mov    rdi,r14
  46a1d4:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1d9:	mov    r9,QWORD PTR [rsp]
  46a1dd:	add    r9,0x10
  46a1e1:	mov    rsi,QWORD PTR [rsp+0x8]
  46a1e6:	mov    rdi,r14
  46a1e9:	mov    QWORD PTR [rsp],r9
  46a1ed:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1f2:	mov    rsi,QWORD PTR [rsp]
  46a1f6:	mov    rdi,r14
  46a1f9:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a1fe:	mov    r9,QWORD PTR [rsp]
  46a202:	add    r9,0x10
  46a206:	mov    rsi,QWORD PTR [rsp+0x8]
  46a20b:	mov    rdi,r14
  46a20e:	mov    QWORD PTR [rsp],r9
  46a212:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a217:	mov    rsi,QWORD PTR [rsp]
  46a21b:	mov    rdi,r14
  46a21e:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a223:	mov    r9,QWORD PTR [rsp]
  46a227:	add    r9,0x10
  46a22b:	cmp    r15,r9
  46a22e:	je     46a315 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5e5>
  46a234:	mov    r12,QWORD PTR [rsp+0x8]
  46a239:	mov    rbx,r9
  46a23c:	mov    rsi,r12
  46a23f:	mov    rdi,r14
  46a242:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a247:	mov    rsi,rbx
  46a24a:	mov    rdi,r14
  46a24d:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a252:	lea    r13,[rbx+0x10]
  46a256:	mov    rsi,r12
  46a259:	mov    rdi,r14
  46a25c:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a261:	mov    rsi,r13
  46a264:	mov    rdi,r14
  46a267:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a26c:	lea    rbp,[rbx+0x20]
  46a270:	mov    rsi,r12
  46a273:	mov    rdi,r14
  46a276:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a27b:	mov    rsi,rbp
  46a27e:	mov    rdi,r14
  46a281:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a286:	lea    r13,[rbx+0x30]
  46a28a:	mov    rsi,r12
  46a28d:	mov    rdi,r14
  46a290:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a295:	mov    rsi,r13
  46a298:	mov    rdi,r14
  46a29b:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2a0:	lea    rbp,[rbx+0x40]
  46a2a4:	mov    rsi,r12
  46a2a7:	mov    rdi,r14
  46a2aa:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2af:	mov    rsi,rbp
  46a2b2:	mov    rdi,r14
  46a2b5:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2ba:	lea    r13,[rbx+0x50]
  46a2be:	mov    rsi,r12
  46a2c1:	mov    rdi,r14
  46a2c4:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2c9:	mov    rsi,r13
  46a2cc:	mov    rdi,r14
  46a2cf:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2d4:	lea    rbp,[rbx+0x60]
  46a2d8:	mov    rsi,r12
  46a2db:	mov    rdi,r14
  46a2de:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2e3:	mov    rsi,rbp
  46a2e6:	mov    rdi,r14
  46a2e9:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2ee:	lea    r13,[rbx+0x70]
  46a2f2:	mov    rsi,r12
  46a2f5:	mov    rdi,r14
  46a2f8:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a2fd:	sub    rbx,0xffffffffffffff80
  46a301:	mov    rsi,r13
  46a304:	mov    rdi,r14
  46a307:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a30c:	cmp    r15,rbx
  46a30f:	jne    46a23c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x50c>
  46a315:	add    rsp,0x58
  46a319:	pop    rbx
  46a31a:	pop    rbp
  46a31b:	pop    r12
  46a31d:	pop    r13
  46a31f:	pop    r14
  46a321:	pop    r15
  46a323:	ret    
  46a324:	nop    DWORD PTR [rax+0x0]
  46a328:	test   r12,r12
  46a32b:	je     46a4ad <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x77d>
  46a331:	add    rsi,0x10
  46a335:	test   sil,0x3f
  46a339:	jne    469f61 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x231>
  46a33f:	mov    r12,r9
  46a342:	crc32  r12,r10
  46a348:	mov    r10,r13
  46a34b:	and    r10,r12
  46a34e:	movd   xmm3,r12d
  46a353:	pinsrd xmm3,DWORD PTR [rcx+0xc],0x1
  46a35a:	shl    r10,0x4
  46a35e:	and    r10,rdi
  46a361:	prefetcht1 BYTE PTR [r15+r10*1]
  46a366:	add    rbx,0x10
  46a36a:	mov    QWORD PTR [rbx-0x10],r11
  46a36e:	movq   QWORD PTR [rbx-0x8],xmm3
  46a373:	mov    rcx,rdx
  46a376:	and    rbx,rax
  46a379:	jmp    469f28 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1f8>
  46a37e:	xchg   ax,ax
  46a380:	test   r12,r12
  46a383:	je     46a4a4 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x774>
  46a389:	add    rsi,0x10
  46a38d:	test   sil,0x3f
  46a391:	jne    469f08 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1d8>
  46a397:	mov    r12,r9
  46a39a:	crc32  r12,r10
  46a3a0:	mov    r10,r13
  46a3a3:	and    r10,r12
  46a3a6:	movd   xmm2,r12d
  46a3ab:	pinsrd xmm2,DWORD PTR [rdx+0xc],0x1
  46a3b2:	shl    r10,0x4
  46a3b6:	and    r10,rdi
  46a3b9:	prefetcht1 BYTE PTR [r15+r10*1]
  46a3be:	add    rbx,0x10
  46a3c2:	mov    QWORD PTR [rbx-0x10],r11
  46a3c6:	movq   QWORD PTR [rbx-0x8],xmm2
  46a3cb:	mov    rdx,rcx
  46a3ce:	and    rbx,rax
  46a3d1:	jmp    469ecf <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x19f>
  46a3d6:	cs nop WORD PTR [rax+rax*1+0x0]
  46a3e0:	test   r12,r12
  46a3e3:	je     46a49b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x76b>
  46a3e9:	add    rsi,0x10
  46a3ed:	test   sil,0x3f
  46a3f1:	jne    469eaf <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x17f>
  46a3f7:	mov    r12,r9
  46a3fa:	crc32  r12,r10
  46a400:	mov    r10,r13
  46a403:	and    r10,r12
  46a406:	movd   xmm1,r12d
  46a40b:	pinsrd xmm1,DWORD PTR [rcx+0xc],0x1
  46a412:	shl    r10,0x4
  46a416:	and    r10,rdi
  46a419:	prefetcht1 BYTE PTR [r15+r10*1]
  46a41e:	add    rbx,0x10
  46a422:	mov    QWORD PTR [rbx-0x10],r11
  46a426:	movq   QWORD PTR [rbx-0x8],xmm1
  46a42b:	mov    rcx,rdx
  46a42e:	and    rbx,rax
  46a431:	jmp    469e77 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x147>
  46a436:	cs nop WORD PTR [rax+rax*1+0x0]
  46a440:	test   r12,r12
  46a443:	je     46a492 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x762>
  46a445:	add    rsi,0x10
  46a449:	test   sil,0x3f
  46a44d:	jne    469e58 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x128>
  46a453:	mov    r12,r9
  46a456:	crc32  r12,r10
  46a45c:	mov    r10,r13
  46a45f:	and    r10,r12
  46a462:	movd   xmm0,r12d
  46a467:	pinsrd xmm0,DWORD PTR [rdx+0xc],0x1
  46a46e:	shl    r10,0x4
  46a472:	and    r10,rdi
  46a475:	prefetcht1 BYTE PTR [r15+r10*1]
  46a47a:	add    rbx,0x10
  46a47e:	mov    QWORD PTR [rbx-0x10],r11
  46a482:	movq   QWORD PTR [rbx-0x8],xmm0
  46a487:	mov    rdx,rcx
  46a48a:	and    rbx,rax
  46a48d:	jmp    469e20 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xf0>
  46a492:	inc    DWORD PTR [rsp+0x10]
  46a496:	jmp    469e77 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x147>
  46a49b:	inc    DWORD PTR [rsp+0x10]
  46a49f:	jmp    469ecf <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x19f>
  46a4a4:	inc    DWORD PTR [rsp+0x10]
  46a4a8:	jmp    469f28 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1f8>
  46a4ad:	inc    DWORD PTR [rsp+0x10]
  46a4b1:	jmp    469f81 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x251>
  46a4b6:	mov    rsi,QWORD PTR [rsp+0x8]
  46a4bb:	mov    rdi,r14
  46a4be:	mov    QWORD PTR [rsp],r9
  46a4c2:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a4c7:	mov    rsi,QWORD PTR [rsp]
  46a4cb:	mov    rdi,r14
  46a4ce:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a4d3:	mov    r9,QWORD PTR [rsp]
  46a4d7:	add    r9,0x10
  46a4db:	jmp    46a14d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x41d>
  46a4e0:	lea    rbp,[rsp+0x30]
  46a4e5:	mov    rdi,rbp
  46a4e8:	call   433330 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE5beginEv>
  46a4ed:	mov    rdi,rbp
  46a4f0:	mov    QWORD PTR [rsp+0x40],rax
  46a4f5:	call   433350 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE3endEv>
  46a4fa:	mov    QWORD PTR [rsp+0x48],rax
  46a4ff:	lea    r12,[rsp+0x40]
  46a504:	lea    r13,[rsp+0x48]
  46a509:	jmp    46a51e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7ee>
  46a50b:	mov    rdi,r14
  46a50e:	mov    rsi,r15
  46a511:	call   469c90 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a516:	mov    rdi,r12
  46a519:	call   4743b0 <_ZN9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEppEv.isra.0>
  46a51e:	mov    rsi,r13
  46a521:	mov    rdi,r12
  46a524:	call   433360 <_ZN9__gnu_cxxeqIPN11kmercounter12FindArgumentES3_St4spanIS2_Lm18446744073709551615EEEEbRKNS_17__normal_iteratorIT_T1_EERKNS6_IT0_S8_EE>
  46a529:	test   al,al
  46a52b:	jne    46a315 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5e5>
  46a531:	mov    rdi,QWORD PTR [rsp+0x40]
  46a536:	call   4743a0 <_ZNK9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEdeEv.isra.0>
  46a53b:	mov    rdi,r14
  46a53e:	mov    r15,rax
  46a541:	call   433370 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE17get_find_queue_szEv>
  46a546:	cmp    rax,rbx
  46a549:	jb     46a50b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7db>
  46a54b:	mov    rsi,QWORD PTR [rsp+0x8]
  46a550:	mov    rdi,r14
  46a553:	call   469b70 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46a558:	jmp    46a50b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7db>
  46a55a:	xor    ebp,ebp
  46a55c:	jmp    46a085 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x355>
