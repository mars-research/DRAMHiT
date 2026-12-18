// DRAFT, not built or run. Intel DSA (Data Streaming Accelerator, SPR / Xeon Max) as a
// "bucket gather engine" for CasHT::find_batch (DEEP_VECTORIZATION path).
//
// What DSA can and cannot do for a hash-table find
//   - No indirection, no compare-and-branch on data: it cannot hash, probe or compare keys.
//     The only "search" op, Compare Pattern, returns the first offset that does NOT equal an
//     8 B pattern (useful for scanning for empty slots, not for key == x).
//   - What it can do: a batch of up to 1024 independent 64 B memmoves (src = bucket line
//     in HBM, dst = a staging slot), with Cache Control so the dst lines land in LLC, and one
//     completion record per batch. That is a hardware gather of buckets into the LLC.
//   So the plan: the core hashes and writes descriptors, DSA gathers the buckets, and the core
//   probes the staged copies (LLC hits, then L1 by prefetcht0) with the existing AVX-512 compare.
//   Misses and reprobes go to the normal find queue.
//
// Why it might help (see report-bwgap.md / report-fbfull.md):
//   - dramblast is not limited by outstanding misses (~25 L2 misses per thread, same as bw_t1). It is limited
//     by cycles per line (32 vs 26) and by the clock under the 350 W limit. DSA helps only if a
//     DSA-served line costs the core fewer cycles/instructions than a core-served line, or
//     if it adds lines on top of the cores' own (DSA misses do not use any core's LFB or L2 queue).
//   - Risks: (1) per-descriptor rate. 64 B ops sit at DSA's per-descriptor floor; even at
//     ~1e8 desc/s per device x 4 devices/socket that is ~25 GB/s, about 10% of 270 GB/s. It
//     helps as a side channel, not as a replacement. MEASURE FIRST (step 0 below). (2) a
//     descriptor is 64 B written per 64 B fetched: the store work is about the same as a find-queue push.
//     (3) DSA power comes out of the same package budget.
//
// Step 0 (microbench before any of this): dsa_gather_bench = N threads, each submitting
// batches of B random 64 B HBM->LLC memmoves from a dedicated WQ, while the other cores
// run bandwidth -inst double. Report: desc/s per device, socket GB/s total vs cores alone.
// If the total does not rise above ~400 GB/s, or desc/s < ~5e7 per device, stop here.

#pragma once
#include <immintrin.h>
#include <linux/idxd.h>  // struct dsa_hw_desc, dsa_completion_record, DSA_OPCODE_*, IDXD_OP_FLAG_*
#include <sys/mman.h>
#include <fcntl.h>
#include <cstdint>
#include <cstring>

namespace kvstore::dsa {

// ---- portal: one dedicated WQ per thread (/dev/dsa/wqD.Q, set up with accel-config:
//      mode=dedicated, block_on_fault=0, priority high; table memory is hugepage + pinned so
//      no page faults; with ATS/SVM the descriptors use virtual addresses (PASID)).
struct Portal {
  void *reg = nullptr;
  bool open(const char *wq_path) {
    int fd = ::open(wq_path, O_RDWR);
    if (fd < 0) return false;
    reg = mmap(nullptr, 0x1000, PROT_WRITE, MAP_SHARED | MAP_POPULATE, fd, 0);
    ::close(fd);
    return reg != MAP_FAILED;
  }
  // dedicated WQ: MOVDIR64B (posted, ~1 store); shared WQ would use ENQCMD + retry on ZF
  inline void submit(const dsa_hw_desc *d) const {
    _mm_sfence();  // descriptor list + staging writes visible before the doorbell
    _movdir64b(reg, d);
  }
};

// ---- one in-flight gather: G buckets fetched into G staging lines
template <uint32_t G>  // G = keys per DSA batch (32..128; amortizes the batch descriptor)
struct alignas(64) Gather {
  dsa_hw_desc desc[G];                        // 64 B each, the memmove descriptors
  alignas(64) uint8_t stage[G][64];           // dst lines (DSA CC flag -> allocated in LLC)
  alignas(32) dsa_completion_record comp;     // batch completion (status != 0 when done)
  alignas(64) dsa_hw_desc batch;
  FQE ent[G];                                 // {key, hash, key_id} of each gathered key
  uint32_t n;
};

// ---- the gather ring: D batches in flight per thread (D x G ~ covers HBM latency x DSA rate)
template <uint32_t G, uint32_t D, class HT>
class DsaFinder {
  Portal portal_;
  Gather<G> ring_[D];
  uint32_t sub_ = 0, done_ = 0;  // submitted / consumed batch counters
  HT *ht_;

 public:
  explicit DsaFinder(HT *ht, const char *wq) : ht_(ht) {
    portal_.open(wq);
    for (auto &g : ring_) {
      std::memset(&g, 0, sizeof g);
      for (uint32_t i = 0; i < G; i++) {  // fixed fields written once, only src changes per use
        g.desc[i].opcode = DSA_OPCODE_MEMMOVE;
        g.desc[i].flags = IDXD_OP_FLAG_CC;  // dst write allocates in LLC (cache control)
        g.desc[i].dst_addr = (uint64_t)g.stage[i];
        g.desc[i].xfer_size = 64;
        // no per-descriptor completion record: only the batch reports
      }
      g.batch.opcode = DSA_OPCODE_BATCH;
      g.batch.flags = IDXD_OP_FLAG_RCR | IDXD_OP_FLAG_CRAV;
      g.batch.desc_list_addr = (uint64_t)g.desc;
      g.batch.completion_addr = (uint64_t)&g.comp;
    }
  }

  // Producer half: hash G keys, fill only src_addr, ring the doorbell once.
  // Per key on the core: crc32 + andn/shl + one 8 B store into the descriptor + one 16 B
  // FQE store (compare: today's push = crc32 + prefetcht2 + 16 B queue store). The prefetch
  // turns into the src store, so this is about the same instruction count, minus the prefetch uop.
  template <class Arg>
  inline bool try_submit(const Arg *k) {
    if (sub_ - done_ == D) return false;  // ring full: caller uses the core path for these keys
    Gather<G> &g = ring_[sub_ % D];
#pragma GCC unroll 8
    for (uint32_t i = 0; i < G; i++) {
      const uint32_t h = (uint32_t)_mm_crc32_u64(0xffffffff, k[i].key);
      g.desc[i].src_addr = (uint64_t)&HT::hashtable[h & HT::bmask()];
      g.ent[i] = FQE{k[i].key, h, k[i].id};
    }
    g.comp.status = 0;
    g.batch.desc_count = G;
    portal_.submit(&g.batch);
    sub_++;
    return true;
  }

  // Consumer half: poll the oldest batch (one load of a line that DSA writes when done:
  // no spinning, return if not ready). Probe the staged lines with the same AVX-512 code as the
  // deep pop; a key not resolved inside its staged bucket (bucket full, no empty slot) goes
  // to the normal find queue (ht_->push_reprobe) with the next hash, as the deep pop does.
  inline uint32_t try_drain(FindResult *&out, uint32_t &not_found) {
    if (done_ == sub_) return 0;
    Gather<G> &g = ring_[done_ % D];
    const uint8_t st = *(volatile uint8_t *)&g.comp.status;
    if (st == 0) return 0;  // still in flight
    if (st != DSA_COMP_SUCCESS) [[unlikely]] {
      // partial: comp.bytes_completed / desc index -> redo the rest on the core path
      for (uint32_t i = 0; i < g.n; i++) ht_->push_find_queue(g.ent[i]);
      done_++;
      return 0;
    }
    for (uint32_t i = 0; i < G; i += 8)
      for (uint32_t j = 0; j < 8 && i + j < G; j++) _mm_prefetch((const char *)g.stage[i + j], _MM_HINT_T0);

    const __m512i zero = _mm512_setzero_si512();
    for (uint32_t i = 0; i < G; i++) {
      const __m512i line = _mm512_load_si512(g.stage[i]);  // LLC/L1 hit, not HBM
      const __mmask8 hit = _mm512_mask_cmpeq_epu64_mask(HT::KEYMSK, line, _mm512_set1_epi64(g.ent[i].key));
      if (hit) [[likely]] {
        const __m128i v = _mm512_castsi512_si128(_mm512_maskz_compress_epi64(_kshiftli_mask8(hit, 1), line));
        _mm_storeu_si128((__m128i *)out++, _mm_unpacklo_epi64(_mm_cvtsi32_si128((int)g.ent[i].key_id), v));
      } else if (_mm512_mask_cmpeq_epu64_mask(HT::KEYMSK, line, zero)) {
        not_found++;
      } else {
        ht_->push_reprobe(g.ent[i]);  // next bucket via the core path (rare at the paper's fills)
      }
    }
    done_++;
    return G;
  }
};

// ---- integration into find_batch_impl (hybrid split)
// Keep the deep-vectorized core path as is and send a fraction of batches to DSA:
//
//   for (batch of 4*k args) {
//     if (++ctr % RATIO == 0 && dsa.try_submit(dp))   // RATIO tuned from step 0's desc/s
//       dp += G, continue;
//     ... existing deep pop / deep push of 4 ...
//     dsa.try_drain(vp_result, not_found);             // one status load per step
//   }
//
// Correctness: finds are reads only, so stale reads are fine under the same rules as today's
// unlocked find (the staged copy is a snapshot, just like a zmm load). Inserts racing with a
// find need the same visibility argument as a core load that was issued earlier. Note it in the paper.
//
// Variant B (cheaper on the core): drop the staging copy and use DSA only as a prefetcher, with
// memmove src=bucket, dst=a throwaway line, and CC=0 ... does NOT work: DSA reads do not fill the
// core's or the LLC's copy of src. The data has to come through dst. Keep the staging design.
//
// Variant C (worth trying first, it is simpler): DSA for the parts that are pure streams,
//   - insert phase / init: DSA_OPCODE_MEMFILL to zero the 8 GiB table (today: cores, before
//     timing; it matters for resize/rehash and hash-join build).
//   - hash join: DSA memmove of the probe-side key columns HBM->LLC ahead of find_batch (the
//     "read request keys ~3 cycles" in human.md becomes LLC/L1 hits with prefetchers off),
//     and DSA copy-out of the result arrays (the "store returning keys ~2 cycles").
//   - occupancy / fill-factor scans: DSA_OPCODE_COMPVAL (compare pattern = 0) over the table.

}  // namespace kvstore::dsa
