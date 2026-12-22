// smt_counter <seconds> <cpu:mode[:pad]>...  modes: t0 t1 (random prefetch, HBM node 2), p0 p1 (same + one rdtsc-timed load per 2048), spin (nops), pause, chase
// Tests offcore_requests_outstanding.data_rd with both hyperthreads active; see ../SESSION_2026-12-22.md
#define _GNU_SOURCE
#include <pthread.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <unistd.h>
#include <x86intrin.h>
#include <time.h>
static volatile int go,stop; static pthread_barrier_t bar;
typedef struct{int cpu;char mode[16];int pad;uint64_t n;double s;char*m;uint64_t lat,cnt;uint32_t h[2048];}T;
#define SZ (512ul<<20)
static double now(){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
#define LOOP(HINT,PAD) for(;!stop;){for(int k=0;k<4096;k++){uint64_t h=_mm_crc32_u64(0xffffffff,i++);h|=(uint64_t)0;_mm_prefetch(m+((h*64)&(SZ-1)),HINT);asm volatile(".rept " #PAD "\n nop\n .endr");}n+=4096;}
#define TL(HINT,PAD) for(;!stop;){for(int k=0;k<2048;k++){uint64_t h=_mm_crc32_u64(0xffffffff,i++);_mm_prefetch(m+((h*64)&(SZ-1)),HINT);asm volatile(".rept " #PAD "\n nop\n .endr");}\
 {uint64_t h=_mm_crc32_u64(0xffffffff,i++);unsigned x;_mm_lfence();uint64_t a0=__rdtsc();*(volatile uint64_t*)(m+((h*64)&(SZ-1)));_mm_lfence();uint64_t d=__rdtsc()-a0;t->lat+=d;t->cnt++;t->h[d<2047?d:2047]++;(void)x;}n+=2049;}
static void*w(void*a){T*t=a;cpu_set_t c;CPU_ZERO(&c);CPU_SET(t->cpu,&c);sched_setaffinity(0,sizeof c,&c);
 char*m=mmap(0,SZ,3,MAP_PRIVATE|MAP_ANONYMOUS|MAP_HUGETLB,-1,0);if(m==MAP_FAILED){perror("mmap");exit(1);}
 unsigned long mask=4;if(syscall(SYS_mbind,m,SZ,2,&mask,64,0)){perror("mbind");exit(1);}memset(m,1,SZ);
 uint64_t N=SZ/64;
 if(!strcmp(t->mode,"chase")){uint32_t*p=malloc(N*4);for(uint64_t j=0;j<N;j++)p[j]=j;uint64_t r=88172645463325252ull;
  for(uint64_t j=N-1;j>0;j--){r^=r<<13;r^=r>>7;r^=r<<17;uint64_t k=r%j;uint32_t x=p[j];p[j]=p[k];p[k]=x;}
  for(uint64_t j=0;j<N;j++)*(uint64_t*)(m+j*64)=(uint64_t)p[j]*64;free(p);}
 pthread_barrier_wait(&bar);uint64_t n=0,i=(uint64_t)t->cpu<<32;double t0=now();
 if(!strcmp(t->mode,"t1")){if(t->pad==0)LOOP(_MM_HINT_T1,0) else if(t->pad==80)LOOP(_MM_HINT_T1,80) else LOOP(_MM_HINT_T1,40)}
 else if(!strcmp(t->mode,"t0")){if(t->pad==0)LOOP(_MM_HINT_T0,0) else if(t->pad==80)LOOP(_MM_HINT_T0,80) else LOOP(_MM_HINT_T0,40)}
 else if(!strcmp(t->mode,"p1")){if(t->pad==0)TL(_MM_HINT_T1,0) else TL(_MM_HINT_T1,80)}
 else if(!strcmp(t->mode,"p0")){if(t->pad==0)TL(_MM_HINT_T0,0) else TL(_MM_HINT_T0,80)}
 else if(!strcmp(t->mode,"lone")){while(!stop){TL(_MM_HINT_T1,0)}}
 else if(!strcmp(t->mode,"spin")){while(!stop){for(int k=0;k<4096;k++)asm volatile("nop\n nop\n nop\n nop");n+=4096;}}
 else if(!strcmp(t->mode,"pause")){while(!stop){_mm_pause();n++;}}
 else if(!strcmp(t->mode,"chase")){uint64_t x=0;while(!stop){for(int k=0;k<64;k++)x=*(volatile uint64_t*)(m+x);n+=64;}}
 t->s=now()-t0;t->n=n;return 0;}
int main(int c,char**v){int s=atoi(v[1]),n=c-2;static T t[8];pthread_t p[8];pthread_barrier_init(&bar,0,n+1);
 for(int i=0;i<n;i++){memset(&t[i],0,sizeof(T));sscanf(v[i+2],"%d:%15[^:]:%d",&t[i].cpu,t[i].mode,&t[i].pad);pthread_create(&p[i],0,w,&t[i]);}
 pthread_barrier_wait(&bar);puts("READY");fflush(stdout);sleep(s);stop=1;for(int i=0;i<n;i++)pthread_join(p[i],0);
 for(int i=0;i<n;i++)if(t[i].cnt){uint64_t c=0;int md=0;for(;md<2048&&c<t[i].cnt/2;md++)c+=t[i].h[md];printf("TIMED cpu%d mean %.0f tsc median %d n %lu\n",t[i].cpu,(double)t[i].lat/t[i].cnt,md,t[i].cnt);}
 for(int i=0;i<n;i++)printf("OUT cpu%d %s pad%d %.1f Mops/s %.1f ns/op\n",t[i].cpu,t[i].mode,t[i].pad,t[i].n/t[i].s/1e6,t[i].s/t[i].n*1e9);}
