# Stage B (beyond-plan): distinct-overflow hunt — GGUF loader arithmetic safety audit

Goal: find an integer-overflow / memory-safety defect in the GGUF loader arithmetic that is
reachable past ALL current guards and is NOT the known ggml_nbytes CVE or covered by the three
in-flight PRs (#27200, #31217, #33264) / advisory GHSA-96jg (CVE-2026-33298).

Method: static enumeration of every arithmetic site reachable through gguf_init_from_* at
upstream master 90a6562c (verified: ggml_nbytes:1335 and ggml_row_size:1364 still multiply-first,
byte-identical to pinned rev cbe28bb). Each site classified guarded / live, with the guard cited.

| Site (gguf.cpp / ggml.c)            | Arithmetic                     | Guard                                               | Verdict |
|-------------------------------------|--------------------------------|-----------------------------------------------------|---------|
| nelements product                   | ne0*ne1*ne2*ne3                | INT64_MAX/ne[i] < cur (divide-first), gguf.cpp:704  | guarded |
| byte-size repr. (GHSA-96jg fix)     | (nelements/blck)*type_size     | divide-first vs SIZE_MAX/ts, gguf.cpp:748           | guarded |
| stride nb[1]                        | nb0*(ne0/blck)                 | divide-first, gguf.cpp:758 / ggml.c:1843            | guarded |
| stride nb[2..3]                     | nb[j-1]*ne[j-1]                | <= total bytes <= SIZE_MAX by byte guard            | guarded |
| KV array length                     | n*sizeof(T)                    | n>SIZE_MAX/sizeof(T) + GGUF_MAX_ARRAY_ELEMENTS, 288 | guarded |
| string length                       | n*sizeof(uint64_t)             | divide-first + GGUF_MAX_STRING_LENGTH, gguf.cpp:345  | guarded |
| alignment / GGML_PAD                 | GGML_PAD(x, alignment)         | alignment!=0 & power-of-2 enforced, gguf.cpp:632    | guarded |
| pad + data-section accumulation     | GGML_PAD(nbytes,a); ctx->size+=| nbytes>SIZE_MAX-(a-1) 805; SIZE_MAX-size<pad 812    | guarded |
| ggml_nbytes / ggml_row_size         | ne0*nb0/blck (multiply-first)  | NONE                                                | LIVE    |

Result: NO distinct, unpatched overflow found. The loader is hardened; every arithmetic site is
either provably guarded (guard cited above) or is the single known live defect
(ggml_nbytes / ggml_row_size multiply-first), which is already the subject of in-flight PR #33264
(patches both ggml.c and gguf.cpp, matches this project's independent analysis) and related
PRs #27200 / #31217.

Methodological note: pointing KLEE/CBMC/AFL at this requires an unguarded candidate site; the
static sweep shows every site is provably guarded or the known bug, so a tool run would only
re-confirm the known defect, not surface a novel one. The audit is therefore the correct
terminal evidence for the hunt (REQ-08: reported as a negative result, not a safety claim about
code we did not fully explore).

Disposition: hunt (plan step B) closed as a well-founded negative. Residual contribution routes
to A (strengthen PR #33264 with formal proof + multi-type oracle vectors) and C (regression tests
the maintainers flagged as missing).
