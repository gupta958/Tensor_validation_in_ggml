<!--
Post-ready review comment for PR #33264. Paste as a PR comment.
Attach alongside: A-oracle-vectors.csv, A-formal-argument.md, and (optionally) the stage logs
referenced below. Contains no private data. Normal prose; no AI/tooling boilerplate beyond the
honest disclosure that formal tools were used.
-->

I independently re-derived this exact defect while verifying the GGUF loader's size arithmetic
with four tools (a differential 128-bit oracle, Z3, KLEE, and CBMC), and I can confirm this PR's
analysis and fix hold up under machine checking. Sharing the evidence in case it's useful for
review; I'm not proposing a competing change.

**The disagreement this PR closes.** The GHSA-96jg loader guard divides first
(`nelements/blck > SIZE_MAX/type_size`) and so accepts a crafted tensor, while pre-fix
`ggml_nbytes`/`ggml_row_size` multiply first (`ne0*nb0/blck`) and wrap `size_t` to a tiny value
for the same tensor. The loader's own stride `nb[1]` is already divide-first, so within a single
accepted tensor `nb[1]` is correct while `ggml_nbytes` wraps — the undersize is purely the
multiply-before-divide order.

**Equivalence argument (checked).** For `n = ne[0] >= 0`, `b = blck`, `nb0 = nb[0]`:

- The new guard `nblocks > SIZE_MAX/nb0` is false **iff** `(n/b)*nb0 <= SIZE_MAX`; when false,
  every term of the divide-first expression is `<= SIZE_MAX`, so the result is exact (for a valid
  loader tensor `n % b == 0`, so it is exactly `(n/b)*nb0`).
- When the guard is true the true size exceeds `SIZE_MAX`, and returning `SIZE_MAX` is a
  saturating sentinel that can't be bypassed in the wrapping direction.
- The pre-fix `n*nb0` can reach `2^64` while `(n/b)*nb0 <= SIZE_MAX`, which is exactly the wrap.

Tool results backing each point:

- **Z3:** `L2 divide-first-never-wraps: PROVED (unsat)` and `L1 multiply-first-can-wrap : sat`
  (q4_1, q8_0, q6_K).
- **CBMC:** `line 19 ... overflow on unsigned * in (uint64_t)ne0 * nb0: FAILURE`,
  `line 20 ... ((uint64_t)ne0 / (uint64_t)blck) * ts: SUCCESS`, and the exact-oracle assertion
  `FAILURE` pre-fix.

Full derivation and log excerpts are in the attached `A-formal-argument.md`.

**Type-general test vectors.** Each row is a crafted `ne[0]` that is a multiple of the block
size, passes the GHSA-96jg loader guard, and wraps the pre-fix size. "wrapped" is what pre-fix
`ggml_nbytes` returns; "true" is the exact size (and the post-fix result, since each true size is
`<= SIZE_MAX` here). I fed these through the real `gguf_init_from_file`: the loader accepts every
one and `ggml_nbytes` returns the wrapped value.

| type  | blck | type_size | ne[0]                   | pre-fix nbytes (wrapped) | true nbytes          |
|-------|------|-----------|-------------------------|--------------------------|----------------------|
| q4_0  | 32   | 18        | 1024819115206086208     | 4                        | 576460752303423492   |
| q4_1  | 32   | 20        | 922337203685477600      | 12                       | 576460752303423500   |
| q8_0  | 32   | 34        | 542551296285575072      | 26                       | 576460752303423514   |
| q6_K  | 256  | 210       | 87841638446236160       | 164                      | 72057594037928100    |
| iq1_s | 256  | 50        | 368934881474191104      | 14                       | 72057594037927950    |

(The q8_0 and q4_0 rows reproduce the `26` and `4` from the PR description.) `f32` (blck 1) is
unchanged, as a control.

**Offer.** I have regression tests (standalone, run against this PR's head and against master to
show before-wrap / after-correct) for `ggml_nbytes`, `ggml_row_size`, a `ggml_nbytes_pad`
case, and the loader-reject path. Happy to open them as a follow-up PR or drop them here if that
would help land this.
