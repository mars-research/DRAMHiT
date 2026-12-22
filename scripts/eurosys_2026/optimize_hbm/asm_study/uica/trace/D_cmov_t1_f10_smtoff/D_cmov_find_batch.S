0000000000469200 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>:
  469200:	push   r15
  469202:	mov    r8,rcx
  469205:	mov    r11,rsi
  469208:	push   r14
  46920a:	mov    r14,rdi
  46920d:	push   r13
  46920f:	push   r12
  469211:	push   rbp
  469212:	push   rbx
  469213:	sub    rsp,0x78
  469217:	mov    QWORD PTR [rsp+0x58],rdx
  46921c:	mov    edx,DWORD PTR [rdi+0xc0]
  469222:	mov    QWORD PTR [rsp+0x28],rcx
  469227:	mov    ecx,DWORD PTR [rdi+0xc4]
  46922d:	mov    ebx,DWORD PTR [rdi+0x78]
  469230:	mov    QWORD PTR [rsp+0x30],rsi
  469235:	mov    QWORD PTR [rsp+0x50],rsi
  46923a:	mov    eax,DWORD PTR [rdi+0x6c]
  46923d:	mov    esi,edx
  46923f:	sub    esi,ecx
  469241:	mov    QWORD PTR [rsp+0x20],rdi
  469246:	and    esi,ebx
  469248:	lea    edi,[rax-0x1]
  46924b:	cmp    esi,edi
  46924d:	jb     469ba3 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9a3>
  469253:	mov    r10,QWORD PTR [r14+0xa0]
  46925a:	shl    rdx,0x4
  46925e:	mov    r9,r14
  469261:	shl    rcx,0x4
  469265:	add    rdx,r10
  469268:	mov    rdi,r11
  46926b:	shl    rax,0x4
  46926f:	mov    QWORD PTR [rsp+0x38],r10
  469274:	mov    QWORD PTR [rsp],rdx
  469278:	mov    r14,QWORD PTR [r8+0x8]
  46927c:	mov    r15,QWORD PTR [r9+0x80]
  469283:	lea    r12,[r10+rcx*1]
  469287:	mov    r13,rax
  46928a:	call   475450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  46928f:	lea    rdi,[rsp+0x50]
  469294:	mov    rbx,rax
  469297:	mov    QWORD PTR [rsp+0x48],rdi
  46929c:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  4692a1:	and    rax,0xfffffffffffffffc
  4692a5:	shl    rax,0x4
  4692a9:	add    rax,rbx
  4692ac:	mov    QWORD PTR [rsp+0x18],rax
  4692b1:	mov    rbp,QWORD PTR [rip+0x2b938]        # 494bf0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  4692b8:	cmp    rbx,rax
  4692bb:	je     469c25 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa25>
  4692c1:	mov    rax,r13
  4692c4:	mov    DWORD PTR [rsp+0x44],0x0
  4692cc:	not    rax
  4692cf:	jmp    469633 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x433>
  4692d4:	nop    DWORD PTR [rax+0x0]
  4692d8:	movd   xmm1,DWORD PTR [r12+0xc]
  4692df:	add    r14,0x10
  4692e3:	pinsrq xmm1,rcx,0x1
  4692ea:	movups XMMWORD PTR [r14-0x10],xmm1
  4692ef:	lea    r12,[rsi+0x180]
  4692f6:	and    r12,rax
  4692f9:	mov    edx,r15d
  4692fc:	and    edx,DWORD PTR [r12+0x8]
  469301:	mov    r13d,DWORD PTR [rsi+0x8]
  469305:	mov    rdi,rdx
  469308:	mov    rdx,r15
  46930b:	and    rdx,r13
  46930e:	shl    rdx,0x4
  469312:	add    rdx,rbp
  469315:	mov    r8,QWORD PTR [rsi]
  469318:	mov    rcx,QWORD PTR [rdx+0x30]
  46931c:	mov    r11,QWORD PTR [rdx]
  46931f:	shl    rdi,0x4
  469323:	mov    r10,QWORD PTR [rdx+0x10]
  469327:	prefetcht0 BYTE PTR [rbp+rdi*1+0x0]
  46932c:	lea    rdi,[rsi+0x10]
  469330:	mov    r9,QWORD PTR [rdx+0x20]
  469334:	lea    r12,[rdx+0x28]
  469338:	mov    QWORD PTR [rsp+0x8],rcx
  46933d:	and    rdi,rax
  469340:	lea    rcx,[rdx+0x38]
  469344:	cmp    r9,r8
  469347:	cmove  rcx,r12
  46934b:	lea    r12,[rdx+0x18]
  46934f:	add    rdx,0x8
  469353:	cmp    r10,r8
  469356:	cmove  rcx,r12
  46935a:	cmp    r11,r8
  46935d:	cmove  rcx,rdx
  469361:	cmp    r8,r11
  469364:	sete   r12b
  469368:	cmp    r8,r10
  46936b:	sete   dl
  46936e:	or     edx,r12d
  469371:	cmp    r8,r9
  469374:	sete   r12b
  469378:	or     r12b,dl
  46937b:	mov    rcx,QWORD PTR [rcx]
  46937e:	jne    46938b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x18b>
  469380:	cmp    r8,QWORD PTR [rsp+0x8]
  469385:	jne    469868 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x668>
  46938b:	movd   xmm3,DWORD PTR [rsi+0xc]
  469390:	add    r14,0x10
  469394:	pinsrq xmm3,rcx,0x1
  46939b:	movups XMMWORD PTR [r14-0x10],xmm3
  4693a0:	mov    r13d,DWORD PTR [rdi+0x8]
  4693a4:	lea    r8,[rdi+0x180]
  4693ab:	mov    rcx,r15
  4693ae:	and    r8,rax
  4693b1:	and    rcx,r13
  4693b4:	mov    edx,r15d
  4693b7:	and    edx,DWORD PTR [r8+0x8]
  4693bb:	shl    rcx,0x4
  4693bf:	add    rcx,rbp
  4693c2:	mov    r10,rdx
  4693c5:	mov    r8,QWORD PTR [rdi]
  4693c8:	mov    r12,QWORD PTR [rcx+0x30]
  4693cc:	mov    r11,QWORD PTR [rcx]
  4693cf:	shl    r10,0x4
  4693d3:	prefetcht0 BYTE PTR [rbp+r10*1+0x0]
  4693d9:	lea    rdx,[rdi+0x10]
  4693dd:	mov    r10,QWORD PTR [rcx+0x10]
  4693e1:	mov    r9,QWORD PTR [rcx+0x20]
  4693e5:	lea    rsi,[rcx+0x38]
  4693e9:	mov    QWORD PTR [rsp+0x8],r12
  4693ee:	and    rdx,rax
  4693f1:	lea    r12,[rcx+0x28]
  4693f5:	cmp    r9,r8
  4693f8:	cmove  rsi,r12
  4693fc:	lea    r12,[rcx+0x18]
  469400:	add    rcx,0x8
  469404:	cmp    r10,r8
  469407:	cmove  rsi,r12
  46940b:	cmp    r11,r8
  46940e:	cmove  rsi,rcx
  469412:	cmp    r8,r11
  469415:	sete   r12b
  469419:	cmp    r8,r10
  46941c:	sete   cl
  46941f:	or     ecx,r12d
  469422:	cmp    r8,r9
  469425:	sete   r12b
  469429:	or     r12b,cl
  46942c:	mov    rsi,QWORD PTR [rsi]
  46942f:	jne    46943c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x23c>
  469431:	cmp    r8,QWORD PTR [rsp+0x8]
  469436:	jne    469760 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x560>
  46943c:	movd   xmm5,DWORD PTR [rdi+0xc]
  469441:	add    r14,0x10
  469445:	pinsrq xmm5,rsi,0x1
  46944c:	movups XMMWORD PTR [r14-0x10],xmm5
  469451:	lea    r8,[rdx+0x180]
  469458:	and    r8,rax
  46945b:	mov    ecx,r15d
  46945e:	and    ecx,DWORD PTR [r8+0x8]
  469462:	mov    r13d,DWORD PTR [rdx+0x8]
  469466:	mov    r10,rcx
  469469:	mov    rcx,r15
  46946c:	and    rcx,r13
  46946f:	shl    rcx,0x4
  469473:	add    rcx,rbp
  469476:	mov    r11,QWORD PTR [rcx+0x30]
  46947a:	shl    r10,0x4
  46947e:	mov    rdi,QWORD PTR [rdx]
  469481:	mov    r9,QWORD PTR [rcx+0x10]
  469485:	mov    r8,QWORD PTR [rcx+0x20]
  469489:	prefetcht0 BYTE PTR [rbp+r10*1+0x0]
  46948f:	lea    rsi,[rcx+0x38]
  469493:	mov    r10,QWORD PTR [rcx]
  469496:	mov    QWORD PTR [rsp+0x10],r11
  46949b:	lea    r11,[rcx+0x28]
  46949f:	cmp    r8,rdi
  4694a2:	cmove  rsi,r11
  4694a6:	lea    r11,[rcx+0x18]
  4694aa:	add    rcx,0x8
  4694ae:	cmp    r9,rdi
  4694b1:	cmove  rsi,r11
  4694b5:	cmp    r10,rdi
  4694b8:	cmove  rsi,rcx
  4694bc:	mov    rcx,QWORD PTR [rsi]
  4694bf:	mov    rsi,QWORD PTR [rsp]
  4694c3:	lea    r12,[rdx+0x10]
  4694c7:	lea    rsi,[rsi+0x10]
  4694cb:	and    r12,rax
  4694ce:	and    rsi,rax
  4694d1:	cmp    rdi,r10
  4694d4:	sete   r11b
  4694d8:	cmp    rdi,r9
  4694db:	mov    QWORD PTR [rsp+0x8],rcx
  4694e0:	sete   cl
  4694e3:	or     ecx,r11d
  4694e6:	cmp    rdi,r8
  4694e9:	sete   r11b
  4694ed:	or     r11b,cl
  4694f0:	jne    4694fd <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x2fd>
  4694f2:	cmp    rdi,QWORD PTR [rsp+0x10]
  4694f7:	jne    4697e8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5e8>
  4694fd:	movd   xmm7,DWORD PTR [rdx+0xc]
  469502:	add    r14,0x10
  469506:	pinsrq xmm7,QWORD PTR [rsp+0x8],0x1
  46950f:	movups XMMWORD PTR [r14-0x10],xmm7
  469514:	mov    rdi,QWORD PTR [rbx]
  469517:	mov    r11d,0xffffffff
  46951d:	mov    r10,QWORD PTR [rsp]
  469521:	crc32  r11,rdi
  469527:	mov    r8,r15
  46952a:	and    r8,r11
  46952d:	movabs r9,0xffffffff0
  469537:	mov    r13,r10
  46953a:	shl    r8,0x4
  46953e:	and    r8,r9
  469541:	and    r13,rax
  469544:	prefetcht2 BYTE PTR [rbp+r8*1+0x0]
  46954a:	mov    QWORD PTR [r13+0x0],rdi
  46954e:	mov    ecx,0xffffffff
  469553:	mov    rdx,r15
  469556:	mov    rdi,QWORD PTR [rbx+0x10]
  46955a:	movd   xmm8,r11d
  46955f:	crc32  rcx,rdi
  469565:	and    rdx,rcx
  469568:	pinsrd xmm8,DWORD PTR [rbx+0xc],0x1
  469570:	shl    rdx,0x4
  469574:	and    rdx,r9
  469577:	movq   QWORD PTR [r13+0x8],xmm8
  46957d:	prefetcht2 BYTE PTR [rbp+rdx*1+0x0]
  469582:	movd   xmm9,ecx
  469587:	mov    QWORD PTR [rsi],rdi
  46958a:	pinsrd xmm9,DWORD PTR [rbx+0x1c],0x1
  469592:	mov    r11d,0xffffffff
  469598:	movq   QWORD PTR [rsi+0x8],xmm9
  46959e:	mov    rsi,QWORD PTR [rbx+0x20]
  4695a2:	mov    r8,r15
  4695a5:	crc32  r11,rsi
  4695ab:	and    r8,r11
  4695ae:	shl    r8,0x4
  4695b2:	mov    r13,r9
  4695b5:	and    r8,r9
  4695b8:	lea    r9,[r10+0x20]
  4695bc:	and    r9,rax
  4695bf:	prefetcht2 BYTE PTR [rbp+r8*1+0x0]
  4695c5:	mov    QWORD PTR [r9],rsi
  4695c8:	movd   xmm10,r11d
  4695cd:	pinsrd xmm10,DWORD PTR [rbx+0x2c],0x1
  4695d5:	mov    rdi,QWORD PTR [rbx+0x30]
  4695d9:	mov    ecx,0xffffffff
  4695de:	crc32  rcx,rdi
  4695e4:	mov    rdx,r15
  4695e7:	movq   QWORD PTR [r9+0x8],xmm10
  4695ed:	and    rdx,rcx
  4695f0:	movd   xmm11,ecx
  4695f5:	pinsrd xmm11,DWORD PTR [rbx+0x3c],0x1
  4695fd:	lea    rsi,[r10+0x30]
  469601:	shl    rdx,0x4
  469605:	lea    r10,[r10+0x40]
  469609:	and    rsi,rax
  46960c:	and    rdx,r13
  46960f:	and    r10,rax
  469612:	add    rbx,0x40
  469616:	prefetcht2 BYTE PTR [rbp+rdx*1+0x0]
  46961b:	mov    QWORD PTR [rsi],rdi
  46961e:	mov    QWORD PTR [rsp],r10
  469622:	movq   QWORD PTR [rsi+0x8],xmm11
  469628:	cmp    QWORD PTR [rsp+0x18],rbx
  46962d:	je     4698f0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x6f0>
  469633:	lea    r8,[r12+0x180]
  46963b:	and    r8,rax
  46963e:	mov    edx,r15d
  469641:	and    edx,DWORD PTR [r8+0x8]
  469645:	mov    r11d,DWORD PTR [r12+0x8]
  46964a:	mov    rcx,rdx
  46964d:	mov    rdx,r15
  469650:	and    rdx,r11
  469653:	shl    rdx,0x4
  469657:	add    rdx,rbp
  46965a:	mov    rdi,QWORD PTR [r12]
  46965e:	mov    r13,QWORD PTR [rdx+0x30]
  469662:	mov    r10,QWORD PTR [rdx]
  469665:	mov    r9,QWORD PTR [rdx+0x10]
  469669:	shl    rcx,0x4
  46966d:	lea    rsi,[r12+0x10]
  469672:	mov    r8,QWORD PTR [rdx+0x20]
  469676:	prefetcht0 BYTE PTR [rbp+rcx*1+0x0]
  46967b:	and    rsi,rax
  46967e:	lea    rcx,[rdx+0x38]
  469682:	mov    QWORD PTR [rsp+0x8],r13
  469687:	lea    r13,[rdx+0x28]
  46968b:	cmp    r8,rdi
  46968e:	cmove  rcx,r13
  469692:	lea    r13,[rdx+0x18]
  469696:	add    rdx,0x8
  46969a:	cmp    r9,rdi
  46969d:	cmove  rcx,r13
  4696a1:	cmp    r10,rdi
  4696a4:	cmove  rcx,rdx
  4696a8:	cmp    rdi,r10
  4696ab:	sete   r13b
  4696af:	cmp    rdi,r9
  4696b2:	sete   dl
  4696b5:	or     edx,r13d
  4696b8:	cmp    rdi,r8
  4696bb:	sete   r13b
  4696bf:	or     r13b,dl
  4696c2:	mov    rcx,QWORD PTR [rcx]
  4696c5:	jne    4692d8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd8>
  4696cb:	cmp    rdi,QWORD PTR [rsp+0x8]
  4696d0:	je     4692d8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd8>
  4696d6:	test   r10,r10
  4696d9:	sete   r10b
  4696dd:	test   r9,r9
  4696e0:	sete   r9b
  4696e4:	or     r10d,r9d
  4696e7:	test   r8,r8
  4696ea:	sete   r8b
  4696ee:	or     r10b,r8b
  4696f1:	jne    469c31 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa31>
  4696f7:	cmp    QWORD PTR [rsp+0x8],0x0
  4696fd:	je     469c31 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa31>
  469703:	mov    ecx,0xffffffff
  469708:	mov    r13,QWORD PTR [rsp]
  46970c:	crc32  rcx,r11
  469712:	mov    rdx,r15
  469715:	and    rdx,rcx
  469718:	movd   xmm0,ecx
  46971c:	pinsrd xmm0,DWORD PTR [r12+0xc],0x1
  469725:	lea    r10,[r13+0x10]
  469729:	shl    rdx,0x4
  46972d:	movabs r11,0xffffffff0
  469737:	and    rdx,r11
  46973a:	and    r10,rax
  46973d:	prefetcht2 BYTE PTR [rbp+rdx*1+0x0]
  469742:	mov    r12,rsi
  469745:	mov    QWORD PTR [r13+0x0],rdi
  469749:	mov    QWORD PTR [rsp],r10
  46974d:	movq   QWORD PTR [r13+0x8],xmm0
  469753:	jmp    469633 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x433>
  469758:	nop    DWORD PTR [rax+rax*1+0x0]
  469760:	test   r11,r11
  469763:	sete   r11b
  469767:	test   r10,r10
  46976a:	sete   r10b
  46976e:	or     r11d,r10d
  469771:	test   r9,r9
  469774:	sete   r9b
  469778:	or     r11b,r9b
  46977b:	jne    469c4c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa4c>
  469781:	cmp    QWORD PTR [rsp+0x8],0x0
  469787:	je     469c4c <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa4c>
  46978d:	mov    esi,0xffffffff
  469792:	mov    r12,QWORD PTR [rsp]
  469796:	crc32  rsi,r13
  46979c:	mov    r13,r15
  46979f:	and    r13,rsi
  4697a2:	movd   xmm4,esi
  4697a6:	pinsrd xmm4,DWORD PTR [rdi+0xc],0x1
  4697ad:	lea    r11,[r12+0x10]
  4697b2:	shl    r13,0x4
  4697b6:	movabs rcx,0xffffffff0
  4697c0:	and    r13,rcx
  4697c3:	and    r11,rax
  4697c6:	prefetcht2 BYTE PTR [rbp+r13*1+0x0]
  4697cc:	mov    rdi,rdx
  4697cf:	mov    QWORD PTR [r12],r8
  4697d3:	mov    QWORD PTR [rsp],r11
  4697d7:	movq   QWORD PTR [r12+0x8],xmm4
  4697de:	jmp    4693a0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1a0>
  4697e3:	nop    DWORD PTR [rax+rax*1+0x0]
  4697e8:	test   r10,r10
  4697eb:	sete   r10b
  4697ef:	test   r9,r9
  4697f2:	sete   r9b
  4697f6:	or     r10d,r9d
  4697f9:	test   r8,r8
  4697fc:	sete   r8b
  469800:	or     r10b,r8b
  469803:	jne    469c43 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa43>
  469809:	cmp    QWORD PTR [rsp+0x10],0x0
  46980f:	je     469c43 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa43>
  469815:	mov    r10d,0xffffffff
  46981b:	crc32  r10,r13
  469821:	mov    r13,r15
  469824:	and    r13,r10
  469827:	movd   xmm6,r10d
  46982c:	pinsrd xmm6,DWORD PTR [rdx+0xc],0x1
  469833:	shl    r13,0x4
  469837:	mov    rdx,QWORD PTR [rsp]
  46983b:	movabs rcx,0xffffffff0
  469845:	and    r13,rcx
  469848:	prefetcht2 BYTE PTR [rbp+r13*1+0x0]
  46984e:	mov    QWORD PTR [rdx],rdi
  469851:	movq   QWORD PTR [rdx+0x8],xmm6
  469856:	mov    QWORD PTR [rsp],rsi
  46985a:	mov    rdx,r12
  46985d:	jmp    469451 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x251>
  469862:	nop    WORD PTR [rax+rax*1+0x0]
  469868:	test   r11,r11
  46986b:	sete   r11b
  46986f:	test   r10,r10
  469872:	sete   r10b
  469876:	or     r11d,r10d
  469879:	test   r9,r9
  46987c:	sete   r9b
  469880:	or     r11b,r9b
  469883:	jne    469c3a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa3a>
  469889:	cmp    QWORD PTR [rsp+0x8],0x0
  46988f:	je     469c3a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xa3a>
  469895:	mov    ecx,0xffffffff
  46989a:	mov    r12,QWORD PTR [rsp]
  46989e:	crc32  rcx,r13
  4698a4:	mov    r13,r15
  4698a7:	and    r13,rcx
  4698aa:	movd   xmm2,ecx
  4698ae:	pinsrd xmm2,DWORD PTR [rsi+0xc],0x1
  4698b5:	lea    r11,[r12+0x10]
  4698ba:	shl    r13,0x4
  4698be:	movabs rdx,0xffffffff0
  4698c8:	and    r13,rdx
  4698cb:	and    r11,rax
  4698ce:	prefetcht2 BYTE PTR [rbp+r13*1+0x0]
  4698d4:	mov    rsi,rdi
  4698d7:	mov    QWORD PTR [r12],r8
  4698db:	mov    QWORD PTR [rsp],r11
  4698df:	movq   QWORD PTR [r12+0x8],xmm2
  4698e6:	jmp    4692ef <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xef>
  4698eb:	nop    DWORD PTR [rax+rax*1+0x0]
  4698f0:	mov    r13d,DWORD PTR [rsp+0x44]
  4698f5:	mov    r11,r10
  4698f8:	mov    r14,QWORD PTR [rsp+0x38]
  4698fd:	mov    rbp,QWORD PTR [rsp+0x20]
  469902:	sub    r11,r14
  469905:	sar    r11,0x4
  469909:	sub    r12,r14
  46990c:	movd   xmm12,r11d
  469911:	mov    r15,QWORD PTR [rsp+0x30]
  469916:	sar    r12,0x4
  46991a:	pinsrd xmm12,r12d,0x1
  469921:	movq   QWORD PTR [rbp+0xc0],xmm12
  46992a:	mov    rdi,r15
  46992d:	call   475450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  469932:	mov    r12,rax
  469935:	mov    rax,QWORD PTR [rsp+0x18]
  46993a:	mov    r11,QWORD PTR [rsp+0x28]
  46993f:	sub    rax,r12
  469942:	sar    rax,0x4
  469946:	sub    rax,r13
  469949:	mov    DWORD PTR [r11],eax
  46994c:	mov    rdi,r15
  46994f:	call   475450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  469954:	mov    rdi,QWORD PTR [rsp+0x48]
  469959:	mov    rbp,rax
  46995c:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  469961:	shl    rax,0x4
  469965:	add    rbp,rax
  469968:	cmp    rbp,rbx
  46996b:	je     469b6e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x96e>
  469971:	mov    r8,rbp
  469974:	sub    r8,rbx
  469977:	sub    r8,0x10
  46997b:	shr    r8,0x4
  46997f:	inc    r8
  469982:	and    r8d,0x7
  469986:	je     469a8b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x88b>
  46998c:	cmp    r8,0x1
  469990:	je     469a61 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x861>
  469996:	cmp    r8,0x2
  46999a:	je     469a40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x840>
  4699a0:	cmp    r8,0x3
  4699a4:	je     469a1f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x81f>
  4699a6:	cmp    r8,0x4
  4699aa:	je     4699fe <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7fe>
  4699ac:	cmp    r8,0x5
  4699b0:	je     4699dd <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7dd>
  4699b2:	cmp    r8,0x6
  4699b6:	jne    469b7d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x97d>
  4699bc:	mov    r14,QWORD PTR [rsp+0x20]
  4699c1:	mov    rsi,QWORD PTR [rsp+0x28]
  4699c6:	mov    rdi,r14
  4699c9:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699ce:	mov    rsi,rbx
  4699d1:	mov    rdi,r14
  4699d4:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699d9:	add    rbx,0x10
  4699dd:	mov    r15,QWORD PTR [rsp+0x20]
  4699e2:	mov    rsi,QWORD PTR [rsp+0x28]
  4699e7:	mov    rdi,r15
  4699ea:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699ef:	mov    rsi,rbx
  4699f2:	mov    rdi,r15
  4699f5:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699fa:	add    rbx,0x10
  4699fe:	mov    r12,QWORD PTR [rsp+0x20]
  469a03:	mov    rsi,QWORD PTR [rsp+0x28]
  469a08:	mov    rdi,r12
  469a0b:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a10:	mov    rsi,rbx
  469a13:	mov    rdi,r12
  469a16:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a1b:	add    rbx,0x10
  469a1f:	mov    r13,QWORD PTR [rsp+0x20]
  469a24:	mov    rsi,QWORD PTR [rsp+0x28]
  469a29:	mov    rdi,r13
  469a2c:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a31:	mov    rsi,rbx
  469a34:	mov    rdi,r13
  469a37:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a3c:	add    rbx,0x10
  469a40:	mov    r14,QWORD PTR [rsp+0x20]
  469a45:	mov    rsi,QWORD PTR [rsp+0x28]
  469a4a:	mov    rdi,r14
  469a4d:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a52:	mov    rsi,rbx
  469a55:	mov    rdi,r14
  469a58:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a5d:	add    rbx,0x10
  469a61:	mov    r15,QWORD PTR [rsp+0x20]
  469a66:	mov    rsi,QWORD PTR [rsp+0x28]
  469a6b:	mov    rdi,r15
  469a6e:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a73:	mov    rsi,rbx
  469a76:	mov    rdi,r15
  469a79:	add    rbx,0x10
  469a7d:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a82:	cmp    rbp,rbx
  469a85:	je     469b6e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x96e>
  469a8b:	mov    r12,QWORD PTR [rsp+0x20]
  469a90:	mov    r13,QWORD PTR [rsp+0x28]
  469a95:	mov    rsi,r13
  469a98:	mov    rdi,r12
  469a9b:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aa0:	mov    rsi,rbx
  469aa3:	mov    rdi,r12
  469aa6:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aab:	lea    r14,[rbx+0x10]
  469aaf:	mov    rsi,r13
  469ab2:	mov    rdi,r12
  469ab5:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aba:	mov    rsi,r14
  469abd:	mov    rdi,r12
  469ac0:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ac5:	lea    r15,[rbx+0x20]
  469ac9:	mov    rsi,r13
  469acc:	mov    rdi,r12
  469acf:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ad4:	mov    rsi,r15
  469ad7:	mov    rdi,r12
  469ada:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469adf:	lea    r14,[rbx+0x30]
  469ae3:	mov    rsi,r13
  469ae6:	mov    rdi,r12
  469ae9:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aee:	mov    rsi,r14
  469af1:	mov    rdi,r12
  469af4:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469af9:	lea    r15,[rbx+0x40]
  469afd:	mov    rsi,r13
  469b00:	mov    rdi,r12
  469b03:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b08:	mov    rsi,r15
  469b0b:	mov    rdi,r12
  469b0e:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b13:	lea    r14,[rbx+0x50]
  469b17:	mov    rsi,r13
  469b1a:	mov    rdi,r12
  469b1d:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b22:	mov    rsi,r14
  469b25:	mov    rdi,r12
  469b28:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b2d:	lea    r15,[rbx+0x60]
  469b31:	mov    rsi,r13
  469b34:	mov    rdi,r12
  469b37:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b3c:	mov    rsi,r15
  469b3f:	mov    rdi,r12
  469b42:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b47:	lea    r14,[rbx+0x70]
  469b4b:	mov    rsi,r13
  469b4e:	mov    rdi,r12
  469b51:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b56:	sub    rbx,0xffffffffffffff80
  469b5a:	mov    rsi,r14
  469b5d:	mov    rdi,r12
  469b60:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b65:	cmp    rbp,rbx
  469b68:	jne    469a95 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x895>
  469b6e:	add    rsp,0x78
  469b72:	pop    rbx
  469b73:	pop    rbp
  469b74:	pop    r12
  469b76:	pop    r13
  469b78:	pop    r14
  469b7a:	pop    r15
  469b7c:	ret    
  469b7d:	mov    r13,QWORD PTR [rsp+0x20]
  469b82:	mov    rsi,QWORD PTR [rsp+0x28]
  469b87:	mov    rdi,r13
  469b8a:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b8f:	mov    rsi,rbx
  469b92:	mov    rdi,r13
  469b95:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b9a:	add    rbx,0x10
  469b9e:	jmp    4699bc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7bc>
  469ba3:	lea    rbp,[rsp+0x50]
  469ba8:	mov    rdi,rbp
  469bab:	mov    r15,r8
  469bae:	call   433450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE5beginEv>
  469bb3:	mov    rdi,rbp
  469bb6:	mov    QWORD PTR [rsp+0x60],rax
  469bbb:	call   433470 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE3endEv>
  469bc0:	mov    QWORD PTR [rsp+0x68],rax
  469bc5:	lea    r12,[rsp+0x60]
  469bca:	lea    r13,[rsp+0x68]
  469bcf:	jmp    469beb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9eb>
  469bd1:	nop    DWORD PTR [rax+0x0]
  469bd8:	mov    rdi,r14
  469bdb:	mov    rsi,rbp
  469bde:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469be3:	mov    rdi,r12
  469be6:	call   475440 <_ZN9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEppEv.isra.0>
  469beb:	mov    rsi,r13
  469bee:	mov    rdi,r12
  469bf1:	call   433480 <_ZN9__gnu_cxxeqIPN11kmercounter12FindArgumentES3_St4spanIS2_Lm18446744073709551615EEEEbRKNS_17__normal_iteratorIT_T1_EERKNS6_IT0_S8_EE>
  469bf6:	test   al,al
  469bf8:	jne    469b6e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x96e>
  469bfe:	mov    rdi,QWORD PTR [rsp+0x60]
  469c03:	call   475430 <_ZNK9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEdeEv.isra.0>
  469c08:	mov    rdi,r14
  469c0b:	mov    rbp,rax
  469c0e:	call   433490 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE17get_find_queue_szEv>
  469c13:	cmp    rax,rbx
  469c16:	jb     469bd8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9d8>
  469c18:	mov    rsi,r15
  469c1b:	mov    rdi,r14
  469c1e:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469c23:	jmp    469bd8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9d8>
  469c25:	mov    r11,QWORD PTR [rsp]
  469c29:	xor    r13d,r13d
  469c2c:	jmp    4698f8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x6f8>
  469c31:	inc    DWORD PTR [rsp+0x44]
  469c35:	jmp    4692ef <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xef>
  469c3a:	inc    DWORD PTR [rsp+0x44]
  469c3e:	jmp    4693a0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1a0>
  469c43:	inc    DWORD PTR [rsp+0x44]
  469c47:	jmp    469514 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x314>
  469c4c:	inc    DWORD PTR [rsp+0x44]
  469c50:	jmp    469451 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x251>
