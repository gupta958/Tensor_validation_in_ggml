#!/usr/bin/env python3
"""Stage 2 / REQ-06 (alignment, accumulation) and REQ-07 (memory range).

Source (gguf.cpp): GGML_PAD(x,n)=((x+n-1)&~(n-1));
  pad guard  805: nbytes > SIZE_MAX-(align-1)  -> reject
  accum guard812: SIZE_MAX - ctx->size < padded_size -> reject
  buffer range (gguf_buffer_reader_callback): offset>size || len>size-offset -> reject
"""
from z3 import *
SIZE_MAX=(1<<64)-1

def pad_and_accum():
    nbytes=BitVec('nbytes',64); align=BitVec('align',64); size=BitVec('size',64)
    powof2 = And(align != 0, (align & (align-1))==0)         # loader line 632
    pad_ok = ULE(nbytes, BitVecVal(SIZE_MAX,64) - (align-1)) # line 805 passes
    # GGML_PAD in 128-bit infinite precision vs size_t
    padded_inf = (ZeroExt(64,nbytes)+ZeroExt(64,align)-1) & ~(ZeroExt(64,align)-1)
    # REQ-06a: pad guard passes => (nbytes+align-1) does not exceed 2^64 (no wrap). UNSAT of violation.
    s=Solver(); s.add(powof2, pad_ok, UGE(ZeroExt(64,nbytes)+ZeroExt(64,align)-1, BitVecVal(1<<64,128)))
    print("REQ-06 pad no-wrap when guard passes       :", "PROVED (unsat)" if s.check()==unsat else "FAILED "+str(s.check()))
    # REQ-06b: accumulation guard: accum_ok => size+padded no wrap. padded is a real size_t value here.
    padded=BitVec('padded',64)
    accum_ok = ULT(BitVecVal(SIZE_MAX,64)-size, padded)==False
    s2=Solver(); s2.add(accum_ok, UGE(ZeroExt(64,size)+ZeroExt(64,padded), BitVecVal(1<<64,128)))
    print("REQ-06 accumulate no-wrap when guard passes:", "PROVED (unsat)" if s2.check()==unsat else "FAILED "+str(s2.check()))

def range_check():
    off=BitVec('off',64); ln=BitVec('ln',64); size=BitVec('size',64)
    check_pass = And(ULE(off,size), ULE(ln, size-off))       # the two-step reference condition
    # REQ-07: check_pass <=> [off,off+ln) within [0,size], computed w/o wrap (128-bit).
    end_inf = ZeroExt(64,off)+ZeroExt(64,ln)
    in_range = ULE(end_inf, ZeroExt(64,size))
    s=Solver(); s.add(check_pass != in_range)
    r=s.check()
    print("REQ-07 two-step range check == true bounds :", "PROVED equiv (unsat)" if r==unsat else "FAILED "+str(r))
    if r==sat:
        m=s.model(); print("   counterexample:",{d.name():m[d].as_long() for d in m})

pad_and_accum(); range_check()
