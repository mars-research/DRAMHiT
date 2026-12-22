/// Compare-and-swap(CAS) with linear probing hashtable based off of
/// the folklore HT https://arxiv.org/pdf/1601.04017.pdf
/// Key and values are stored directly in the table.
/// CASHashtable is not parititioned, meaning that there will be
/// at max one instance of it. All threads will share the same
/// instance.
/// The original one is called the casht and the one we modified with
/// batching + prefetching though is called casht++.
// TODO bloom filters for high frequency kmers?

#ifndef HASHTABLES_CAS_KHT_HPP
#define HASHTABLES_CAS_KHT_HPP

#include <sys/mman.h>
#include <unistd.h>
#include <xmmintrin.h>

#include <atomic>
#include <cassert>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <iostream>
#include <mutex>
#include <type_traits>

#include "constants.hpp"
#include "hasher.hpp"
#include "helper.hpp"
#include "ht_helper.hpp"
#include "plog/Log.h"
#include "sync.h"
#include "xorwow.hpp"

// The find queue uses 16 B entries {key, 32-bit hash, key_id} (CAS_FIND_QUEUE16)
// wherever that is exact: 8 B keys; with uniform probing the probe chain is seeded
// by crc32, whose values are 32 bits. Otherwise (other key sizes or hashers, the
// non-SIMD find, latency collection) the find queue keeps the 32 B ItemQueue.
#if (KEY_LEN == 8) && defined(CAS_SIMD) && !defined(LATENCY_COLLECTION) && \
    (defined(CRC_HASH) || !defined(UNIFORM_HT_SUPPORT))
#define CAS_FIND_QUEUE16
#endif

// DEEP_VEC_INSERT: the insert queue is two rings of the same length, {key, value} (16 B) and the
// entry's 32-bit hash (4 B), so 4 entries are one 64 B load plus one 16 B load.
#ifdef DEEP_VEC_INSERT
#if !defined(DEEP_VECTORIZATION) || !defined(CAS_FIND_QUEUE16) || !defined(BUCKETIZATION) || \
    !defined(CAS_INSERT_PREFETCH_DOUBLE)
#error "DEEP_VEC_INSERT needs DEEP_VECTORIZATION (16 B find queue), BUCKETIZATION and CAS_PREFETCH_INSERTION=DOUBLE"
#endif
#endif
#ifdef INS_PF_DIST
#define PREFETCH_INSERT_DEEP_DISTANCE INS_PF_DIST
#else
#define PREFETCH_INSERT_DEEP_DISTANCE 8
#endif

namespace kmercounter {


template <typename KV, typename KVQ>
class CASHashTable : public BaseHashTable {
 public:
  /// The global instance is shared by all threads.
  static KV *hashtable;
  /// A dedicated slot for the empty value.
  static uint64_t empty_slot_;
  /// True if the empty value is inserted.
  static bool empty_slot_exists_;

  /// File descriptor backs the memory
  int fd;
  int id;
  size_t data_length, key_length;
  const static uint64_t CACHELINE_SIZE = 64;
  const static uint64_t KV_IN_CACHELINE = CACHELINE_SIZE / sizeof(KV);
  const static uint64_t KEYS_IN_CACHELINE_MASK =
      (CACHELINE_SIZE / sizeof(KV)) - 1;

  uint8_t tid;
  uint8_t cpuid;

  uint32_t find_queue_sz;
  uint32_t insert_queue_sz;
  uint32_t INSERT_QUEUE_SZ_MASK;
  uint32_t FIND_QUEUE_SZ_MASK;
  uint64_t HT_BUCKET_MASK;

  // Bits of the hash that select the slot index. DEEP_HASH_X8: bits 1.. instead of 0.., so that
  // hash & (HT_BUCKET_MASK << 1) is the bucket index * 2 and a bucket's address is table + that * 8:
  // a scaled addressing mode, no shift (see find_batch_d_lean). Insert and find must agree on this.
  static inline uint64_t hash_idx(uint64_t h) {
#ifdef DEEP_HASH_X8
    return h >> 1;
#else
    return h;
#endif
  }

#ifdef CAS_FIND_QUEUE16
  // 16 B find-queue entry: {key, hash, key_id}. With uniform probing `hash` is the
  // full 32-bit crc32 value (crc32 results are 32 bits, so the 8 B key_hash held
  // nothing more); the bucket index is hash & HT_BUCKET_MASK, and the unmasked
  // value seeds the next probe on a reprobe. With linear probing it holds the
  // bucket index itself. Four entries fill one cache line.
  struct FindQ16 {
    key_type key;
    uint32_t hash;
    uint32_t key_id;
  };
  static_assert(sizeof(FindQ16) == 16 && offsetof(FindQ16, key_id) == 12,
                "16 B find-queue entry");
  using FQE = FindQ16;
#else
  using FQE = KVQ;
#endif

  const static __mmask8 KEYMSK = 0b01010101;
// #define KEYMSK ((__mmask8)(0b01010101))
#define PREFETCH_INSERT_NEXT_DISTANCE 8
// find: how many queue slots ahead the next bucket is prefetched into L1
// (cmake -DFIND_PF_DIST=N; must stay below the find-queue length)
#ifdef FIND_PF_DIST
#define PREFETCH_FIND_NEXT_DISTANCE FIND_PF_DIST
#else
#define PREFETCH_FIND_NEXT_DISTANCE 8
#endif

  CASHashTable(uint64_t c) : CASHashTable(c, 8, 0) {};

  CASHashTable(uint64_t c, uint32_t queue_sz, uint8_t tid)
      : fd(-1), id(1), find_head(0), find_tail(0), ins_head(0), ins_tail(0) {
    this->capacity = kmercounter::utils::next_pow2(c);
    if (capacity % KV_IN_CACHELINE != 0) {
      PLOGE.printf("Capacity %lu is not a multiple of KV_IN_CACHELINE %d\n",
                   capacity, KV_IN_CACHELINE);
      abort();
    }

    this->insert_queue_sz = this->find_queue_sz = queue_sz;

    if (find_queue_sz > 0 && find_queue_sz % 2 != 0) {
      PLOGE.printf("Queue size %lu is not a power of 2\n", find_queue_sz);
      abort();
    }

    {
      const std::lock_guard<std::mutex> lock(ht_init_mutex);

      if (!this->hashtable) {
        assert(this->ref_cnt == 0);
        this->hashtable = calloc_ht<KV>(this->capacity, this->id, &this->fd);

        PLOGI.printf(
            "Hashtable base: %p Hashtable size: %lu, %lu GB", this->hashtable,
            this->capacity,
            (this->capacity * sizeof(KV)) / (1024ULL * 1024ULL * 1024ULL));
        PLOGI.printf("queue sz: %lu, queue item sz: %d, find queue item sz: %d",
                     find_queue_sz, sizeof(KVQ), sizeof(FQE));
      }
      this->ref_cnt++;
    }

    this->tid = sched_getcpu();
    this->cpuid = tid >= 28 ? tid - 28 : tid;
    this->empty_item = this->empty_item.get_empty_key();
    this->key_length = empty_item.key_length();
    this->data_length = empty_item.data_length();

    PLOGV << "Empty item: " << this->empty_item;
#ifdef DEEP_VEC_INSERT
    this->insert_queue = nullptr;
    this->ins_kv = (InsKV *)(aligned_alloc(64, insert_queue_sz * sizeof(InsKV)));
    // the deep pop takes 4 entries and needs room for 4 pushes behind a full queue; >= 16 entries also
    // makes the hash ring a multiple of 64 B, as aligned_alloc requires
    if (insert_queue_sz < 16) {
      PLOGE.printf("DEEP_VEC_INSERT needs an insert queue of >= 16 entries (got %u)", insert_queue_sz);
      abort();
    }
    // + 64 B: the deep pop's look-ahead prefetch reads up to 3 hashes past the ring end unmasked (zeroed:
    // they only steer a prefetch)
    this->ins_h = (uint32_t *)(aligned_alloc(64, insert_queue_sz * sizeof(uint32_t) + 64));
    memset(this->ins_h + insert_queue_sz, 0, 64);
#else
    this->insert_queue =
        (KVQ *)(aligned_alloc(64, insert_queue_sz * sizeof(KVQ)));
#endif
#ifdef DEEP_FIND_LEAN
    this->alloc_mirrored_find_queue();
#elif defined(DEEP_FIND_READABLE)
    // find_batch_d_best walks the ring with pointers and wraps them by clearing one address bit: the ring
    // must be aligned to twice its size (see find_batch_d_best)
    this->find_queue = (FQE *)(aligned_alloc(2 * find_queue_sz * sizeof(FQE), 2 * find_queue_sz * sizeof(FQE)));
#else
    this->find_queue = (FQE *)(aligned_alloc(64, find_queue_sz * sizeof(FQE)));
#endif
#ifdef DEEP_FIND_LEAN
    // the ring has find_ring_slots() >= find_queue_sz slots (a whole page); head/tail wrap at that, and at most
    // find_queue_sz - 1 entries are queued
    this->FIND_QUEUE_SZ_MASK = this->find_ring_slots() - 1;
#else
    this->FIND_QUEUE_SZ_MASK = this->find_queue_sz - 1;
#endif
    this->INSERT_QUEUE_SZ_MASK = this->insert_queue_sz - 1;

    this->HT_BUCKET_MASK =
        (uint32_t)((this->capacity - 1) & ~(KEYS_IN_CACHELINE_MASK));
#ifdef DEEP_VECTORIZATION
    // the deep find path works in steps of 4 arguments
    if (config.batch_len % 4 != 0) {
      PLOGE.printf("DEEP_VECTORIZATION needs a batch length that is a multiple of 4 (got %u)",
                   (unsigned)config.batch_len);
      abort();
    }
#endif
  }

#ifdef DEEP_FIND_LEAN
  uint32_t find_ring_slots() const { return std::max<uint32_t>(find_queue_sz, 4096 / sizeof(FQE)); }

  // One physical ring mapped twice back to back: slot i and slot i + find_ring_slots() are the same memory, so
  // an entry up to a whole ring ahead of any slot is reached by a constant offset, without wrapping. Aligned
  // to 2x its size: a pointer wraps by clearing one address bit.
  void alloc_mirrored_find_queue() {
    const size_t bytes = (size_t)find_ring_slots() * sizeof(FQE);
    const int mfd = memfd_create("find_queue", 0);
    char *const area = (char *)mmap(nullptr, 4 * bytes, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (mfd < 0 || ftruncate(mfd, bytes) != 0 || area == MAP_FAILED) {
      PLOGE.printf("find queue: cannot create the mirrored ring");
      abort();
    }
    char *const base = (char *)(((uintptr_t)area + 2 * bytes - 1) & ~(uintptr_t)(2 * bytes - 1));
    for (int i = 0; i < 2; i++)
      if (mmap(base + i * bytes, bytes, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED | MAP_POPULATE, mfd, 0) ==
          MAP_FAILED) {
        PLOGE.printf("find queue: cannot map the mirrored ring");
        abort();
      }
    close(mfd);
    this->find_queue_area = area;
    this->find_queue = (FQE *)base;
  }
#endif

  ~CASHashTable() {
#ifdef DEEP_FIND_LEAN
    munmap(find_queue_area, 4 * (size_t)find_ring_slots() * sizeof(FQE));
#else
    free(find_queue);
#endif
    free(insert_queue);
#ifdef DEEP_VEC_INSERT
    free(ins_kv);
    free(ins_h);
#endif

    // Deallocate the global hashtable if ref_cnt goes down to zero.
    {
      const std::lock_guard<std::mutex> lock(ht_init_mutex);
      this->ref_cnt--;
      if (this->ref_cnt == 0) {
        free_mem<KV>(this->hashtable, this->capacity, this->id, this->fd);
        this->hashtable = nullptr;
      }
    }
  }

  void clear() override { memset(this->hashtable, 0, capacity * sizeof(KV)); }

  void prefetch_queue(QueueType qtype) override {}

  void insert_noprefetch(const void *data, collector_type *collector) override {
#ifdef LATENCY_COLLECTION
    const auto timer_start = collector->sync_start();
#endif

    uint64_t hash = this->hash((const char *)data);
    size_t idx = hash & (this->capacity - 1);  // modulo
    // size_t idx = fastrange32(hash, this->capacity);  // modulo

    KVQ *elem = const_cast<KVQ *>(reinterpret_cast<const KVQ *>(data));

    for (auto i = 0u; i < this->capacity; i++) {
      KV *curr = &this->hashtable[idx];
    retry:
      if (curr->is_empty()) {
        bool cas_res = curr->insert_cas(elem);
        if (cas_res) {
          break;
        } else {
          goto retry;
        }
      } else if (curr->compare_key(data)) {
        curr->update_cas(elem);
        break;
      } else {
        idx++;
        idx = idx & (this->capacity - 1);
      }
    }

#ifdef LATENCY_COLLECTION
    collector->sync_end(timer_start);
#endif
  }

  bool insert(const void *data) {
    cout << "Not implemented!" << endl;
    assert(false);
    return false;
  }

  inline uint32_t get_insert_queue_sz() {
    return (ins_head - ins_tail) & INSERT_QUEUE_SZ_MASK;
  }

  // overridden function for insertion
  inline void flush_if_needed(collector_type *collector) {
    size_t curr_queue_sz = get_insert_queue_sz();
#ifdef CAS_INSERT_PREFETCH_DOUBLE
    uint32_t next_tail;
    const void *next_tail_addr;
#endif
    while (curr_queue_sz > INS_FLUSH_THRESHOLD) {
#ifdef CAS_INSERT_PREFETCH_DOUBLE
      next_tail = (this->ins_tail + PREFETCH_INSERT_NEXT_DISTANCE) &
                  INSERT_QUEUE_SZ_MASK;
      next_tail_addr = &this->hashtable[this->insert_queue[next_tail].idx];
      __builtin_prefetch(next_tail_addr, true, 3);
#endif
      __insert_one(&this->insert_queue[this->ins_tail], collector);
      this->ins_tail++;
      this->ins_tail &= INSERT_QUEUE_SZ_MASK;
      curr_queue_sz = get_insert_queue_sz();
    }
    return;
  }

#ifdef DEEP_VEC_INSERT
  // the next probe's hash: crc32 of the current one (uniform probing), or the next bucket (linear)
  static inline uint32_t ins_next_hash(uint32_t h, uint32_t bmask) {
#ifdef UNIFORM_HT_SUPPORT
    (void)bmask;
    return (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)h);
#else
    return ((h & bmask) + KV_IN_CACHELINE) & bmask;
#endif
  }

  // One insert into its bucket, from registers: kv holds the entry's {key, value} in every 128-bit lane,
  // so the key compare runs against kv directly (keys are the even qwords of both) and an update is a
  // masked store of kv's value lane. Same semantics as __insert_branched: update a matching key, else
  // claim the first empty slot by CAS (walking on if it was taken meanwhile). Returns false when the
  // bucket has neither (the caller pushes the entry back with the next hash).
  static inline __attribute__((always_inline)) bool ins_entry(KV *bkt, const __m512i kv) {
    const __m512i line = _mm512_load_si512(bkt);
    const __mmask8 hit = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, kv);
    if (hit) [[likely]] {
      if constexpr (std::is_same_v<KV, Aggr_KV>) {
        // shared table: the count bump has to be atomic (see __insert_branched)
        __sync_fetch_and_add(&reinterpret_cast<uint64_t *>(bkt)[_bit_scan_forward(hit) + 1], 1);
      } else {
        // the value lane after the key: hit << 1 as hit + hit (kaddb, port 0; kshiftlb is a port-5 uop).
        // In asm: gcc folds _kadd_mask8(hit, hit) back into kshiftlb.
        __mmask8 val;
        __asm__("kaddb %1, %1, %0" : "=k"(val) : "k"(hit));
        _mm512_mask_storeu_epi64(bkt, val, kv);
      }
      return true;
    }
    const __mmask8 ept = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, _mm512_setzero_si512());
    if (!ept) return false;
    return ins_claim(bkt, _bit_scan_forward(ept) >> 1, kv);
  }

  // rare: a deep push whose 4 entries wrap the ring end (head = byte offset into the hash ring, room = bytes
  // left before its end). Out of line, so the hot path keeps no wrap addresses live.
  static __attribute__((noinline, cold)) void ins_push_wrap(char *kvb, char *hb, uint64_t head, uint64_t room,
                                                            __m512i nb, __m128i hv) {
    const __mmask8 lo = (__mmask8)((1u << (room / 2)) - 1);  // 2 qwords per entry
    _mm512_mask_storeu_epi64(kvb + 4 * head, lo, nb);
    _mm512_mask_storeu_epi64(kvb - 4 * room, (__mmask8)~lo, nb);  // masked-off lanes before the ring: not accessed
    const __mmask8 lo4 = (__mmask8)((1u << (room / 4)) - 1);
    _mm_mask_storeu_epi32(hb + head, lo4, hv);
    _mm_mask_storeu_epi32(hb - room, (__mmask8)~lo4, hv);
  }

  // rare: claim an empty slot (s = the first one seen empty) by CAS, as __insert_branched's try_insert
  static __attribute__((noinline)) bool ins_claim(KV *bkt, uint32_t s, const __m512i kv) {
    KVQ q;
    _mm_storeu_si128(reinterpret_cast<__m128i *>(&q), _mm512_castsi512_si128(kv));  // {key, value}
    for (; s < KV_IN_CACHELINE; s++) {
      KV *const curr = bkt + s;
#ifdef READ_BEFORE_CAS
      if (curr->is_empty())
#endif
        if (__sync_bool_compare_and_swap((__int128 *)curr, 0, empty_slot_payload(&q))) return true;
      if (curr->compare_key(&q)) {
        curr->update_cas(&q);
        return true;
      }
    }
    return false;
  }

  // split queue: complete one insert (popping through its reprobes), as the KVQ pop_insert_queue
  inline void pop_insert_queue(collector_type *collector) {
    const uint32_t bmask = (uint32_t)HT_BUCKET_MASK;
    for (;;) {
      const uint32_t t = this->ins_tail;
      __builtin_prefetch(&this->hashtable[hash_idx(this->ins_h[(t + PREFETCH_INSERT_DEEP_DISTANCE) & INSERT_QUEUE_SZ_MASK]) & bmask],
                         true, 3);
      this->ins_tail = (t + 1) & INSERT_QUEUE_SZ_MASK;
      const uint32_t h = this->ins_h[t];
      const __m512i kv = _mm512_broadcast_i32x4(_mm_load_si128(reinterpret_cast<const __m128i *>(&this->ins_kv[t])));
      if (this->ins_kv[t].key == this->empty_item.get_key()) [[unlikely]] {
        KVQ q;
        q.key = this->ins_kv[t].key;
        q.value = this->ins_kv[t].value;
        __insert_empty(&q);
        return;
      }
      if (ins_entry(&this->hashtable[hash_idx(h) & bmask], kv)) return;
      const uint32_t nh = ins_next_hash(h, bmask);
      prefetch_insert(hash_idx(nh) & bmask);
      _mm_store_si128(reinterpret_cast<__m128i *>(&this->ins_kv[this->ins_head]), _mm512_castsi512_si128(kv));
      this->ins_h[this->ins_head] = nh;
      this->ins_head = (this->ins_head + 1) & INSERT_QUEUE_SZ_MASK;
    }
  }
#else
  inline void pop_insert_queue(collector_type *collector) {
    uint64_t retry = 0;
#ifdef CAS_INSERT_PREFETCH_DOUBLE
    uint32_t next_tail;
    const void *next_tail_addr;
#endif
    do {
#ifdef CAS_INSERT_PREFETCH_DOUBLE
      next_tail = (this->ins_tail + PREFETCH_INSERT_NEXT_DISTANCE) &
                  INSERT_QUEUE_SZ_MASK;
      next_tail_addr = &this->hashtable[this->insert_queue[next_tail].idx];
      __builtin_prefetch(next_tail_addr, true, 3);
#endif
      retry = __insert_one(&this->insert_queue[this->ins_tail], collector);
      this->ins_tail++;
      this->ins_tail &= INSERT_QUEUE_SZ_MASK;

    } while ((retry));
  }
#endif  // DEEP_VEC_INSERT

#if defined(DRAMHiT_2023)

  // insert a batch
  void insert_batch(const InsertFindArguments &kp, collector_type *collector) {
    this->flush_if_needed(collector);

    for (auto &data : kp) {
      add_to_insert_queue(&data, collector);
    }

    this->flush_if_needed(collector);
  }
#elif defined(DRAMHiT_2025)
#if defined(CAS_NO_ABSTRACT)
  void insert_batch(const InsertFindArguments &kp,
                    collector_type *collector) override {}
  void insert_batch_inline(const InsertFindArguments &kp,
                           collector_type *collector) {
#else
  void insert_batch(const InsertFindArguments &kp, collector_type *collector) {
#endif
    if ((get_insert_queue_sz() >= INSERT_QUEUE_SZ_MASK)) {
      for (auto &data : kp) {
        pop_insert_queue(collector);
        add_to_insert_queue(&data, collector);
      }
    } else {
      for (auto &data : kp) {
        if ((get_insert_queue_sz() >= INSERT_QUEUE_SZ_MASK)) {
          pop_insert_queue(collector);
        }
        add_to_insert_queue(&data, collector);
      }
    }
  }

#elif defined(DRAMHiT_2025_INLINED)

#if defined(CAS_NO_ABSTRACT)
  void insert_batch(const InsertFindArguments &kp,
                    collector_type *collector) override {}
  void insert_batch_inline(const InsertFindArguments &kp,
                           collector_type *collector) {
    insert_batch_impl(kp, collector);
  }
#else
  void insert_batch(const InsertFindArguments &kp, collector_type *collector) {
    insert_batch_impl(kp, collector);
  }
#endif
  // 16 B insert arguments {key, value} (not part of the BaseHashTable interface)
  void insert_batch(const InsertArguments &kp, collector_type *collector) {
    insert_batch_impl(kp, collector);
  }

#ifdef DEEP_FIND_LP
  // Unbucketized insert (DEEP_FIND_LP), the probe sequence find_batch_best_scalar follows: home slot
  // hash & (capacity - 1); walk slot by slot to the end of that 64 B line; then hash = crc32(hash) and start again
  // from that slot. Synchronous (no insert queue), with a software prefetch a few arguments ahead; CAS on the 16 B
  // slot. Only the find phase is measured, so this just has to be correct.
  template <typename Arg>
  void insert_batch_lp(std::span<Arg> kp) {
    const uint64_t mask = this->capacity - 1;
    constexpr size_t AHEAD = 16;
    for (size_t i = 0; i < kp.size(); i++) {
      if (i + AHEAD < kp.size())
        __builtin_prefetch(&this->hashtable[(uint32_t)_mm_crc32_u64(0xffffffff, kp[i + AHEAD].key) & mask], true, 3);
      const uint64_t key = kp[i].key, value = kp[i].value;
      if (key == 0) continue;  // 0 marks an empty slot
      uint32_t h = (uint32_t)_mm_crc32_u64(0xffffffff, key);  // as find_batch's push
      for (;;) {
        uint64_t *p = reinterpret_cast<uint64_t *>(&this->hashtable[h & mask]);
        bool done = false;
        for (;;) {
          if (p[0] == 0) {
            const unsigned __int128 kv = ((unsigned __int128)value << 64) | key;
            if (__sync_bool_compare_and_swap((unsigned __int128 *)p, (unsigned __int128)0, kv)) {
              done = true;
              break;
            }
          }
          if (p[0] == key) {  // already present (or another thread just inserted it): update
            p[1] = value;
            done = true;
            break;
          }
          if (p[0] == 0) continue;  // CAS lost to nothing (spurious): retry this slot
          p += 2;
          if (((uintptr_t)p & 63) == 0) break;
        }
        if (done) break;
        h = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)h);
      }
    }
  }
#endif

  // The insert fast/slow paths, for either argument type (InsertFindArgument, 24 B, or
  // InsertArgument, 16 B). Inserts return nothing, so the insert queue does not carry
  // an id (ItemQueue::key_id is left unwritten on the insert side).
  template <typename Arg>
  inline __attribute__((always_inline)) void insert_batch_impl(std::span<Arg> kp,
                                                               collector_type *collector) {
#ifdef DEEP_FIND_LP
    insert_batch_lp(kp);
    return;
#endif
    bool fast_path = (((ins_head - ins_tail) & INSERT_QUEUE_SZ_MASK) >=
                      (insert_queue_sz - 1));
    if (fast_path) {
#ifdef DEEP_VEC_INSERT
      // ===== deep vectorization: the batch in steps of 4 =====
      // The split queue: slot i = {ins_kv[i] (16 B {key, value}), ins_h[i] (32-bit hash)}. tail/head are
      // byte offsets into ins_h (o = 4 i); the same slot of ins_kv is at 4 o, a scaled index, so neither
      // ring address needs a shift.
      //  - deep pop: 4 entries as one 64 B load of {key, value} and one 16 B load of their hashes. Lane k's
      //    pair is broadcast to every 128-bit lane (one vshufi64x2); the key compare and the value update
      //    (a masked store) run on that register. A reprobe pushes the entry back with its next hash.
      //    Blocks are popped until there is room for 4 pushes behind the queue (one block when no entry
      //    reprobes), so the queue stays at insert_queue_sz - 1 entries.
      //  - deep push: the next 4 arguments as one 64 B block of {key, value} and 4 dword hash stores.
      char *const kvb = reinterpret_cast<char *>(this->ins_kv);
      char *const hb = reinterpret_cast<char *>(this->ins_h);
      const uint64_t qmask = (uint64_t)this->insert_queue_sz * sizeof(uint32_t) - 1;  // ring of hashes, bytes
      uint64_t tail = (uint64_t)this->ins_tail * sizeof(uint32_t);
      uint64_t head = (uint64_t)this->ins_head * sizeof(uint32_t);
#define IKV(o) (*reinterpret_cast<InsKV *>(kvb + 4 * (o)))
#define IH(o) (*reinterpret_cast<uint32_t *>(hb + (o)))
      const uint32_t bmask = (uint32_t)HT_BUCKET_MASK;
      const uint32_t nbmask = ~bmask;
      static_assert(sizeof(KV) == 16, "bucket byte offset = index << 4");
      // byte offset of a hash's bucket: andn then << 4, as the deep find path's hoff
      #ifdef DEEP_HASH_X8
      const uint32_t nbmask2 = ~(bmask << 1);
      (void)nbmask;
      const auto hoff = [nbmask2](uint32_t h) -> uint64_t {
        uint64_t r;
        __asm__("andnl %2, %1, %k0\n\tshlq $3, %0" : "=&r"(r) : "r"(nbmask2), "rm"(h));
        return r;
      };
#else
      const auto hoff = [nbmask](uint32_t h) -> uint64_t {
        uint64_t r;
        __asm__("andnl %2, %1, %k0\n\tshlq $4, %0" : "=&r"(r) : "r"(nbmask), "rm"(h));
        return r;
      };
#endif
      char *const htb = reinterpret_cast<char *>(this->hashtable);
      constexpr uint64_t E = sizeof(uint32_t);  // one slot in tail/head units
      // room for 4 pushes: at most insert_queue_sz - 5 entries queued after the pops, i.e. >= 5 free slots.
      // free bytes = (tail - head) & qmask (the queue is never empty here), compared with an immediate
      // 24 B InsertFindArguments {key, value, id, part_id}: entry j = dwords 6j..6j+3 of the 96 B, loaded as
      // dwords 0..15 (a) and 8..23 (b). 16 B InsertArguments are already the block layout.
      const __m512i push_perm =
          _mm512_set_epi32(29, 28, 27, 26, 15, 14, 13, 12, 9, 8, 7, 6, 3, 2, 1, 0);
      static_assert(sizeof(Arg) == 16 || sizeof(Arg) == 24, "insert argument: 16 B {key, value} or 24 B");
      Arg *dp = kp.data();
      Arg *const in_end = dp + (kp.size() & ~(size_t)3);
      for (; dp != in_end; dp += 4) {
        // ---- deep pop: blocks of 4 until there is room for the push ----
        do {
          __m512i blk;
#ifndef DEEP_INS_HASH_SCALAR
          __m128i hv;
#else
          const uint32_t *hp;  // the block's 4 hashes: the ring itself, or hw[] if the block wraps
          uint32_t hw[4];
#endif
          if (tail + 4 * E <= qmask + 1) [[likely]] {
            blk = _mm512_loadu_si512(&IKV(tail));  // head/tail move by single entries too: not 64 B aligned
#ifndef DEEP_INS_HASH_SCALAR
            hv = _mm_loadu_si128(reinterpret_cast<const __m128i *>(&IH(tail)));
#else
            hp = &IH(tail);
#endif
          } else {  // the block wraps: the n entries before the ring end, the rest from the start
            const uint64_t room = qmask + 1 - tail;  // 4, 8 or 12 bytes of hashes = n entries
            const __mmask8 lo = (__mmask8)((1u << (room / 2)) - 1);  // 2 qwords per entry
            // masked-off lanes of the second load lie before the ring: not accessed (fault-suppressed)
            blk = _mm512_mask_loadu_epi64(_mm512_maskz_loadu_epi64(lo, &IKV(tail)), (__mmask8)~lo, kvb - 4 * room);
#ifndef DEEP_INS_HASH_SCALAR
            const __mmask8 lo4 = (__mmask8)((1u << (room / 4)) - 1);
            hv = _mm_mask_loadu_epi32(_mm_maskz_loadu_epi32(lo4, &IH(tail)), (__mmask8)~lo4, hb - room);
#else
            for (uint64_t j = 0; j < 4; j++) hw[j] = IH((tail + j * E) & qmask);
            hp = hw;
#endif
          }
          // dequeue-time prefetchw of the buckets PREFETCH_INSERT_DEEP_DISTANCE slots behind this block
          {
            const uint64_t a = (tail + PREFETCH_INSERT_DEEP_DISTANCE * E) & qmask;
#ifdef DEEP_INS_AHEAD_SLACK
            // one wrap mask for the 4: near the ring end they read up to 3 hashes from the zeroed slack after it.
            // Measured slower (E45): every thread then prefetchw's bucket 0, one shared line.
            const uint32_t *const ahead = &IH(a);
#pragma GCC unroll 4
            for (uint64_t j = 0; j < 4; j++) __builtin_prefetch(htb + hoff(ahead[j]), true, 3);
#else
            // the 4 hashes unmasked unless they wrap (one predictable branch, ~1 in insert_queue_sz / 4 blocks)
            if (a + 4 * E <= qmask + 1) [[likely]] {
              const uint32_t *const ahead = &IH(a);
#pragma GCC unroll 4
              for (uint64_t j = 0; j < 4; j++) __builtin_prefetch(htb + hoff(ahead[j]), true, 3);
            } else {
#pragma GCC unroll 4
              for (uint64_t j = 0; j < 4; j++) __builtin_prefetch(htb + hoff(IH((a + j * E) & qmask)), true, 3);
            }
#endif
          }
          tail = (tail + 4 * E) & qmask;
          // lane k of the block: one insert from registers; a reprobe goes back on the queue
          const auto lane = [&](auto kc) __attribute__((always_inline)) {
            constexpr int k = decltype(kc)::value;
            const __m512i kv = _mm512_shuffle_i64x2(blk, blk, 0x55 * k);  // pair k in every 128-bit lane
#ifdef DEEP_INS_HASH_SCALAR
            const uint32_t h = hp[k];
#else
            const uint32_t h = (uint32_t)_mm_extract_epi32(hv, k);
#endif
            if (!ins_entry(reinterpret_cast<KV *>(htb + hoff(h)), kv)) [[unlikely]] {
              const uint32_t nh = ins_next_hash(h, bmask);
              __builtin_prefetch(htb + hoff(nh), false, 2);  // = prefetch_insert
              _mm_storeu_si128(reinterpret_cast<__m128i *>(&IKV(head)), _mm512_castsi512_si128(kv));
              IH(head) = nh;
              head = (head + E) & qmask;
#ifdef CALC_STATS
              this->num_reprobes++;
#endif
            }
          };
          lane(std::integral_constant<int, 0>{});
          lane(std::integral_constant<int, 1>{});
          lane(std::integral_constant<int, 2>{});
          lane(std::integral_constant<int, 3>{});
        } while (((tail - head) & qmask) < 5 * E);

        // ---- deep push: the next 4 arguments ----
        uint32_t hh[4];
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) {
          hh[j] = (uint32_t)_mm_crc32_u64(0xffffffff, dp[j].key);
          __builtin_prefetch(htb + hoff(hh[j]), false, 2);  // = prefetch_insert (prefetcht1)
#ifndef UNIFORM_HT_SUPPORT
          hh[j] &= bmask;  // linear probing keeps the bucket index itself
#endif
        }
        __m512i nb;
        if constexpr (sizeof(Arg) == 16)
          nb = _mm512_loadu_si512(dp);
        else
          nb = _mm512_permutex2var_epi32(_mm512_loadu_si512(dp), push_perm,
                                         _mm512_loadu_si512(reinterpret_cast<const char *>(dp) + 32));
#ifdef DEEP_INS_PUSH_H128
        // the 4 hashes as one 16 B store (vmovd + 3 vpinsrd build it)
        const __m128i hv4 = _mm_set_epi32(hh[3], hh[2], hh[1], hh[0]);
#endif
        if (head + 4 * E <= qmask + 1) [[likely]] {
          _mm512_storeu_si512(&IKV(head), nb);
#ifdef DEEP_INS_PUSH_H128
          _mm_storeu_si128(reinterpret_cast<__m128i *>(&IH(head)), hv4);
#else
#pragma GCC unroll 4
          for (int j = 0; j < 4; j++) IH(head + j * E) = hh[j];
#endif
        } else {  // the block would wrap: the n entries that fit at head, the rest at the ring start
#ifdef DEEP_INS_PUSH_H128
          ins_push_wrap(kvb, hb, head, qmask + 1 - head, nb, hv4);
#else
          ins_push_wrap(kvb, hb, head, qmask + 1 - head, nb, _mm_set_epi32(hh[3], hh[2], hh[1], hh[0]));
#endif
        }
        head = (head + 4 * E) & qmask;
      }
      this->ins_tail = tail / E;
      this->ins_head = head / E;
#undef IKV
#undef IH
      // 1-3 leftover arguments (a short final batch): the per-item path
      for (Arg *const end = kp.data() + kp.size(); dp != end; ++dp) {
        pop_insert_queue(collector);
        add_to_insert_queue_t(dp, collector);
      }
#else
      // TODo lift head and tail out to local var

      uint32_t head = this->ins_head;
      uint32_t tail = this->ins_tail;
      for (auto &data : kp) {
        // pop
        {
          uint64_t retry = 0;
          do {
#ifdef CAS_INSERT_PREFETCH_DOUBLE
            uint32_t next_tail =
                (tail + PREFETCH_INSERT_NEXT_DISTANCE) & INSERT_QUEUE_SZ_MASK;
            const void *next_tail_addr =
                &this->hashtable[this->insert_queue[next_tail].idx];

            __builtin_prefetch(next_tail_addr, true, 3);
#endif
            KVQ *q = &this->insert_queue[tail];

            tail++;
            tail &= INSERT_QUEUE_SZ_MASK;

            {
              // hashtable idx at which data is to be inserted

              size_t idx = q->idx;
              KV *curr;

              uint64_t *bucket = (uint64_t *)&this->hashtable[idx];
              __m512i cacheline = _mm512_load_si512(bucket);

              // Check of the keys exists,
              __m512i key_vector = _mm512_set1_epi64(q->key);
              __mmask8 key_cmp =
                  _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, key_vector);
              if (key_cmp > 0) {
                __mmask8 offset = _bit_scan_forward(key_cmp);
                if constexpr (std::is_same_v<KV, Aggr_KV>) {
                  // This table is shared by every thread, so the count bump
                  // has to be atomic; a plain read-modify-write here loses
                  // updates whenever two threads hit the same key at once.
                  __sync_fetch_and_add(&bucket[(offset + 1)], 1);
                } else {
                  bucket[(offset + 1)] = q->value;
                }
                break;
              }

              // Check for empty slot
              __m512i zero_vector = _mm512_setzero_si512();
              __mmask8 ept_cmp =
                  _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, zero_vector);
              if (ept_cmp != 0) {
                idx += (_bit_scan_forward(ept_cmp) >> 1);
              } else {
                // No empty slot here. Step to the next bucket ourselves, so
                // that every path reaches retry_add_to_queue with idx already
                // pointing at the bucket to probe next.
                idx += KV_IN_CACHELINE;
                idx = idx & (this->capacity - 1);
                goto retry_add_to_queue;
              }

            try_insert:
              curr = &this->hashtable[idx];
#ifdef READ_BEFORE_CAS
              if (curr->is_empty())
#endif
                if (__sync_bool_compare_and_swap((__int128 *)curr, 0,
                                                 empty_slot_payload(q))) {
                  break;
                }

              if (curr->compare_key(q)) {
                curr->update_cas(q);
                break;
              }

              /* insert back into queue, and prefetch next bucket.
              next bucket will be probed in the next run
              */
              idx++;
              idx = idx & (this->capacity - 1);  // modulo

              // |  CACHELINE_SIZE   |
              // | 0 | 1 | . | . | n | n+1 ....
              if ((idx & KEYS_IN_CACHELINE_MASK) != 0) {
                goto try_insert;  // FIXME: @David get rid of the goto for
                                  // crying out loud
              }
              // Walked off the end of the bucket: idx is already the next
              // bucket's base, so it must NOT be advanced again below. It used
              // to be, which sent this path to bucket N+2 while the
              // bucket-full path above went to N+1 -- two threads inserting
              // the same key could then probe disjoint buckets, never see each
              // other, and each insert it, leaving one key in two slots.
            retry_add_to_queue:

#ifdef UNIFORM_HT_SUPPORT
              uint64_t old_hash = q->key_hash;
              uint64_t hash = this->hash(&old_hash);
              idx = hash & (this->capacity - 1);
              idx = idx & ~(size_t)KEYS_IN_CACHELINE_MASK;
              this->insert_queue[head].key_hash = hash;
#endif

              prefetch_insert(idx);
              this->insert_queue[head].key = q->key;
              this->insert_queue[head].value = q->value;
              this->insert_queue[head].idx = idx;

#ifdef LATENCY_COLLECTION
              this->insert_queue[head].timer_id = q->timer_id;
#endif

              head++;
              head &= INSERT_QUEUE_SZ_MASK;

              retry = 1;
            }

          } while ((retry));
        }
        // add to insert queue
        {
          Arg *key_data = &data;

#ifdef LATENCY_COLLECTION
          const auto timer = collector->start();
#endif

          uint64_t hash = this->hash((const char *)&key_data->key);
          size_t idx = hash & (this->capacity - 1);

#if defined(BUCKETIZATION)
          idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif
          prefetch_insert(idx);

          this->insert_queue[head].idx = idx;
          this->insert_queue[head].key = key_data->key;
          this->insert_queue[head].value = key_data->value;

#ifdef UNIFORM_HT_SUPPORT
          this->insert_queue[head].key_hash = hash;
#endif

#ifdef LATENCY_COLLECTION
          this->insert_queue[head].timer_id = timer;
#endif

          head++;
          head &= INSERT_QUEUE_SZ_MASK;
        }
      }

      this->ins_head = head;
      this->ins_tail = tail;
#endif  // DEEP_VEC_INSERT

    } else {
      for (auto &data : kp) {
        if (((ins_head - ins_tail) & INSERT_QUEUE_SZ_MASK) >=
            (insert_queue_sz - 1)) {
          pop_insert_queue(collector);
        }
        add_to_insert_queue_t(&data, collector);
      }
    }  // end slow path
  }  // end insert unrolled
#endif

  void flush_insert_queue(collector_type *collector) override {
    size_t curr_queue_sz = get_insert_queue_sz();
    while (curr_queue_sz > 0) {
      pop_insert_queue(collector);
      curr_queue_sz--;
    }

    // all store must be flushed.
    _mm_sfence();
  }

  size_t flush_find_queue(ValuePairs &vp, collector_type *collector) override {
    size_t curr_queue_sz = get_find_queue_sz();
    while ((curr_queue_sz > 0) && (vp.first < config.batch_len)) {
      pop_find_queue(vp, collector);  // gurantee to reduce curr_queue_sz
      curr_queue_sz--;
    }

    return curr_queue_sz;  // how many has been flushed
  }

  inline size_t get_find_queue_sz() {
    return (this->find_head - this->find_tail) & FIND_QUEUE_SZ_MASK;
  }

  void flush_if_needed(ValuePairs &vp, collector_type *collector) {
#ifdef DOUBLE_PREFETCH
    uint32_t next_tail;
    const void *next_tail_addr;
#endif
    size_t curr_queue_sz = get_find_queue_sz();
    while ((curr_queue_sz > FLUSH_THRESHOLD) &&
           (vp.first < config.batch_len)) {  // 32 64 16
#ifdef DOUBLE_PREFETCH
      next_tail =
          (this->find_tail + PREFETCH_FIND_NEXT_DISTANCE) & FIND_QUEUE_SZ_MASK;
      next_tail_addr = &this->hashtable[fq_idx(&this->find_queue[next_tail])];
      __builtin_prefetch(next_tail_addr, false, 3);
#endif

      __find_one(&this->find_queue[this->find_tail], vp, collector);
      this->find_tail++;
      this->find_tail &= FIND_QUEUE_SZ_MASK;
      curr_queue_sz = get_find_queue_sz();
    }
    return;
  }

#ifdef DEEP_VECTORIZATION
  // Deep pop: complete 4 finds -- pop_find_queue x 4, each retrying through reprobes
  // -- and write their results with one 64 B store. The 4 completed entries can be
  // anywhere in the queue (reprobes are pushed back in between), so each hit's value
  // and key_id are loaded on their own and placed in lane k of one register.
  // A not-found completion leaves its lane out (compress store). This is the reference
  // form of the deep pop; find_batch's fast path inlines the same logic with tail and
  // head kept in registers, followed by a 4-argument deep push. Needs >= 4 queued
  // entries and room for 4 results at vp.second + vp.first.
  inline void deep_pop_find_queue(ValuePairs &vp, collector_type *collector) {
    (void)collector;
    const uint32_t bmask = (uint32_t)HT_BUCKET_MASK;
    __m512i res = _mm512_setzero_si512();
    uint32_t found = 0;  // bit k: completion k was a hit (has a result in lane k)
    for (uint32_t k = 0; k < 4; k++) {
      for (;;) {  // until this entry completes (hit or not found)
#ifdef DOUBLE_PREFETCH
        __builtin_prefetch(&this->hashtable[fq_idx(&this->find_queue[(this->find_tail + PREFETCH_FIND_NEXT_DISTANCE) &
                                                                     FIND_QUEUE_SZ_MASK])],
                           false, 3);
#endif
        FQE *const e = &this->find_queue[this->find_tail];
        this->find_tail = (this->find_tail + 1) & FIND_QUEUE_SZ_MASK;
        const __m512i line = _mm512_load_si512(&this->hashtable[fq_idx(e)]);
        const __mmask8 hit = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, _mm512_set1_epi64(e->key));
        if (hit) {  // {key_id, value} -> lane k: the value is the lane after the key
          const __m128i r = _mm_unpacklo_epi64(
              _mm_cvtsi32_si128((int)e->key_id),
              _mm512_castsi512_si128(_mm512_maskz_compress_epi64(_kshiftli_mask8(hit, 1), line)));
          res = _mm512_mask_broadcast_i32x4(res, (__mmask16)(0xFu << (4 * k)), r);
          found |= 1u << k;
          break;
        }
        if (_mm512_mask_cmpeq_epu64_mask(KEYMSK, line, _mm512_setzero_si512()))  // not found
          break;
        // reprobe: push back with the next hash
#ifdef UNIFORM_HT_SUPPORT
        const uint32_t nh = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)e->hash);
#else
        const uint32_t nh = ((e->hash & bmask) + CACHELINE_SIZE / sizeof(KV)) & bmask;
#endif
        prefetch_read(nh & bmask);
        fq_put(&this->find_queue[this->find_head], e->key, nh, e->key_id);
        this->find_head = (this->find_head + 1) & FIND_QUEUE_SZ_MASK;
#ifdef CALC_STATS
        this->num_reprobes++;
#endif
      }
    }
    FindResult *const out = vp.second + vp.first;
    if (found == 0xF)
      _mm512_storeu_si512(out, res);
    else
      _mm512_mask_compressstoreu_epi64(out, (__mmask8)(_pdep_u32(found, 0x55) * 3), res);
    vp.first += _mm_popcnt_u32(found);
  }
#endif

#ifdef DEEP_FIND_LP
  // unbucketized table (DEEP_FIND_LP): complete the entry at the tail; a full line without the key re-queues it with
  // the next hash and moves on to the next entry, as __find_one does for the bucketized table
  inline void pop_find_queue(ValuePairs &vp, collector_type *collector) {
    (void)collector;
    const uint64_t mask = this->capacity - 1;
    for (;;) {
      const FQE *ahead = &this->find_queue[(this->find_tail + PREFETCH_FIND_NEXT_DISTANCE) & FIND_QUEUE_SZ_MASK];
      __builtin_prefetch(&this->hashtable[ahead->hash & mask], false, 3);
      const FQE e = this->find_queue[this->find_tail];
      this->find_tail = (this->find_tail + 1) & FIND_QUEUE_SZ_MASK;
      const uint64_t *p = reinterpret_cast<const uint64_t *>(&this->hashtable[e.hash & mask]);
      for (;;) {
        if (p[0] == e.key) {
          vp.second[vp.first].id = e.key_id;
          vp.second[vp.first].value = p[1];
          vp.first++;
          return;
        }
        if (p[0] == 0) return;  // absent
        p += 2;
        if (((uintptr_t)p & 63) == 0) break;
      }
      const uint32_t nh = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)e.hash);
      __builtin_prefetch(&this->hashtable[nh & mask], false, 2);
      fq_put(&this->find_queue[this->find_head], e.key, nh, e.key_id);
      this->find_head = (this->find_head + 1) & FIND_QUEUE_SZ_MASK;
    }
  }
#else
  inline void pop_find_queue(ValuePairs &vp, collector_type *collector) {
    uint64_t retry = 0;
#ifdef DOUBLE_PREFETCH
    uint32_t next_tail;
    const void *next_tail_addr;
#endif
    do {
#ifdef DOUBLE_PREFETCH
      next_tail =
          (this->find_tail + PREFETCH_FIND_NEXT_DISTANCE) & FIND_QUEUE_SZ_MASK;
      next_tail_addr = &this->hashtable[fq_idx(&this->find_queue[next_tail])];
      __builtin_prefetch(next_tail_addr, false, 3);
#endif
      retry = __find_one(&this->find_queue[this->find_tail], vp, collector);
      this->find_tail++;
      this->find_tail &= FIND_QUEUE_SZ_MASK;

    } while ((retry));
  }
#endif  // DEEP_FIND_LP

#if defined(DRAMHiT_2023)
  void find_batch(const InsertFindArguments &kp, ValuePairs &values,
                  collector_type *collector) override {
    this->flush_if_needed(values, collector);

    //
    // 1. (curr_queue_sz <= FLUSH_THRESHOLD) and vp.first < FLUSH_THRESHOLD/2
    // 2. (curr_queue_sz > FLUSH_THRESHOLD) and vp.first == FLUSH_THRESHOLD/2,
    // => queue sz < 48.
    //
    for (auto &data : kp) {
      add_to_find_queue(&data, collector);
    }

    this->flush_if_needed(values, collector);
  }

#elif defined(DRAMHiT_2025)

#if defined(CAS_NO_ABSTRACT)
  void find_batch(const InsertFindArguments &kp, ValuePairs &values,
                  collector_type *collector) override {}

  // trickery: we return at most batch sz things due to pop_find_queue.
  void find_batch_inline(const InsertFindArguments &kp, ValuePairs &values,
                         collector_type *collector) {

#else
  void find_batch(const InsertFindArguments &kp, ValuePairs &values,
                  collector_type *collector) {
#endif

#if defined(FAST_PATH)
    if ((get_find_queue_sz() >= FIND_QUEUE_SZ_MASK)) {
      for (auto &data : kp) {
        pop_find_queue(values, collector);
        add_to_find_queue(&data, collector);
      }
    } else {
      for (auto &data : kp) {
        if ((get_find_queue_sz() >= FIND_QUEUE_SZ_MASK)) {
          pop_find_queue(values, collector);
        }
        add_to_find_queue(&data, collector);
      }
    }
#else
    for (auto &data : kp) {
      if ((get_find_queue_sz() >= FIND_QUEUE_SZ_MASK)) {
        pop_find_queue(values, collector);
      }
      add_to_find_queue(&data, collector);
    }
#endif
  }

#elif defined(DRAMHiT_2025_INLINED)

#if defined(CAS_NO_ABSTRACT)
  void find_batch(const InsertFindArguments &kp, ValuePairs &values,
                  collector_type *collector) override {}

  // trickery: we return at most batch sz things due to pop_find_queue.
  void find_batch_inline(const InsertFindArguments &kp, ValuePairs &vp,
                         collector_type *collector) {
    find_batch_impl(kp, vp, collector);
  }
#else
  void find_batch(const InsertFindArguments &kp, ValuePairs &vp,
                  collector_type *collector) {
    find_batch_impl(kp, vp, collector);
  }
#endif
  // 16 B find arguments {key, -, id} (not part of the BaseHashTable interface).
  // noinline: one out-of-line find_batch per build, so its asm can be extracted and compared
  // (the scalar path was otherwise inlined into the harness; the deep path was already out of line)
  __attribute__((noinline)) void find_batch(const FindArguments &kp, ValuePairs &vp, collector_type *collector) {
#if defined(DEEP_FIND_SCALAR)
    find_batch_best_scalar(kp, vp, collector);  // D_best without vector instructions
#elif defined(DEEP_FIND_LEAN)
    find_batch_d_lean(kp, vp, collector);  // D_best without ring-wrap (and, DEEP_HASH_X8, shift) uops
#elif defined(DEEP_FIND_READABLE)
    find_batch_d_best(kp, vp, collector);  // D_best written out in one body (see find_batch_d_best)
#else
    find_batch_impl(kp, vp, collector);
#endif
  }

  // The find fast/slow paths, for either argument type (InsertFindArgument, 24 B, or
  // FindArgument, 16 B); both have .key and .id.
  template <typename Arg>
  inline __attribute__((always_inline)) void find_batch_impl(std::span<Arg> kp, ValuePairs &vp,
                                                             collector_type *collector) {
#if defined(DEEP_VECTORIZATION) && \
    !(defined(CAS_FIND_QUEUE16) && defined(CAS_FIND_RING_OFFSETS) && defined(CAS_FIND_COMPRESS_VALUE) && \
      defined(CAS_FIND_KSHIFT) && defined(DOUBLE_PREFETCH))
#error "DEEP_VECTORIZATION needs the 16 B find queue, CAS_FIND_RING_OFFSETS, CAS_FIND_COMPRESS_VALUE, CAS_FIND_KSHIFT and PREFETCH=DOUBLE"
#endif
#ifdef DEEP_FIND_LEAN
    // this path assumes a ring of exactly find_queue_sz slots; only 16 B FindArguments use the mirrored ring's
    // fast path, anything else goes one argument at a time
    for (auto &data : kp) {
      if (get_find_queue_sz() >= find_queue_sz - 1) pop_find_queue(vp, collector);
      add_to_find_queue_t(&data, collector);
    }
    return;
#endif
    bool fast_path = ((this->find_head - this->find_tail) &
                      FIND_QUEUE_SZ_MASK) >= (find_queue_sz - 1);
    // fast path
    if (fast_path) [[likely]] {
#ifdef DEEP_VECTORIZATION
    {
      // ===== deep vectorization: the batch in steps of 4 =====
      __m512i zero_vector = _mm512_setzero_si512();
      // tail/head are byte offsets into find_queue (a slot is base + offset)
      char *const fq_base = reinterpret_cast<char *>(this->find_queue);
      const uint64_t fq_mask = (uint64_t)this->find_queue_sz * sizeof(FQE) - 1;
      uint64_t tail = (uint64_t)this->find_tail * sizeof(FQE);
      uint64_t head = (uint64_t)this->find_head * sizeof(FQE);
#define FQ(off) (*reinterpret_cast<FQE *>(fq_base + (off)))
      uint32_t not_found = 0;
      FindResult *vp_result = vp.second;
      const uint32_t bmask = (uint32_t)HT_BUCKET_MASK;  // kept in a register
      // bucket index = hash & bmask, written as andn(~bmask, hash): BMI1 andn has 3
      // operands, so the mask register is not copied before every AND
      const uint32_t nbmask = ~bmask;
      // byte offset of a hash's bucket: andn(~bmask) then << 4 (sizeof(KV)) in one asm, so bmask is never
      // needed (only nbmask is live) and the 32-bit index is not copied to another register before the shift
      static_assert(sizeof(KV) == 16, "bucket byte offset = index << 4");
#ifdef DEEP_FIND_PLAIN_AND
      // A/B for the andn asm: plain C (h & bmask) << 4, the compiler picks the instructions
      (void)nbmask;
      const auto hoff = [bmask](uint32_t h) -> uint64_t { return (uint64_t)(h & bmask) << 4; };
#else
      const auto hoff = [nbmask](uint32_t h) -> uint64_t {
        uint64_t r;
        __asm__("andnl %2, %1, %k0\n\tshlq $4, %0" : "=&r"(r) : "r"(nbmask), "rm"(h));
        return r;
      };
#endif
      const char *const htb = reinterpret_cast<const char *>(this->hashtable);  // static member: one register
      // the entry's bucket as a byte offset (hash read straight from the entry by andn)
      const auto boff = [&hoff](const FQE *x) -> uint64_t { return hoff(x->hash); };
      // the key broadcast straight from memory (vpbroadcastq m64, one load uop): through
      // _mm512_set1_epi64 gcc loads the key into a GPR first, as the reprobe path reuses it
      const auto bcast_key = [](const FQE *x) -> __m512i {
        __m512i v;
        __asm__("vpbroadcastq %1, %0" : "=v"(v) : "m"(x->key));
        return v;
      };
      // Each step completes 4 finds (deep pop) and pushes the next 4 arguments (deep push).
      //  - deep pop: 4 completions with pop_find_queue's semantics: a reprobe pushes the
      //    entry back with its next hash and pops the next entry. So the 4 completed
      //    entries can come from any queue slots; each hit's {key_id, value} is loaded
      //    on its own and placed in lane k of one register, and the 4 results go out
      //    with one 64 B store (a compress store if some lane was not found).
      //  - deep push: the next 4 arguments as one 64 B block of 16 B entries (4 entry
      //    stores instead if the block would wrap the ring).
      // 4 completions free 4 slots and 4 pushes refill them: the queue stays full.
      static_assert(sizeof(FQE) == 16 && offsetof(FQE, key_id) == 12, "16 B find-queue entry");
      static_assert(sizeof(FindResult) == 16 && offsetof(FindResult, value) == 8,
                    "4 results are written as 64 B");
      static_assert(sizeof(Arg) == 24 || (sizeof(Arg) == 16 && offsetof(FindArgument, id) == 12),
                    "push block: 24 B InsertFindArgument (permuted) or 16 B FindArgument (as is)");
      constexpr uint64_t E = sizeof(FQE);
      // 24 B arguments: 4 InsertFindArguments (key = dwords 6j,6j+1, id = dword 6j+4),
      // loaded as dwords 0..15 (a) and 8..23 (b) -> block {key lo, key hi, -, id} per entry.
      // 16 B FindArguments already have the block layout.
      const __m512i push_perm =
          _mm512_set_epi32(30, 0, 27, 26, 24, 0, 13, 12, 10, 0, 7, 6, 4, 0, 1, 0);
      constexpr __mmask16 HASH_LANES = 0x4444;  // dword 4j+2 = hash of entry j
      Arg *dp = kp.data();
      // batch_len is a multiple of 4 (checked in the constructor); only a caller's short
      // final batch can leave 1-3 arguments, handled after the loop
      Arg *const in_end = dp + (kp.size() & ~(size_t)3);
      for (; dp != in_end; dp += 4) {
        // ---- deep pop: 4 completed finds ----
        __m512i res = _mm512_setzero_si512();
        uint32_t found = 0;  // bit k: completion k was a hit (has a result in lane k)
#pragma GCC unroll 4
        for (uint32_t k = 0; k < 4; k++) {
          for (;;) {  // until this entry completes (hit or not found)
#if !defined(DEEP_NO_POP_T0) && !defined(DEEP_PUSH_T0)
            // (asm_study timing experiments: DEEP_NO_POP_T0 drops this L2 -> L1 prefetch; DEEP_PUSH_T0 moves it
            // to the push, which then prefetches straight to L1)
            __builtin_prefetch(htb + boff(&FQ((tail + PREFETCH_FIND_NEXT_DISTANCE * E) & fq_mask)), false, 3);
#endif
            FQE *const e = &FQ(tail);
            tail = (tail + E) & fq_mask;
            const char *const bkt = htb + boff(e);
            const __m512i line = _mm512_load_si512(bkt);
#if defined(DEEP_FIND_EMBCAST) && defined(DEEP_EMBCAST_FLAG)
            // {1to8} compare + kortestb in one asm; the branch uses the ZF output, so the mask never
            // has to be tested (and kept) in a GPR
            __mmask8 hit;
            const bool any_hit = cmp_key_bcast_nz(line, &e->key, hit);
#elif defined(DEEP_FIND_EMBCAST)
            // compare against the entry's key as a {1to8} memory-broadcast operand (no vpbroadcastq)
            const __mmask8 hit = cmp_key_bcast(line, &e->key);
            const bool any_hit = hit;
#else
            const __mmask8 hit = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, bcast_key(e));
            const bool any_hit = hit;
#endif
            if (any_hit) [[likely]] {
              // {key_id, value}: the value is the lane after the key
#ifdef DEEP_VAL_LOAD
              // asm_study: the value from the cache line (in L1: it was just loaded) instead of from the zmm:
              // kmovb + tzcnt + vpinsrq m64 instead of kaddb + vpcompressq + vpunpcklqdq
              const uint32_t lane = _tzcnt_u32((uint32_t)hit);
              const __m128i r = _mm_insert_epi64(_mm_cvtsi32_si128((int)e->key_id),
                                                 *reinterpret_cast<const long long *>(bkt + lane * 8 + 8), 1);
#else
#ifdef DEEP_FIND_KADD
              // hit << 1 as hit + hit: kaddb (port 0) instead of kshiftlb (port 5); asm, as gcc folds
              // _kadd_mask8(hit, hit) back into kshiftlb
              __mmask8 vlane;
              __asm__("kaddb %1, %1, %0" : "=k"(vlane) : "k"(hit));
#else
              const __mmask8 vlane = _kshiftli_mask8(hit, 1);
#endif
              const __m128i r = _mm_unpacklo_epi64(
                  _mm_cvtsi32_si128((int)e->key_id),
                  _mm512_castsi512_si128(_mm512_maskz_compress_epi64(vlane, line)));
#endif  // DEEP_VAL_LOAD
#ifdef DEEP_FIND_RES128
              // one 16 B store per hit, straight into the results (no lane insert, no found mask)
              _mm_storeu_si128(reinterpret_cast<__m128i *>(vp_result), r);
              vp_result++;
              (void)res;
              (void)found;
#else
              // -> lane k of res
              res = _mm512_mask_broadcast_i32x4(res, (__mmask16)(0xFu << (4 * k)), r);
              found |= 1u << k;
#endif
              break;
            }
            if (_mm512_mask_cmpeq_epu64_mask(KEYMSK, line, zero_vector)) {  // empty slot: not found
              not_found++;
              break;
            }
            // reprobe (bucket full, key elsewhere): push back with the next hash
#ifdef UNIFORM_HT_SUPPORT
            const uint32_t nh = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)e->hash);
#else
            const uint32_t nh = ((e->hash & bmask) + CACHELINE_SIZE / sizeof(KV)) & bmask;
#endif
            __builtin_prefetch(htb + hoff(nh), false, 1);  // = prefetch_read, local base
            // the entry with its hash replaced: one 16 B load, vpinsrd, one 16 B store (was 2 x 8 B stores
            // of a GPR key and a vmovd/vpinsrd-built {hash, key_id})
            _mm_storeu_si128(reinterpret_cast<__m128i *>(&FQ(head)),
                             _mm_insert_epi32(_mm_loadu_si128(reinterpret_cast<const __m128i *>(e)), (int)nh, 2));
            head = (head + E) & fq_mask;
#ifdef CALC_STATS
            this->num_reprobes++;
#endif
          }
        }
#ifndef DEEP_FIND_RES128
        if (found == 0xF) [[likely]] {
          _mm512_storeu_si512(vp_result, res);  // one 64 B store of 4 results
          vp_result += 4;
        } else {  // write only the lanes that have a result (2 qwords each)
          _mm512_mask_compressstoreu_epi64(vp_result, (__mmask8)(_pdep_u32(found, 0x55) * 3), res);
          vp_result += _mm_popcnt_u32(found);
        }
#endif

        // ---- deep push: the next 4 arguments ----
        uint32_t hh[4];
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) {
          hh[j] = (uint32_t)_mm_crc32_u64(0xffffffff, dp[j].key);
#if defined(DEEP_PUSH_T0) || defined(DEEP_PUSH_T0_KEEP)
          // asm_study: straight to L1 (DEEP_PUSH_T0 also drops the pop-time prefetch, _KEEP keeps it)
          __builtin_prefetch(htb + hoff(hh[j]), false, 3);
#else
          __builtin_prefetch(htb + hoff(hh[j]), false, 1);  // = prefetch_read, local base
#endif
#ifndef UNIFORM_HT_SUPPORT
          hh[j] &= bmask;  // linear probing keeps the bucket index itself
#endif
        }
        __m512i blk;
        if constexpr (sizeof(Arg) == 16)  // 4 x {key, -, id}: already the block layout
          blk = _mm512_loadu_si512(dp);
        else
          blk = _mm512_permutex2var_epi32(
              _mm512_loadu_si512(dp), push_perm,
              _mm512_loadu_si512(reinterpret_cast<const char *>(dp) + 32));
        if (head + 4 * E <= fq_mask + 1) [[likely]] {
          // the block as loaded, then the 4 hashes as dword stores into it: 4 store uops instead of
          // building the hash vector (vmovd, 2x vpinsrd, vpunpcklqdq, kmovw, vpexpandd: ~9 p5 uops).
          // The entries are read again only ~a queue length later, so nothing forwards from these stores.
          _mm512_storeu_si512(&FQ(head), blk);
#pragma GCC unroll 4
          for (int j = 0; j < 4; j++) FQ(head + j * E).hash = hh[j];
        } else {  // the block would wrap the ring: the n entries that fit go at head, the rest at the ring start.
          blk = _mm512_mask_expand_epi32(
              blk, HASH_LANES, _mm512_castsi128_si512(_mm_set_epi32(hh[3], hh[2], hh[1], hh[0])));
          // Both are stores of blk itself, so the keys/ids need not stay live in GPRs for this rare path.
          // The second store's address lies before fq_base by the n entries; those lanes are masked off
          // (AVX-512 masked stores do not fault on masked lanes).
          const uint64_t room = fq_mask + 1 - head;  // 16, 32 or 48 bytes
          const __mmask16 lo = (__mmask16)((1u << (room / 4)) - 1);
          _mm512_mask_storeu_epi32(&FQ(head), lo, blk);
          _mm512_mask_storeu_epi32(fq_base - room, (__mmask16)~lo, blk);
        }
        head = (head + 4 * E) & fq_mask;
      }
      this->find_tail = tail / sizeof(FQE);
      this->find_head = head / sizeof(FQE);
#undef FQ
      vp.first += (in_end - kp.data()) - not_found;
      // 1-3 leftover arguments (a short final batch): the generic per-item path
      for (Arg *const end = kp.data() + kp.size(); dp != end; ++dp) {
        pop_find_queue(vp, collector);
        add_to_find_queue_t(dp, collector);
      }
    }
#else
    {
      // ===== scalar: one find at a time =====
      __m512i zero_vector = _mm512_setzero_si512();
#ifdef CAS_FIND_RING_OFFSETS
      // Inside this loop tail/head are byte offsets into find_queue, so a slot
      // is base + offset with no index scaling; converted back on exit.
      static_assert((sizeof(FQE) & (sizeof(FQE) - 1)) == 0,
                    "find queue entry size must be a power of two");
      char *const fq_base = reinterpret_cast<char *>(this->find_queue);
      // 64-bit so an offset can be used directly as an addressing-mode index.
      const uint64_t fq_mask = (uint64_t)this->find_queue_sz * sizeof(FQE) - 1;
      uint64_t tail = (uint64_t)this->find_tail * sizeof(FQE);
      uint64_t head = (uint64_t)this->find_head * sizeof(FQE);
#define FQ(off) (*reinterpret_cast<FQE *>(fq_base + (off)))
#else
      uint32_t tail = this->find_tail;
      uint32_t head = this->find_head;
#define FQ(i) (this->find_queue[i])
#endif
      uint32_t not_found = 0;
      FindResult *vp_result = vp.second;
      uint64_t key;
      uint64_t *bucket;
      __m512i key_vector;
      __m512i cacheline;
      __mmask8 key_cmp;
      FQE *q;
      uint64_t hash;
      const uint32_t bmask = (uint32_t)HT_BUCKET_MASK;  // kept in a register
      // pointer loop (same code as the span iterator)
      Arg *const in_end = kp.data() + kp.size();
      for (Arg *dp = kp.data(); dp != in_end; ++dp) {
        auto &data = *dp;
      retry:

#ifdef DOUBLE_PREFETCH
        // Prefetch next tail bucket
#ifdef CAS_FIND_RING_OFFSETS
        uint64_t next_tail =
            (tail + PREFETCH_FIND_NEXT_DISTANCE * sizeof(FQE)) & fq_mask;
#else
        uint32_t next_tail = (tail + PREFETCH_FIND_NEXT_DISTANCE) & FIND_QUEUE_SZ_MASK;
#endif
        const void *next_tail_addr =
            &this->hashtable[fq_idx(&FQ(next_tail), bmask)];
        __builtin_prefetch(next_tail_addr, false, 3);
#endif
        q = &FQ(tail);
        uint32_t idx = fq_idx(q, bmask);
        bucket = (uint64_t *)&this->hashtable[idx];
        cacheline = _mm512_load_si512(bucket);
#ifdef CAS_FIND_EMBCAST
        // compare straight against the entry ({1to8} memory broadcast); the
        // key is reloaded from q only on the retry path
        key_cmp = cmp_key_bcast(cacheline, &q->key);
#else
        key = q->key;
        key_vector = _mm512_set1_epi64(key);
        key_cmp = _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, key_vector);
#endif
        // update tails before we enter branching.
#ifdef CAS_FIND_RING_OFFSETS
        tail = (tail + sizeof(FQE)) & fq_mask;
#else
        tail = (tail + 1) & FIND_QUEUE_SZ_MASK;
#endif

        if (key_cmp > 0) {
#ifdef CAS_FIND_COMPRESS_VALUE
          // The value sits in the lane after its key; take it from the line
          // already in cacheline rather than locating and reloading it.
#ifdef CAS_FIND_KSHIFT
          // One mask-register shift. Written as integer arithmetic (key_cmp << 1)
          // gcc moves the mask to a GPR, shifts, and moves it back: 3 instructions.
          const __mmask8 value_lanes = _kshiftli_mask8(key_cmp, 1);
#else
          const __mmask8 value_lanes = (__mmask8)(key_cmp << 1);
#endif
#ifdef SCALAR_FIND_RES128
          // {key_id, value} assembled in an xmm and written with one 16 B store
          _mm_storeu_si128(reinterpret_cast<__m128i *>(vp_result),
                           _mm_unpacklo_epi64(_mm_cvtsi32_si128((int)q->key_id),
                                              _mm512_castsi512_si128(
                                                  _mm512_maskz_compress_epi64(value_lanes, cacheline))));
#else
          vp_result->value = _mm_cvtsi128_si64(_mm512_castsi512_si128(
              _mm512_maskz_compress_epi64(value_lanes, cacheline)));
          vp_result->id = q->key_id;
#endif
#else
          __mmask8 offset = _bit_scan_forward(key_cmp);
          vp_result->value = bucket[(offset + 1)];
          vp_result->id = q->key_id;
#endif
          vp_result++;
        } else {
          __mmask8 ept_cmp =
              _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, zero_vector);

          // if ept found ept_cmp > 0, then we stop retry
          if (ept_cmp == 0) {  // retry
#ifdef CALC_STATS
            this->num_reprobes++;
#endif

#ifdef CAS_FIND_QUEUE16
#ifdef UNIFORM_HT_SUPPORT
            hash = _mm_crc32_u64(0xffffffff, (uint64_t)q->hash);
            idx = hash & bmask;
#else
            idx += CACHELINE_SIZE / sizeof(KV);
            idx = idx & HT_BUCKET_MASK;
            hash = idx;
#endif
            prefetch_read(idx);
            fq_put(&FQ(head), q->key, (uint32_t)hash, q->key_id);
#else
#ifdef UNIFORM_HT_SUPPORT
            hash = _mm_crc32_u64(
                0xffffffff,
                *static_cast<const std::uint64_t *>(&(q->key_hash)));
            idx = hash & HT_BUCKET_MASK;
#else
            idx += CACHELINE_SIZE / sizeof(KV);
            idx = idx & HT_BUCKET_MASK;
#endif
            prefetch_read(idx);

#ifdef UNIFORM_HT_SUPPORT
            FQ(head).key_hash = hash;
#endif
#ifdef CAS_FIND_EMBCAST
            FQ(head).key = q->key;
#else
            FQ(head).key = key;
#endif
            FQ(head).key_id = q->key_id;
            FQ(head).idx = idx;
#ifdef LATENCY_COLLECTION
            FQ(head).timer_id = q->timer_id;
#endif
#endif
#ifdef CAS_FIND_RING_OFFSETS
            head = (head + sizeof(FQE)) & fq_mask;
#else
            head += 1;
            head &= FIND_QUEUE_SZ_MASK;
#endif
            goto retry;
          } else {
            not_found++;
          }
        }

        // add to find queue
        Arg *key_data = &data;

#ifdef LATENCY_COLLECTION
        const auto timer = collector->start();
#endif

        hash = _mm_crc32_u64(
            0xffffffff, *static_cast<const std::uint64_t *>(&key_data->key));

        uint32_t new_idx = hash & HT_BUCKET_MASK;

        prefetch_read(new_idx);
#ifdef CAS_FIND_QUEUE16
#ifdef UNIFORM_HT_SUPPORT
        fq_put(&FQ(head), key_data->key, (uint32_t)hash, key_data->id);
#else
        fq_put(&FQ(head), key_data->key, new_idx, key_data->id);
#endif
#else
        FQ(head).key = key_data->key;
#ifdef CAS_FIND_SCALAR_PACK
        {
          // idx and key_id are adjacent 32-bit fields. Left alone, gcc packs them
          // through an xmm register (vmovd + vpinsrd + vmovq, all port 5). Passing
          // both through an empty asm leaves two scalar stores.
          uint32_t pack_idx = new_idx, pack_id = key_data->id;
          __asm__("" : "+r"(pack_idx), "+r"(pack_id));
          FQ(head).idx = pack_idx;
          FQ(head).key_id = pack_id;
        }
#else
        FQ(head).idx = new_idx;
        FQ(head).key_id = key_data->id;
#endif

#ifdef UNIFORM_HT_SUPPORT
        FQ(head).key_hash = hash;
#endif

#ifdef LATENCY_COLLECTION
        FQ(head).timer_id = timer;
#endif
#endif  // CAS_FIND_QUEUE16
#ifdef CAS_FIND_RING_OFFSETS
        head = (head + sizeof(FQE)) & fq_mask;
#else
        head += 1;
        head &= FIND_QUEUE_SZ_MASK;
#endif
      }  // end for loop

#ifdef CAS_FIND_RING_OFFSETS
      this->find_tail = tail / sizeof(FQE);
      this->find_head = head / sizeof(FQE);
#else
      this->find_tail = tail;
      this->find_head = head;
#endif
#undef FQ
      vp.first += (kp.size() - not_found);
    }
#endif
    }  // end of fast path
    else [[unlikely]] {  // slow paths
      for (auto &data : kp) {
        if ((get_find_queue_sz() >= FIND_QUEUE_SZ_MASK)) {
          pop_find_queue(vp, collector);
        }
        add_to_find_queue_t(&data, collector);
      }
    }
  }  // end unrolled

#ifdef DEEP_FIND_LEAN
#if !(defined(DEEP_VECTORIZATION) && defined(CAS_FIND_QUEUE16) && defined(UNIFORM_HT_SUPPORT)) || \
    defined(DEEP_FIND_SCALAR) || defined(DEEP_FIND_READABLE) || defined(CALC_STATS)
#error "DEEP_FIND_LEAN: D_best's flags, without DEEP_FIND_SCALAR / DEEP_FIND_READABLE / CALC_STATS"
#endif
  // =============================================================================================
  // find_batch_d_best's algorithm (same probes, prefetches, look-ahead and results) with less address work:
  //   ring     mapped twice back to back (alloc_mirrored_find_queue): completion k of a step reads entry tail[k]
  //            and prefetches for tail[k + DISTANCE] at constant offsets. One wrap of tail and head per 4 finds
  //            instead of 2 per find, and the push never has to split its block.
  //   hash     read by the andn straight from the entry; the reprobe path loads it again.
  //   results  written at result[k]; result moves once per step (a not-found completion moves it back by one).
  //   table    with DEEP_HASH_X8 the masked hash is the bucket index * 2: address = table + masked * 8, no shl.
  // =============================================================================================
  inline __attribute__((always_inline)) void find_batch_d_lean(FindArguments args, ValuePairs &vp,
                                                               collector_type *collector) {
    static_assert(sizeof(FQE) == 16 && offsetof(FQE, hash) == 8 && offsetof(FQE, key_id) == 12);
    static_assert(sizeof(FindArgument) == 16 && offsetof(FindArgument, id) == 12);
    static_assert(sizeof(FindResult) == 16 && offsetof(FindResult, value) == 8 && sizeof(KV) == 16);
    if (get_find_queue_sz() >= find_queue_sz - 1) [[likely]] {
      FQE *const ring = this->find_queue;
      const uintptr_t ring_bytes = (uintptr_t)find_ring_slots() * sizeof(FQE);
      const auto wrap = [ring_bytes](FQE *p) -> FQE * { return reinterpret_cast<FQE *>((uintptr_t)p & ~ring_bytes); };
      FQE *tail = ring + this->find_tail;
      FQE *head = ring + this->find_head;
      FindResult *result = vp.second;
      const char *const table = reinterpret_cast<const char *>(this->hashtable);
#ifdef DEEP_HASH_X8
      const uint32_t not_mask = ~((uint32_t)HT_BUCKET_MASK << 1);
#define LEAN_ANDN "andnl %2, %1, %k0"
      constexpr uint64_t SCALE = 8;
#else
      const uint32_t not_mask = ~(uint32_t)HT_BUCKET_MASK;
#define LEAN_ANDN "andnl %2, %1, %k0\n\tshlq $4, %0"
      constexpr uint64_t SCALE = 1;
#endif
      // bucket of a hash in memory / in a register
      const auto bucket_m = [not_mask, table](const uint32_t &hash) -> const char * {
        uint64_t o;
        __asm__(LEAN_ANDN : "=r"(o) : "r"(not_mask), "m"(hash));
        return table + o * SCALE;
      };
      const auto bucket_r = [not_mask, table](uint32_t hash) -> const char * {
        uint64_t o;
        __asm__(LEAN_ANDN : "=r"(o) : "r"(not_mask), "r"(hash));
        return table + o * SCALE;
      };
#undef LEAN_ANDN
      const __m512i zero = _mm512_setzero_si512();
      FindArgument *arg = args.data();
      FindArgument *const steps_end = arg + (args.size() & ~(size_t)3);
      for (; arg != steps_end; arg += 4) {
        // ===== pop: complete 4 finds =====
#pragma GCC unroll 4
        for (uint32_t k = 0; k < 4; k++) {
          for (;;) {  // until entry tail[k] completes; a reprobe moves tail on by one
            __builtin_prefetch(bucket_m(tail[k + PREFETCH_FIND_NEXT_DISTANCE].hash), false, 3);
            const __m512i line = _mm512_load_si512(bucket_m(tail[k].hash));
            __m512i keys;
            __asm__("vpbroadcastq %1, %0" : "=v"(keys) : "m"(tail[k].key));
            const __mmask8 key_hit = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, keys);
            if (key_hit) [[likely]] {
              __mmask8 value_lane;
              __asm__("kaddb %1, %1, %0" : "=k"(value_lane) : "k"(key_hit));
              const __m128i value = _mm512_castsi512_si128(_mm512_maskz_compress_epi64(value_lane, line));
              _mm_storeu_si128(reinterpret_cast<__m128i *>(result + k),
                               _mm_unpacklo_epi64(_mm_cvtsi32_si128((int)tail[k].key_id), value));
              break;
            }
            if (_mm512_mask_cmpeq_epu64_mask(KEYMSK, line, zero)) {  // absent: result[k] is not used up
              result--;
              break;
            }
            // bucket full, key elsewhere: re-queue with the next probe's hash (reads *entry before head moves)
            const FQE &entry = tail[k];
            const uint32_t next_hash = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)entry.hash);
            __builtin_prefetch(bucket_r(next_hash), false, 1);
            _mm_storeu_si128(
                reinterpret_cast<__m128i *>(head),
                _mm_insert_epi32(_mm_loadu_si128(reinterpret_cast<const __m128i *>(&entry)), (int)next_hash, 2));
            head = wrap(head + 1);
            tail = wrap(tail + 1);
          }
        }
        tail = wrap(tail + 4);
        result += 4;
        // ===== push: queue the next 4 arguments =====
        uint32_t hash[4];
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) {
          hash[j] = (uint32_t)_mm_crc32_u64(0xffffffff, arg[j].key);
          __builtin_prefetch(bucket_r(hash[j]), false, 1);
        }
        _mm512_storeu_si512(head, _mm512_loadu_si512(arg));  // may run into the second mapping
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) head[j].hash = hash[j];
        head = wrap(head + 4);
      }
      this->find_tail = tail - ring;
      this->find_head = head - ring;
      vp.first += result - vp.second;
      for (FindArgument *const end = args.data() + args.size(); arg != end; ++arg) {
        pop_find_queue(vp, collector);
        add_to_find_queue_t(arg, collector);
      }
    } else [[unlikely]] {
      for (auto &data : args) {
        if (get_find_queue_sz() >= find_queue_sz - 1) pop_find_queue(vp, collector);
        add_to_find_queue_t(&data, collector);
      }
    }
  }
#endif  // DEEP_FIND_LEAN

#ifdef DEEP_FIND_READABLE
#if !(defined(DEEP_VECTORIZATION) && defined(CAS_FIND_QUEUE16) && defined(DEEP_FIND_RES128) && \
      defined(DEEP_FIND_KADD) && defined(UNIFORM_HT_SUPPORT)) ||                               \
    defined(DEEP_FIND_PLAIN_AND) || defined(DEEP_FIND_EMBCAST) || defined(CALC_STATS)
#error "DEEP_FIND_READABLE is the D_best configuration written out; build it with D_best's flags"
#endif
  // =============================================================================================
  // find_batch for 16 B FindArguments, D_best written out in one body.
  //
  // Same algorithm and the same machine code as find_batch_impl's DEEP_VECTORIZATION path with
  // DEEP_FIND_RES128, DEEP_FIND_KADD, the andn asm and UNIFORM_HT_SUPPORT (asm_study build D_best).
  //
  // Data structures
  //   table   buckets of 64 B = one cache line = 4 KV pairs {key, value}; keys in the even
  //           qwords, values in the odd ones. A key lives in bucket (hash & bucket mask).
  //   ring    the find queue: a ring of 16 B entries {key, hash, key_id}, kept full. tail/head are
  //           pointers to entries. The ring is S bytes and aligned to 2*S, so every entry address has
  //           bit S clear and the address one past the end (ring + S) has it set: a pointer wraps by
  //           clearing that bit (pointer & ~S), no base + offset arithmetic.
  //   prefetches: each bucket is prefetched twice. When a key is queued (push): prefetcht2,
  //           DRAM -> L2. PREFETCH_FIND_NEXT_DISTANCE entries before it is popped: prefetcht0,
  //           L2 -> L1. So the pop's load of the bucket normally hits L1.
  //
  // One step = 4 arguments:
  //   pop   complete 4 finds from the tail of the ring. Per entry: load its bucket, compare the
  //         4 keys with the entry's key.
  //           hit       -> write the 16 B result {key_id, value}.
  //           empty key -> not found.
  //           otherwise -> the bucket is full and the key is elsewhere: re-queue the entry at the
  //                        head with the next probe's hash, and pop the next entry instead.
  //   push  hash the next 4 arguments, prefetch their buckets, append them to the ring.
  // 4 completions free 4 slots and 4 pushes fill them, so the ring stays full.
  // =============================================================================================
  inline __attribute__((always_inline)) void find_batch_d_best(FindArguments args, ValuePairs &vp,
                                                               collector_type *collector) {
    static_assert(sizeof(FQE) == 16 && offsetof(FQE, hash) == 8 && offsetof(FQE, key_id) == 12,
                  "16 B ring entry {key, hash, key_id}");
    static_assert(sizeof(FindArgument) == 16 && offsetof(FindArgument, id) == 12,
                  "a FindArgument {key, -, id} has the ring entry's layout");
    static_assert(sizeof(FindResult) == 16 && offsetof(FindResult, value) == 8, "16 B result {id, value}");
    static_assert(sizeof(KV) == 16, "bucket byte offset = bucket index * 16");
    constexpr uint64_t ENTRY = 16;  // bytes per ring entry

    const bool ring_full = ((this->find_head - this->find_tail) & FIND_QUEUE_SZ_MASK) >= (find_queue_sz - 1);
    if (ring_full) [[likely]] {
      // ---- the ring ----
      FQE *const ring = this->find_queue;
      FQE *const ring_end = ring + this->find_queue_sz;
      const uintptr_t ring_bytes = (uintptr_t)this->find_queue_sz * ENTRY;  // S: a power of 2
      // p in [ring, ring + 2S) -> p wrapped into [ring, ring + S)
      const auto wrap = [ring_bytes](FQE *p) -> FQE * { return reinterpret_cast<FQE *>((uintptr_t)p & ~ring_bytes); };
      FQE *tail = ring + this->find_tail;  // next entry to pop
      FQE *head = ring + this->find_head;  // next free slot

      // ---- the results ----
      FindResult *result = vp.second;  // next 16 B result slot
      uint32_t not_found = 0;

      // ---- the table ----
      const char *const table = reinterpret_cast<const char *>(this->hashtable);
      const uint32_t not_bucket_mask = ~(uint32_t)HT_BUCKET_MASK;
      // Byte offset of a hash's bucket: (hash & bucket_mask) * 16, written as andn + shl.
      // Why asm: in C, gcc copies the mask register before every `and`; andn has a separate
      // destination, and doing the shift in the same asm keeps the index in that register.
      // "rm": the hash can be read straight from a ring entry.
      const auto bucket_offset = [not_bucket_mask](uint32_t hash) -> uint64_t {
        uint64_t offset;
        __asm__("andnl %2, %1, %k0\n\tshlq $4, %0" : "=&r"(offset) : "r"(not_bucket_mask), "rm"(hash));
        return offset;
      };
      // The entry's key in all 8 qwords, broadcast straight from memory (one load uop).
      // Why asm: with _mm512_set1_epi64 gcc loads the key into a GPR first.
      const auto broadcast_key = [](const FQE &entry) -> __m512i {
        __m512i keys;
        __asm__("vpbroadcastq %1, %0" : "=v"(keys) : "m"(entry.key));
        return keys;
      };
      // mask << 1 as mask + mask (kaddb). Why asm: gcc turns _kadd_mask8(m, m) back into kshiftlb.
      const auto mask_shift_left_1 = [](__mmask8 mask) -> __mmask8 {
        __mmask8 shifted;
        __asm__("kaddb %1, %1, %0" : "=k"(shifted) : "k"(mask));
        return shifted;
      };

      const __m512i zero = _mm512_setzero_si512();
      FindArgument *arg = args.data();
      // batch_len is a multiple of 4 (checked in the constructor); only a caller's short final
      // batch leaves 1-3 arguments, handled one by one after the loop
      FindArgument *const steps_end = arg + (args.size() & ~(size_t)3);

      for (; arg != steps_end; arg += 4) {
        // ===== pop: complete 4 finds =====
#pragma GCC unroll 4
        for (uint32_t k = 0; k < 4; k++) {
          for (;;) {  // pop entries until one completes (hit or not found)
            // second prefetch, L2 -> L1, for the entry PREFETCH_FIND_NEXT_DISTANCE slots behind this one
            const FQE &ahead = *wrap(tail + PREFETCH_FIND_NEXT_DISTANCE);
            __builtin_prefetch(table + bucket_offset(ahead.hash), false, 3);

            FQE &entry = *tail;
            tail = wrap(tail + 1);
            const char *const bucket = table + bucket_offset(entry.hash);
            const __m512i line = _mm512_load_si512(bucket);  // {key0, value0, ..., key3, value3}
            // which key slot holds the key (KEYMSK = the even qwords)
            const __mmask8 key_hit = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, broadcast_key(entry));

            if (key_hit) [[likely]] {
              // the value is the qword after the matching key: compress that lane down to lane 0,
              // pair it with the key_id, and write the 16 B result {key_id, value}
              const __mmask8 value_lane = mask_shift_left_1(key_hit);
              const __m128i value = _mm512_castsi512_si128(_mm512_maskz_compress_epi64(value_lane, line));
              const __m128i id_value = _mm_unpacklo_epi64(_mm_cvtsi32_si128((int)entry.key_id), value);
              _mm_storeu_si128(reinterpret_cast<__m128i *>(result), id_value);
              result++;
              break;
            }
            if (_mm512_mask_cmpeq_epu64_mask(KEYMSK, line, zero)) {  // an empty key slot: the key is absent
              not_found++;
              break;
            }
            // The bucket is full and does not hold the key: probe the next bucket (uniform probing:
            // next hash = crc32 of this one). Prefetch it (DRAM -> L2) and re-queue the entry at the
            // head with the new hash: one 16 B load of the entry, replace dword 2 (the hash), one store.
            const uint32_t next_hash = (uint32_t)_mm_crc32_u64(0xffffffff, (uint64_t)entry.hash);
            __builtin_prefetch(table + bucket_offset(next_hash), false, 1);
            const __m128i requeued =
                _mm_insert_epi32(_mm_loadu_si128(reinterpret_cast<const __m128i *>(&entry)), (int)next_hash, 2);
            _mm_storeu_si128(reinterpret_cast<__m128i *>(head), requeued);
            head = wrap(head + 1);
          }
        }

        // ===== push: queue the next 4 arguments =====
        uint32_t hash[4];
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) {
          hash[j] = (uint32_t)_mm_crc32_u64(0xffffffff, arg[j].key);
          __builtin_prefetch(table + bucket_offset(hash[j]), false, 1);  // first prefetch, DRAM -> L2
        }
        // A FindArgument {key, -, id} already has the ring entry's layout: copy the 4 of them as
        // one 64 B block, then write the 4 hashes into it (4 dword stores; cheaper than building
        // the hashes into the vector).
        const __m512i block = _mm512_loadu_si512(arg);
        if (head + 4 <= ring_end) [[likely]] {
          _mm512_storeu_si512(head, block);
#pragma GCC unroll 4
          for (int j = 0; j < 4; j++) head[j].hash = hash[j];
        } else {
          // The block would run past the end of the ring: insert the hashes (dword 4j+2 of
          // entry j), store the part that fits at head and the rest at the start of the ring.
          // The second store's address lies before the ring by `room` bytes; those lanes are
          // masked off (AVX-512 masked stores do not fault on masked lanes).
          const __m512i with_hashes = _mm512_mask_expand_epi32(
              block, 0x4444, _mm512_castsi128_si512(_mm_set_epi32(hash[3], hash[2], hash[1], hash[0])));
          const uint64_t room = (char *)ring_end - (char *)head;  // 16, 32 or 48 bytes
          const __mmask16 fits = (__mmask16)((1u << (room / 4)) - 1);
          _mm512_mask_storeu_epi32(head, fits, with_hashes);
          _mm512_mask_storeu_epi32((char *)ring - room, (__mmask16)~fits, with_hashes);
        }
        head = wrap(head + 4);
      }

      this->find_tail = tail - ring;
      this->find_head = head - ring;
      vp.first += (steps_end - args.data()) - not_found;
      // 1-3 leftover arguments: the generic one-at-a-time path
      for (FindArgument *const end = args.data() + args.size(); arg != end; ++arg) {
        pop_find_queue(vp, collector);
        add_to_find_queue_t(arg, collector);
      }
    } else [[unlikely]] {
      // the ring is not full yet (the first batches): one argument at a time
      for (auto &data : args) {
        if (get_find_queue_sz() >= FIND_QUEUE_SZ_MASK) pop_find_queue(vp, collector);
        add_to_find_queue_t(&data, collector);
      }
    }
  }
#endif  // DEEP_FIND_READABLE

#ifdef DEEP_FIND_SCALAR
  // =============================================================================================
  // find_batch_best_scalar: find_batch_d_best with every AVX-512 / SSE vector operation replaced by
  // plain 64-bit loads, compares and stores (for running find_batch in an emulator without AVX).
  // Same ring, same prefetches (distance and hints), same table layout, same results.
  //   vector op in find_batch_d_best                 -> here
  //   64 B bucket load + vpcmpuq vs broadcast key    -> 4 qword loads of the key slots, 4 compares
  //   kaddb + vpcompressq (value after the key)       -> load the qword after the matching key
  //   vpcmpuq vs zero (empty key slot)                -> the same 4 key qwords compared with 0
  //   16 B result store {key_id, value}               -> two qword stores
  //   16 B re-queue (load, pinsrd hash, store)        -> qword key + dword hash + dword key_id stores
  //   64 B push of 4 arguments (+ masked wrap stores) -> per argument: qword key, dword hash, dword id
  //   andn asm for the bucket offset (BMI1, VEX)      -> (hash & mask) << 4 in C
  // crc32 (SSE4.2, a scalar instruction) is kept, via __builtin_ia32_crc32di: the _mm_crc32_u64 wrapper
  // carries the file's AVX target and cannot be inlined into a no-avx function.
  // =============================================================================================
  // noinline + target("no-avx"): compiled without AVX/AVX2/AVX-512 (and without VEX encodings), so the
  // compiler cannot re-vectorize the scalar code; out of line so it is not inlined into AVX code. No lambdas
  // (they would not inherit the target). Calls out of it (pop_find_queue, add_to_find_queue_t: 1-3 leftover
  // arguments, or a ring that is not yet full) still go to the regular, vectorized code.
  //
  // DEEP_FIND_SCALAR_VCMP: the same function with only the bucket compare vectorized: one 64 B zmm load of the bucket
  // and two vpcmpuq (vs the broadcast key, vs zero) give the hit / empty masks; the value is a scalar load at
  // bucket[ctz(hit) + 1]. This removes the data-dependent "key in slot 0?" branch (mispredicted ~21 % of finds at
  // fill 10); everything else is the scalar code. Compiled with the file's target (AVX-512) instead of no-avx.
#ifdef DEEP_FIND_SCALAR_CMOV
  // (a == b) ? t : f, guaranteed to be a cmp + cmove (a C ternary may be if-converted back into a branch)
  static inline __attribute__((always_inline, target("no-avx"))) const uint64_t *cmov_eq(uint64_t a, uint64_t b,
                                                                                  const uint64_t *t, const uint64_t *f) {
    asm("cmpq %[b], %[a]\n\tcmoveq %[t], %[f]" : [f] "+r"(f) : [a] "r"(a), [b] "r"(b), [t] "r"(t) : "cc");
    return f;
  }
#define CMOV_EQ(a, b, t, f) cmov_eq((a), (b), (t), (f))
  uint64_t lp_sentinel_ = 0;  // DEEP_CMOV_SENTINEL: "no slot matched" (never dereferenced on the hit path)
#endif
#ifdef DEEP_FIND_SCALAR_VCMP
  __attribute__((noinline)) void find_batch_best_scalar(FindArguments args, ValuePairs &vp, collector_type *collector) {
#else
  __attribute__((noinline, target("no-avx"))) void find_batch_best_scalar(FindArguments args, ValuePairs &vp,
                                                                          collector_type *collector) {
#endif
    static_assert(sizeof(FQE) == 16 && offsetof(FQE, hash) == 8 && offsetof(FQE, key_id) == 12,
                  "16 B ring entry {key, hash, key_id}");
    static_assert(sizeof(FindArgument) == 16 && offsetof(FindArgument, id) == 12,
                  "a FindArgument {key, -, id} has the ring entry's layout");
    static_assert(sizeof(FindResult) == 16 && offsetof(FindResult, value) == 8, "16 B result {id, value}");
    static_assert(sizeof(KV) == 16, "bucket byte offset = bucket index * 16");
    constexpr uint64_t ENTRY = 16;  // bytes per ring entry

    const bool ring_full = ((this->find_head - this->find_tail) & FIND_QUEUE_SZ_MASK) >= (find_queue_sz - 1);
    if (ring_full) [[likely]] {
      FQE *const ring = this->find_queue;
      const uintptr_t ring_bytes = (uintptr_t)this->find_queue_sz * ENTRY;
#define WRAP(p) (reinterpret_cast<FQE *>((uintptr_t)(p) & ~ring_bytes))
      FQE *tail = ring + this->find_tail;
      FQE *head = ring + this->find_head;

      FindResult *result = vp.second;
      uint32_t not_found = 0;

      const char *const table = reinterpret_cast<const char *>(this->hashtable);
#ifdef DEEP_FIND_LP
      const uint64_t bucket_mask = this->capacity - 1;  // no buckets: the hash picks a 16 B slot
#else
      const uint64_t bucket_mask = (uint64_t)HT_BUCKET_MASK;
#endif
#define BUCKET_OFFSET(h) ((((uint64_t)(h)) & bucket_mask) << 4)

      FindArgument *arg = args.data();
      FindArgument *const steps_end = arg + (args.size() & ~(size_t)3);

      for (; arg != steps_end; arg += 4) {
        // ===== pop: complete 4 finds =====
#pragma GCC unroll 4
        for (uint32_t k = 0; k < 4; k++) {
          for (;;) {
            const FQE &ahead = *WRAP(tail + PREFETCH_FIND_NEXT_DISTANCE);
            __builtin_prefetch(table + BUCKET_OFFSET(ahead.hash), false, 3);

            FQE &entry = *tail;
            tail = WRAP(tail + 1);
            const uint64_t *const bucket = reinterpret_cast<const uint64_t *>(table + BUCKET_OFFSET(entry.hash));
            const uint64_t key = entry.key;
#ifdef DEEP_FIND_SCALAR_VCMP
            // whole bucket in one zmm; key slots = even qwords (mask 0x55)
            const __m512i line = _mm512_load_si512(bucket);
            const __mmask8 hit = _mm512_mask_cmpeq_epu64_mask(0x55, line, _mm512_set1_epi64((long long)key));
            if (hit) [[likely]] {
              *reinterpret_cast<uint64_t *>(result) = (uint64_t)entry.key_id;  // {id, zero padding}
              result->value = bucket[__builtin_ctz(hit) + 1];                  // the qword after the matching key
              result++;
              break;
            }
            if (_mm512_mask_cmpeq_epu64_mask(0x55, line, _mm512_setzero_si512())) {  // an empty key slot: absent
              not_found++;
              break;
            }
#elif defined(DEEP_FIND_LP)
            // no buckets: start at the home slot, walk slot by slot to the end of its cache line; at the line end
            // reprobe (crc32 of the hash -> a new home slot, prefetcht1, re-queue) as the insert does
            {
              const uint64_t *p = bucket;
              bool done = false;
              for (;;) {
                const uint64_t k = p[0];
                if (k == key) [[likely]] {
                  *reinterpret_cast<uint64_t *>(result) = (uint64_t)entry.key_id;  // {id, zero padding}
                  result->value = p[1];
                  result++;
                  done = true;
                  break;
                }
                if (k == 0) {  // an empty slot: the key is absent
                  not_found++;
                  done = true;
                  break;
                }
                p += 2;
                if (((uintptr_t)p & 63) == 0) break;  // crossed the cache line: reprobe
              }
              if (done) break;
            }
#elif defined(DEEP_FIND_SCALAR_CMOV) && defined(DEEP_CMOV_SENTINEL)
            // branch-free slot select through all 4 slots, starting from a sentinel: hit = "pointer moved", so the
            // compares are done once (in the cmov chain) and not again for the hit test
            const uint64_t k0 = bucket[0], k1 = bucket[2], k2 = bucket[4], k3 = bucket[6];
            const uint64_t *const none = &lp_sentinel_;
            const uint64_t *vp_ = none;
            vp_ = CMOV_EQ(k3, key, bucket + 7, vp_);
            vp_ = CMOV_EQ(k2, key, bucket + 5, vp_);
            vp_ = CMOV_EQ(k1, key, bucket + 3, vp_);
            vp_ = CMOV_EQ(k0, key, bucket + 1, vp_);
            if (vp_ != none) [[likely]] {
              *reinterpret_cast<uint64_t *>(result) = (uint64_t)entry.key_id;  // {id, zero padding}
              result->value = *vp_;
              result++;
              break;
            }
            if ((k0 == 0) | (k1 == 0) | (k2 == 0) | (k3 == 0)) {  // an empty key slot: the key is absent
              not_found++;
              break;
            }
#elif defined(DEEP_FIND_SCALAR_CMOV)
            // branch-free slot select: keys are unique, so at most one slot matches. Pick the value pointer with a
            // cmov chain (no "key in slot 0?" branch), then one branch on "found at all", which is taken for every
            // present key and so predicts well. The value load is unconditional (it stays inside the bucket).
            const uint64_t k0 = bucket[0], k1 = bucket[2], k2 = bucket[4], k3 = bucket[6];
            const uint64_t *vp_ = bucket + 7;           // slot 3's value
            vp_ = CMOV_EQ(k2, key, bucket + 5, vp_);
            vp_ = CMOV_EQ(k1, key, bucket + 3, vp_);
            vp_ = CMOV_EQ(k0, key, bucket + 1, vp_);
            const uint64_t value = *vp_;
            const bool hit = (k0 == key) | (k1 == key) | (k2 == key) | (k3 == key);  // bitwise |: no short circuit
            if (hit) [[likely]] {
              *reinterpret_cast<uint64_t *>(result) = (uint64_t)entry.key_id;  // {id, zero padding}
              result->value = value;
              result++;
              break;
            }
            if ((k0 == 0) | (k1 == 0) | (k2 == 0) | (k3 == 0)) {  // an empty key slot: the key is absent
              not_found++;
              break;
            }
#else
            // the 4 key slots are qwords 0, 2, 4, 6; each value is the qword after its key
            const uint64_t k0 = bucket[0], k1 = bucket[2], k2 = bucket[4], k3 = bucket[6];
            int slot = -1;
            if (k0 == key) slot = 0;
            else if (k1 == key) slot = 1;
            else if (k2 == key) slot = 2;
            else if (k3 == key) slot = 3;

            if (slot >= 0) [[likely]] {
              *reinterpret_cast<uint64_t *>(result) = (uint64_t)entry.key_id;  // {id, zero padding}
              result->value = bucket[2 * slot + 1];
              result++;
              break;
            }
            if (k0 == 0 || k1 == 0 || k2 == 0 || k3 == 0) {  // an empty key slot: the key is absent
              not_found++;
              break;
            }
#endif
            // full bucket without the key: next probe (uniform probing), prefetch it, re-queue at head
            const uint32_t next_hash = (uint32_t)__builtin_ia32_crc32di(0xffffffff, (uint64_t)entry.hash);
#ifdef DEEP_FIND_LP
            __builtin_prefetch(table + BUCKET_OFFSET(next_hash), false, 2);  // prefetcht1
#else
            __builtin_prefetch(table + BUCKET_OFFSET(next_hash), false, 1);
#endif
            const uint32_t key_id = entry.key_id;
            head->key = key;
            head->hash = next_hash;
            head->key_id = key_id;
            head = WRAP(head + 1);
          }
        }

        // ===== push: queue the next 4 arguments =====
#pragma GCC unroll 4
        for (int j = 0; j < 4; j++) {
          const uint32_t hash = (uint32_t)__builtin_ia32_crc32di(0xffffffff, arg[j].key);
          __builtin_prefetch(table + BUCKET_OFFSET(hash), false, 1);  // first prefetch, DRAM -> L2
          FQE *const slot = WRAP(head + j);                            // wraps per entry: no split store
          slot->key = arg[j].key;
          slot->hash = hash;
          slot->key_id = arg[j].id;
        }
        head = WRAP(head + 4);
      }
      this->find_tail = tail - ring;
      this->find_head = head - ring;
      vp.first += (steps_end - args.data()) - not_found;
      for (FindArgument *const end = args.data() + args.size(); arg != end; ++arg) {
        pop_find_queue(vp, collector);
        add_to_find_queue_t(arg, collector);
      }
    } else [[unlikely]] {
      for (auto &data : args) {
        if (get_find_queue_sz() >= FIND_QUEUE_SZ_MASK) pop_find_queue(vp, collector);
        add_to_find_queue_t(&data, collector);
      }
    }
#undef WRAP
#undef BUCKET_OFFSET
  }
#endif  // DEEP_FIND_SCALAR

#endif

  void *find_noprefetch(const void *data, collector_type *collector) override {
#ifdef CALC_STATS
    uint64_t distance_from_bucket = 0;
#endif
#ifdef LATENCY_COLLECTION
    const auto timer_start = collector->sync_start();
#endif

    uint64_t hash = this->hash((const char *)data);
    size_t idx = hash;
    // size_t idx = fastrange32(hash, this->capacity);  // modulo
    InsertFindArgument *item = const_cast<InsertFindArgument *>(
        reinterpret_cast<const InsertFindArgument *>(data));
    KV *curr;
    bool found = false;

    // printf("Thread %" PRIu64 ": Trying memcmp at: %" PRIu64 "\n",
    // this->thread_id, idx);
    for (auto i = 0u; i < this->capacity; i++) {
      idx = idx & (this->capacity - 1);
      curr = &this->hashtable[idx];

      if (curr->is_empty()) {
        found = false;
        goto exit;
      } else if (curr->compare_key(data)) {
        found = true;
        break;
      }
#ifdef CALC_STATS
      distance_from_bucket++;
#endif
      idx++;
    }

#ifdef CALC_STATS
    if (distance_from_bucket > this->max_distance_from_bucket) {
      this->max_distance_from_bucket = distance_from_bucket;
    }
    this->sum_distance_from_bucket += distance_from_bucket;
#endif
  exit:
#ifdef LATENCY_COLLECTION
    collector->sync_end(timer_start);
#endif

    // return empty_element if nothing is found
    if (!found) {
      // printf("key %" PRIu64 " not found at idx %" PRIu64 " | hash %" PRIu64
      //        "\n",
      //        item->key, idx, hash);
      curr = nullptr;
    }

    return curr;
  }

  void display() const override {
    for (size_t i = 0; i < this->capacity; i++) {
      if (!this->hashtable[i].is_empty()) {
        cout << this->hashtable[i] << endl;
      }
    }
  }

  size_t get_fill() const override {
    size_t count = 0;
    for (size_t i = 0; i < this->capacity; i++) {
      if (!this->hashtable[i].is_empty()) {
        count++;
      }
    }
    return count;
  }

  void flush_ht_from_cache() {
    for (size_t i = 0; i < this->capacity; i += 4) {
      _mm_clflush(&this->hashtable[i]);
    }
  }

  size_t get_capacity() const override { return this->capacity; }

  size_t get_max_count() const override {
    size_t count = 0;
    for (size_t i = 0; i < this->capacity; i++) {
      if (this->hashtable[i].get_value() > count) {
        count = this->hashtable[i].get_value();
      }
    }
    return count;
  }

  void print_to_file(std::string &outfile) const override {
    std::ofstream f(outfile);
    if (!f) {
      PLOG_ERROR.printf("Could not open outfile %s", outfile.c_str());
      return;
    }

    for (size_t i = 0; i < this->get_capacity(); i++) {
      if (!this->hashtable[i].is_empty()) {
        f << this->hashtable[i] << std::endl;
      }
    }
  }

 private:
  /// Assure thread-safety in constructor and destructor.
  static std::mutex ht_init_mutex;
  /// Reference counter of the global `hashtable`.
  static uint32_t ref_cnt;
  uint64_t capacity;

  KV empty_item;
  FQE *find_queue;
#ifdef DEEP_FIND_LEAN
  void *find_queue_area;  // the reservation the mirrored ring lies in
#endif
  KVQ *insert_queue;
#ifdef DEEP_VEC_INSERT
  // split insert queue: slot i is {ins_kv[i], ins_h[i]}. ins_h holds the crc hash (uniform probing) or
  // the bucket index (linear probing), as FindQ16::hash does.
  struct InsKV {
    key_type key;
    value_type value;
  };
  static_assert(sizeof(InsKV) == 16 && sizeof(InsertArgument) == 16 && offsetof(InsertArgument, value) == 8 &&
                    offsetof(InsertFindArgument, value) == 8 && sizeof(KV) == 16,
                "{key, value} entries are copied as 16 B between arguments, queue and buckets");
  InsKV *ins_kv;
  uint32_t *ins_h;
#endif

  // bucket index of a find-queue entry
  inline uint32_t fq_idx(const FQE *e) const { return fq_idx(e, (uint32_t)HT_BUCKET_MASK); }
  // same with the mask passed in: the find fast path keeps it in a register (the
  // entry stores could otherwise alias HT_BUCKET_MASK and force a reload each find)
  static inline uint32_t fq_idx(const FQE *e, uint32_t bmask) {
#ifdef CAS_FIND_QUEUE16
    return hash_idx(e->hash) & bmask;
#else
    (void)bmask;
    return e->idx;
#endif
  }

#ifdef CAS_FIND_QUEUE16
  // Write a 16 B entry. h = the crc hash (uniform probing) or the bucket index
  // (linear probing).
  static inline void fq_put(FQE *e, uint64_t key, uint32_t h, uint32_t id) {
    e->key = key;
    e->hash = h;
    e->key_id = id;
  }
#endif
  uint32_t find_head;
  uint32_t find_tail;
  uint32_t ins_head;
  uint32_t ins_tail;

  // const __mmask8 KEYMSK = 0b01010101;

  Hasher hasher_;

  uint64_t hash(const void *k) { return hasher_(k, this->key_length); }


  // void prefetch(uint64_t i) {
  //   prefetch_object<true /* write */>(
  //       &this->hashtable[i & (this->capacity - 1)],
  //       sizeof(this->hashtable[i & (this->capacity - 1)]));
  // }

  // // remove &, as it will generate instructions
  // void prefetch_read(uint64_t i) {
  //   prefetch_object<false /* write */>(&this->hashtable[i], 64);

  //   // we use pref_obj other places in code, probably good to keep it so we
  //   // only change pref type once
  //   //  const void* addr = (const void*) &this->hashtable[i];
  //   //  __builtin_prefetch((const void *)addr, false, 1);
  // }

#if defined(AVX_SUPPORT) && defined(BUCKETIZATION)

  uint64_t __find_simd(FQE *q, ValuePairs &vp) {
    uint64_t retry;
#ifdef CAS_FIND_QUEUE16
    // Item::find_simd reads an ItemQueue; the 16 B entry is compared here instead.
    size_t idx = fq_idx(q);
    {
      uint64_t *bucket = (uint64_t *)&this->hashtable[idx];
      const __m512i line = _mm512_load_si512(bucket);
      const __mmask8 key_cmp =
          _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, _mm512_set1_epi64(q->key));
      if (key_cmp) {
        vp.second[vp.first].id = q->key_id;
        vp.second[vp.first].value = bucket[_bit_scan_forward(key_cmp) + 1];
        vp.first++;
        return 0;
      }
      retry = _mm512_mask_cmpeq_epu64_mask(KEYMSK, line, _mm512_setzero_si512()) == 0;
    }
    if (retry) {
#ifdef UNIFORM_HT_SUPPORT
      uint64_t old_hash = q->hash;
      uint64_t hash = this->hash(&old_hash);
      idx = hash_idx(hash) & HT_BUCKET_MASK;
#else
      idx = (idx + CACHELINE_SIZE / sizeof(KV)) & HT_BUCKET_MASK;
      uint64_t hash = idx;
#endif
      prefetch_read(idx);
      fq_put(&this->find_queue[this->find_head], q->key, (uint32_t)hash, q->key_id);
      this->find_head++;
      this->find_head &= FIND_QUEUE_SZ_MASK;
#ifdef CALC_STATS
      this->num_reprobes++;
#endif
    }
    return retry;
#else
    size_t idx = q->idx;

    KV *curr_cacheline = &this->hashtable[idx];
    uint64_t found = curr_cacheline->find_simd(q, &retry, vp);

    if (retry) {
#ifdef UNIFORM_HT_SUPPORT
      uint64_t old_hash = q->key_hash;
      uint64_t hash = this->hash(&old_hash);
      idx = hash & (this->capacity - 1);
#ifdef BUCKETIZATION
      idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif
      this->find_queue[this->find_head].key_hash = hash;
#else
      idx += CACHELINE_SIZE / sizeof(KV);
      idx = idx & (this->capacity - 1);
#endif

      prefetch_read(idx);

      this->find_queue[this->find_head].key = q->key;
      this->find_queue[this->find_head].key_id = q->key_id;
      this->find_queue[this->find_head].idx = idx;
#ifdef LATENCY_COLLECTION
      this->find_queue[this->find_head].timer_id = q->timer_id;
#endif
      this->find_head++;
      this->find_head &= FIND_QUEUE_SZ_MASK;

#ifdef CALC_STATS
      this->num_reprobes++;
#endif
    }

    return retry;
#endif  // CAS_FIND_QUEUE16
  }

#endif

#ifndef CAS_FIND_QUEUE16
  uint64_t __find_branched(KVQ *q, ValuePairs &vp, collector_type *collector) {
    // hashtable idx where the data should be found
    size_t idx = q->idx;
    uint64_t found = 0;

  try_find:
    KV *curr = &this->hashtable[idx];
    uint64_t retry;
    found = curr->find(q, &retry, vp);

    if (retry) {
      // insert back into queue, and prefetch next bucket.
      // next bucket will be probed in the next run
      idx++;
      idx = idx & (this->capacity - 1);  // modulo

      // If idx still on a cacheline, keep looking until idx spill over
      if ((idx & KEYS_IN_CACHELINE_MASK) != 0) {
        goto try_find;
      }

#ifdef UNIFORM_HT_SUPPORT
      uint64_t old_hash = q->key_hash;
      uint64_t hash = this->hash(&old_hash);
      idx = hash & (this->capacity - 1);
#ifdef BUCKETIZATION
      idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif
      this->find_queue[this->find_head].key_hash = hash;
#else
      // we don't need this part of code, because branched idx already at start of next cacheline
      // idx += CACHELINE_SIZE / sizeof(KV);
      // idx = idx & (this->capacity - 1);
#endif

      // key is at a different cacheline, prefetch and delay the find

      prefetch_read(idx);

      this->find_queue[this->find_head].key = q->key;
      this->find_queue[this->find_head].key_id = q->key_id;
      this->find_queue[this->find_head].idx = idx;
#ifdef LATENCY_COLLECTION
      this->find_queue[this->find_head].timer_id = q->timer_id;
#endif

      this->find_head++;
      this->find_head &= FIND_QUEUE_SZ_MASK;
#ifdef CALC_STATS
      this->num_reprobes++;
#endif
    } else {
#ifdef LATENCY_COLLECTION
      collector->end(q->timer_id);
#endif
    }

    return retry;
  }
#endif

  uint64_t __find_one(FQE *q, ValuePairs &vp, collector_type *collector) {
    if (q->key == this->empty_item.get_key()) {
      return __find_empty(q, vp);
    }
#if defined(CAS_SIMD)
#ifdef AVX_SUPPORT
    return __find_simd(q, vp);
#else
#error "AVX is not supported, compilation failed."
#endif
#else
    return __find_branched(q, vp, collector);
#endif
  }  // end __find_one()

  /// Update or increment the empty key.
  uint64_t __find_empty(FQE *q, ValuePairs &vp) {
    if (empty_slot_exists_) {
      vp.second[vp.first].id = q->key_id;
      vp.second[vp.first].value = empty_slot_;
      vp.first++;
    }
    return empty_slot_;
  }


  // Insert-path prefetch, selected by -DCAS_PREFETCH_INSERTION (see
  // CMakeLists.txt). DOUBLE pairs this queue-time prefetch with a second,
  // dequeue-time prefetchw in flush_if_needed/pop_insert_queue/insert_batch;
  // PREFETCHT1_ONLY is the same queue-time prefetch without that second one.
  // (locality 2 is prefetcht1.)
  inline void prefetch_insert(uint64_t idx) {
#if defined(CAS_INSERT_PREFETCH_DOUBLE) || defined(CAS_INSERT_PREFETCHT1_ONLY)
    __builtin_prefetch(&this->hashtable[idx], false, 2); // L2 prefetch first
#elif defined(CAS_INSERT_PREFETCH_PREFETCHW)
    __builtin_prefetch(&this->hashtable[idx], true, 3);
#elif defined(CAS_INSERT_PREFETCH_NONE)
    (void)idx;
#else
#error "no CAS_PREFETCH_INSERTION choice defined; configure with cmake"
#endif
  }

#if defined(CAS_FIND_EMBCAST) || defined(DEEP_FIND_EMBCAST)
  // vpcmpequq against the key as a {1to8} memory-broadcast operand. gcc does not
  // fold _mm512_set1_epi64(*key) into the compare by itself: it keeps the key in
  // a GPR + vpbroadcastq, or emits a separate broadcast load.
  static inline __mmask8 cmp_key_bcast(__m512i line, const uint64_t *key) {
    __mmask8 k;
    const __mmask8 km = KEYMSK;
    __asm__("vpcmpequq %2%{1to8%}, %1, %0%{%3%}"
            : "=k"(k)
            : "v"(line), "m"(*key), "Yk"(km));
    return k;
  }
  // same compare, plus kortestb inside the asm; returns "any lane hit" as a flag output (=@ccnz)
  static inline bool cmp_key_bcast_nz(__m512i line, const uint64_t *key, __mmask8 &k) {
    bool nz;
    const __mmask8 km = KEYMSK;
    __asm__("vpcmpequq %3%{1to8%}, %2, %0%{%4%}\n\tkortestb %0, %0"
            : "=k"(k), "=@ccnz"(nz)
            : "v"(line), "m"(*key), "Yk"(km));
    return nz;
  }
#endif

  inline void prefetch_read(uint64_t idx) {
#ifdef DOUBLE_PREFETCH
    __builtin_prefetch(&this->hashtable[idx], false, 1);
#elif L1_PREFETCH
    __builtin_prefetch(&this->hashtable[idx], false, 3);
#elif L2_PREFETCH
    __builtin_prefetch(&this->hashtable[idx], false, 2);
#elif L3_PREFETCH
    __builtin_prefetch(&this->hashtable[idx], false, 1);
#elif NTA_PREFETCH
    __builtin_prefetch(&this->hashtable[idx], false, 0);
#elif NONE_PREFETCH
    // do nothing...
#endif
  }

  // The 128-bit CAS below claims an empty slot by writing the queue entry's
  // first 16 bytes ({key, value}) straight into the bucket. For the
  // aggregating table that is wrong: an insert means "one more occurrence of
  // this key", so the slot must be seeded with a count of 1, not with the
  // caller-supplied value (kmer counting inserts carry no meaningful value).
  // Every other Aggr_KV update path -- update_cas, insert_cas, insert, and the
  // SIMD key-match branch -- already increments by 1 and ignores q->value, so
  // this was the one place that leaked the caller's value into the count,
  // costing exactly one observation per distinct key. The Item path is
  // unchanged: for Item the helper is the same reinterpret it always was.
  static inline __int128 empty_slot_payload(KVQ *q) {
    if constexpr (std::is_same_v<KV, Aggr_KV>) {
      static_assert(sizeof(Aggr_KV) == sizeof(__int128),
                    "128-bit slot claim assumes a 16-byte Aggr_KV");
      Aggr_KV kv;
      kv.key = q->key;
      kv.count = 1;
      __int128 payload;
      memcpy(&payload, &kv, sizeof(payload));
      return payload;
    } else {
      return *(__int128 *)q;
    }
  }

  uint64_t __insert_branched(KVQ *q, collector_type *collector) {
    // hashtable idx at which data is to be inserted

    size_t idx = q->idx;
    KV *curr;

#if defined(CAS_SIMD) && defined(BUCKETIZATION)
    //  The intuition is, we load a snapshot of a cacheline of keys and see
    //  how far ahead we can skip into. It is okay to be outdated with the
    //  world, because, that just means we skip less than we could have. We can
    //  do this because keys are never deleted in the hashtable.

    // ex. We load a cacheline like this | - , - , 0, 0 |.
    //  The world can update the keys like this during operation | -, -, X, 0|
    // but it will never remove any of keys.

    uint64_t *bucket = (uint64_t *)&this->hashtable[idx];
    __m512i cacheline = _mm512_load_si512(bucket);

    // Check of the keys exists,
    __m512i key_vector = _mm512_set1_epi64(q->key);
    __mmask8 key_cmp =
        _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, key_vector);
    if (key_cmp > 0) {
      __mmask8 offset = _bit_scan_forward(key_cmp);
      if constexpr (std::is_same_v<KV, Aggr_KV>) {
        // Shared table: the count bump has to be atomic (see above).
        __sync_fetch_and_add(&bucket[(offset + 1)], 1);
      } else {
        bucket[(offset + 1)] = q->value;
        //_mm_stream_si64((long long int *)&bucket[(offset + 1)], (long long
        // int)q->value);
      }
      return 0;
    }

    // Check for empty slot
    __m512i zero_vector = _mm512_setzero_si512();
    __mmask8 ept_cmp =
        _mm512_mask_cmpeq_epu64_mask(KEYMSK, cacheline, zero_vector);
    if (ept_cmp != 0) {
      idx += (_bit_scan_forward(ept_cmp) >> 1);  // |-, -, 0, 0|
    } else {
#ifdef UNIFORM_HT_SUPPORT
      uint64_t old_hash = q->key_hash;
      uint64_t hash = this->hash(&old_hash);
      idx = hash & (this->capacity - 1);
#ifdef BUCKETIZATION
      idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif
      this->insert_queue[this->ins_head].key_hash = hash;
#else
      idx += 4;
      idx = idx & (this->capacity - 1);
#endif

      prefetch_insert(idx);

      this->insert_queue[this->ins_head].key = q->key;
      this->insert_queue[this->ins_head].value = q->value;
      this->insert_queue[this->ins_head].idx = idx;

#ifdef LATENCY_COLLECTION
      this->insert_queue[this->ins_head].timer_id = q->timer_id;
#endif

      ++this->ins_head;
      this->ins_head &= INSERT_QUEUE_SZ_MASK;

      return 1;
    }
#endif

    // cpu 1 -> | - -  - - |
    // cpu 2
  try_insert:
    curr = &this->hashtable[idx];

    // we first check if key is 0.if we use cas,
    // it will request for exclusive state unneccesarrily.

#ifdef READ_BEFORE_CAS
    if (curr->is_empty())
#endif
      if (__sync_bool_compare_and_swap((__int128 *)curr, 0,
                                       empty_slot_payload(q))) {
        return 0;
      }

    if (curr->compare_key(q)) {
      curr->update_cas(q);

#ifdef LATENCY_COLLECTION
      collector->end(q->timer_id);
#endif
      return 0;
    }

    idx++;
    idx = idx & (this->capacity - 1);  // modulo

    if ((idx & KEYS_IN_CACHELINE_MASK) != 0) {
      goto try_insert;
    }

#ifdef UNIFORM_HT_SUPPORT
    uint64_t old_hash = q->key_hash;
    uint64_t hash = this->hash(&old_hash);
    idx = hash & (this->capacity - 1);
#ifdef BUCKETIZATION
    idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif
    this->insert_queue[this->ins_head].key_hash = hash;
#endif

    prefetch_insert(idx);

    this->insert_queue[this->ins_head].key = q->key;
    this->insert_queue[this->ins_head].value = q->value;
    this->insert_queue[this->ins_head].idx = idx;

#ifdef LATENCY_COLLECTION
    this->insert_queue[this->ins_head].timer_id = q->timer_id;
#endif

    this->ins_head++;
    this->ins_head &= INSERT_QUEUE_SZ_MASK;

    return 1;
  }

  uint64_t __insert_one(KVQ *q, collector_type *collector) {
    if (q->key == this->empty_item.get_key()) {
      __insert_empty(q);
      return 0;
    } else {
      return __insert_branched(q, collector);
    }
  }

  /// Update or increment the empty key.
  void __insert_empty(KVQ *q) {
    if constexpr (std::is_same_v<KV, Item>) {
      empty_slot_ = q->value;
    } else if constexpr (std::is_same_v<KV, Aggr_KV>) {
      empty_slot_ += q->value;
    } else {
      assert(false && "Invalid template type");
    }
    empty_slot_exists_ = true;
  }

  uint64_t read_hashtable_element(const void *data) override {
    PLOG_FATAL << "Not implemented";
    assert(false);
    return -1;
  }

  void add_to_find_queue(void *data, collector_type *collector) {
    add_to_find_queue_t(reinterpret_cast<InsertFindArgument *>(data), collector);
  }

  template <typename Arg>
  void add_to_find_queue_t(const Arg *key_data, collector_type *collector) {

#ifdef LATENCY_COLLECTION
    const auto timer = collector->start();
#endif

    uint64_t hash = this->hash((const char *)&key_data->key);
    size_t idx = hash_idx(hash) & (this->capacity - 1);

#ifdef BUCKETIZATION
    idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif

    prefetch_read(idx);

#ifdef CAS_FIND_QUEUE16
#ifdef UNIFORM_HT_SUPPORT
    fq_put(&this->find_queue[this->find_head], key_data->key, (uint32_t)hash, key_data->id);
#else
    fq_put(&this->find_queue[this->find_head], key_data->key, (uint32_t)idx, key_data->id);
#endif
#else
    this->find_queue[this->find_head].idx = idx;
    this->find_queue[this->find_head].key = key_data->key;
    this->find_queue[this->find_head].key_id = key_data->id;

#ifdef UNIFORM_HT_SUPPORT
    this->find_queue[this->find_head].key_hash = hash;
#endif

#ifdef LATENCY_COLLECTION
    this->find_queue[this->find_head].timer_id = timer;
#endif
#endif

    this->find_head++;
    this->find_head &= FIND_QUEUE_SZ_MASK;
  }

  inline void add_to_insert_queue(void *data, collector_type *collector) {
    add_to_insert_queue_t(reinterpret_cast<InsertFindArgument *>(data), collector);
  }

#ifdef DEEP_VEC_INSERT
  template <typename Arg>
  inline void add_to_insert_queue_t(const Arg *key_data, collector_type *collector) {
    uint64_t hash = this->hash((const char *)&key_data->key);
    size_t idx = (hash_idx(hash) & (this->capacity - 1)) & ~(size_t)KEYS_IN_CACHELINE_MASK;
    prefetch_insert(idx);
    this->ins_kv[this->ins_head].key = key_data->key;
    this->ins_kv[this->ins_head].value = key_data->value;
#ifdef UNIFORM_HT_SUPPORT
    this->ins_h[this->ins_head] = (uint32_t)hash;
#else
    this->ins_h[this->ins_head] = (uint32_t)idx;
#endif
    this->ins_head = (this->ins_head + 1) & INSERT_QUEUE_SZ_MASK;
  }
#else
  template <typename Arg>
  inline void add_to_insert_queue_t(const Arg *key_data, collector_type *collector) {

#ifdef LATENCY_COLLECTION
    const auto timer = collector->start();
#endif

    uint64_t hash = this->hash((const char *)&key_data->key);
    size_t idx = hash & (this->capacity - 1);
#ifdef BUCKETIZATION
    idx = idx - (size_t)(idx & KEYS_IN_CACHELINE_MASK);
#endif

    prefetch_insert(idx);

    this->insert_queue[this->ins_head].idx = idx;
    this->insert_queue[this->ins_head].key = key_data->key;
    this->insert_queue[this->ins_head].value = key_data->value;

#ifdef UNIFORM_HT_SUPPORT
    this->insert_queue[this->ins_head].key_hash = hash;
#endif

#ifdef LATENCY_COLLECTION
    this->insert_queue[this->ins_head].timer_id = timer;
#endif

    this->ins_head++;
    this->ins_head &= INSERT_QUEUE_SZ_MASK;
  }
#endif  // DEEP_VEC_INSERT
};

/// Static variables
template <class KV, class KVQ>
KV *CASHashTable<KV, KVQ>::hashtable = nullptr;

template <class KV, class KVQ>
uint64_t CASHashTable<KV, KVQ>::empty_slot_ = 0;

template <class KV, class KVQ>
bool CASHashTable<KV, KVQ>::empty_slot_exists_ = false;

template <class KV, class KVQ>
std::mutex CASHashTable<KV, KVQ>::ht_init_mutex;

template <class KV, class KVQ>
uint32_t CASHashTable<KV, KVQ>::ref_cnt = 0;
}  // namespace kmercounter
#endif  // HASHTABLES_CAS_KHT_HPP
