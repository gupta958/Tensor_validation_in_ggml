#!/usr/bin/env python3
"""Stage 2 / REQ-05. Faithful SMT model of the byte-size arithmetic in the pinned loader.

Source correspondence (ggml/src/gguf.cpp @ cbe28bb, ggml/src/ggml.c ggml_nbytes):
  accept guard line 749:  uint64(ggml_nelements(&t)/blck) <= SIZE_MAX/type_size
  ggml_nbytes quantized:  nbytes = ne0*nb0/blck ,  nb0 = type_size   (size_t, 64-bit unsigned)
We model a single-row tensor (ne1=ne2=ne3=1) so nelements = ne0, isolating the ne0 arithmetic.

Two obligations, phrased as the loader's OWN precondition:
  L1  multiply-first product ne0*type_size can exceed 2^64 (wrap) for a guard-ACCEPTED shape.  -> expect SAT (witness)
  L2  divide-first product (ne0/blck)*type_size NEVER reaches 2^64 under the same guard.        -> expect UNSAT (proof)
"""
from z3 import *

SIZE_MAX = (1<<64) - 1

def model(type_name, blck, ts):
    ne0 = BitVec('ne0', 64)                      # file-supplied extent, read as int64
    nonneg   = Extract(63,63,ne0) == 0           # loader rejects ne0 < 0
    divisible = URem(ne0, BitVecVal(blck,64)) == 0   # row divisible by block size
    guard = UDiv(ne0, BitVecVal(blck,64)) <= BitVecVal(SIZE_MAX // ts, 64)  # line 749 (divide-first)
    accepted = And(nonneg, divisible, guard)

    ne0_128 = ZeroExt(64, ne0)
    ts_128   = BitVecVal(ts, 128)
    blck_128 = BitVecVal(blck, 128)
    two64    = BitVecVal(1<<64, 128)

    mul_first = ne0_128 * ts_128                 # ggml_nbytes order: ne0*nb0 (before /blck)
    div_first = UDiv(ne0_128, blck_128) * ts_128 # oracle order: (ne0/blck)*ts

    # L1: accepted AND multiply-first wraps (true product >= 2^64)
    s1 = Solver(); s1.add(accepted, UGE(mul_first, two64))
    r1 = s1.check()
    print(f"[{type_name} blck={blck} ts={ts}]")
    print(f"  L1 multiply-first-can-wrap : {r1}")
    if r1 == sat:
        m = s1.model(); v = m[ne0].as_long()
        true_prod = v*ts
        impl = (true_prod % (1<<64)) // blck
        oracle = (v//blck)*ts
        print(f"     witness ne0 = {v}  (=2^{v.bit_length()-1} if power of two)")
        print(f"     true ne0*ts = {true_prod}  >= 2^64 ({1<<64}) -> wraps")
        print(f"     ggml_nbytes (wrapped/blck) = {impl}")
        print(f"     oracle (ne0/blck*ts)       = {oracle}")

    # L2: accepted AND divide-first reaches 2^64  -> want UNSAT
    s2 = Solver(); s2.add(accepted, UGE(div_first, two64))
    r2 = s2.check()
    print(f"  L2 divide-first-never-wraps: {'PROVED (unsat)' if r2==unsat else 'FAILED '+str(r2)}")
    return r1, r2

if __name__ == "__main__":
    # real q4_1 traits from evidence/stage1/type-table.csv
    model("q4_1", 32, 20)
    model("q8_0", 32, 34)
    model("q6_K", 256, 210)
