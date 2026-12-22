0000000000469200 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>:
  469200:	push   r15
  469202:	mov    r9,rcx
  469205:	mov    r10,rsi
  469208:	push   r14
  46920a:	mov    r11,rdi
  46920d:	push   r13
  46920f:	push   r12
  469211:	push   rbp
  469212:	push   rbx
  469213:	sub    rsp,0x78
  469217:	mov    QWORD PTR [rsp+0x58],rdx
  46921c:	mov    edx,DWORD PTR [rdi+0xc0]
  469222:	mov    QWORD PTR [rsp+0x20],rcx
  469227:	mov    ecx,DWORD PTR [rdi+0xc4]
  46922d:	mov    ebx,DWORD PTR [rdi+0x78]
  469230:	mov    QWORD PTR [rsp+0x28],rsi
  469235:	mov    QWORD PTR [rsp+0x50],rsi
  46923a:	mov    eax,DWORD PTR [rdi+0x6c]
  46923d:	mov    esi,edx
  46923f:	sub    esi,ecx
  469241:	mov    QWORD PTR [rsp+0x18],rdi
  469246:	and    esi,ebx
  469248:	lea    edi,[rax-0x1]
  46924b:	cmp    esi,edi
  46924d:	jb     46994d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x74d>
  469253:	mov    r8,QWORD PTR [r11+0xa0]
  46925a:	mov    rdi,r10
  46925d:	shl    rcx,0x4
  469261:	shl    rdx,0x4
  469265:	shl    rax,0x4
  469269:	mov    QWORD PTR [rsp+0x30],r8
  46926e:	mov    rbx,QWORD PTR [r9+0x8]
  469272:	mov    r15,QWORD PTR [r11+0x80]
  469279:	lea    r13,[r8+rcx*1]
  46927d:	lea    r14,[r8+rdx*1]
  469281:	mov    QWORD PTR [rsp+0x10],rax
  469286:	call   4754d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  46928b:	lea    rdi,[rsp+0x50]
  469290:	mov    rbp,rax
  469293:	mov    QWORD PTR [rsp+0x40],rdi
  469298:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  46929d:	and    rax,0xfffffffffffffffc
  4692a1:	shl    rax,0x4
  4692a5:	lea    r10,[rbp+rax*1+0x0]
  4692aa:	mov    QWORD PTR [rsp+0x8],r10
  4692af:	mov    r12,QWORD PTR [rip+0x2b93a]        # 494bf0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  4692b6:	cmp    rbp,r10
  4692b9:	je     469946 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x746>
  4692bf:	mov    rax,QWORD PTR [rsp+0x10]
  4692c4:	mov    DWORD PTR [rsp+0x3c],0x0
  4692cc:	not    rax
  4692cf:	nop
  4692d0:	lea    r9,[r13+0x180]
  4692d7:	and    r9,rax
  4692da:	mov    edx,r15d
  4692dd:	and    edx,DWORD PTR [r9+0x8]
  4692e1:	mov    r8d,DWORD PTR [r13+0x8]
  4692e5:	mov    rcx,rdx
  4692e8:	mov    rdx,r15
  4692eb:	and    rdx,r8
  4692ee:	shl    rdx,0x4
  4692f2:	add    rdx,r12
  4692f5:	shl    rcx,0x4
  4692f9:	mov    rdi,QWORD PTR [rdx+0x30]
  4692fd:	mov    rsi,QWORD PTR [r13+0x0]
  469301:	mov    r9,QWORD PTR [rdx]
  469304:	prefetcht0 BYTE PTR [r12+rcx*1]
  469309:	lea    rcx,[r13+0x10]
  46930d:	mov    QWORD PTR [rsp+0x10],rdi
  469312:	mov    r10,QWORD PTR [rdx+0x10]
  469316:	mov    r11,QWORD PTR [rdx+0x20]
  46931a:	and    rcx,rax
  46931d:	cmp    rsi,r9
  469320:	jne    469878 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x678>
  469326:	mov    edi,0x8
  46932b:	mov    r13d,DWORD PTR [r13+0xc]
  46932f:	add    rbx,0x10
  469333:	mov    QWORD PTR [rbx-0x10],r13
  469337:	mov    rsi,QWORD PTR [rdx+rdi*1]
  46933b:	mov    QWORD PTR [rbx-0x8],rsi
  46933f:	lea    r10,[rcx+0x180]
  469346:	and    r10,rax
  469349:	mov    edx,r15d
  46934c:	and    edx,DWORD PTR [r10+0x8]
  469350:	mov    r9d,DWORD PTR [rcx+0x8]
  469354:	mov    rdi,rdx
  469357:	mov    rdx,r15
  46935a:	and    rdx,r9
  46935d:	shl    rdx,0x4
  469361:	add    rdx,r12
  469364:	shl    rdi,0x4
  469368:	prefetcht0 BYTE PTR [r12+rdi*1]
  46936d:	mov    r8,QWORD PTR [rdx]
  469370:	mov    rdi,QWORD PTR [rcx]
  469373:	lea    rsi,[rcx+0x10]
  469377:	mov    r10,QWORD PTR [rdx+0x10]
  46937b:	mov    r11,QWORD PTR [rdx+0x20]
  46937f:	mov    r13,QWORD PTR [rdx+0x30]
  469383:	and    rsi,rax
  469386:	cmp    rdi,r8
  469389:	jne    469860 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x660>
  46938f:	mov    r9d,0x8
  469395:	mov    edi,DWORD PTR [rcx+0xc]
  469398:	add    rbx,0x10
  46939c:	mov    QWORD PTR [rbx-0x10],rdi
  4693a0:	mov    rdx,QWORD PTR [rdx+r9*1]
  4693a4:	mov    QWORD PTR [rbx-0x8],rdx
  4693a8:	lea    r8,[rsi+0x180]
  4693af:	and    r8,rax
  4693b2:	mov    edx,r15d
  4693b5:	and    edx,DWORD PTR [r8+0x8]
  4693b9:	mov    r9d,DWORD PTR [rsi+0x8]
  4693bd:	mov    r10,rdx
  4693c0:	mov    rdx,r15
  4693c3:	and    rdx,r9
  4693c6:	shl    rdx,0x4
  4693ca:	add    rdx,r12
  4693cd:	mov    rdi,QWORD PTR [rsi]
  4693d0:	mov    r8,QWORD PTR [rdx]
  4693d3:	shl    r10,0x4
  4693d7:	lea    rcx,[rsi+0x10]
  4693db:	prefetcht0 BYTE PTR [r12+r10*1]
  4693e0:	mov    r11,QWORD PTR [rdx+0x20]
  4693e4:	mov    r10,QWORD PTR [rdx+0x10]
  4693e8:	mov    r13,QWORD PTR [rdx+0x30]
  4693ec:	and    rcx,rax
  4693ef:	cmp    r8,rdi
  4693f2:	jne    469840 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x640>
  4693f8:	mov    r9d,0x8
  4693fe:	mov    edi,DWORD PTR [rsi+0xc]
  469401:	add    rbx,0x10
  469405:	mov    QWORD PTR [rbx-0x10],rdi
  469409:	mov    rdx,QWORD PTR [rdx+r9*1]
  46940d:	mov    QWORD PTR [rbx-0x8],rdx
  469411:	lea    r8,[rcx+0x180]
  469418:	and    r8,rax
  46941b:	mov    edx,r15d
  46941e:	and    edx,DWORD PTR [r8+0x8]
  469422:	mov    r8d,DWORD PTR [rcx+0x8]
  469426:	mov    r10,rdx
  469429:	mov    rdx,r15
  46942c:	and    rdx,r8
  46942f:	shl    rdx,0x4
  469433:	add    rdx,r12
  469436:	mov    rsi,QWORD PTR [rcx]
  469439:	mov    rdi,QWORD PTR [rdx]
  46943c:	shl    r10,0x4
  469440:	lea    r13,[rcx+0x10]
  469444:	prefetcht0 BYTE PTR [r12+r10*1]
  469449:	mov    r9,QWORD PTR [rdx+0x10]
  46944d:	mov    r10,QWORD PTR [rdx+0x20]
  469451:	mov    r11,QWORD PTR [rdx+0x30]
  469455:	and    r13,rax
  469458:	cmp    rdi,rsi
  46945b:	jne    469820 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x620>
  469461:	mov    r8d,0x8
  469467:	mov    esi,DWORD PTR [rcx+0xc]
  46946a:	add    rbx,0x10
  46946e:	mov    QWORD PTR [rbx-0x10],rsi
  469472:	mov    rdx,QWORD PTR [rdx+r8*1]
  469476:	mov    QWORD PTR [rbx-0x8],rdx
  46947a:	mov    r9,QWORD PTR [rbp+0x0]
  46947e:	mov    r10d,0xffffffff
  469484:	crc32  r10,r9
  46948a:	mov    r11,r15
  46948d:	and    r11,r10
  469490:	movabs rdi,0xffffffff0
  46949a:	mov    rcx,r14
  46949d:	shl    r11,0x4
  4694a1:	and    r11,rdi
  4694a4:	and    rcx,rax
  4694a7:	prefetcht2 BYTE PTR [r12+r11*1]
  4694ac:	mov    QWORD PTR [rcx],r9
  4694af:	mov    esi,0xffffffff
  4694b4:	mov    rdx,r15
  4694b7:	mov    r8,QWORD PTR [rbp+0x10]
  4694bb:	movd   xmm4,r10d
  4694c0:	crc32  rsi,r8
  4694c6:	and    rdx,rsi
  4694c9:	pinsrd xmm4,DWORD PTR [rbp+0xc],0x1
  4694d0:	lea    r9,[r14+0x10]
  4694d4:	shl    rdx,0x4
  4694d8:	and    rdx,rdi
  4694db:	and    r9,rax
  4694de:	movq   QWORD PTR [rcx+0x8],xmm4
  4694e3:	prefetcht2 BYTE PTR [r12+rdx*1]
  4694e8:	mov    QWORD PTR [r9],r8
  4694eb:	mov    r11d,0xffffffff
  4694f1:	mov    rcx,r15
  4694f4:	mov    r10,QWORD PTR [rbp+0x20]
  4694f8:	movd   xmm5,esi
  4694fc:	crc32  r11,r10
  469502:	and    rcx,r11
  469505:	pinsrd xmm5,DWORD PTR [rbp+0x1c],0x1
  46950c:	lea    r8,[r14+0x20]
  469510:	shl    rcx,0x4
  469514:	and    rcx,rdi
  469517:	and    r8,rax
  46951a:	movq   QWORD PTR [r9+0x8],xmm5
  469520:	prefetcht2 BYTE PTR [r12+rcx*1]
  469525:	mov    QWORD PTR [r8],r10
  469528:	movd   xmm6,r11d
  46952d:	mov    r9d,0xffffffff
  469533:	mov    rsi,QWORD PTR [rbp+0x30]
  469537:	pinsrd xmm6,DWORD PTR [rbp+0x2c],0x1
  46953e:	crc32  r9,rsi
  469544:	mov    rdx,r15
  469547:	and    rdx,r9
  46954a:	movq   QWORD PTR [r8+0x8],xmm6
  469550:	shl    rdx,0x4
  469554:	movd   xmm7,r9d
  469559:	pinsrd xmm7,DWORD PTR [rbp+0x3c],0x1
  469560:	and    rdx,rdi
  469563:	lea    rdi,[r14+0x30]
  469567:	and    rdi,rax
  46956a:	lea    r14,[r14+0x40]
  46956e:	add    rbp,0x40
  469572:	prefetcht2 BYTE PTR [r12+rdx*1]
  469577:	and    r14,rax
  46957a:	mov    QWORD PTR [rdi],rsi
  46957d:	movq   QWORD PTR [rdi+0x8],xmm7
  469582:	cmp    QWORD PTR [rsp+0x8],rbp
  469587:	jne    4692d0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd0>
  46958d:	mov    ebx,DWORD PTR [rsp+0x3c]
  469591:	mov    r12,QWORD PTR [rsp+0x30]
  469596:	mov    rax,r14
  469599:	sub    rax,r12
  46959c:	sar    rax,0x4
  4695a0:	sub    r13,r12
  4695a3:	sar    r13,0x4
  4695a7:	movd   xmm8,eax
  4695ac:	pinsrd xmm8,r13d,0x1
  4695b3:	mov    r15,QWORD PTR [rsp+0x28]
  4695b8:	mov    r13,QWORD PTR [rsp+0x18]
  4695bd:	mov    rdi,r15
  4695c0:	movq   QWORD PTR [r13+0xc0],xmm8
  4695c9:	call   4754d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  4695ce:	mov    r11,QWORD PTR [rsp+0x8]
  4695d3:	mov    rdi,r15
  4695d6:	sub    r11,rax
  4695d9:	sar    r11,0x4
  4695dd:	sub    r11,rbx
  4695e0:	mov    rbx,QWORD PTR [rsp+0x20]
  4695e5:	mov    DWORD PTR [rbx],r11d
  4695e8:	call   4754d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  4695ed:	mov    rdi,QWORD PTR [rsp+0x40]
  4695f2:	mov    r15,rax
  4695f5:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  4695fa:	shl    rax,0x4
  4695fe:	add    r15,rax
  469601:	cmp    rbp,r15
  469604:	je     469806 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x606>
  46960a:	mov    rcx,r15
  46960d:	sub    rcx,rbp
  469610:	sub    rcx,0x10
  469614:	shr    rcx,0x4
  469618:	inc    rcx
  46961b:	and    ecx,0x7
  46961e:	je     469723 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x523>
  469624:	cmp    rcx,0x1
  469628:	je     4696f9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4f9>
  46962e:	cmp    rcx,0x2
  469632:	je     4696d8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4d8>
  469638:	cmp    rcx,0x3
  46963c:	je     4696b7 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4b7>
  46963e:	cmp    rcx,0x4
  469642:	je     469696 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x496>
  469644:	cmp    rcx,0x5
  469648:	je     469675 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x475>
  46964a:	cmp    rcx,0x6
  46964e:	jne    469920 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x720>
  469654:	mov    r12,QWORD PTR [rsp+0x18]
  469659:	mov    rsi,QWORD PTR [rsp+0x20]
  46965e:	mov    rdi,r12
  469661:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469666:	mov    rsi,rbp
  469669:	mov    rdi,r12
  46966c:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469671:	add    rbp,0x10
  469675:	mov    r13,QWORD PTR [rsp+0x18]
  46967a:	mov    rsi,QWORD PTR [rsp+0x20]
  46967f:	mov    rdi,r13
  469682:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469687:	mov    rsi,rbp
  46968a:	mov    rdi,r13
  46968d:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469692:	add    rbp,0x10
  469696:	mov    rbx,QWORD PTR [rsp+0x18]
  46969b:	mov    rsi,QWORD PTR [rsp+0x20]
  4696a0:	mov    rdi,rbx
  4696a3:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696a8:	mov    rsi,rbp
  4696ab:	mov    rdi,rbx
  4696ae:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696b3:	add    rbp,0x10
  4696b7:	mov    r14,QWORD PTR [rsp+0x18]
  4696bc:	mov    rsi,QWORD PTR [rsp+0x20]
  4696c1:	mov    rdi,r14
  4696c4:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696c9:	mov    rsi,rbp
  4696cc:	mov    rdi,r14
  4696cf:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696d4:	add    rbp,0x10
  4696d8:	mov    r12,QWORD PTR [rsp+0x18]
  4696dd:	mov    rsi,QWORD PTR [rsp+0x20]
  4696e2:	mov    rdi,r12
  4696e5:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696ea:	mov    rsi,rbp
  4696ed:	mov    rdi,r12
  4696f0:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4696f5:	add    rbp,0x10
  4696f9:	mov    r13,QWORD PTR [rsp+0x18]
  4696fe:	mov    rsi,QWORD PTR [rsp+0x20]
  469703:	mov    rdi,r13
  469706:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46970b:	mov    rsi,rbp
  46970e:	mov    rdi,r13
  469711:	add    rbp,0x10
  469715:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46971a:	cmp    r15,rbp
  46971d:	je     469806 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x606>
  469723:	mov    rbx,QWORD PTR [rsp+0x18]
  469728:	mov    r12,QWORD PTR [rsp+0x20]
  46972d:	mov    rsi,r12
  469730:	mov    rdi,rbx
  469733:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469738:	mov    rsi,rbp
  46973b:	mov    rdi,rbx
  46973e:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469743:	lea    r14,[rbp+0x10]
  469747:	mov    rsi,r12
  46974a:	mov    rdi,rbx
  46974d:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469752:	mov    rsi,r14
  469755:	mov    rdi,rbx
  469758:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46975d:	lea    r13,[rbp+0x20]
  469761:	mov    rsi,r12
  469764:	mov    rdi,rbx
  469767:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46976c:	mov    rsi,r13
  46976f:	mov    rdi,rbx
  469772:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469777:	lea    r14,[rbp+0x30]
  46977b:	mov    rsi,r12
  46977e:	mov    rdi,rbx
  469781:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469786:	mov    rsi,r14
  469789:	mov    rdi,rbx
  46978c:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469791:	lea    r13,[rbp+0x40]
  469795:	mov    rsi,r12
  469798:	mov    rdi,rbx
  46979b:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697a0:	mov    rsi,r13
  4697a3:	mov    rdi,rbx
  4697a6:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697ab:	lea    r14,[rbp+0x50]
  4697af:	mov    rsi,r12
  4697b2:	mov    rdi,rbx
  4697b5:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697ba:	mov    rsi,r14
  4697bd:	mov    rdi,rbx
  4697c0:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697c5:	lea    r13,[rbp+0x60]
  4697c9:	mov    rsi,r12
  4697cc:	mov    rdi,rbx
  4697cf:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697d4:	mov    rsi,r13
  4697d7:	mov    rdi,rbx
  4697da:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697df:	lea    r14,[rbp+0x70]
  4697e3:	mov    rsi,r12
  4697e6:	mov    rdi,rbx
  4697e9:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697ee:	sub    rbp,0xffffffffffffff80
  4697f2:	mov    rsi,r14
  4697f5:	mov    rdi,rbx
  4697f8:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4697fd:	cmp    r15,rbp
  469800:	jne    46972d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x52d>
  469806:	add    rsp,0x78
  46980a:	pop    rbx
  46980b:	pop    rbp
  46980c:	pop    r12
  46980e:	pop    r13
  469810:	pop    r14
  469812:	pop    r15
  469814:	ret    
  469815:	mov    r13,QWORD PTR [rsp+0x10]
  46981a:	mov    r14,QWORD PTR [rsp+0x48]
  46981f:	nop
  469820:	cmp    rsi,r9
  469823:	jne    4699dd <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7dd>
  469829:	mov    r8d,0x18
  46982f:	jmp    469467 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x267>
  469834:	mov    rcx,QWORD PTR [rsp+0x10]
  469839:	mov    r14,QWORD PTR [rsp+0x48]
  46983e:	xchg   ax,ax
  469840:	cmp    rdi,r10
  469843:	jne    4699ed <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7ed>
  469849:	mov    r9d,0x18
  46984f:	jmp    4693fe <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1fe>
  469854:	mov    rsi,QWORD PTR [rsp+0x10]
  469859:	mov    r14,QWORD PTR [rsp+0x48]
  46985e:	xchg   ax,ax
  469860:	cmp    rdi,r10
  469863:	jne    4699cd <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7cd>
  469869:	mov    r9d,0x18
  46986f:	jmp    469395 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x195>
  469874:	nop    DWORD PTR [rax+0x0]
  469878:	mov    edi,0x18
  46987d:	cmp    rsi,r10
  469880:	je     46932b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x12b>
  469886:	mov    edi,0x28
  46988b:	cmp    rsi,r11
  46988e:	je     46932b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x12b>
  469894:	mov    edi,0x38
  469899:	cmp    rsi,QWORD PTR [rsp+0x10]
  46989e:	je     46932b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x12b>
  4698a4:	test   r9,r9
  4698a7:	je     469a35 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x835>
  4698ad:	test   r10,r10
  4698b0:	je     469a35 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x835>
  4698b6:	test   r11,r11
  4698b9:	je     469a35 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x835>
  4698bf:	cmp    QWORD PTR [rsp+0x10],0x0
  4698c5:	je     469a35 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x835>
  4698cb:	mov    r11d,0xffffffff
  4698d1:	crc32  r11,r8
  4698d7:	mov    r8,r15
  4698da:	and    r8,r11
  4698dd:	movd   xmm0,r11d
  4698e2:	pinsrd xmm0,DWORD PTR [r13+0xc],0x1
  4698ea:	lea    r9,[r14+0x10]
  4698ee:	shl    r8,0x4
  4698f2:	movabs rdx,0xffffffff0
  4698fc:	and    r8,rdx
  4698ff:	and    r9,rax
  469902:	prefetcht2 BYTE PTR [r12+r8*1]
  469907:	mov    r13,rcx
  46990a:	mov    QWORD PTR [r14],rsi
  46990d:	movq   QWORD PTR [r14+0x8],xmm0
  469913:	mov    r14,r9
  469916:	jmp    4692d0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xd0>
  46991b:	nop    DWORD PTR [rax+rax*1+0x0]
  469920:	mov    r14,QWORD PTR [rsp+0x18]
  469925:	mov    rsi,QWORD PTR [rsp+0x20]
  46992a:	mov    rdi,r14
  46992d:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469932:	mov    rsi,rbp
  469935:	mov    rdi,r14
  469938:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46993d:	add    rbp,0x10
  469941:	jmp    469654 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x454>
  469946:	xor    ebx,ebx
  469948:	jmp    469591 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x391>
  46994d:	lea    rbp,[rsp+0x50]
  469952:	mov    rdi,rbp
  469955:	mov    r14,r11
  469958:	mov    r15,r9
  46995b:	call   433450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE5beginEv>
  469960:	mov    rdi,rbp
  469963:	mov    QWORD PTR [rsp+0x60],rax
  469968:	call   433470 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE3endEv>
  46996d:	mov    QWORD PTR [rsp+0x68],rax
  469972:	lea    r12,[rsp+0x60]
  469977:	lea    r13,[rsp+0x68]
  46997c:	jmp    469993 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x793>
  46997e:	xchg   ax,ax
  469980:	mov    rdi,r14
  469983:	mov    rsi,rbp
  469986:	call   469160 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  46998b:	mov    rdi,r12
  46998e:	call   4754c0 <_ZN9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEppEv.isra.0>
  469993:	mov    rsi,r13
  469996:	mov    rdi,r12
  469999:	call   433480 <_ZN9__gnu_cxxeqIPN11kmercounter12FindArgumentES3_St4spanIS2_Lm18446744073709551615EEEEbRKNS_17__normal_iteratorIT_T1_EERKNS6_IT0_S8_EE>
  46999e:	test   al,al
  4699a0:	jne    469806 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x606>
  4699a6:	mov    rdi,QWORD PTR [rsp+0x60]
  4699ab:	call   4754b0 <_ZNK9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEdeEv.isra.0>
  4699b0:	mov    rdi,r14
  4699b3:	mov    rbp,rax
  4699b6:	call   433490 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE17get_find_queue_szEv>
  4699bb:	cmp    rax,rbx
  4699be:	jb     469980 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x780>
  4699c0:	mov    rsi,r15
  4699c3:	mov    rdi,r14
  4699c6:	call   468f30 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699cb:	jmp    469980 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x780>
  4699cd:	cmp    rdi,r11
  4699d0:	jne    469a25 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x825>
  4699d2:	mov    r9d,0x28
  4699d8:	jmp    469395 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x195>
  4699dd:	cmp    rsi,r10
  4699e0:	jne    469a11 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x811>
  4699e2:	mov    r8d,0x28
  4699e8:	jmp    469467 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x267>
  4699ed:	cmp    rdi,r11
  4699f0:	jne    4699fd <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7fd>
  4699f2:	mov    r9d,0x28
  4699f8:	jmp    4693fe <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1fe>
  4699fd:	cmp    rdi,r13
  469a00:	jne    469b12 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x912>
  469a06:	mov    r9d,0x38
  469a0c:	jmp    4693fe <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1fe>
  469a11:	cmp    rsi,r11
  469a14:	jne    469be5 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9e5>
  469a1a:	mov    r8d,0x38
  469a20:	jmp    469467 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x267>
  469a25:	cmp    rdi,r13
  469a28:	jne    469a3e <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x83e>
  469a2a:	mov    r9d,0x38
  469a30:	jmp    469395 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x195>
  469a35:	inc    DWORD PTR [rsp+0x3c]
  469a39:	jmp    46933f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x13f>
  469a3e:	test   r8,r8
  469a41:	je     469cc2 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xac2>
  469a47:	test   r10,r10
  469a4a:	je     469cc2 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xac2>
  469a50:	test   r11,r11
  469a53:	je     469cc2 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xac2>
  469a59:	test   r13,r13
  469a5c:	je     469cc2 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xac2>
  469a62:	mov    r13d,0xffffffff
  469a68:	crc32  r13,r9
  469a6e:	mov    r9,r15
  469a71:	and    r9,r13
  469a74:	movd   xmm1,r13d
  469a79:	pinsrd xmm1,DWORD PTR [rcx+0xc],0x1
  469a80:	movabs r10,0xffffffff0
  469a8a:	shl    r9,0x4
  469a8e:	and    r9,r10
  469a91:	prefetcht2 BYTE PTR [r12+r9*1]
  469a96:	lea    r8,[r14+0x10]
  469a9a:	mov    QWORD PTR [r14],rdi
  469a9d:	movq   QWORD PTR [r14+0x8],xmm1
  469aa3:	lea    r14,[rsi+0x180]
  469aaa:	and    r14,rax
  469aad:	mov    edx,r15d
  469ab0:	and    edx,DWORD PTR [r14+0x8]
  469ab4:	mov    r9d,DWORD PTR [rsi+0x8]
  469ab8:	mov    rcx,rdx
  469abb:	mov    rdx,r15
  469abe:	and    rdx,r9
  469ac1:	shl    rdx,0x4
  469ac5:	add    rdx,r12
  469ac8:	and    r8,rax
  469acb:	mov    QWORD PTR [rsp+0x48],r8
  469ad0:	lea    r11,[rsi+0x10]
  469ad4:	mov    rdi,QWORD PTR [rsi]
  469ad7:	mov    r8,QWORD PTR [rdx]
  469ada:	and    r11,rax
  469add:	shl    rcx,0x4
  469ae1:	mov    QWORD PTR [rsp+0x10],r11
  469ae6:	prefetcht0 BYTE PTR [r12+rcx*1]
  469aeb:	mov    r10,QWORD PTR [rdx+0x10]
  469aef:	mov    r11,QWORD PTR [rdx+0x20]
  469af3:	mov    r13,QWORD PTR [rdx+0x30]
  469af7:	mov    rcx,rsi
  469afa:	cmp    rdi,r8
  469afd:	jne    469854 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x654>
  469b03:	mov    r14,QWORD PTR [rsp+0x48]
  469b08:	mov    rsi,QWORD PTR [rsp+0x10]
  469b0d:	jmp    46938f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x18f>
  469b12:	test   r8,r8
  469b15:	je     469cb9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xab9>
  469b1b:	test   r10,r10
  469b1e:	je     469cb9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xab9>
  469b24:	test   r11,r11
  469b27:	je     469cb9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xab9>
  469b2d:	test   r13,r13
  469b30:	je     469cb9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xab9>
  469b36:	mov    r8d,0xffffffff
  469b3c:	crc32  r8,r9
  469b42:	mov    r9,r15
  469b45:	and    r9,r8
  469b48:	movd   xmm2,r8d
  469b4d:	pinsrd xmm2,DWORD PTR [rsi+0xc],0x1
  469b54:	movabs rdx,0xffffffff0
  469b5e:	shl    r9,0x4
  469b62:	and    r9,rdx
  469b65:	lea    rsi,[rcx+0x180]
  469b6c:	prefetcht2 BYTE PTR [r12+r9*1]
  469b71:	and    rsi,rax
  469b74:	movq   QWORD PTR [r14+0x8],xmm2
  469b7a:	mov    edx,r15d
  469b7d:	and    edx,DWORD PTR [rsi+0x8]
  469b80:	mov    r9d,DWORD PTR [rcx+0x8]
  469b84:	mov    QWORD PTR [r14],rdi
  469b87:	lea    r13,[r14+0x10]
  469b8b:	mov    r14,rdx
  469b8e:	mov    rdx,r15
  469b91:	and    rdx,r9
  469b94:	shl    rdx,0x4
  469b98:	add    rdx,r12
  469b9b:	lea    r11,[rcx+0x10]
  469b9f:	mov    rdi,QWORD PTR [rcx]
  469ba2:	mov    r8,QWORD PTR [rdx]
  469ba5:	and    r11,rax
  469ba8:	and    r13,rax
  469bab:	shl    r14,0x4
  469baf:	mov    QWORD PTR [rsp+0x10],r11
  469bb4:	mov    QWORD PTR [rsp+0x48],r13
  469bb9:	mov    r10,QWORD PTR [rdx+0x10]
  469bbd:	mov    r11,QWORD PTR [rdx+0x20]
  469bc1:	mov    r13,QWORD PTR [rdx+0x30]
  469bc5:	mov    rsi,rcx
  469bc8:	prefetcht0 BYTE PTR [r12+r14*1]
  469bcd:	cmp    rdi,r8
  469bd0:	jne    469834 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x634>
  469bd6:	mov    r14,QWORD PTR [rsp+0x48]
  469bdb:	mov    rcx,QWORD PTR [rsp+0x10]
  469be0:	jmp    4693f8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1f8>
  469be5:	test   rdi,rdi
  469be8:	je     469ccb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xacb>
  469bee:	test   r9,r9
  469bf1:	je     469ccb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xacb>
  469bf7:	test   r10,r10
  469bfa:	je     469ccb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xacb>
  469c00:	test   r11,r11
  469c03:	je     469ccb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xacb>
  469c09:	mov    r9d,0xffffffff
  469c0f:	crc32  r9,r8
  469c15:	mov    rdi,r15
  469c18:	and    rdi,r9
  469c1b:	movd   xmm3,r9d
  469c20:	pinsrd xmm3,DWORD PTR [rcx+0xc],0x1
  469c27:	movabs r8,0xffffffff0
  469c31:	shl    rdi,0x4
  469c35:	and    rdi,r8
  469c38:	lea    rcx,[r13+0x180]
  469c3f:	prefetcht2 BYTE PTR [r12+rdi*1]
  469c44:	and    rcx,rax
  469c47:	movq   QWORD PTR [r14+0x8],xmm3
  469c4d:	mov    edx,r15d
  469c50:	and    edx,DWORD PTR [rcx+0x8]
  469c53:	mov    r8d,DWORD PTR [r13+0x8]
  469c57:	mov    QWORD PTR [r14],rsi
  469c5a:	lea    r11,[r14+0x10]
  469c5e:	mov    r14,rdx
  469c61:	mov    rdx,r15
  469c64:	and    rdx,r8
  469c67:	lea    rsi,[r13+0x10]
  469c6b:	shl    rdx,0x4
  469c6f:	add    rdx,r12
  469c72:	and    rsi,rax
  469c75:	shl    r14,0x4
  469c79:	prefetcht0 BYTE PTR [r12+r14*1]
  469c7e:	mov    rdi,QWORD PTR [rdx]
  469c81:	mov    QWORD PTR [rsp+0x10],rsi
  469c86:	mov    rsi,QWORD PTR [r13+0x0]
  469c8a:	and    r11,rax
  469c8d:	mov    QWORD PTR [rsp+0x48],r11
  469c92:	mov    r9,QWORD PTR [rdx+0x10]
  469c96:	mov    r10,QWORD PTR [rdx+0x20]
  469c9a:	mov    r11,QWORD PTR [rdx+0x30]
  469c9e:	mov    rcx,r13
  469ca1:	cmp    rsi,rdi
  469ca4:	jne    469815 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x615>
  469caa:	mov    r14,QWORD PTR [rsp+0x48]
  469caf:	mov    r13,QWORD PTR [rsp+0x10]
  469cb4:	jmp    469461 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x261>
  469cb9:	inc    DWORD PTR [rsp+0x3c]
  469cbd:	jmp    469411 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x211>
  469cc2:	inc    DWORD PTR [rsp+0x3c]
  469cc6:	jmp    4693a8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x1a8>
  469ccb:	inc    DWORD PTR [rsp+0x3c]
  469ccf:	jmp    46947a <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x27a>
