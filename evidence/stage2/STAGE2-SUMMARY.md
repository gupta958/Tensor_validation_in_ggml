# Stage 2 — Z3 arithmetic model (proposal Step 2). COMPLETE

Z3 5.4.1 (python). 64-bit SMT-LIB bitvectors matching int64 (dims) and size_t (bytes/offsets).
Source-faithful: each model cites the exact guard it encodes at revision cbe28bb.

## Verdicts
- REQ-05 L1 multiply-first-can-wrap  : SAT for q4_1, q8_0, q6_K. Witness ne0=2^62-class, replayed
  through the real loader (evidence/stage2/Z3_req05_witness_q4_1.gguf) -> ACCEPTED, ggml_nbytes
  under-reports vs 128-bit oracle. Solver<->concrete agreement confirmed. (= formal F-01.)
- REQ-05 L2 divide-first-never-wraps : PROVED unsat for all three types, under the loader's own
  line-749 precondition. So the guard is sound for the FINAL size; only ggml_nbytes's evaluation
  order is unsafe.
- REQ-06 pad no-wrap   : PROVED unsat (GGML_PAD intermediate fits when line-805 guard passes).
- REQ-06 accumulate    : PROVED unsat (size+padded fits when line-812 guard passes).
- REQ-07 range         : PROVED the two-step check (offset<=size, len<=size-offset) is exactly
  equivalent to offset+len<=size in infinite precision -> no unsigned-wrap bypass.
- REQ-03 dimension guard sound  : PROVED unsat (guard pass => current*ne[i] fits int64).
- REQ-03 dimension guard tight  : PROVED unsat (guard reject => product would overflow; no needless reject).
- REQ-04 order/zero             : witness confirms rejection at the overflowing step before any later
  zero extent is processed; corroborated by concrete case D09 on the real loader.

## Assumptions / scope
- Single-row model (ne1=ne2=ne3=1) isolates the ne0 arithmetic for REQ-05; multi-dim product is
  the separate REQ-03/04 obligation.
- Real type traits (blck,type_size) taken from evidence/stage1/type-table.csv, not invented.
- L2/REQ-06/REQ-07 are 64-bit proofs, not reduced-width calibration.


## Modeling note (REQ-08 honesty)
First dimension encoding used a 128-bit Euclidean quotient `q` left unbounded; `q*ne` wrapped mod 2^128
and produced a spurious SAT ("guard unsound"). Caught by inspecting the witness (q ~ 2^124, not a real
quotient), not reported as a finding. Refit in Z3 Int theory with 0<=v<=INT64_MAX, which is faithful to
the int64 code (INT64_MAX/ne is exact; only current*ne[i] can overflow) and proves instantly. Lesson:
bound every derived quantity; always replay a solver verdict's witness before trusting it.

## Net Stage-2 result
Every modeled obligation discharged: dimension guard sound+tight (REQ-03/04), byte-size divide-first
safe while multiply-first is the lone unsafe order (REQ-05 = F-01), pad/accumulate no-wrap (REQ-06),
range check equivalent to true bounds (REQ-07). One real defect (F-01) carried, formally characterized.
