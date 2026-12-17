/* Stage 4 CBMC — dimension representability loop (REQ-03/04), faithful to gguf.cpp:703-712.
 * Full 4-D nondeterministic shape, real loop. The safety property is checked by CBMC's native
 * --signed-overflow-check on the implementation's own `cur *= ne[i]`: REQ-03 says every executed
 * dimension multiplication must be representable as int64_t. No separate oracle needed.
 * -DWEAKEN swaps the guard for the unsafe multiply-first check (negative control, REQ-09).
 */
#include <stdint.h>
#define GGML_MAX_DIMS 4
long long nondet_ll(void);
int main(void){
    int64_t ne[GGML_MAX_DIMS];
    for (int j=0;j<GGML_MAX_DIMS;j++){ ne[j]=nondet_ll(); __CPROVER_assume(ne[j] >= 0); }
    int64_t cur = ne[0];
    for (int i=1;i<GGML_MAX_DIMS;i++){
        if (ne[i] > 1){
#ifdef WEAKEN
            if (cur*ne[i] < 0) continue;             /* unsafe: self-overflowing check */
#else
            if (INT64_MAX / ne[i] < cur) return 0;   /* faithful divide-first guard */
#endif
        }
        cur *= ne[i];                                /* REQ-03: must not overflow int64 */
    }
    return 0;
}
