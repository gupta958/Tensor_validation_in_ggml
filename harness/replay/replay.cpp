// Concrete replay driver against the ORIGINAL pinned loader (linked from the unmodified build).
// For each input it runs the three loading modes and compares ggml_nbytes with an exact
// 128-bit oracle: bytes = (ne0/blck)*type_size*ne1*ne2*ne3 (REQ-05, REQ-07, REQ-08).
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cinttypes>
#include <vector>
#include "ggml.h"
#include "gguf.h"

typedef unsigned __int128 u128;

static void print_u128(u128 v) {
    char buf[64]; int i = 63; buf[i] = 0;
    if (v == 0) { buf[--i] = '0'; }
    while (v) { buf[--i] = char('0' + int(v % 10)); v /= 10; }
    printf("%s", buf + i);
}

static void report(const char * mode, gguf_context * g, ggml_context * gc) {
    if (!g) { printf("  [%s] REJECTED\n", mode); return; }
    printf("  [%s] ACCEPTED n_tensors=%" PRId64 " data_offset=%zu alignment=%zu\n",
           mode, gguf_get_n_tensors(g), gguf_get_data_offset(g), gguf_get_alignment(g));
    for (int64_t i = 0; i < gguf_get_n_tensors(g); ++i) {
        const char * name = gguf_get_tensor_name(g, i);
        enum ggml_type t = gguf_get_tensor_type(g, i);
        size_t nbytes = gguf_get_tensor_size(g, i);
        printf("    tensor %" PRId64 " '%s' type=%s offset=%zu ggml_nbytes=%zu", i, name, ggml_type_name(t),
               gguf_get_tensor_offset(g, i), nbytes);
        if (gc) {
            ggml_tensor * tt = ggml_get_tensor(gc, name);
            if (tt) {
                u128 oracle = (u128)(uint64_t)(tt->ne[0] / ggml_blck_size(t)) * ggml_type_size(t);
                bool empty = false;
                for (int d = 0; d < GGML_MAX_DIMS; ++d) if (tt->ne[d] == 0) empty = true;
                for (int d = 1; d < GGML_MAX_DIMS; ++d) oracle *= (u128)(uint64_t)tt->ne[d];
                if (empty) oracle = 0;
                printf(" ne=[%" PRId64 ",%" PRId64 ",%" PRId64 ",%" PRId64 "] nb=[%zu,%zu,%zu,%zu] oracle=",
                       tt->ne[0], tt->ne[1], tt->ne[2], tt->ne[3], tt->nb[0], tt->nb[1], tt->nb[2], tt->nb[3]);
                print_u128(oracle);
                printf(" row_size=%zu %s", ggml_row_size(t, tt->ne[0]),
                       (u128)ggml_nbytes(tt) == oracle ? "MATCH" : "MISMATCH");
            }
        }
        printf("\n");
    }
}

// usage: replay MODE file...   MODE = meta | noalloc | alloc | all
int main(int argc, char ** argv) {
    if (argc < 3) { fprintf(stderr, "usage: %s meta|noalloc|alloc|all file...\n", argv[0]); return 2; }
    const char * mode = argv[1];
    const bool m0 = !strcmp(mode, "meta") || !strcmp(mode, "all");
    const bool m1 = !strcmp(mode, "noalloc") || !strcmp(mode, "all");
    const bool m2 = !strcmp(mode, "alloc") || !strcmp(mode, "all");
    for (int a = 2; a < argc; ++a) {
        FILE * f = fopen(argv[a], "rb");
        if (!f) { perror(argv[a]); return 2; }
        std::vector<uint8_t> buf;
        uint8_t tmp[65536]; size_t n;
        while ((n = fread(tmp, 1, sizeof tmp, f)) > 0) buf.insert(buf.end(), tmp, tmp + n);
        fclose(f);
        printf("%s (%zu bytes)\n", argv[a], buf.size());

        if (m0) {
        gguf_init_params p0 = { true, nullptr };
        gguf_context * g0 = gguf_init_from_buffer(buf.data(), buf.size(), p0);
        report("metadata-only", g0, nullptr);
        if (g0) gguf_free(g0);
        }
        if (m1) {

        ggml_context * c1 = nullptr;
        gguf_init_params p1 = { true, &c1 };
        gguf_context * g1 = gguf_init_from_buffer(buf.data(), buf.size(), p1);
        report("no_alloc ctx", g1, c1);
        if (g1) gguf_free(g1);
        if (c1) ggml_free(c1);
        }
        if (m2) {

        ggml_context * c2 = nullptr;
        gguf_init_params p2 = { false, &c2 };
        gguf_context * g2 = gguf_init_from_buffer(buf.data(), buf.size(), p2);
        report("alloc+data", g2, c2);
        if (g2) gguf_free(g2);
        if (c2) ggml_free(c2);
        }
    }
    return 0;
}
