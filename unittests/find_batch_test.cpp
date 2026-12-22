// find_batch correctness: every result {id, value} checked against a reference map.
// Built in each variant's build dir (the test inherits its add_definitions), so the same test checks
// D_best (find_batch_d_best, AVX-512) and D_scalar (find_batch_best_scalar, DEEP_FIND_SCALAR).
//
// One table, filled in stages (10, 50, 90, 99 % of slots). At each stage: find a shuffled mix of present
// keys and absent keys (random, never inserted), in batches of 64 plus a ragged batch (not a multiple of 4,
// exercises the leftover path), then flush the find queue. Checks:
//   - each present key's id returned exactly once, with that key's value
//   - no absent key's id returned
//   - vp.first per call matches the number of results written
// High fills exercise full buckets (re-probe + re-queue at head), absent keys the empty-slot exit.
#include <gtest/gtest.h>

#include <algorithm>
#include <cstdint>
#include <random>
#include <unordered_map>
#include <vector>

#include "hashtables/base_kht.hpp"
#include "types.hpp"
#include "hashtables/cas_kht.hpp"

namespace kmercounter {
extern Configuration config;
namespace {

constexpr uint64_t CAPACITY = 1ull << 22;  // slots (16 B each): 64 MiB, 2 MiB pages
constexpr uint32_t QUEUE = 128;            // find queue as in the benchmark (--find_queue 128)
constexpr uint32_t BATCH = 64;             // --batch-len 64

uint64_t splitmix(uint64_t &s) {
  uint64_t z = (s += 0x9e3779b97f4a7c15ull);
  z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ull;
  z = (z ^ (z >> 27)) * 0x94d049bb133111ebull;
  return z ^ (z >> 31);
}

TEST(FindBatchTest, ResultsMatchReference) {
  config.batch_len = BATCH;
  config.numa_split = 0;
  auto *ht = new CASHashTable<Item, ItemQueue>(CAPACITY, QUEUE, 0);
  collector_type *const collector{};

  uint64_t seed = 0x5eed1234abcdull;
  std::unordered_map<uint64_t, uint64_t> ref;  // key -> value
  std::vector<uint64_t> present;
  auto fresh_key = [&]() {
    for (;;) {
      uint64_t k = splitmix(seed);
      if (k != 0 && !ref.count(k)) return k;
    }
  };

  std::mt19937_64 rng(42);
  for (int fill : {10, 50, 90, 99}) {
    // ---- insert up to fill % of slots
    const uint64_t target = CAPACITY * fill / 100;
    std::vector<InsertFindArgument> ins;
    while (present.size() < target) {
      uint64_t k = fresh_key(), v = splitmix(seed) | 1;  // value != key, != 0
      ref[k] = v;
      present.push_back(k);
      ins.push_back(InsertFindArgument{k, v, 0});
    }
    for (size_t i = 0; i < ins.size(); i += BATCH) {
      size_t n = std::min<size_t>(BATCH, ins.size() - i);
      ht->insert_batch(InsertFindArguments(ins.data() + i, n), collector);
    }
    ht->flush_insert_queue(collector);
    ASSERT_EQ(ht->get_fill(), present.size()) << "fill " << fill;

    // ---- finds: 200k present (sampled) + 50k absent, shuffled
    std::vector<FindArgument> args;
    std::vector<uint64_t> expect;  // by id: value, or 0 = absent
    for (int i = 0; i < 200000; i++) {
      uint64_t k = present[rng() % present.size()];
      args.push_back(FindArgument{k, 0, (uint32_t)args.size()});
      expect.push_back(ref[k]);
    }
    for (int i = 0; i < 50000; i++) {
      uint64_t k;
      do k = splitmix(seed) | 2; while (ref.count(k));
      args.push_back(FindArgument{k, 0, (uint32_t)args.size()});
      expect.push_back(0);
    }
    std::shuffle(args.begin(), args.end(), rng);
    // re-number ids in shuffled order (ids are positions, so the check is a direct index)
    {
      std::vector<uint64_t> e2(args.size());
      for (size_t i = 0; i < args.size(); i++) { e2[i] = expect[args[i].id]; args[i].id = i; }
      expect.swap(e2);
    }

    std::vector<uint32_t> seen(args.size(), 0);
    uint64_t n_results = 0, bad_value = 0, absent_hit = 0;
    std::vector<FindResult> res(BATCH * 2 + QUEUE);
    auto consume = [&](ValuePairs &vp) {
      for (uint32_t r = 0; r < vp.first; r++) {
        const FindResult &f = res[r];
        ASSERT_LT(f.id, args.size());
        seen[f.id]++;
        n_results++;
        if (expect[f.id] == 0) absent_hit++;
        else if (f.value != expect[f.id]) bad_value++;
      }
    };
    size_t i = 0;
    const size_t ragged = 4 * 7 + 3;  // one call with 31 arguments: 7 deep steps + 3 leftovers
    while (i < args.size()) {
      size_t n = std::min<size_t>(i == BATCH * 10 ? ragged : BATCH, args.size() - i);
      ValuePairs vp{0, res.data()};
      ht->find_batch(FindArguments(args.data() + i, n), vp, collector);
      ASSERT_LE(vp.first, n + QUEUE);
      consume(vp);
      i += n;
    }
    for (int guard = 0; guard < 1000; guard++) {
      ValuePairs vp{0, res.data()};
      size_t left = ht->flush_find_queue(vp, collector);
      consume(vp);
      if (left == 0 && vp.first == 0) break;
    }

    uint64_t missing = 0, dup = 0, n_present = 0;
    for (size_t id = 0; id < args.size(); id++) {
      if (expect[id]) { n_present++; if (seen[id] == 0) missing++; }
      if (seen[id] > 1) dup++;
    }
    printf("fill %2d%%: %zu finds, %lu present, %lu results, missing %lu, dup %lu, bad value %lu, absent hit %lu\n",
           fill, args.size(), n_present, n_results, missing, dup, bad_value, absent_hit);
    EXPECT_EQ(missing, 0u) << "fill " << fill;
    EXPECT_EQ(dup, 0u) << "fill " << fill;
    EXPECT_EQ(bad_value, 0u) << "fill " << fill;
    EXPECT_EQ(absent_hit, 0u) << "fill " << fill;
    EXPECT_EQ(n_results, n_present) << "fill " << fill;
  }
}

}  // namespace
}  // namespace kmercounter
