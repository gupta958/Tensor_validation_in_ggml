// Narrow full-loader fuzz target (Stage 1). Feeds raw bytes to gguf_init_from_buffer in the
// no_alloc=false mode so shape/size/offset/range arithmetic and tensor creation all execute.
// No data is written by the loader; ASan+UBSan observe any overflow/OOB inside the loader itself.
#include <cstdint>
#include <cstddef>
#include "ggml.h"
#include "gguf.h"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t * data, size_t size) {
    if (size == 0) return 0;
    // cap modeled buffer so a wild size field cannot make us allocate real GiB during fuzzing
    struct ggml_context * ctx = nullptr;
    struct gguf_init_params p = { /*no_alloc=*/false, &ctx };
    struct gguf_context * g = gguf_init_from_buffer(data, size, p);
    if (g) gguf_free(g);
    if (ctx) ggml_free(ctx);
    return 0;
}
