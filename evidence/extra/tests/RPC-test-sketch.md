# RPC reject-path test — sketch

Reviewers on PR #31217 noted a direct RPC reject-path test is still missing. A faithful one is
awkward to stand up as a standalone binary, because the relevant logic is internal to the RPC
translation unit and otherwise reached only through a server round-trip:

- `rpc_tensor_nbytes(const rpc_tensor & tensor, uint64_t & nbytes)` (ggml/src/ggml-rpc/ggml-rpc.cpp,
  ~line 1473) — "computes ggml_nbytes on the wire values, false if it overflows" — is `static`.
- `deserialize_tensor` and the `SET_TENSOR` / `GET_ROWS` handlers validate against it, but only
  while servicing a connection.

Rather than ship a half-working socket harness, this documents the exact test.

## Scope note (important)

PR #33264 fixes only the quantized (`blck_size != 1`) branch of `ggml_nbytes`. The RPC PoC below
is an **F32** tensor, which uses the `blck_size == 1` branch (`nbytes += (ne[i]-1)*nb[i]`), still
unguarded after #33264. That branch, and the multi-dimensional stride accumulation in both
branches, are the sibling issue PR #31217 addresses with SIZE_MAX propagation. The two PRs are
complementary; this sketch belongs with #31217.

## The PoC (from PR #31217)

```
type = GGML_TYPE_F32
ne   = [4294967295, 2147483647, 1, 1]
nb   = [4294967295, 7, 1, 1]
```

`ggml_nbytes` here evaluates `type_size + (ne0-1)*nb0 + (ne1-1)*nb1` with
`(ne0-1)*nb0 = 4294967294 * 4294967295 ≈ 2^64`, which wraps. The post-#31217 code returns
`SIZE_MAX` instead, and the RPC handler rejects the tensor.

## The test (two faithful options)

**Option 1 — in-TU unit test (preferred for upstream).** Add to a test that is compiled together
with `ggml-rpc.cpp` (or expose `rpc_tensor_nbytes` for testing), then:

```c
rpc_tensor t = {0};
t.type = GGML_TYPE_F32;
t.ne[0]=4294967295ull; t.ne[1]=2147483647ull; t.ne[2]=1; t.ne[3]=1;
t.nb[0]=4294967295ull; t.nb[1]=7; t.nb[2]=1; t.nb[3]=1;
uint64_t nbytes = 0;
bool ok = rpc_tensor_nbytes(t, nbytes);
assert(!ok);                 // BEFORE: returns true with a wrapped nbytes; AFTER: false
```

**Option 2 — server round-trip (integration).** Start an in-process RPC endpoint, send a
`SET_TENSOR` carrying the PoC `rpc_tensor`, and assert the server closes/errors the request
instead of allocating. Heavier; exercises `deserialize_tensor` end-to-end.

## Before/after expectation

- BEFORE (master): `rpc_tensor_nbytes` returns `true` with a small wrapped `nbytes`; the handler
  proceeds and the undersized region is read/written out of bounds (reproducible under ASan, as
  reported on #31217).
- AFTER (#31217): returns `false`; the handler rejects the tensor; no OOB.
