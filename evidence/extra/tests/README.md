# Regression tests for the `ggml_nbytes` / `ggml_row_size` quantized-size overflow (bypasses the GHSA-96jg guard; PR #33264 / #31217)

These accompany PR #33264 (quantized-branch fix) and PR #31217 (blck==1 / RPC sibling). They are
standalone; each was built against two real libggml and run to observe the before/after behavior,
rather than asserted. "Before" = upstream master `90a6562c` (bug present). "After" =
`gh pr checkout 33264` head `8d82ff3c`.

## Files

| File | Covers | Upstream home |
|------|--------|---------------|
| `test_nbytes_overflow.c` | `ggml_nbytes` + `ggml_row_size` across q4_0/q4_1/q8_0/q6_K/iq1_s, an F32 control, and a strided `SIZE_MAX`-sentinel case | `tests/test-alloc.cpp` |
| `test_loader_reject.c` + `overflow_q8_0.gguf` | `gguf_init_from_file` must reject a tensor whose true size exceeds the file | `tests/test-gguf.cpp` |
| `RPC-test-sketch.md` | the RPC/`blck==1` reject path reviewers flagged missing on #31217 (documented, not built — the logic is `static`/server-bound) | RPC tests |

## How they were built and run

A throwaway clone was built twice (core `ggml` target only):

```
cmake -B build-before -DGGML_OPENMP=OFF -DGGML_METAL=OFF -DBUILD_SHARED_LIBS=OFF -DGGML_BUILD_TESTS=OFF   # on master
cmake -B build-after  ... same ...                                                                        # on gh pr checkout 33264
cmake --build build-<which> --target ggml -j
```

Each test linked the static libs from one build (macOS shown):

```
clang++ -I<clone>/ggml/include test_nbytes_overflow.c \
  build-<which>/ggml/src/libggml.a build-<which>/ggml/src/libggml-cpu.a build-<which>/ggml/src/libggml-base.a \
  -framework Accelerate -framework Foundation -framework Metal -framework MetalKit -o t_nbytes
./t_nbytes
./t_loader_reject overflow_q8_0.gguf
```

## Observed results (logs in ../)

- `test_nbytes_overflow.c`: BEFORE `RESULT FAIL: 11 failure(s)` (every quant type and the sentinel
  wrap; F32 unchanged) → AFTER `RESULT PASS: 0 failure(s)`. See `C-unit-before.log`,
  `C-unit-after.log`.
- `test_loader_reject.c`: BEFORE loader ACCEPTS the overflow tensor (under-allocation) → AFTER
  loader REJECTS with `tensor data size 576460752303423520 exceeds remaining file size 64 bytes`.
  See `C-loader-before.log`, `C-loader-after.log`. Note: a non-NULL `params.ctx` is required to
  reach the data-allocation / reject path.

## Notes for upstream integration

- `test_nbytes_overflow.c` constructs tensors on the stack and derives strides via the public
  `ggml_type_size`/`ggml_blck_size`, so it drops into `test-alloc.cpp` with minimal change.
- The crafted GGUF is generated offline by `tools/mkgguf.py` (raw little-endian GGUF v3); the
  fixture `overflow_q8_0.gguf` is 160 bytes and committed here for convenience.
- The vectors come from `../A-oracle-vectors.csv`; q8_0/q4_0 reproduce the `26`/`4` figures in the
  #33264 description.
