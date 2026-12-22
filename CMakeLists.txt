cmake_minimum_required(VERSION 3.13)
project(dramhit VERSION 0.1.0)

# To select SIMD or CMOV type for partitioned hashtable, use -DBRANCH= To set the variable.

# Declare options
option(SANITIZE "Enable ASAN." OFF)
option(SANITIZE_TESTING "Enable ASAN for tests." OFF)
option(BUILD_APP "Build the main application, dramhit." ON)
option(BUILD_TESTING "Build tests." OFF)
option(BUILD_EXAMPLE "Build examples." OFF)

option(AGGR "Use aggregation hashtable (histogram)" OFF)
option(BQUEUE "Enable bqueue tests" OFF)
option(XORWOW "Xorwow" OFF)
option(BQ_ZIPFIAN "Enable global zipfian distribution generation" OFF)
option(BQ_ZIPFIAN_LOCAL "Enable local zipfian distribution generation" OFF)
option(CALC_STATS "Enable hashtable statistics" OFF)
#option(ZIPF_FAST "Enable faster zipfian distribution generation" ON)
option(LATENCY_COLLECTION "Enable latency data collection" OFF)
option(BQ_KMER_TEST "Bqueue kmer test" OFF)
option(AVX_SUPPORT "SIMD" ON)
option(UNIFORM_PROBING "Uniform hashing" OFF)
option(FAST_RANGE "fast range" OFF)
option(PART_ID "partition id for multilevel and partition hashtable" OFF)
option(BUCKETIZATION "buckets" OFF)
option(BUDDY_QUEUE "remote access experiment" OFF)
option(REMOTE_QUEUE "remote prefetch engine" OFF)
option(READ_BEFORE_CAS "read before cas operation for insertion" ON)
option(CAS_FIND_BANDWIDTH_TEST "read bandwidth test" OFF)
option(GROWT "growt hashtable" OFF)
option(CLHT " CLHT hashtable" OFF)
option(CAS_NO_ABSTRACT "remove abstract so method can be inlined" OFF)
option(CAS_FAST_PATH "minimize branch in cas" ON)
option(CAS_FIND_RING_OFFSETS "find_batch fast path: byte-offset find-queue ring (2025_INLINE)" OFF)
option(CAS_FIND_COMPRESS_VALUE "find_batch fast path: hit value via vpcompressq (2025_INLINE)" OFF)
option(CAS_FIND_KSHIFT "find_batch fast path: mask shift in the mask register (needs CAS_FIND_COMPRESS_VALUE)" OFF)
option(CAS_FIND_SCALAR_PACK "find_batch fast path: scalar stores for the idx/key_id pair of a new queue entry" OFF)
option(DEEP_VECTORIZATION "find_batch fast path: complete 4 finds (deep pop, results assembled into one 64 B store) and push 4 arguments as one 64 B block per step while >= 4 arguments remain (needs the 16 B find queue, RING_OFFSETS, COMPRESS_VALUE, KSHIFT)" OFF)
option(CAS_FIND_EMBCAST "find_batch fast path: compare against the queue entry's key via a {1to8} memory broadcast" OFF)


# Check if the user forgot to define CPUFREQ_MHZ or left it blank
if(NOT DEFINED CPUFREQ_MHZ OR "${CPUFREQ_MHZ}" STREQUAL "")
    message(FATAL_ERROR "CPUFREQ_MHZ is required! Please provide it during configuration using: cmake -DCPUFREQ_MHZ=<value> ...")
endif()

set(CPUFREQ_MHZ "${CPUFREQ_MHZ}" CACHE STRING "Target CPU frequency in MHz" FORCE)
add_definitions(-DCPUFREQ_MHZ=${CPUFREQ_MHZ})

if(CAS_FAST_PATH)
    add_definitions(-DFAST_PATH)
endif()

if(CAS_FIND_RING_OFFSETS)
    add_definitions(-DCAS_FIND_RING_OFFSETS)
endif()

if(CAS_FIND_COMPRESS_VALUE)
    add_definitions(-DCAS_FIND_COMPRESS_VALUE)
endif()

if(CAS_FIND_KSHIFT)
    add_definitions(-DCAS_FIND_KSHIFT)
endif()

if(CAS_FIND_SCALAR_PACK)
    add_definitions(-DCAS_FIND_SCALAR_PACK)
endif()

if(DEEP_VECTORIZATION)
    add_definitions(-DDEEP_VECTORIZATION)
endif()

# insert_batch fast path with a split insert queue: {key, value} ring + 32-bit hash ring, 4-entry
# block pop (one 64 B + one 16 B load) and block push per step (needs DEEP_VECTORIZATION)
option(DEEP_VEC_INSERT "insert_batch: split {key,value}/hash insert queue, deep pop/push of 4 entries" OFF)
if(DEEP_VEC_INSERT)
    add_definitions(-DDEEP_VEC_INSERT)
endif()
# insert: dequeue-time prefetchw distance in queue slots (empty = 8, as before)
set(INS_PF_DIST "" CACHE STRING "insert_batch: prefetchw the bucket this many queue slots ahead (empty = 8)")
if(NOT INS_PF_DIST STREQUAL "")
    add_definitions(-DINS_PF_DIST=${INS_PF_DIST})
endif()
# 0 = the 4 hashes come from one 16 B load and are extracted from the register; 1 = each hash is read
# from the hash ring by the andn that computes its bucket offset (A/B of the deep insert pop)
set(DEEP_INS_HASH_SCALAR "" CACHE STRING "deep insert pop: 1 = per-entry hash loads instead of one 16 B load")
if(DEEP_INS_HASH_SCALAR STREQUAL "1")
    add_definitions(-DDEEP_INS_HASH_SCALAR)
endif()

# deep find pop: RES128 = each hit's 16 B result stored on its own (instead of 4 assembled into one 64 B store);
# KADD = the value-lane compress mask (hit << 1) by kaddb instead of kshiftlb
option(DEEP_FIND_RES128 "deep find pop: one 16 B result store per hit" OFF)
if(DEEP_FIND_RES128)
    add_definitions(-DDEEP_FIND_RES128)
endif()
option(DEEP_FIND_KADD "deep find pop: value-lane mask by kaddb" OFF)
if(DEEP_FIND_KADD)
    add_definitions(-DDEEP_FIND_KADD)
endif()

# PLAN.md A/B switches (asm_study): deep find bucket offset by plain C `&` instead of the BMI1 andn asm;
# deep find key compare via {1to8} memory broadcast; scalar find result as one 16 B store
option(DEEP_FIND_PLAIN_AND "deep find: bucket offset (h & bmask) << 4 in C instead of the andn asm" OFF)
if(DEEP_FIND_PLAIN_AND)
    add_definitions(-DDEEP_FIND_PLAIN_AND)
endif()
option(DEEP_FIND_EMBCAST "deep find pop: key compare with a {1to8} memory-broadcast operand" OFF)
# find_batch_best_scalar: D_best (find_batch_d_best) with the vector instructions replaced by scalar ones.
# Needs D_best's flags; turns on DEEP_FIND_READABLE too (the pointer ring needs its 2x-aligned allocation).
option(DEEP_FIND_SCALAR "find_batch: D_best written with scalar loads/compares/stores (no AVX in the find loop)" OFF)
if(DEEP_FIND_SCALAR)
    add_definitions(-DDEEP_FIND_SCALAR -DDEEP_FIND_READABLE)
endif()
# find_batch_best_scalar with only the bucket compare in AVX-512 (zmm load + vpcmpuq); implies DEEP_FIND_SCALAR.
option(DEEP_FIND_SCALAR_VCMP "find_batch: the scalar D_best with the bucket compare as one zmm load + vpcmpuq" OFF)
if(DEEP_FIND_SCALAR_VCMP)
    add_definitions(-DDEEP_FIND_SCALAR -DDEEP_FIND_SCALAR_VCMP -DDEEP_FIND_READABLE)
endif()
option(DEEP_FIND_SCALAR_CMOV "find_batch: the scalar D_best with a branch-free (cmov) slot select" OFF)
if(DEEP_FIND_SCALAR_CMOV)
    add_definitions(-DDEEP_FIND_SCALAR -DDEEP_FIND_SCALAR_CMOV -DDEEP_FIND_READABLE)
endif()
option(DEEP_FIND_LP "find_batch: no buckets (16 B slots, linear walk to the cache-line end, then crc32 reprobe); scalar, no AVX" OFF)
if(DEEP_FIND_LP)
    add_definitions(-DDEEP_FIND_SCALAR -DDEEP_FIND_LP -DDEEP_FIND_READABLE)
endif()
if(DEEP_FIND_EMBCAST)
    add_definitions(-DDEEP_FIND_EMBCAST)
endif()
option(SCALAR_FIND_RES128 "scalar find (CAS_FIND_COMPRESS_VALUE): one 16 B result store per hit" OFF)
if(SCALAR_FIND_RES128)
    add_definitions(-DSCALAR_FIND_RES128)
endif()

# deep insert push: 1 = the 4 hashes as one 16 B store (built with vmovd/vpinsrd) instead of 4 dword stores
set(DEEP_INS_PUSH_H128 "" CACHE STRING "deep insert push: 1 = one 16 B store of the 4 hashes")
if(DEEP_INS_PUSH_H128 STREQUAL "1")
    add_definitions(-DDEEP_INS_PUSH_H128)
endif()

# 16 B find {key, id} and insert {key, value} arguments between the zipfian harness and
# the CAS table (ht-type 3 only), instead of the shared 24 B InsertFindArgument
option(SPLIT_ARGS "zipfian harness + CAS table: 16 B find / insert arguments" OFF)
if(SPLIT_ARGS)
    add_definitions(-DSPLIT_ARGS)
endif()

# find: L1 prefetch distance in queue slots (default 8, as before)
set(FIND_PF_DIST "" CACHE STRING "find_batch: prefetch the bucket this many queue slots ahead (empty = 8)")
if(NOT FIND_PF_DIST STREQUAL "")
    add_definitions(-DFIND_PF_DIST=${FIND_PF_DIST})
endif()

if(CAS_FIND_EMBCAST)
    add_definitions(-DCAS_FIND_EMBCAST)
endif()

if(CAS_NO_ABSTRACT)
        add_definitions(-DCAS_NO_ABSTRACT)
endif()

if(CAS_FIND_BANDWIDTH_TEST)
        add_definitions(-DCAS_FIND_BANDWIDTH_TEST)
endif()

if(READ_BEFORE_CAS)
    add_definitions(-DREAD_BEFORE_CAS)
endif()

if(REMOTE_QUEUE)
    add_definitions(-DREMOTE_QUEUE)
endif()

if(BUDDY_QUEUE)
    add_definitions(-DBUDDY_QUEUE)
endif()

# Define a single option variable with 3 choices for find_batch()
set(DRAMHiT_VARIANT "2025" CACHE STRING "Choose DRAMHiT variant: 2023, 2025, 2025_INLINE")
# Tell CMake what the valid values are (for GUIs like ccmake / cmake-gui)
set_property(CACHE DRAMHiT_VARIANT PROPERTY STRINGS 2023 2023_INLINE 2025 2025_INLINE)
# Now use it in conditions
if(DRAMHiT_VARIANT STREQUAL "2023")
    add_definitions(-DDRAMHiT_2023)
elseif(DRAMHiT_VARIANT STREQUAL "2025")
    add_definitions(-DDRAMHiT_2025)
elseif(DRAMHiT_VARIANT STREQUAL "2025_INLINE")
    add_definitions(-DDRAMHiT_2025_INLINED)
    add_definitions(-DBUCKETIZATION)
    add_definitions(-DCAS_SIMD)
elseif(DRAMHiT_VARIANT STREQUAL "2023_INLINE")
    add_definitions(-DDRAMHiT_2023_INLINED)
    add_definitions(-DBUCKETIZATION)
    add_definitions(-DCAS_SIMD)
else()
    message(FATAL_ERROR "Invalid DRAMHiT_VARIANT: ${DRAMHiT_VARIANT}")
endif()

# Define a single option variable with X choices for PREFETCH
set(PREFETCH "DOUBLE" CACHE STRING "Choose PREFETCH: DOUBLE, L1, L2, L3, NTA, NONE")
# Tell CMake what the valid values are (for GUIs like ccmake / cmake-gui)
set_property(CACHE PREFETCH PROPERTY STRINGS DOUBLE L1 L2 L3 NTA NONE)
# Map PREFETCH choice into compiler definitions
if(PREFETCH STREQUAL "DOUBLE")
    add_definitions(-DDOUBLE_PREFETCH)
elseif(PREFETCH STREQUAL "L1")
    add_definitions(-DL1_PREFETCH)
elseif(PREFETCH STREQUAL "L2")
    add_definitions(-DL2_PREFETCH)
elseif(PREFETCH STREQUAL "L3")
    add_definitions(-DL3_PREFETCH)
elseif(PREFETCH STREQUAL "NTA")
    add_definitions(-DNTA_PREFETCH)
elseif(PREFETCH STREQUAL "NONE")
    add_definitions(-DNONE_PREFETCH)
else()
    message(FATAL_ERROR "Invalid PREFETCH option: ${PREFETCH}")
endif()

# PREFETCH above drives both sides of the cas hashtable. CAS_PREFETCH_INSERTION
# splits the insert side back out so the build phase can be tuned on its own:
#   DOUBLE     prefetcht1 when the entry is queued, prefetchw when it is
#              dequeued -- two prefetches per insert.
#   PREFETCHW  one prefetchw, issued when the entry is queued.
#   PREFETCHT1_ONLY
#              DOUBLE without the dequeue-time prefetchw: one prefetcht1 when
#              the entry is queued, and nothing else.
#   NONE       no software prefetch on the insert path.
#   AUTO       (default) follow PREFETCH, which is what the knob did before it
#              existed: DOUBLE -> DOUBLE, NONE -> NONE, anything else ->
#              PREFETCHW. Keeps every existing -DPREFETCH= command line, and
#              the numbers collected with one, reproducible.
set(CAS_PREFETCH_INSERTION "AUTO" CACHE STRING
    "Choose cas insert-path prefetch: AUTO, DOUBLE, PREFETCHW, PREFETCHT1_ONLY, NONE")
set_property(CACHE CAS_PREFETCH_INSERTION PROPERTY STRINGS AUTO DOUBLE PREFETCHW PREFETCHT1_ONLY NONE)

set(_cas_insert_prefetch "${CAS_PREFETCH_INSERTION}")
if(_cas_insert_prefetch STREQUAL "AUTO")
    if(PREFETCH STREQUAL "DOUBLE")
        set(_cas_insert_prefetch "DOUBLE")
    elseif(PREFETCH STREQUAL "NONE")
        set(_cas_insert_prefetch "NONE")
    else()
        set(_cas_insert_prefetch "PREFETCHW")
    endif()
endif()

if(_cas_insert_prefetch STREQUAL "DOUBLE")
    add_definitions(-DCAS_INSERT_PREFETCH_DOUBLE)
elseif(_cas_insert_prefetch STREQUAL "PREFETCHW")
    add_definitions(-DCAS_INSERT_PREFETCH_PREFETCHW)
elseif(_cas_insert_prefetch STREQUAL "PREFETCHT1_ONLY")
    add_definitions(-DCAS_INSERT_PREFETCHT1_ONLY)
elseif(_cas_insert_prefetch STREQUAL "NONE")
    add_definitions(-DCAS_INSERT_PREFETCH_NONE)
else()
    message(FATAL_ERROR "Invalid CAS_PREFETCH_INSERTION option: ${CAS_PREFETCH_INSERTION}")
endif()
message(STATUS "cas insert-path prefetch: ${_cas_insert_prefetch} "
               "(CAS_PREFETCH_INSERTION=${CAS_PREFETCH_INSERTION}, PREFETCH=${PREFETCH})")


if(BUCKETIZATION)
    add_definitions(-DBUCKETIZATION)
endif()

# Check g++ version
if(CMAKE_CXX_COMPILER_ID STREQUAL GNU AND CMAKE_CXX_COMPILER_VERSION VERSION_LESS 8.0)
    message(FATAL_ERROR "g++ must be version 8.0 or above")
endif()

# Setup default build type to release with debug information
if (NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "RelWithDebInfo" CACHE STRING "" FORCE)
  endif()
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")

find_package(Threads REQUIRED)
find_package(Boost 1.67 REQUIRED program_options)

# Set up toolchain
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Export compile commands for clang-tidy
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# -march target. "native" on a cpu the compiler does not know (gcc 11 on Emerald
# Rapids) falls back to an older arch with generic tuning; set e.g.
# -DMARCH=sapphirerapids to get the same code as on the Xeon Max.
set(MARCH "native" CACHE STRING "value passed to -march=")
add_compile_options(
    -O3
    -Wall
    -march=${MARCH}
    -fcf-protection=none
    -fno-stack-protector
    -funroll-all-loops
    #-rdynamic
    #-mpreferred-stack-boundary=6
)
# Enable lto
set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)

# A standalone library without any of the benchmarking/application code.
add_library(dramhit_lib
    "src/hashtables/kvtypes.cpp"
    "src/input_reader/eth_rel_gen.cpp"
    "src/types.cpp"
    "src/zipf_distribution.cpp"
    #"src/misc_lib.cpp"
)
target_include_directories(dramhit_lib PUBLIC include lib/plog/include/ lib)
target_link_libraries(dramhit_lib PRIVATE
    eth_hashjoin
    numa
)




if(BUILD_APP)
    # Build all the source files for the executable.
    add_executable(dramhit
        "src/tests/queue_tests.cpp"
        "src/tests/zipfian_test.cpp"
        "src/tests/prefetch_tests.cpp"
        "src/tests/cachemiss_test.cpp"
        "src/tests/kmer_tests.cpp"
        "src/tests/hashjoin_test.cpp"
        "src/tests/bandwidth_test.cpp"
        "src/tests/uniform_test.cpp"
        "src/tests/rw_ratio.cpp"
        "src/tests/synth_test.cpp"
        "src/misc_lib.cpp"
        "src/xorwow.cpp"
        "src/Application.cpp"
        "src/dramhit.cpp"
        "src/zipf_distribution.cpp"
        "src/Latency.cpp"
    )

    # Add subdirectory
    target_link_directories(dramhit PRIVATE lib/)
    target_link_libraries(dramhit PRIVATE
        dramhit_lib
        fnv
        xxhash
        cityhash
        capstone
        boost_program_options
        Threads::Threads
    )

    if(GROWT)
        #if find fails, scripts/install_tbb.sh
        list(APPEND CMAKE_PREFIX_PATH "${CMAKE_CURRENT_SOURCE_DIR}/growt/oneapi-tbb-2022.2.0/lib/cmake/tbb")
        find_package(TBB REQUIRED)
        if (NOT TBB_FOUND)
            message(FATAL_ERROR "TBB not found. Run scripts/install_tbb.sh to install it.")
        endif()
        add_definitions(-DGROWT)
        target_include_directories(dramhit PUBLIC growt ${CMAKE_CURRENT_SOURCE_DIR}/growt/oneapi-tbb-2022.2.0/include/)
        target_link_libraries(dramhit PRIVATE TBB::tbb TBB::tbbmalloc)
    endif()

    if(CLHT)
        # LINK CLHT
        # Include external headers
        include_directories(${CMAKE_CURRENT_SOURCE_DIR}/CLHT/external/include ${CMAKE_CURRENT_SOURCE_DIR}/CLHT/include)
        # Link external prebuilt libraries
        link_directories(${CMAKE_CURRENT_SOURCE_DIR}/CLHT/external/lib)
        # Link CLHT and other prebuilt libraries to dramhit
        target_link_libraries(dramhit PRIVATE
            ${CMAKE_CURRENT_SOURCE_DIR}/CLHT/libclht.a
            ${CMAKE_CURRENT_SOURCE_DIR}/CLHT/external/lib/libssmem.a
            ${CMAKE_CURRENT_SOURCE_DIR}/CLHT/external/lib/libsspfd.a
        )
        # required by clht
        add_definitions(-DCORES_PER_SOCKET=64)
        add_definitions(-DNUMBER_OF_SOCKETS=2)
        add_definitions(-DCACHE_LINE_SIZE=64)
        add_definitions(-DCLHT)
    endif()



endif()

# Declare include directory.
include_directories(include/ lib/ lib/cityhash/src/)

# Declare string type options.
set(hasher_types city crc xxhash wyhash citycrc xxhash3 fnv direct_index)


set(HASHER "crc" CACHE STRING "Hasher")
#set(HASHER "direct_index" CACHE STRING "Hasher")
set_property(CACHE HASHER PROPERTY STRINGS ${hasher_types})
if (NOT HASHER IN_LIST hasher_types)
    message(FATAL_ERROR "hasher type must be one of: ${hasher_types}; but get ${HASHER}")
else()
    message(WARNING "Hasher type selected was: ${HASHER}")
endif()

if(FAST_RANGE)
    message(WARNING "fastrange on")
    add_definitions(-DFAST_RANGE)
endif()

if(PART_ID)
    message(WARNING "part_id enabled")
    add_definitions(-DPART_ID)
endif()

if(UNIFORM_PROBING)
    message(WARNING "uniform hashtable")
    add_definitions(-DUNIFORM_HT_SUPPORT)
endif()

if(AVX_SUPPORT)
    message(WARNING "SIMD supported, you may set BRANCH variable to simd")
    add_definitions(-DAVX_SUPPORT)
else()
    message(WARNING "SIMD not supported")
endif()

set(branch_types simd cmov branched)

if(AVX_SUPPORT)
    set(BRANCH branched CACHE STRING "Branch style")
else()
    set(BRANCH cmov CACHE STRING "Branch style")
endif()

set_property(CACHE BRANCH PROPERTY STRINGS ${branch_types})
if (NOT BRANCH IN_LIST branch_types)
    message(FATAL_ERROR "branching type must be one of: ${branch_types}")
else()
    message(WARNING "Branch type selected was: ${BRANCH}")
endif()



set(experiments none prefetch_only nop_insert insert_dry_run aggr_kv_write_key_only)
set(experiment none CACHE STRING "Benchmarking experiment")
set_property(CACHE experiment PROPERTY STRINGS ${experiments})
if (NOT experiment IN_LIST experiments)
    message(FATAL_ERROR "experiment must be one of: ${experiments}")
else()
    message(WARNING "Building for experiment: ${experiment}")
    if (NOT experiment STREQUAL none AND NOT BRANCH STREQUAL branched)
        message(FATAL_ERROR "Branchless insertion not supported by all experiments")
    endif()
    add_definitions(-DDRAMHIT_ACTIVE_EXPERIMENT=experiment_type::${experiment})
endif()

set(KEY_LEN "8" CACHE STRING "Size of key/value for join benchmarks in bytes")
add_definitions(-DKEY_LEN=${KEY_LEN})

if(KEY_LEN STREQUAL 8)
add_definitions(-DKEY_8B)
endif()

set(KMER_LEN "8" CACHE STRING "The K in KMer")
add_definitions(-DKMER_LEN=${KMER_LEN})

# if(ZIPF_FAST)
#     message(WARNING "Using fast zipfian")
#     add_definitions(-DZIPF_FAST)
# endif()

if(XORWOW)
    message(WARNING "Xorwow synthetic tests")
    add_definitions(-DXORWOW)
    add_definitions(-DBQ_TESTS_INSERT_XORWOW_NEW)
endif()

if(BQ_ZIPFIAN)
    message(WARNING "Zipfian Bqueues")
    add_definitions(-DBQ_TESTS_INSERT_ZIPFIAN)
endif()

if(BQ_ZIPFIAN_LOCAL)
    message(WARNING "Zipfian Bqueues")
    add_definitions(-DBQ_TESTS_INSERT_ZIPFIAN_LOCAL)
endif()


if(BRANCH STREQUAL "simd")
    add_definitions(-DBRANCHLESS_SIMD)
    add_definitions(-DCAS_SIMD)
    add_definitions(-DBUCKETIZATION)
elseif(BRANCH STREQUAL "cmov")
    add_definitions(-DBRANCHLESS_CMOVE)
elseif(BRANCH STREQUAL "branched")
endif()

if(HASHER STREQUAL "city")
    add_definitions(-DCITY_HASH)
elseif(HASHER STREQUAL "xxhash")
    add_definitions(-DXX_HASH)
elseif(HASHER STREQUAL "xxhash3")
    add_definitions(-DXX_HASH_3)
elseif(HASHER STREQUAL "fnv")
    add_definitions(-DFNV_HASH)
elseif(HASHER STREQUAL "crc")
    add_definitions(-DCRC_HASH)
elseif(HASHER STREQUAL "direct_index")
    add_definitions(-DDIRECT_INDEX)
elseif(HASHER STREQUAL "citycrc")
    add_definitions(-DCITY_CRC_HASH)
elseif(HASHER STREQUAL "wyhash")
    add_definitions(-DWYHASH)
endif()


# Benchmark backend

set(BENCHMARK_BACKEND "NONE" CACHE STRING "Benchmark backend to use (PERFCPP, PCM, LEGACY_PAPI, HIGH_LEVEL_PAPI, VTUNE, NONE)")

set(VALID_BACKENDS PERFCPP PCM LEGACY_PAPI HIGH_LEVEL_PAPI VTUNE NONE)

list(FIND VALID_BACKENDS ${BENCHMARK_BACKEND} BACKEND_INDEX)
if(BENCHMARK_BACKEND AND BACKEND_INDEX EQUAL -1)
    message(STATUS "No benchmarking backend selected.")
elseif(BENCHMARK_BACKEND)
    message(STATUS "Selected benchmarking backend: ${BENCHMARK_BACKEND}")
else()
    message(STATUS "No benchmarking backend selected.")
endif()

if (BENCHMARK_BACKEND STREQUAL "LEGACY_PAPI")
    message(WARNING "PAPI support is currently broken!")
    target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE papi)
    target_link_directories(${CMAKE_PROJECT_NAME} PRIVATE papi/src/)
    include_directories(papi/src/)
    add_definitions(-DWITH_PAPI_LIB)
elseif (BENCHMARK_BACKEND STREQUAL "HIGH_LEVEL_PAPI")
    message(WARNING "Enabled high-level PAPI support")
    target_link_directories(${CMAKE_PROJECT_NAME} PRIVATE papi/src/)
    target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE papi)
    include_directories(papi/src/)
    add_definitions(-DENABLE_HIGH_LEVEL_PAPI)
elseif (BENCHMARK_BACKEND STREQUAL "PCM")
    set(PCM_LIB_PATH "${CMAKE_SOURCE_DIR}/pcm/build/src/libpcm.a")
    set(PCM_INCLUDE_PATH "${CMAKE_SOURCE_DIR}/pcm/src/")

    if (NOT EXISTS ${PCM_LIB_PATH})
        message(STATUS "libpcm.a not found. Running PCM build script...")

        # Run your PCM build script (make sure it's executable)
        execute_process(
            COMMAND ${CMAKE_SOURCE_DIR}/scripts/build_pcm.sh
            WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}/scripts
            RESULT_VARIABLE PCM_BUILD_RESULT
        )

        if (NOT PCM_BUILD_RESULT EQUAL 0)
            message(FATAL_ERROR "PCM build script failed with exit code ${PCM_BUILD_RESULT}")
        endif()
    endif()

    message(WARNING "Building with intel pcm from ${PCM_LIB_PATH}")

    target_link_libraries(dramhit PRIVATE ${PCM_LIB_PATH})
    target_include_directories(dramhit PRIVATE ${PCM_INCLUDE_PATH})

    add_definitions(-DWITH_PCM)
elseif (BENCHMARK_BACKEND STREQUAL "PERFCPP")
    message(WARNING "Building with perf-cpp from ${CMAKE_CURRENT_BINARY_DIR}")

    # Add the perf-cpp subdirectory (make sure the path to the perf-cpp source is correct)
    add_subdirectory(${CMAKE_SOURCE_DIR}/perf-cpp ${CMAKE_CURRENT_BINARY_DIR}/perf-cpp-build)

    # Include perf-cpp headers
    target_include_directories(dramhit PRIVATE ${CMAKE_SOURCE_DIR}/perf-cpp/include)

    # Link perf-cpp static library
    target_link_libraries(dramhit PRIVATE perf-cpp)

    # Add the define for using perf-cpp
    add_definitions(-DWITH_PERFCPP)
elseif (BENCHMARK_BACKEND STREQUAL "VTUNE")
    if (NOT VTUNE_ROOT)
        set(VTUNE_ROOT "/opt/intel/oneapi/vtune/latest/")
    endif ()

    message(WARNING "Using VTUNE_ROOT: ${VTUNE_ROOT}")

    find_file(ITT_HEADER NAMES "ittnotify.h" PATHS "${VTUNE_ROOT}/include/")
    find_file(ITT_LIB NAMES "libittnotify.a" PATHS "${VTUNE_ROOT}/lib64/")

    if (ITT_HEADER STREQUAL "ITT_HEADER-NOTFOUND" OR ITT_LIB STREQUAL "ITT_LIB-NOTFOUND")
        message(FATAL_ERROR "Could not find itt libs/headers! Check ${VTUNE_ROOT} directory")
    endif ()

    message(WARNING "Building with vtune")
    include_directories(${VTUNE_ROOT}/include/)
    target_link_libraries(dramhit PRIVATE ${VTUNE_ROOT}/lib64/libittnotify.a dl)
    add_definitions(-DWITH_VTUNE_LIB)
endif ()

if (NOT AGGR)
    add_definitions(-DNOAGGR)
endif ()

if (BQUEUE)
    message(WARNING "Enabling bqueues")
    add_definitions(-DBQ_TESTS_DO_HT_INSERTS)
    #add_definitions(-DBQ_KEY_UPPER_BITS_HAS_HASH)
endif()

if (CALC_STATS)
    message(WARNING "Enabling CALC_STATS")
    add_definitions(-DCALC_STATS)
endif()

if (SANITIZE)
    message(WARNING "Enabling ASAN")
    add_compile_options(-fsanitize=address)
    add_link_options(-fsanitize=address)
endif()

if (LATENCY_COLLECTION)
    message(WARNING "Latency collection enabled")
    add_definitions(-DLATENCY_COLLECTION)
endif()

if (BQ_KMER_TEST)
    message(WARNING "Bqueue kmer test")
    add_definitions(-DBQUEUE_KMER_TEST)
endif()
# Copied from https://github.com/mars-research/kmer-counting-hash-table/blob/129b03a50fa86497f971b43ba91841d830a07faf/Makefile#L32
add_definitions(-D__MMAP_FILE)
add_definitions(-DSERIAL_SCAN)
add_definitions(-DPREFETCH_WITH_PREFETCH_INSTR)
#add_definitions(-DCONFIG_ALIGN_BQUEUE_METADATA)
add_definitions(-DCONFIG_BQUEUE_SECTION)
# add_definitions(-DCONFIG_NUMA_AFFINITY)
# add_definitions(-DXX_HASH)
# add_definitions(-DTOUCH_DEPENDENCY)
# add_definitions(-DXORWOW_SCAN)
# add_definitions(-DSAME_KMER)
# add_definitions(-DPREFETCH_TWOLINE)
# add_definitions(-DPREFETCH_WITH_WRITE)
# add_definitions(-DPREFETCH_RUN)
# add_definitions(-DBQ_TESTS_INSERT_XORWOW)
# add_definitions(-DCHAR_ARRAY_PARSE_BUFFER)
# add_definitions(-DNO_CORNER_CASES)
# add_definitions(-DBQ_TESTS_USE_HALT)
# add_definitions(-DUSE_ATOMICS)

# Import 3p libraries
add_subdirectory(lib)

if (BUILD_TESTING)
    enable_testing()
    add_subdirectory(unittests)
endif()

if (BUILD_EXAMPLE)
    add_subdirectory(examples)
endif()
