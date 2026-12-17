# Stage 3 — KLEE symbolic exploration (proposal Step 3)

KLEE 3.3, Z3 solver backend, LLVM 19 toolchain (Homebrew llvm@19 clang -> bitcode).
Triple warning 'arm64-apple-macosx16.0.0' != 'arm64-apple-darwin25.6.0' is cosmetic for these
pure-arithmetic slices (no pointer/memory-model dependence); noted per spec, does not affect results.
Slices are faithful transcriptions with source line citations; real type traits from type-table.csv.

## Byte-size slice (slices/gguf_bytesize_slice.c, REQ-05) -- COMPLETE
Symbolic type-id + ne0, single-row. Property: ggml_nbytes (size_t multiply-first) == 128-bit oracle
under the loader's accept guards.
Result: KLEE: ERROR ... ASSERTION FAIL at line 39 ((__int128)impl == oracle). 7 tests generated.
Counterexample (test000006): type=8 (q8_0, blck=32, ts=34), ne0=2452078055842121728.
Replayed on the REAL loader (evidence/stage3/KLEE_bytesize_ce.gguf):
  ACCEPTED; ggml_nbytes=299489925118560384 vs oracle 2605332934332254336 (MISMATCH).
This is a THIRD independent confirmation of F-01 (after Stage-1 differential oracle and Stage-2 Z3),
with a NEW witness type (q8_0) distinct from the Stage-1/2 witness (q4_1) -- the defect is not
type-specific.

## Dimension slice (slices/gguf_dims_slice.c, REQ-03/04) -- see run logs
Faithful build: symbolic 4-D int64 shape; property: every accepted shape has product <= INT64_MAX.
Negative control (-DWEAKEN, control only, never in source): guard replaced by multiply-first
`cur*ne<0` check; expected to FAIL (proves KLEE can detect an unsafe guard = REQ-09 non-vacuity).
Verdicts recorded in evidence/stage3/dims-*.log.

## Dimension slice verdicts (recorded)
- faithful : KLEE "Query timed out (fork)" on the 128-bit nonlinear assertion. 3 completed, 1 partial.
  INCOMPLETE - not a proof, not a counterexample. Timeout recorded as incomplete (REQ-08). Dimension
  safety is established by Stage-2 Z3 Int-theory instead; KLEE bit-blasting hits the same nonlinear cost.
- weaken (control) : KLEE "ASSERTION FAIL" - weakened multiply-first guard caught. KLEE harness is
  non-vacuous (REQ-09).

## Stage-3 net
- REQ-05: KLEE reproduces F-01 with a new witness (q8_0), replayed on the real loader. 3rd independent
  confirmation of the one real defect.
- REQ-03/04: harness validated by negative control; positive proof carried by Stage 2. Limit recorded.
- Environment: Z3 backend used; --watchdog required to enforce --max-time (a hang was caught & fixed).
