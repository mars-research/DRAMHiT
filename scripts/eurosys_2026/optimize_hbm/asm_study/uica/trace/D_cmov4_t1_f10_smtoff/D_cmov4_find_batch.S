0000000000469210 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>:
  469210:	push   r15
  469212:	mov    r8,rsi
  469215:	mov    r11,rcx
  469218:	push   r14
  46921a:	mov    r9,rdi
  46921d:	push   r13
  46921f:	push   r12
  469221:	push   rbp
  469222:	push   rbx
  469223:	sub    rsp,0x78
  469227:	mov    eax,DWORD PTR [rdi+0xc8]
  46922d:	mov    QWORD PTR [rsp+0x58],rdx
  469232:	mov    edx,DWORD PTR [rdi+0xcc]
  469238:	mov    ebx,DWORD PTR [rdi+0x78]
  46923b:	mov    QWORD PTR [rsp+0x30],rsi
  469240:	mov    QWORD PTR [rsp+0x50],rsi
  469245:	mov    QWORD PTR [rsp+0x28],rcx
  46924a:	mov    esi,eax
  46924c:	mov    ecx,DWORD PTR [rdi+0x6c]
  46924f:	sub    esi,edx
  469251:	mov    QWORD PTR [rsp+0x20],rdi
  469256:	and    esi,ebx
  469258:	lea    edi,[rcx-0x1]
  46925b:	cmp    esi,edi
  46925d:	jb     469b2d <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x91d>
  469263:	mov    r10,QWORD PTR [r9+0xa8]
  46926a:	shl    rax,0x4
  46926e:	shl    rcx,0x4
  469272:	shl    rdx,0x4
  469276:	add    rax,r10
  469279:	mov    rdi,r8
  46927c:	mov    QWORD PTR [rsp+0x38],r10
  469281:	mov    rbx,QWORD PTR [r11+0x8]
  469285:	mov    r14,QWORD PTR [r9+0x80]
  46928c:	mov    r15,rcx
  46928f:	lea    r13,[r10+rdx*1]
  469293:	mov    QWORD PTR [rsp+0x8],rax
  469298:	call   4753d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  46929d:	lea    rdi,[rsp+0x50]
  4692a2:	mov    rbp,rax
  4692a5:	mov    QWORD PTR [rsp+0x48],rdi
  4692aa:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  4692af:	and    rax,0xfffffffffffffffc
  4692b3:	shl    rax,0x4
  4692b7:	add    rax,rbp
  4692ba:	mov    QWORD PTR [rsp+0x10],rax
  4692bf:	mov    r12,QWORD PTR [rip+0x2b92a]        # 494bf0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE9hashtableE>
  4692c6:	cmp    rbp,rax
  4692c9:	je     469bad <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x99d>
  4692cf:	mov    r11,QWORD PTR [rsp+0x20]
  4692d4:	mov    rcx,r15
  4692d7:	lea    rax,[r11+0x88]
  4692de:	mov    QWORD PTR [rsp],rax
  4692e2:	mov    DWORD PTR [rsp+0x44],0x0
  4692ea:	not    rcx
  4692ed:	jmp    4695eb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x3db>
  4692f2:	nop    WORD PTR [rax+rax*1+0x0]
  4692f8:	mov    r13d,DWORD PTR [r13+0xc]
  4692fc:	add    rbx,0x10
  469300:	mov    QWORD PTR [rbx-0x10],r13
  469304:	mov    rdi,QWORD PTR [rax]
  469307:	mov    QWORD PTR [rbx-0x8],rdi
  46930b:	lea    rdx,[rsi+0x180]
  469312:	and    rdx,rcx
  469315:	mov    eax,r14d
  469318:	and    eax,DWORD PTR [rdx+0x8]
  46931b:	mov    r9,rax
  46931e:	mov    edx,DWORD PTR [rsi+0x8]
  469321:	shl    r9,0x4
  469325:	prefetcht0 BYTE PTR [r12+r9*1]
  46932a:	mov    QWORD PTR [rsp+0x18],rdx
  46932f:	and    rdx,r14
  469332:	shl    rdx,0x4
  469336:	add    rdx,r12
  469339:	lea    rdi,[rsi+0x10]
  46933d:	mov    r8,QWORD PTR [rsi]
  469340:	mov    r10,QWORD PTR [rdx+0x10]
  469344:	mov    r9,QWORD PTR [rdx+0x20]
  469348:	mov    r13,QWORD PTR [rdx+0x30]
  46934c:	lea    r15,[rdx+0x38]
  469350:	mov    r11,QWORD PTR [rdx]
  469353:	mov    rax,QWORD PTR [rsp]
  469357:	and    rdi,rcx
  46935a:	cmp    r13,r8
  46935d:	cmove  rax,r15
  469361:	lea    r15,[rdx+0x28]
  469365:	cmp    r9,r8
  469368:	cmove  rax,r15
  46936c:	lea    r15,[rdx+0x18]
  469370:	add    rdx,0x8
  469374:	cmp    r10,r8
  469377:	cmove  rax,r15
  46937b:	cmp    r11,r8
  46937e:	cmove  rax,rdx
  469382:	cmp    rax,QWORD PTR [rsp]
  469386:	je     4697f8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x5e8>
  46938c:	mov    r8d,DWORD PTR [rsi+0xc]
  469390:	add    rbx,0x10
  469394:	mov    QWORD PTR [rbx-0x10],r8
  469398:	mov    rdx,QWORD PTR [rax]
  46939b:	mov    QWORD PTR [rbx-0x8],rdx
  46939f:	lea    r10,[rdi+0x180]
  4693a6:	and    r10,rcx
  4693a9:	mov    eax,r14d
  4693ac:	and    eax,DWORD PTR [r10+0x8]
  4693b0:	mov    edx,DWORD PTR [rdi+0x8]
  4693b3:	mov    r13,rax
  4693b6:	shl    r13,0x4
  4693ba:	prefetcht0 BYTE PTR [r12+r13*1]
  4693bf:	mov    QWORD PTR [rsp+0x18],rdx
  4693c4:	and    rdx,r14
  4693c7:	shl    rdx,0x4
  4693cb:	add    rdx,r12
  4693ce:	lea    rsi,[rdi+0x10]
  4693d2:	mov    r8,QWORD PTR [rdi]
  4693d5:	mov    r10,QWORD PTR [rdx+0x10]
  4693d9:	mov    r9,QWORD PTR [rdx+0x20]
  4693dd:	mov    r13,QWORD PTR [rdx+0x30]
  4693e1:	lea    r15,[rdx+0x38]
  4693e5:	mov    r11,QWORD PTR [rdx]
  4693e8:	mov    rax,QWORD PTR [rsp]
  4693ec:	and    rsi,rcx
  4693ef:	cmp    r13,r8
  4693f2:	cmove  rax,r15
  4693f6:	lea    r15,[rdx+0x28]
  4693fa:	cmp    r9,r8
  4693fd:	cmove  rax,r15
  469401:	lea    r15,[rdx+0x18]
  469405:	add    rdx,0x8
  469409:	cmp    r10,r8
  46940c:	cmove  rax,r15
  469410:	cmp    r11,r8
  469413:	cmove  rax,rdx
  469417:	cmp    rax,QWORD PTR [rsp]
  46941b:	je     469770 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x560>
  469421:	mov    r8d,DWORD PTR [rdi+0xc]
  469425:	add    rbx,0x10
  469429:	mov    QWORD PTR [rbx-0x10],r8
  46942d:	mov    rdx,QWORD PTR [rax]
  469430:	mov    QWORD PTR [rbx-0x8],rdx
  469434:	lea    r10,[rsi+0x180]
  46943b:	and    r10,rcx
  46943e:	mov    eax,r14d
  469441:	and    eax,DWORD PTR [r10+0x8]
  469445:	mov    edx,DWORD PTR [rsi+0x8]
  469448:	mov    r13,rax
  46944b:	shl    r13,0x4
  46944f:	prefetcht0 BYTE PTR [r12+r13*1]
  469454:	mov    QWORD PTR [rsp+0x18],rdx
  469459:	and    rdx,r14
  46945c:	shl    rdx,0x4
  469460:	add    rdx,r12
  469463:	mov    rdi,QWORD PTR [rsi]
  469466:	mov    r9,QWORD PTR [rdx+0x10]
  46946a:	mov    r8,QWORD PTR [rdx+0x20]
  46946e:	mov    r11,QWORD PTR [rdx+0x30]
  469472:	mov    r10,QWORD PTR [rdx]
  469475:	lea    r15,[rdx+0x38]
  469479:	mov    rax,QWORD PTR [rsp]
  46947d:	cmp    r11,rdi
  469480:	cmove  rax,r15
  469484:	lea    r15,[rdx+0x28]
  469488:	cmp    r8,rdi
  46948b:	cmove  rax,r15
  46948f:	lea    r15,[rdx+0x18]
  469493:	add    rdx,0x8
  469497:	cmp    r9,rdi
  46949a:	cmove  rax,r15
  46949e:	cmp    r10,rdi
  4694a1:	cmove  rax,rdx
  4694a5:	mov    rdx,QWORD PTR [rsp+0x8]
  4694aa:	lea    r13,[rsi+0x10]
  4694ae:	add    rdx,0x10
  4694b2:	and    r13,rcx
  4694b5:	and    rdx,rcx
  4694b8:	cmp    rax,QWORD PTR [rsp]
  4694bc:	je     4696f0 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x4e0>
  4694c2:	mov    edi,DWORD PTR [rsi+0xc]
  4694c5:	add    rbx,0x10
  4694c9:	mov    QWORD PTR [rbx-0x10],rdi
  4694cd:	mov    r10,QWORD PTR [rax]
  4694d0:	mov    QWORD PTR [rbx-0x8],r10
  4694d4:	mov    r9,QWORD PTR [rbp+0x0]
  4694d8:	mov    r8d,0xffffffff
  4694de:	mov    r10,QWORD PTR [rsp+0x8]
  4694e3:	crc32  r8,r9
  4694e9:	mov    r11,r14
  4694ec:	and    r11,r8
  4694ef:	movabs r15,0xffffffff0
  4694f9:	shl    r11,0x4
  4694fd:	mov    rax,r10
  469500:	and    r11,r15
  469503:	and    rax,rcx
  469506:	prefetcht2 BYTE PTR [r12+r11*1]
  46950b:	mov    QWORD PTR [rax],r9
  46950e:	mov    esi,0xffffffff
  469513:	mov    r9,r14
  469516:	mov    rdi,QWORD PTR [rbp+0x10]
  46951a:	movd   xmm4,r8d
  46951f:	crc32  rsi,rdi
  469525:	and    r9,rsi
  469528:	pinsrd xmm4,DWORD PTR [rbp+0xc],0x1
  46952f:	shl    r9,0x4
  469533:	and    r9,r15
  469536:	movq   QWORD PTR [rax+0x8],xmm4
  46953b:	prefetcht2 BYTE PTR [r12+r9*1]
  469540:	mov    QWORD PTR [rdx],rdi
  469543:	movd   xmm5,esi
  469547:	pinsrd xmm5,DWORD PTR [rbp+0x1c],0x1
  46954e:	mov    r8,QWORD PTR [rbp+0x20]
  469552:	movq   QWORD PTR [rdx+0x8],xmm5
  469557:	mov    edx,0xffffffff
  46955c:	crc32  rdx,r8
  469562:	mov    r11,r14
  469565:	and    r11,rdx
  469568:	shl    r11,0x4
  46956c:	mov    rdi,r15
  46956f:	and    r11,r15
  469572:	lea    r15,[r10+0x20]
  469576:	and    r15,rcx
  469579:	prefetcht2 BYTE PTR [r12+r11*1]
  46957e:	mov    QWORD PTR [r15],r8
  469581:	movd   xmm6,edx
  469585:	pinsrd xmm6,DWORD PTR [rbp+0x2c],0x1
  46958c:	mov    rsi,QWORD PTR [rbp+0x30]
  469590:	mov    r9d,0xffffffff
  469596:	crc32  r9,rsi
  46959c:	mov    rax,r14
  46959f:	movq   QWORD PTR [r15+0x8],xmm6
  4695a5:	and    rax,r9
  4695a8:	movd   xmm7,r9d
  4695ad:	pinsrd xmm7,DWORD PTR [rbp+0x3c],0x1
  4695b4:	shl    rax,0x4
  4695b8:	lea    r8,[r10+0x30]
  4695bc:	and    r8,rcx
  4695bf:	and    rax,rdi
  4695c2:	prefetcht2 BYTE PTR [r12+rax*1]
  4695c7:	mov    QWORD PTR [r8],rsi
  4695ca:	movq   QWORD PTR [r8+0x8],xmm7
  4695d0:	lea    r8,[r10+0x40]
  4695d4:	and    r8,rcx
  4695d7:	add    rbp,0x40
  4695db:	mov    QWORD PTR [rsp+0x8],r8
  4695e0:	cmp    QWORD PTR [rsp+0x10],rbp
  4695e5:	je     469880 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x670>
  4695eb:	lea    rdx,[r13+0x180]
  4695f2:	and    rdx,rcx
  4695f5:	mov    eax,r14d
  4695f8:	and    eax,DWORD PTR [rdx+0x8]
  4695fb:	mov    rsi,rax
  4695fe:	mov    edx,DWORD PTR [r13+0x8]
  469602:	shl    rsi,0x4
  469606:	prefetcht0 BYTE PTR [r12+rsi*1]
  46960b:	mov    QWORD PTR [rsp+0x18],rdx
  469610:	and    rdx,r14
  469613:	shl    rdx,0x4
  469617:	add    rdx,r12
  46961a:	lea    rsi,[r13+0x10]
  46961e:	mov    rdi,QWORD PTR [r13+0x0]
  469622:	mov    r9,QWORD PTR [rdx+0x10]
  469626:	mov    r8,QWORD PTR [rdx+0x20]
  46962a:	mov    r11,QWORD PTR [rdx+0x30]
  46962e:	lea    r15,[rdx+0x38]
  469632:	mov    r10,QWORD PTR [rdx]
  469635:	mov    rax,QWORD PTR [rsp]
  469639:	and    rsi,rcx
  46963c:	cmp    r11,rdi
  46963f:	cmove  rax,r15
  469643:	lea    r15,[rdx+0x28]
  469647:	cmp    r8,rdi
  46964a:	cmove  rax,r15
  46964e:	lea    r15,[rdx+0x18]
  469652:	add    rdx,0x8
  469656:	cmp    r9,rdi
  469659:	cmove  rax,r15
  46965d:	cmp    r10,rdi
  469660:	cmove  rax,rdx
  469664:	cmp    rax,QWORD PTR [rsp]
  469668:	jne    4692f8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xe8>
  46966e:	test   r10,r10
  469671:	sete   r10b
  469675:	test   r9,r9
  469678:	sete   dl
  46967b:	or     r10d,edx
  46967e:	test   r8,r8
  469681:	sete   r9b
  469685:	or     r10b,r9b
  469688:	jne    469bba <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9aa>
  46968e:	test   r11,r11
  469691:	je     469bba <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9aa>
  469697:	mov    r15d,0xffffffff
  46969d:	mov    r11,QWORD PTR [rsp+0x8]
  4696a2:	crc32  r15,QWORD PTR [rsp+0x18]
  4696aa:	mov    rax,r14
  4696ad:	and    rax,r15
  4696b0:	movd   xmm0,r15d
  4696b5:	pinsrd xmm0,DWORD PTR [r13+0xc],0x1
  4696bd:	lea    r8,[r11+0x10]
  4696c1:	shl    rax,0x4
  4696c5:	movabs r10,0xffffffff0
  4696cf:	and    rax,r10
  4696d2:	and    r8,rcx
  4696d5:	prefetcht2 BYTE PTR [r12+rax*1]
  4696da:	mov    r13,rsi
  4696dd:	mov    QWORD PTR [r11],rdi
  4696e0:	mov    QWORD PTR [rsp+0x8],r8
  4696e5:	movq   QWORD PTR [r11+0x8],xmm0
  4696eb:	jmp    4695eb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x3db>
  4696f0:	test   r10,r10
  4696f3:	sete   r10b
  4696f7:	test   r9,r9
  4696fa:	sete   r9b
  4696fe:	or     r10d,r9d
  469701:	test   r8,r8
  469704:	sete   r8b
  469708:	or     r10b,r8b
  46970b:	jne    469bd5 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9c5>
  469711:	test   r11,r11
  469714:	je     469bd5 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9c5>
  46971a:	mov    r11d,0xffffffff
  469720:	crc32  r11,QWORD PTR [rsp+0x18]
  469728:	mov    rax,r14
  46972b:	and    rax,r11
  46972e:	movd   xmm3,r11d
  469733:	pinsrd xmm3,DWORD PTR [rsi+0xc],0x1
  46973a:	shl    rax,0x4
  46973e:	mov    rsi,QWORD PTR [rsp+0x8]
  469743:	movabs r15,0xffffffff0
  46974d:	and    rax,r15
  469750:	prefetcht2 BYTE PTR [r12+rax*1]
  469755:	mov    QWORD PTR [rsi],rdi
  469758:	movq   QWORD PTR [rsi+0x8],xmm3
  46975d:	mov    QWORD PTR [rsp+0x8],rdx
  469762:	mov    rsi,r13
  469765:	jmp    469434 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x224>
  46976a:	nop    WORD PTR [rax+rax*1+0x0]
  469770:	test   r11,r11
  469773:	sete   r11b
  469777:	test   r10,r10
  46977a:	sete   dl
  46977d:	or     r11d,edx
  469780:	test   r9,r9
  469783:	sete   r10b
  469787:	or     r11b,r10b
  46978a:	jne    469bcc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9bc>
  469790:	test   r13,r13
  469793:	je     469bcc <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9bc>
  469799:	mov    r15d,0xffffffff
  46979f:	mov    r13,QWORD PTR [rsp+0x8]
  4697a4:	crc32  r15,QWORD PTR [rsp+0x18]
  4697ac:	mov    rax,r14
  4697af:	and    rax,r15
  4697b2:	movd   xmm2,r15d
  4697b7:	pinsrd xmm2,DWORD PTR [rdi+0xc],0x1
  4697be:	lea    r9,[r13+0x10]
  4697c2:	shl    rax,0x4
  4697c6:	movabs r11,0xffffffff0
  4697d0:	and    rax,r11
  4697d3:	and    r9,rcx
  4697d6:	prefetcht2 BYTE PTR [r12+rax*1]
  4697db:	mov    rdi,rsi
  4697de:	mov    QWORD PTR [r13+0x0],r8
  4697e2:	mov    QWORD PTR [rsp+0x8],r9
  4697e7:	movq   QWORD PTR [r13+0x8],xmm2
  4697ed:	jmp    46939f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x18f>
  4697f2:	nop    WORD PTR [rax+rax*1+0x0]
  4697f8:	test   r11,r11
  4697fb:	sete   r11b
  4697ff:	test   r10,r10
  469802:	sete   dl
  469805:	or     r11d,edx
  469808:	test   r9,r9
  46980b:	sete   r10b
  46980f:	or     r11b,r10b
  469812:	jne    469bc3 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9b3>
  469818:	test   r13,r13
  46981b:	je     469bc3 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x9b3>
  469821:	mov    r15d,0xffffffff
  469827:	mov    r13,QWORD PTR [rsp+0x8]
  46982c:	crc32  r15,QWORD PTR [rsp+0x18]
  469834:	mov    rax,r14
  469837:	and    rax,r15
  46983a:	movd   xmm1,r15d
  46983f:	pinsrd xmm1,DWORD PTR [rsi+0xc],0x1
  469846:	lea    r9,[r13+0x10]
  46984a:	shl    rax,0x4
  46984e:	movabs r11,0xffffffff0
  469858:	and    rax,r11
  46985b:	and    r9,rcx
  46985e:	prefetcht2 BYTE PTR [r12+rax*1]
  469863:	mov    rsi,rdi
  469866:	mov    QWORD PTR [r13+0x0],r8
  46986a:	mov    QWORD PTR [rsp+0x8],r9
  46986f:	movq   QWORD PTR [r13+0x8],xmm1
  469875:	jmp    46930b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xfb>
  46987a:	nop    WORD PTR [rax+rax*1+0x0]
  469880:	mov    r15d,DWORD PTR [rsp+0x44]
  469885:	mov    rbx,QWORD PTR [rsp+0x38]
  46988a:	mov    r14,QWORD PTR [rsp+0x30]
  46988f:	sub    r8,rbx
  469892:	sar    r8,0x4
  469896:	sub    r13,rbx
  469899:	movd   xmm8,r8d
  46989e:	sar    r13,0x4
  4698a2:	mov    r12,QWORD PTR [rsp+0x20]
  4698a7:	pinsrd xmm8,r13d,0x1
  4698ae:	movq   QWORD PTR [r12+0xc8],xmm8
  4698b8:	mov    rdi,r14
  4698bb:	call   4753d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  4698c0:	mov    r13,QWORD PTR [rsp+0x10]
  4698c5:	mov    r10,QWORD PTR [rsp+0x28]
  4698ca:	sub    r13,rax
  4698cd:	sar    r13,0x4
  4698d1:	sub    r13,r15
  4698d4:	mov    DWORD PTR [r10],r13d
  4698d7:	mov    rdi,r14
  4698da:	call   4753d0 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4dataEv.isra.0>
  4698df:	mov    rdi,QWORD PTR [rsp+0x48]
  4698e4:	mov    r15,rax
  4698e7:	call   433460 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE4sizeEv>
  4698ec:	shl    rax,0x4
  4698f0:	add    r15,rax
  4698f3:	cmp    rbp,r15
  4698f6:	je     469af8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8e8>
  4698fc:	mov    rdx,r15
  4698ff:	sub    rdx,rbp
  469902:	sub    rdx,0x10
  469906:	shr    rdx,0x4
  46990a:	inc    rdx
  46990d:	and    edx,0x7
  469910:	je     469a15 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x805>
  469916:	cmp    rdx,0x1
  46991a:	je     4699eb <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7db>
  469920:	cmp    rdx,0x2
  469924:	je     4699ca <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x7ba>
  46992a:	cmp    rdx,0x3
  46992e:	je     4699a9 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x799>
  469930:	cmp    rdx,0x4
  469934:	je     469988 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x778>
  469936:	cmp    rdx,0x5
  46993a:	je     469967 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x757>
  46993c:	cmp    rdx,0x6
  469940:	jne    469b07 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8f7>
  469946:	mov    r12,QWORD PTR [rsp+0x20]
  46994b:	mov    rsi,QWORD PTR [rsp+0x28]
  469950:	mov    rdi,r12
  469953:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469958:	mov    rsi,rbp
  46995b:	mov    rdi,r12
  46995e:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469963:	add    rbp,0x10
  469967:	mov    r14,QWORD PTR [rsp+0x20]
  46996c:	mov    rsi,QWORD PTR [rsp+0x28]
  469971:	mov    rdi,r14
  469974:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469979:	mov    rsi,rbp
  46997c:	mov    rdi,r14
  46997f:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469984:	add    rbp,0x10
  469988:	mov    r13,QWORD PTR [rsp+0x20]
  46998d:	mov    rsi,QWORD PTR [rsp+0x28]
  469992:	mov    rdi,r13
  469995:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  46999a:	mov    rsi,rbp
  46999d:	mov    rdi,r13
  4699a0:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699a5:	add    rbp,0x10
  4699a9:	mov    rbx,QWORD PTR [rsp+0x20]
  4699ae:	mov    rsi,QWORD PTR [rsp+0x28]
  4699b3:	mov    rdi,rbx
  4699b6:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699bb:	mov    rsi,rbp
  4699be:	mov    rdi,rbx
  4699c1:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699c6:	add    rbp,0x10
  4699ca:	mov    r12,QWORD PTR [rsp+0x20]
  4699cf:	mov    rsi,QWORD PTR [rsp+0x28]
  4699d4:	mov    rdi,r12
  4699d7:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699dc:	mov    rsi,rbp
  4699df:	mov    rdi,r12
  4699e2:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699e7:	add    rbp,0x10
  4699eb:	mov    r14,QWORD PTR [rsp+0x20]
  4699f0:	mov    rsi,QWORD PTR [rsp+0x28]
  4699f5:	mov    rdi,r14
  4699f8:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  4699fd:	mov    rsi,rbp
  469a00:	mov    rdi,r14
  469a03:	add    rbp,0x10
  469a07:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a0c:	cmp    r15,rbp
  469a0f:	je     469af8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8e8>
  469a15:	mov    rbx,QWORD PTR [rsp+0x20]
  469a1a:	mov    r13,QWORD PTR [rsp+0x28]
  469a1f:	mov    rsi,r13
  469a22:	mov    rdi,rbx
  469a25:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a2a:	mov    rsi,rbp
  469a2d:	mov    rdi,rbx
  469a30:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a35:	lea    r12,[rbp+0x10]
  469a39:	mov    rsi,r13
  469a3c:	mov    rdi,rbx
  469a3f:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a44:	mov    rsi,r12
  469a47:	mov    rdi,rbx
  469a4a:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a4f:	lea    r14,[rbp+0x20]
  469a53:	mov    rsi,r13
  469a56:	mov    rdi,rbx
  469a59:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a5e:	mov    rsi,r14
  469a61:	mov    rdi,rbx
  469a64:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a69:	lea    r12,[rbp+0x30]
  469a6d:	mov    rsi,r13
  469a70:	mov    rdi,rbx
  469a73:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a78:	mov    rsi,r12
  469a7b:	mov    rdi,rbx
  469a7e:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a83:	lea    r14,[rbp+0x40]
  469a87:	mov    rsi,r13
  469a8a:	mov    rdi,rbx
  469a8d:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a92:	mov    rsi,r14
  469a95:	mov    rdi,rbx
  469a98:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469a9d:	lea    r12,[rbp+0x50]
  469aa1:	mov    rsi,r13
  469aa4:	mov    rdi,rbx
  469aa7:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aac:	mov    rsi,r12
  469aaf:	mov    rdi,rbx
  469ab2:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ab7:	lea    r14,[rbp+0x60]
  469abb:	mov    rsi,r13
  469abe:	mov    rdi,rbx
  469ac1:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ac6:	mov    rsi,r14
  469ac9:	mov    rdi,rbx
  469acc:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ad1:	lea    r12,[rbp+0x70]
  469ad5:	mov    rsi,r13
  469ad8:	mov    rdi,rbx
  469adb:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469ae0:	sub    rbp,0xffffffffffffff80
  469ae4:	mov    rsi,r12
  469ae7:	mov    rdi,rbx
  469aea:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469aef:	cmp    r15,rbp
  469af2:	jne    469a1f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x80f>
  469af8:	add    rsp,0x78
  469afc:	pop    rbx
  469afd:	pop    rbp
  469afe:	pop    r12
  469b00:	pop    r13
  469b02:	pop    r14
  469b04:	pop    r15
  469b06:	ret    
  469b07:	mov    rbx,QWORD PTR [rsp+0x20]
  469b0c:	mov    rsi,QWORD PTR [rsp+0x28]
  469b11:	mov    rdi,rbx
  469b14:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b19:	mov    rsi,rbp
  469b1c:	mov    rdi,rbx
  469b1f:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b24:	add    rbp,0x10
  469b28:	jmp    469946 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x736>
  469b2d:	lea    rbp,[rsp+0x50]
  469b32:	mov    rdi,rbp
  469b35:	mov    r14,r9
  469b38:	mov    r15,r11
  469b3b:	call   433450 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE5beginEv>
  469b40:	mov    rdi,rbp
  469b43:	mov    QWORD PTR [rsp+0x60],rax
  469b48:	call   433470 <_ZNKSt4spanIN11kmercounter12FindArgumentELm18446744073709551615EE3endEv>
  469b4d:	mov    QWORD PTR [rsp+0x68],rax
  469b52:	lea    r12,[rsp+0x60]
  469b57:	lea    r13,[rsp+0x68]
  469b5c:	jmp    469b73 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x963>
  469b5e:	xchg   ax,ax
  469b60:	mov    rdi,r14
  469b63:	mov    rsi,rbp
  469b66:	call   469170 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE19add_to_find_queue_tINS_12FindArgumentEEEvPKT_PNS_16LatencyCollectorILm2048EEE.constprop.0>
  469b6b:	mov    rdi,r12
  469b6e:	call   4753c0 <_ZN9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEppEv.isra.0>
  469b73:	mov    rsi,r13
  469b76:	mov    rdi,r12
  469b79:	call   433480 <_ZN9__gnu_cxxeqIPN11kmercounter12FindArgumentES3_St4spanIS2_Lm18446744073709551615EEEEbRKNS_17__normal_iteratorIT_T1_EERKNS6_IT0_S8_EE>
  469b7e:	test   al,al
  469b80:	jne    469af8 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x8e8>
  469b86:	mov    rdi,QWORD PTR [rsp+0x60]
  469b8b:	call   4753b0 <_ZNK9__gnu_cxx17__normal_iteratorIPN11kmercounter12FindArgumentESt4spanIS2_Lm18446744073709551615EEEdeEv.isra.0>
  469b90:	mov    rdi,r14
  469b93:	mov    rbp,rax
  469b96:	call   433490 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE17get_find_queue_szEv>
  469b9b:	cmp    rax,rbx
  469b9e:	jb     469b60 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x950>
  469ba0:	mov    rsi,r15
  469ba3:	mov    rdi,r14
  469ba6:	call   468f40 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE14pop_find_queueERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0>
  469bab:	jmp    469b60 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x950>
  469bad:	mov    r8,QWORD PTR [rsp+0x8]
  469bb2:	xor    r15d,r15d
  469bb5:	jmp    469885 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x675>
  469bba:	inc    DWORD PTR [rsp+0x44]
  469bbe:	jmp    46930b <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0xfb>
  469bc3:	inc    DWORD PTR [rsp+0x44]
  469bc7:	jmp    46939f <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x18f>
  469bcc:	inc    DWORD PTR [rsp+0x44]
  469bd0:	jmp    469434 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x224>
  469bd5:	inc    DWORD PTR [rsp+0x44]
  469bd9:	jmp    4694d4 <_ZN11kmercounter12CASHashTableINS_4ItemENS_9ItemQueueEE22find_batch_best_scalarESt4spanINS_12FindArgumentELm18446744073709551615EERSt4pairIjPNS_10FindResultEEPNS_16LatencyCollectorILm2048EEE.constprop.0+0x2c4>
