.intel_syntax noprefix
l:
kaddb k4,k7,k7
vpcompressq zmm3{k4}{z},zmm15
dec r15
jnz l
