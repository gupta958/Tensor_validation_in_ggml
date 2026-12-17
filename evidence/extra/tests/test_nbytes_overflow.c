/* Regression test for the ggml_nbytes / ggml_row_size multiply-first overflow
 * Bypasses the GHSA-96jg guard (PR #33264); distinct from CVE-2026-33298 (the blck==1 bug).
 *
 * Maps to upstream tests/test-alloc.cpp, where the existing ggml_nbytes size tests live.
 * Each case builds a tensor whose strides match ggml_new_tensor_impl and asserts the
 * CORRECT (divide-first) byte size. Built and run against two libggml:
 *   BEFORE (master, multiply-first): cases 1..N FAIL (the function wraps to a tiny value).
 *   AFTER  (PR #33264, divide-first + SIZE_MAX sentinel): all cases PASS.
 *
 * Build/run: see evidence/extra/tests/README.md.
 */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "ggml.h"

static int failures = 0;

/* ne0 chosen so (ne0/blck)*type_size <= SIZE_MAX (loader guard passes) but
 * ne0*type_size >= 2^64 (multiply-first wraps). ne1=ne2=ne3=1, contiguous. */
struct vec { const char *name; enum ggml_type type; int64_t ne0; };

static const struct vec VECS[] = {
    { "q4_0",  GGML_TYPE_Q4_0,  1024819115206086208LL },
    { "q4_1",  GGML_TYPE_Q4_1,  922337203685477600LL  },
    { "q8_0",  GGML_TYPE_Q8_0,  542551296285575072LL  },
    { "q6_K",  GGML_TYPE_Q6_K,  87841638446236160LL   },
    { "iq1_s", GGML_TYPE_IQ1_S, 368934881474191104LL  },
    { "f32",   GGML_TYPE_F32,   1024LL                 }, /* control: unchanged */
};

static void set_contiguous_strides(struct ggml_tensor *t) {
    const size_t ts  = ggml_type_size(t->type);
    const int64_t bk = ggml_blck_size(t->type);
    t->nb[0] = ts;
    t->nb[1] = t->nb[0] * (t->ne[0] / bk); /* divide-first, as the loader/ggml_new_tensor_impl do */
    for (int j = 2; j < GGML_MAX_DIMS; ++j) {
        t->nb[j] = t->nb[j - 1] * t->ne[j - 1];
    }
}

static void check_eq(const char *label, uint64_t got, uint64_t want) {
    if (got == want) {
        printf("  PASS %-28s ggml_nbytes=%llu\n", label, (unsigned long long) got);
    } else {
        printf("  FAIL %-28s got=%llu want=%llu\n", label,
               (unsigned long long) got, (unsigned long long) want);
        failures++;
    }
}

int main(void) {
    for (size_t i = 0; i < sizeof(VECS) / sizeof(VECS[0]); ++i) {
        struct ggml_tensor t;
        memset(&t, 0, sizeof(t));
        t.type = VECS[i].type;
        t.ne[0] = VECS[i].ne0;
        t.ne[1] = t.ne[2] = t.ne[3] = 1;
        set_contiguous_strides(&t);

        const size_t  ts = ggml_type_size(t.type);
        const int64_t bk = ggml_blck_size(t.type);
        /* exact divide-first size; fits uint64_t for these vectors */
        const uint64_t expect = (uint64_t)(t.ne[0] / bk) * ts;

        /* ggml_nbytes and ggml_row_size must both equal the exact size */
        check_eq(VECS[i].name, (uint64_t) ggml_nbytes(&t), expect);
        {
            char rl[48];
            snprintf(rl, sizeof(rl), "%s:row_size", VECS[i].name);
            check_eq(rl, (uint64_t) ggml_row_size(t.type, t.ne[0]), expect);
        }
    }

    /* ggml_nbytes_pad is GGML_PAD(ggml_nbytes(), GGML_MEM_ALIGN); #33264 fixes the ggml_nbytes it
     * calls, so the padded size must also become correct (q8_0 vector). */
    {
        struct ggml_tensor t;
        memset(&t, 0, sizeof(t));
        t.type = GGML_TYPE_Q8_0;
        t.ne[0] = 542551296285575072LL;
        t.ne[1] = t.ne[2] = t.ne[3] = 1;
        set_contiguous_strides(&t);
        const size_t ts = ggml_type_size(t.type);
        const int64_t bk = ggml_blck_size(t.type);
        const uint64_t exact = (uint64_t)(t.ne[0] / bk) * ts;
        const uint64_t want = (exact + (GGML_MEM_ALIGN - 1)) & ~((uint64_t) GGML_MEM_ALIGN - 1);
        check_eq("q8_0:nbytes_pad", (uint64_t) ggml_nbytes_pad(&t), want);
    }

    /* Sentinel case: a strided block tensor whose true size exceeds SIZE_MAX.
     * nblocks=2, nb0 just over SIZE_MAX/2, so nblocks*nb0 overflows.
     * Correct (post-fix) behavior is the SIZE_MAX saturating sentinel. */
    {
        struct ggml_tensor t;
        memset(&t, 0, sizeof(t));
        t.type = GGML_TYPE_Q4_0;                 /* blck 32 */
        const int64_t bk = ggml_blck_size(t.type);
        t.ne[0] = bk * 2;                         /* nblocks = 2 */
        t.ne[1] = t.ne[2] = t.ne[3] = 1;
        t.nb[0] = (SIZE_MAX / 2) + 10;            /* nblocks*nb0 > SIZE_MAX */
        t.nb[1] = t.nb[0] * (t.ne[0] / bk);
        t.nb[2] = t.nb[1] * t.ne[1];
        t.nb[3] = t.nb[2] * t.ne[2];
        check_eq("q4_0:strided_sentinel", (uint64_t) ggml_nbytes(&t), (uint64_t) SIZE_MAX);
    }

    printf("%s: %d failure(s)\n", failures ? "RESULT FAIL" : "RESULT PASS", failures);
    return failures ? 1 : 0;
}
