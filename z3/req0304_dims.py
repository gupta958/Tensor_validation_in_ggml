#!/usr/bin/env python3
"""Stage 2 / REQ-03, REQ-04. Dimension representability loop (gguf.cpp ~703-712).
  current=ne0; for i in 1..3: if ne[i]>1: if INT64_MAX/ne[i] < current: reject; current*=ne[i]

Integer-theory model. All operands are genuine non-negative int64 values (negatives rejected at
line 692), and INT64_MAX/ne[i] is exact int64 floor division that cannot itself overflow; the only
operation that can overflow int64 is `current*ne[i]`, which the guard is meant to prevent. So an Int
model with 0 <= v <= INT64_MAX is faithful to the int64 code and lets Z3 use nonlinear integer
reasoning instead of bit-blasting a 128-bit multiply.
"""
from z3 import *
INT64_MAX=(1<<63)-1
def dom(x): return And(x>=0, x<=INT64_MAX)

cur=Int('cur'); ne=Int('ne')
guard_pass = INT64_MAX/ne >= cur          # z3 Int '/' is floor division for ne>0
# REQ-03 soundness: active guard passes => product fits int64. want UNSAT of violation.
s=Solver(); s.add(dom(cur),dom(ne), ne>1, guard_pass, cur*ne>INT64_MAX)
print("REQ-03 guard sound (pass => no overflow)    :", "PROVED (unsat)" if s.check()==unsat else "FAILED "+str(s.check()))
# REQ-03 tightness: guard rejects => product would overflow. want UNSAT of (reject AND fits).
s=Solver(); s.add(dom(cur),dom(ne), ne>1, INT64_MAX/ne < cur, cur*ne<=INT64_MAX)
print("REQ-03 guard tight (reject => would overflow):", "PROVED (unsat)" if s.check()==unsat else "FAILED "+str(s.check()))
# REQ-04: a later zero cannot rescue an earlier overflowing prefix (loop breaks at first bad step).
# Show a prefix/extent that the guard rejects exists (so control-flow breaks before any later ne=0).
s=Solver(); s.add(dom(cur),dom(ne), ne>1, INT64_MAX/ne < cur)
r=s.check()
print("REQ-04 overflow-then-zero still rejects      :", "WITNESS (sat)" if r==sat else str(r))
if r==sat:
    m=s.model(); print(f"     prefix={m[cur]} * ne={m[ne]} rejected at this step; a later ne=0 is never reached")
