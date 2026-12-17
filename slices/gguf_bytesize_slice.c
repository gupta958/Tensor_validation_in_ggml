/* Stage 3 KLEE slice — byte-size representability (REQ-05), faithful to cbe28bb.
 * Source correspondence:
 *   gguf.cpp:730  type range check  (0 <= type < GGML_TYPE_COUNT)
 *   gguf.cpp:740  block divisibility (blck!=0 && ne0 % blck == 0)
 *   gguf.cpp:749  size guard         uint64(nelements/blck) <= SIZE_MAX/type_size   (divide-first)
 *   gguf.cpp:758  nb[1] = nb[0]*(ne0/blck)
 *   ggml.c ggml_nbytes (quantized):  nbytes = ne0*nb0/blck  (size_t, MULTIPLY-first)
 * Single-row tensor (ne1=ne2=ne3=1) isolates the ne0 byte arithmetic (matches Stage-2 decomposition).
 * Property: under the loader's accept guards, ggml_nbytes must equal the exact 128-bit oracle.
 */
#include <klee/klee.h>
#include <stdint.h>
#include "traits.inc"

int main(void) {
    int32_t type; int64_t ne0;
    klee_make_symbolic(&type, sizeof type, "type");
    klee_make_symbolic(&ne0,  sizeof ne0,  "ne0");

    /* gguf.cpp:730 */
    if (type < 0 || type >= GGML_TYPE_COUNT) return 0;
    uint64_t ts   = TSIZE[type];
    int64_t  blck = BLCK[type];
    /* gguf.cpp:740 */
    if (blck == 0 || (ne0 % blck) != 0) return 0;
    if (ne0 < 0) return 0;                       /* gguf.cpp:692 non-negative */

    /* nelements = ne0 (ne1=ne2=ne3=1). gguf.cpp:749 size guard (divide-first) */
    uint64_t nelem = (uint64_t)ne0;
    if (!(nelem / (uint64_t)blck <= (uint64_t)UINT64_MAX / ts)) return 0;  /* rejected */

    /* ACCEPTED path. nb[0]=ts (gguf.cpp:757). */
    uint64_t nb0 = ts;
    /* ggml_nbytes quantized branch: nbytes = ne0*nb0/blck  (size_t, wraps) */
    uint64_t impl = ((uint64_t)ne0 * nb0) / (uint64_t)blck;
    /* exact oracle in 128-bit: (ne0/blck)*ts */
    unsigned __int128 oracle = (unsigned __int128)((uint64_t)ne0 / (uint64_t)blck) * ts;

    klee_assert((unsigned __int128)impl == oracle);   /* F-01 fires here */
    return 0;
}
