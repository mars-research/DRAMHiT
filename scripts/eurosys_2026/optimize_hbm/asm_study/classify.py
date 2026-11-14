#!/usr/bin/env python3
"""Classify the instructions of a find_batch.S (objdump -d -M intel) into instruction classes.

    classify.py <find_batch.S> [--counts <addr_counts.json>] [--per-find N] [--hot 0.2] [--json out.json]
                               [--list-hot]

Static mode (no --counts): every instruction of the function counted once.
Dynamic mode (--counts): each instruction weighted by its PEBS `instructions:upp` sample count
(profile.sh -> addr_counts.json), scaled so the total equals --per-find (find_batch instructions
per find, measured). "hot" = instructions executed >= --hot times per find; that set is the hot
path, also printed in address order with --list-hot.

Classes (one per instruction; a folded memory operand is reported in the ld/st columns as well):
  ld        scalar load into a GPR (mov/movzx/movsxd r, [m])
  st        scalar store (mov [m], r|imm)
  vld       vector load (vmovdq*/vmovq/vmovd/vpbroadcast* x/zmm, [m])
  vst       vector store (incl. masked and compress stores)
  pf        software prefetch
  vec       SIMD compute on registers (vpcmp, vpcompress, shuffles, inserts, ...) incl. folded-load forms
  kmask     mask-register ops (kmov, kshift, kadd, kortest, ...)
  crc       crc32
  bmi       andn / tzcnt / popcnt / pdep / shlx ... (BMI1/BMI2/POPCNT)
  shift     shl / shr / sar
  lea       lea
  alu       add / sub / and / or / xor / inc / dec / neg / not / cmp / test / cmov
  mov       register-to-register copies (mov r,r; movsxd/movzx r,r; vmovdqa64 z,z; mov r,imm)
  br        jcc / jmp / call / ret
  other     anything else (nop excluded from every count)
An unknown mnemonic is put in `other` and listed on stderr, so nothing is silently misfiled.
"""
import argparse
import json
import re
import sys
from collections import Counter, OrderedDict

CLASSES = ["ld", "st", "vld", "vst", "pf", "vec", "kmask", "crc", "bmi", "shift", "lea", "alu", "mov", "br", "other"]
ALU = {"add", "sub", "and", "or", "xor", "inc", "dec", "neg", "not", "cmp", "test", "adc", "sbb", "imul",
       "cmove", "cmovne", "cmovb", "cmovae", "cmova", "cmovbe", "cmovl", "cmovg", "cmovle", "cmovge", "cmovs",
       "sete", "setne", "setb", "seta", "xchg", "cdqe", "cdq", "cqo"}
BMI = {"andn", "tzcnt", "lzcnt", "popcnt", "pdep", "pext", "shlx", "shrx", "sarx", "blsr", "blsi", "blsmsk",
       "bzhi", "bsf", "bsr", "rorx", "bextr"}
SHIFT = {"shl", "shr", "sar", "rol", "ror", "sal"}
VMOVE = re.compile(r"^v?(movdq[au](8|16|32|64)?|movdq[au]|movq|movd|movap[sd]|movup[sd])$")
VBCAST = re.compile(r"^vpbroadcast[bwdq]$|^vbroadcasti(32x4|64x2|32x8|64x4)$")
VSTORE_SPECIAL = re.compile(r"^vp?compressq?|^vpcompress[dq]$|^vpscatter")


def parse(path):
    """-> [(addr, mnemonic, operands, text)] in address order (nops dropped)."""
    out = []
    for line in open(path):
        m = re.match(r"^\s+([0-9a-f]+):\s+(.*?)\s*$", line)
        if not m:
            continue
        t = re.sub(r"\s*<[^>]*>", "", m.group(2)).strip()
        t = re.sub(r"\s*#.*$", "", t)
        parts = t.split(None, 1)
        mn = parts[0]
        while mn in ("notrack", "bnd", "rep", "lock", "data16", "cs", "ds") and len(parts) > 1:
            parts = parts[1].split(None, 1); mn = parts[0]
        ops = parts[1] if len(parts) > 1 else ""
        if mn.startswith("nop") or mn in ("xchg",) and ops == "ax,ax" or mn == "int3":
            continue
        out.append((int(m.group(1), 16), mn, ops, t))
    return out


def split_ops(ops):
    res, depth, cur = [], 0, ""
    for ch in ops:
        if ch in "[{":
            depth += 1
        elif ch in "]}":
            depth -= 1
        if ch == "," and depth == 0:
            res.append(cur.strip()); cur = ""
        else:
            cur += ch
    if cur.strip():
        res.append(cur.strip())
    return res


def classify(mn, ops):
    """-> (class, has_load, has_store)"""
    o = split_ops(ops)
    mem = [i for i, x in enumerate(o) if "[" in x]
    is_store = bool(mem) and mem[0] == 0
    is_load = bool(mem) and not is_store
    if mn == "lea":
        return "lea", False, False
    if mn.startswith("prefetch"):
        return "pf", False, False
    if mn.startswith("j") or mn in ("call", "ret", "jmp"):
        return "br", is_load, False
    if mn.startswith("crc32"):
        return "crc", is_load, False
    if mn[0] == "k":
        return "kmask", is_load, is_store
    if mn in BMI:
        return "bmi", is_load, False
    if mn in SHIFT:
        return "shift", is_load, is_store
    if mn.startswith("v") or mn in ("movq", "movd") and any(r.startswith(("xmm", "ymm", "zmm")) for r in o):
        if VSTORE_SPECIAL.match(mn) and is_store:
            return "vst", False, True
        if VMOVE.match(mn) or VBCAST.match(mn) or mn.startswith(("vmovdq", "vpmaskmov")):
            if is_store:
                return "vst", False, True
            if is_load:
                return "vld", True, False
            if mn.startswith("vmovdq") and all(x.startswith(("xmm", "ymm", "zmm")) or x.startswith(("{",)) for x in o):
                return "mov", False, False
            return "vec", False, False          # vmovd/vmovq GPR<->xmm, register broadcast
        if is_store:                             # masked stores of compute ops (rare)
            return "vst", False, True
        return "vec", is_load, False
    if mn in ("mov", "movzx", "movsx", "movsxd", "movabs", "movbe"):
        if is_store:
            return "st", False, True
        if is_load:
            return "ld", True, False
        return "mov", False, False
    if mn == "push":
        return "st", False, True
    if mn == "pop":
        return "ld", True, False
    if mn in ALU or mn.startswith(("cmov", "set")):
        return "alu", is_load, is_store
    return "other", is_load, is_store


def tally(ins, weight):
    c, ld, st, unk = Counter(), 0.0, 0.0, Counter()
    for (a, mn, ops, t) in ins:
        w = weight(a)
        if not w:
            continue
        k, l, s = classify(mn, ops)
        c[k] += w
        ld += w * (l or k in ("ld", "vld"))
        st += w * (s or k in ("st", "vst"))
        if k == "other":
            unk[mn] += 1
    return c, ld, st, unk


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("asm")
    ap.add_argument("--counts", help="addr_counts.json from profile.sh ({hex addr: samples})")
    ap.add_argument("--per-find", type=float, help="find_batch instructions per find (scales --counts)")
    ap.add_argument("--hot", type=float, default=0.2, help="hot = executed >= this many times per find")
    ap.add_argument("--list-hot", action="store_true")
    ap.add_argument("--json")
    a = ap.parse_args()
    ins = parse(a.asm)
    res = OrderedDict(file=a.asm, static_total=len(ins))
    c, ld, st, unk = tally(ins, lambda _: 1)
    res["static"] = {k: c.get(k, 0) for k in CLASSES} | {"mem_ld": ld, "mem_st": st}
    if a.counts:
        cnt = {int(k, 16): v for k, v in json.load(open(a.counts))["addr"].items()}
        addrs = {x[0] for x in ins}
        tot = sum(v for k, v in cnt.items() if k in addrs)
        scale = (a.per_find / tot) if a.per_find else (1.0 / tot)
        per = {x[0]: cnt.get(x[0], 0) * scale for x in ins}
        c, ld, st, unk2 = tally(ins, lambda ad: per[ad])
        unk += unk2
        res["dynamic_per_find"] = {k: round(c.get(k, 0), 3) for k in CLASSES} | {"mem_ld": round(ld, 3), "mem_st": round(st, 3)}
        res["dynamic_total"] = round(sum(c.values()), 3)
        hot = [x for x in ins if per[x[0]] >= a.hot]
        c, ld, st, _ = tally(hot, lambda _: 1)
        res["hot_static_total"] = len(hot)
        res["hot_static"] = {k: c.get(k, 0) for k in CLASSES} | {"mem_ld": ld, "mem_st": st}
        if a.list_hot:
            for (ad, mn, ops, t) in hot:
                print(f"{ad:x}  {per[ad]:6.2f}/find  {classify(mn, ops)[0]:6s} {t}")
    if unk:
        print("unclassified mnemonics (in 'other'):", dict(unk), file=sys.stderr)
    if a.json:
        json.dump(res, open(a.json, "w"), indent=1)
    if not a.list_hot:
        print(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
