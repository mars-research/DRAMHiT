


# This folder is self-contained folder that will use to investigate lfb and xq using perf counter. 


The goal of this folder is to build a performance mathemetical model base off little law.
Previous investigation has shown that on intel platform processor, lfb seems to be performance 
bottleneck. For the same bandwidth measure program, 
prefetchT1 or prefetchT2 instruction will change cpu's ability to generate memory traffic by measuring program 
throughput. 

# A list of metrics (counter) we are recordings

-hbm memory bandwidth. 
-xq full
-fb full
-cycle
-processor freq
-l1d replacement
-l1d pend miss
-offcore_request_outstanding.data_rd
-offcore_requests.data_rd


# equation of deriving metrics.
