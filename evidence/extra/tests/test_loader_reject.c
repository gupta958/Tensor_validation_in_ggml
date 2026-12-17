/* Loader-level regression for the ggml_nbytes overflow that bypasses the GHSA-96jg guard (PR #33264; distinct from CVE-2026-33298, the blck==1 bug).
 *
 * Maps to upstream tests/test-gguf.cpp. Feeds a crafted single-tensor GGUF (overflow_q8_0.gguf:
 * q8_0, ne[0]=542551296285575072) through the public gguf_init_from_file. The tensor passes the
 * GHSA-96jg representability guard, but its true byte size is ~5.76e17 while pre-fix ggml_nbytes
 * reports 26, so the loader under-allocates its data buffer.
 *
 * CORRECT (post-fix) behavior: reject the file (NULL). PR #33264 makes ggml_nbytes return the
 * true size, which then trips the data-section guards (and the new gr.remain() check), so the
 * loader refuses it instead of allocating a 26-byte buffer for a 5.76e17-byte tensor.
 *
 *   BEFORE (master): file is ACCEPTED (non-NULL) -> test FAILS (the bug).
 *   AFTER  (#33264): file is REJECTED (NULL)      -> test PASSES.
 *
 * argv[1] = path to overflow_q8_0.gguf. Build/run: see README.md.
 */
#include <stdio.h>
#include "ggml.h"
#include "gguf.h"

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s <overflow_q8_0.gguf>\n", argv[0]);
        return 2;
    }
    /* A non-NULL ctx is required to reach the data-allocation path (gguf.cpp: the
     * `if (params.ctx != nullptr)` block). That block is where the loader allocates the
     * data buffer sized by ggml_nbytes (the under-allocation) and where PR #33264's
     * gr.remain() reject fires. With ctx==NULL only metadata is parsed and the bug is
     * never exercised. */
    struct ggml_context *data_ctx = NULL;
    struct gguf_init_params p = { /*no_alloc=*/false, /*ctx=*/&data_ctx };
    struct gguf_context *ctx = gguf_init_from_file(argv[1], p);

    if (ctx == NULL) {
        printf("PASS: loader REJECTED the overflow tensor (correct, post-fix)\n");
        return 0;
    }
    printf("FAIL: loader ACCEPTED the overflow tensor (under-allocation bug, pre-fix)\n");
    gguf_free(ctx);
    return 1;
}
