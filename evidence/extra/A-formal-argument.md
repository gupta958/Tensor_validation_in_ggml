# Formal argument: PR #33264 correctly fixes the `ggml_nbytes` / `ggml_row_size` quantized-size overflow

This note accompanies a review comment on PR #33264. It is the result of an independent,
tool-checked re-derivation of the defect that PR addresses: an integer overflow in the
block-quantized (`blck_size != 1`) size path that **bypasses** the GHSA-96jg loader guard. This is
a *distinct* bug from CVE-2026-33298 (which was the `blck_size == 1` strided-sum branch and whose
fix added that divide-first guard); the crafted tensor here passes the guard and is still accepted
on current master. It does not claim novelty — PR #33264 and sibling PRs already report it; the
goal is to give the fix a machine-checked correctness argument and a type-general test-vector set.
The argument below is scoped to the quantized dimension-0 computation this PR changes; the
higher-dimension accumulation and the `blck_size == 1` branch are out of scope here (see the note
at the end) and are addressed by PR #31217.

## The defect, precisely

For a block-quantized tensor the size of dimension 0 is computed multiply-before-divide in
`size_t` (unsigned, wraps mod 2^64):

- `ggml_nbytes` (ggml.c): `nbytes = tensor->ne[0]*tensor->nb[0]/blck_size;`
- `ggml_row_size` (ggml.c): `return ggml_type_size(type)*ne/ggml_blck_size(type);`

With `nb[0] == type_size`, the product `ne[0]*type_size` can exceed 2^64 and wrap *even when the
true byte size `(ne[0]/blck)*type_size` fits in `size_t`*. The GHSA-96jg loader guard in
`gguf_init_from_reader` divides first:

```c
uint64_t(ggml_nelements(&info.t)/ggml_blck_size(info.t.type)) > SIZE_MAX/ggml_type_size(info.t.type)
```

so it does not wrap and *accepts* the crafted tensor, while `ggml_nbytes` *disagrees* and returns a
tiny value. The consumer then allocates a buffer sized by `ggml_nbytes` for a tensor whose element
count (`ne[]`) is enormous — a heap under-allocation. Impact is an out-of-bounds access in any
consumer that sizes work by element count; we do not claim more than that.

The two computations disagreeing is the crux: the loader's own stride `nb[1]` is already computed
divide-first (`nb[0]*(ne[0]/blck_size)`, ggml.c and gguf.cpp), so within one accepted tensor
`nb[1]` holds the correct value while `ggml_nbytes`/`ggml_row_size` wrap.

## What PR #33264 changes

Both functions become divide-first with an explicit representability guard returning `SIZE_MAX`:

```c
const size_t nblocks = (size_t) tensor->ne[0]/blck_size;
if (tensor->nb[0] != 0 && nblocks > SIZE_MAX/tensor->nb[0]) {
    return SIZE_MAX;
}
nbytes = nblocks*tensor->nb[0] + (size_t)(tensor->ne[0] % (int64_t)blck_size)*tensor->nb[0]/blck_size;
```

(`ggml_row_size` mirrors this.) The PR also adds a `gr.remain()` check in `gguf.cpp` so the loader
rejects a declared data section larger than the file.

## Equivalence lemma (what the tools check)

Let `nb0 = nb[0]`, `b = blck_size`, and `n = ne[0] >= 0`. Write the true byte size as the integer
`T = (n / b)*nb0 + ((n mod b)*nb0)/b` (the PR's expression, over the integers).

1. **Exact when representable.** The guard `nblocks > SIZE_MAX/nb0` is false **iff**
   `(n/b)*nb0 <= SIZE_MAX`. When it is false, every term of the post-fix expression is `<= T <=
   SIZE_MAX`, so the `size_t` computation equals `T` with no wrap. For a valid loader tensor
   `n mod b == 0`, so `T = (n/b)*nb0` exactly.
2. **Safe when not representable.** When the guard is true, `T > SIZE_MAX`; returning `SIZE_MAX` is a
   saturating sentinel that no longer disagrees downward with the element count, so a size check
   using it cannot be bypassed in the wrapping direction.
3. **The old form is unsafe.** `n*nb0` can be `>= 2^64` while `(n/b)*nb0 <= SIZE_MAX`, so the
   pre-fix result wraps to a small value under the same inputs that case 1 handles exactly.

Points 1 and 3 are the whole bug and the whole fix: same inputs, exact vs wrapped.

## Machine-checked evidence

Independent re-derivation with four tools; logs attached.

- **Z3 (SMT), `evidence/stage2/req05-bytesize.log`.** Over `size_t` bitvectors for q4_1, q8_0, q6_K:
  - `L1 multiply-first-can-wrap : sat` — a concrete `ne0` with true `ne0*ts >= 2^64` whose
    wrapped `/blck` value is tiny (point 3).
  - `L2 divide-first-never-wraps: PROVED (unsat)` — no input makes the divide-first form wrap when
    the representability guard holds (point 1).
- **CBMC (bounded model checking), `evidence/stage4/bytesize.log`.** Nondeterministic type and `ne0`;
  the harness computes the pre-fix size and compares it against a 128-bit `__int128` oracle:
  - `line 19 arithmetic overflow on unsigned * in (uint64_t)ne0 * nb0: FAILURE` — the pre-fix
    multiply-first op can overflow `size_t` (point 3).
  - `line 21 F-01: ggml_nbytes equals exact byte-size oracle: FAILURE` — the pre-fix result
    disagrees with the exact size.
  - (The companion `line 20 ... (unsigned __int128)((uint64_t)ne0 / (uint64_t)blck) * (unsigned
    __int128)ts: SUCCESS` says only that the *128-bit oracle* computation does not overflow 128 bits
    — it establishes the oracle is well-defined, **not** that the post-fix `size_t` code is
    overflow-free. The `size_t` divide-first form *can* exceed `SIZE_MAX`, which is exactly why the
    fix adds the `nblocks > SIZE_MAX/nb0` guard and the `SIZE_MAX` sentinel; the no-wrap-while-the-
    guard-holds property is the Z3 `L2` result above, not this CBMC check.)
- **KLEE (symbolic execution), `evidence/stage3/`.** Symbolic `type` and `ne0` over the same
  byte-size obligation produced a concrete counterexample (q8_0) that replays on the real loader —
  a third independent engine reaching the same defect.
- **Differential oracle, `evidence/extra/A-oracle-vectors.csv` + `A-vectors-replay.log`.** For each
  quantized type, a crafted `ne0` (multiple of `blck`, passing the loader guard) is fed through the
  real `gguf_init_from_file`: the loader accepts it and `ggml_nbytes` returns the wrapped value,
  against the 128-bit oracle's true value. The q8_0 vector `ne0 = 542551296285575072` reproduces the
  value `26` cited in this PR's description, and the q4_0 vector reproduces `4`.

The tools agree with the lemma: the divide-first form in #33264 is exact for representable inputs and
saturating otherwise, and the pre-fix form wraps on inputs the loader currently accepts.

## A small note on the guard shape

The new `nblocks > SIZE_MAX/nb0` guard has the same divide-first shape as the GHSA-96jg loader guard.
After this PR the two use the same representability test, which is what removes the
accept-here / undersize-there disagreement that made the loader guard bypassable.
