# Stage 4 — CBMC bounded model checking (proposal Step 4)

CBMC 6.11.0. Same slices/requirement IDs as Stages 2-3; nondeterministic inputs; all relevant
checks enabled (bounds, pointer, div-by-zero, signed/unsigned overflow, conversion); loop
unwinding with --unwinding-assertions.

## Byte-size harness (cbmc/bytesize_harness.c, REQ-05) -- COMPLETE
All 15 automatic checks reported; decisive results:
  line 19 unsigned '*' overflow in (uint64_t)ne0 * nb0            : FAILURE   <- ggml_nbytes multiply-first
  line 20 unsigned '*' overflow in (ne0/blck)*ts                  : SUCCESS   <- oracle divide-first safe
  assertion "ggml_nbytes equals exact byte-size oracle"           : FAILURE   <- F-01
CBMC pinpoints the exact unsafe operation and proves the divide-first order safe (mirrors Z3 L2).
Counterexample trace: type=19 (iq1_s, blck=256, type_size=50), ne0=379114819830447872.
Replayed on the REAL loader (evidence/stage4/CBMC_bytesize_ce.gguf):
  ACCEPTED; ggml_nbytes=1988269210206414 vs oracle 74045863248134350 (MISMATCH).
Fourth independent method, fifth distinct witness type -> F-01 is type-general.

## Dimension harness (cbmc/dims_harness.c, REQ-03/04)
Safety checked by CBMC's native --signed-overflow-check on the implementation's own `cur *= ne[i]`
(REQ-03: every executed dimension multiplication must be representable as int64_t) + unwinding
assertions at --unwind 6 (loop is 3 iterations, fully unwound).
  WEAKEN control (unsafe multiply-first guard) : VERIFICATION FAILED - overflow found at lines 17,22.
    Confirms the CBMC harness is non-vacuous (REQ-09): it detects an unsafe guard.
  FAITHFUL (divide-first guard)                : INCOMPLETE (evidence/stage4/dims-faithful.log).
    Neither CBMC SAT backend nor CBMC Z3 backend terminated (Z3 run killed after 02:27:17, no
    verdict). KLEE dims-faithful also timed out. The nonlinear symbolic 64-bit division+multiply
    is the wall all bit-precise engines hit. Recorded as INCOMPLETE, NOT as a safety claim (REQ-08).
    Dimension-guard soundness+tightness (REQ-03/04) is DISCHARGED by Stage-2 Z3 Int-theory
    (evidence/stage2/req0304.log), which reasons over integers and avoids the bit-precise
    nonlinearity. The WEAKEN control terminated and correctly FAILED, so the harness is
    non-vacuous (REQ-09).

## Verdict
F-01 confirmed by a 4th independent method (CBMC), 5th distinct witness type (iq1_s). CBMC
uniquely pinpoints the exact unsafe operation and proves the divide-first order safe. Faithful
dimension proof is the one obligation CBMC could not discharge within budget; it is carried by
Stage-2 Z3 and recorded honestly as incomplete, not safe.
