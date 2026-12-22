#!/usr/bin/env bash
# asm_study: build one find-path variant from a fresh build dir and extract its find_batch asm.
#
#   ./build_variant.sh <variant> [outdir-suffix]
#   CXX_SET=gcc14 ./build_variant.sh D_best          # other compiler (see compilers below)
#
# Output: <variant>[<suffix>]/{dramhit, find_batch.S, find_batch.lines.S, compile_cmd.txt, macros.txt, md5.txt}
# Variants: two families, each a base build plus one-flag toggles (one PLAN.md technique per toggle).
#   S_* = scalar find path (DEEP_VECTORIZATION=OFF), the attempt10/qcs configuration
#   D_* = deep find path (DEEP_VECTORIZATION=ON), the attempt11/dvk_rka configuration
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC=/opt/DRAMHiT
V="${1:?variant}"; SUF="${2:-}"; FN=find_batch  # FN = function whose asm is extracted
OUT="$HERE/builds/$V$SUF"; BUILD="$OUT/build"
export NIX_CFLAGS_COMPILE="${NIX_CFLAGS_COMPILE//-march=native/}"

COMMON=(
  -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  -DDRAMHiT_VARIANT=2025_INLINE -DBRANCH=simd -DHASHER=crc -DKEY_LEN=8 -DKMER_LEN=8
  -DBENCHMARK_BACKEND=NONE -DCPUFREQ_MHZ=2700 -DBUCKETIZATION=ON -DUNIFORM_PROBING=ON
  -DREAD_BEFORE_CAS=ON -DCAS_FAST_PATH=ON -DPREFETCH=DOUBLE -DCAS_PREFETCH_INSERTION=DOUBLE
  -DCAS_FIND_COMPRESS_VALUE=ON -DCAS_FIND_KSHIFT=ON -DCALC_STATS=OFF -DLATENCY_COLLECTION=OFF
  -DSPLIT_ARGS=ON -DMARCH=native
)
# scalar base = attempt10/qcs (ring offsets, compress value, kshift; default prefetch distance 8)
SCALAR=(-DDEEP_VECTORIZATION=OFF -DFIND_PF_DIST= -DCAS_FIND_RING_OFFSETS=ON -DCAS_FIND_EMBCAST=OFF -DSCALAR_FIND_RES128=OFF)
# deep base = attempt11/dvk_rka (deep pop/push, distance 24, deep insert, RES128 + KADD, andn asm)
DEEP=(-DDEEP_VECTORIZATION=ON -DFIND_PF_DIST=24 -DCAS_FIND_RING_OFFSETS=ON -DDEEP_VEC_INSERT=ON
      -DDEEP_INS_HASH_SCALAR=1 -DINS_PF_DIST=24 -DDEEP_FIND_RES128=ON -DDEEP_FIND_KADD=ON
      -DDEEP_FIND_PLAIN_AND=OFF -DDEEP_FIND_EMBCAST=OFF)
case "$V" in
  S_base)    ARGS=("${SCALAR[@]}") ;;
  S_idx)     ARGS=("${SCALAR[@]}" -DCAS_FIND_RING_OFFSETS=OFF) ;;   # ring by index (PLAN: direct address)
  S_embcast) ARGS=("${SCALAR[@]}" -DCAS_FIND_EMBCAST=ON) ;;         # {1to8} compare (PLAN: avx mem compare)
  S_res128)  ARGS=("${SCALAR[@]}" -DSCALAR_FIND_RES128=ON) ;;       # 16 B result store (PLAN: register pressure)
  S_gprshift) ARGS=("${SCALAR[@]}" -DCAS_FIND_KSHIFT=OFF) ;;        # value mask shift in a GPR
  D_best)    ARGS=("${DEEP[@]}") ;;
  D_kshift)  ARGS=("${DEEP[@]}" -DDEEP_FIND_KADD=OFF) ;;            # kshiftlb instead of kaddb (PLAN: kadd)
  D_and)     ARGS=("${DEEP[@]}" -DDEEP_FIND_PLAIN_AND=ON) ;;        # C '&' instead of andn asm (PLAN: andn)
  D_embcast) ARGS=("${DEEP[@]}" -DDEEP_FIND_EMBCAST=ON) ;;          # {1to8} compare (PLAN: avx mem compare)
  D_embflag) ARGS=("${DEEP[@]}" -DDEEP_FIND_EMBCAST=ON "-DCMAKE_CXX_FLAGS=-DDEEP_EMBCAST_FLAG") ;;  # {1to8} + kortestb in asm, flag output
  D_valload) ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_VAL_LOAD") ;;      # value from the cache line (vpinsrq m64), not vpcompressq
  D_nopopt0) ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_NO_POP_T0") ;;     # no pop-time prefetcht0 (demand load refills L2 -> L1)
  D_pusht0)  ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_PUSH_T0") ;;       # push prefetcht0 (DRAM -> L1), no pop-time prefetch
  D_pusht0k) ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_PUSH_T0_KEEP") ;;  # push prefetcht0 (DRAM -> L1), pop-time prefetcht0 kept
  D_readable) ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_FIND_READABLE") ;;  # D_best written out readably (find_batch_d_best)
  D_rptr)    ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_FIND_READABLE") ;;  # = D_readable since master 8d4fbcbc: find_batch_d_best with the ring as pointers
  D_lring)   ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_FIND_LEAN") ;;      # D_best, ring mapped twice: no per-find wrap (find_batch_d_lean)
  D_lean)    ARGS=("${DEEP[@]}" "-DCMAKE_CXX_FLAGS=-DDEEP_FIND_LEAN -DDEEP_HASH_X8") ;;  # D_lring + bucket index from hash bits 1.. (scaled address, no shl)
  D_res512)  ARGS=("${DEEP[@]}" -DDEEP_FIND_RES128=OFF) ;;          # 64 B result assembly (PLAN: 128-bit store)
  D_scalar)  ARGS=("${DEEP[@]}" -DDEEP_FIND_SCALAR=ON); FN=find_batch_best_scalar ;;  # D_best with scalar loads/compares/stores (no AVX in the loop)
  D_vcmp)    ARGS=("${DEEP[@]}" -DDEEP_FIND_SCALAR_VCMP=ON); FN=find_batch_best_scalar ;;  # D_scalar with the bucket compare in AVX-512 (zmm load + vpcmpuq)
  D_cmov)    ARGS=("${DEEP[@]}" -DDEEP_FIND_SCALAR_CMOV=ON); FN=find_batch_best_scalar ;;  # D_scalar with a branch-free cmov slot select (no AVX)
  D_cmov4)   ARGS=("${DEEP[@]}" -DDEEP_FIND_SCALAR_CMOV=ON "-DCMAKE_CXX_FLAGS=-DDEEP_CMOV_SENTINEL"); FN=find_batch_best_scalar ;;  # D_cmov, 4-slot cmov chain from a sentinel (compares done once)
  D_lp)      ARGS=("${DEEP[@]}" -DDEEP_FIND_LP=ON); FN=find_batch_best_scalar ;;  # no buckets: 16 B slots, walk to the line end, crc32 reprobe (scalar find + insert)
  *) echo "unknown variant $V" >&2; exit 2 ;;
esac

# compilers (task 2). Default = the dev shell's gcc 11.3.
case "${CXX_SET:-default}" in
  default) ;;
  gcc*|clang*)
    BIN="$HERE/compilers/${CXX_SET}/bin"
    [[ -x $BIN/cc && -x $BIN/c++ ]] || { echo "no $BIN/{cc,c++}; run compilers/fetch.sh" >&2; exit 2; }
    ARGS+=(-DCMAKE_C_COMPILER="$BIN/cc" -DCMAKE_CXX_COMPILER="$BIN/c++")
    # clang: LTO bitcode needs the same LLVM's ar/ranlib and lld (the dev shell has LLVM 14)
    [[ -x $BIN/ar ]] && ARGS+=(-DCMAKE_AR="$BIN/ar" -DCMAKE_RANLIB="$BIN/ranlib" -DCMAKE_C_COMPILER_AR="$BIN/ar"
      -DCMAKE_CXX_COMPILER_AR="$BIN/ar" -DCMAKE_C_COMPILER_RANLIB="$BIN/ranlib" -DCMAKE_CXX_COMPILER_RANLIB="$BIN/ranlib"
      "-DCMAKE_EXE_LINKER_FLAGS=--ld-path=$BIN/ld.lld" "-DCMAKE_CXX_FLAGS=-Wno-c++11-narrowing") ;;
  *) echo "unknown CXX_SET" >&2; exit 2 ;;
esac

die() { echo "FAIL[$V$SUF]: $*" >&2; exit 1; }
rm -rf "$BUILD"; mkdir -p "$BUILD"
cmake -S "$SRC" -B "$BUILD" "${COMMON[@]}" "${ARGS[@]}" > "$BUILD/cmake.log" 2>&1 || { tail -20 "$BUILD/cmake.log"; die cmake; }
make -C "$BUILD" -j"${JOBS:-32}" dramhit > "$BUILD/make.log" 2>&1 || { grep -m5 -A8 -E "error" "$BUILD/make.log"; die make; }

CMD=$(python3 -c '
import json,sys
for e in json.load(open(sys.argv[1])):
    if e["file"].endswith("/zipfian_test.cpp"): print(e["command"]); break' "$BUILD/compile_commands.json")
echo "$CMD" > "$OUT/compile_cmd.txt"
SRCFILE=$(grep -oE '[^ ]+/zipfian_test\.cpp' <<<"$CMD" | tail -1)
PP=$(sed -E 's/ -o [^ ]+//; s/ -c [^ ]+//; s/ -MD|-MT [^ ]+|-MF [^ ]+//g' <<<"$CMD")
(cd "$BUILD" && eval "$PP -dM -E $SRCFILE") > "$OUT/macros.txt" 2>/dev/null || die preprocess
# every ON toggle must be a visible macro, every OFF toggle absent
for a in "${ARGS[@]}"; do
  [[ $a =~ ^-D(DEEP_FIND_[A-Z0-9_]+|CAS_FIND_[A-Z_]+|SCALAR_FIND_[A-Z0-9_]+|DEEP_VECTORIZATION)=(ON|OFF)$ ]] || continue
  m=${BASH_REMATCH[1]}; on=${BASH_REMATCH[2]}
  # last occurrence wins (variant toggles come after the family defaults)
  last=$(printf '%s\n' "${ARGS[@]}" | grep -E "^-D$m=" | tail -1); on=${last##*=}
  if [[ $on == ON ]]; then grep -qE "^#define $m( |$)" "$OUT/macros.txt" || die "$m not defined"
  else ! grep -qE "^#define $m( |$)" "$OUT/macros.txt" || die "$m defined"; fi
done

cp "$BUILD/dramhit" "$OUT/dramhit"
nm -S "$OUT/dramhit" > "$OUT/syms.txt"
SYM=$(c++filt < "$OUT/syms.txt" | grep -E "CASHashTable<.*>::$FN\(std::span<kmercounter::FindArgument" | grep -v "\.cold" | awk 'NR==1 {print $1}')
[[ -n $SYM ]] || die "no $FN(span<FindArgument>)"
START=$((16#$SYM)); SIZE=$(awk -v a="$SYM" '$1==a && !n++ {print $2}' "$OUT/syms.txt")
objdump -d --no-show-raw-insn -M intel --start-address=$START --stop-address=$((START + 16#$SIZE)) "$OUT/dramhit" \
  | sed -n '/>:$/,$p' > "$OUT/find_batch.S"
objdump -dl --no-show-raw-insn -M intel --start-address=$START --stop-address=$((START + 16#$SIZE)) "$OUT/dramhit" > "$OUT/find_batch.lines.S"
CXXV=$(awk '{print $1}' <<<"$CMD"); "$CXXV" --version | head -1 > "$OUT/compiler.txt"
md5sum "$OUT/dramhit" > "$OUT/md5.txt"
printf "OK %-12s %-10s %4d instr in find_batch  (%s)\n" "$V$SUF" "${CXX_SET:-default}" \
  "$(grep -cE '^ +[0-9a-f]+:' "$OUT/find_batch.S")" "$(cat "$OUT/compiler.txt")"
echo "$FN 0x$SYM 0x$SIZE" > "$OUT/fn.txt"
