/* Stage 4 CBMC — byte-size representability (REQ-05), faithful to cbe28bb.
 * Nondeterministic type-id + ne0; same guards as the loader; assert impl size matches exact oracle.
 * CBMC's native overflow/div checks run alongside the explicit assertion.
 */
#include <stdint.h>
#include "../slices/traits.inc"
int nondet_int(void); long long nondet_ll(void);
int main(void){
    int32_t type = nondet_int();
    int64_t ne0  = nondet_ll();
    __CPROVER_assume(type >= 0 && type < GGML_TYPE_COUNT);
    uint64_t ts = TSIZE[type]; int64_t blck = BLCK[type];
    __CPROVER_assume(blck != 0);
    __CPROVER_assume(ne0 >= 0);
    __CPROVER_assume(ne0 % blck == 0);
    uint64_t nelem = (uint64_t)ne0;
    __CPROVER_assume(nelem / (uint64_t)blck <= (uint64_t)UINT64_MAX / ts);  /* line 749 accept */
    uint64_t nb0  = ts;
    uint64_t impl = ((uint64_t)ne0 * nb0) / (uint64_t)blck;                 /* ggml_nbytes order */
    unsigned __int128 oracle = (unsigned __int128)((uint64_t)ne0/(uint64_t)blck) * ts;
    __CPROVER_assert((unsigned __int128)impl == oracle, "F-01: ggml_nbytes equals exact byte-size oracle");
    return 0;
}
