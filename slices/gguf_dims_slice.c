/* Stage 3 KLEE slice — ordered-prefix dimension guard (REQ-03/04), faithful to gguf.cpp:703-712.
 * Two symbolic extents ne0,ne1 (ne2=ne3=1) exercise one guarded transition — the ordered-prefix
 * policy Stage 2 proved. Property: an accepted (ne0,ne1) has product <= INT64_MAX.
 * -DWEAKEN swaps the divide-first guard for a multiply-first self-overflowing check (control only).
 */
#include <klee/klee.h>
#include <stdint.h>
int main(void){
    int64_t ne0, ne1;
    klee_make_symbolic(&ne0, sizeof ne0, "ne0");
    klee_make_symbolic(&ne1, sizeof ne1, "ne1");
    if (ne0 < 0 || ne1 < 0) return 0;
    int64_t cur = ne0;
    if (ne1 > 1){
#ifdef WEAKEN
        if (cur*ne1 < 0) return 0;              /* UNSAFE multiply-first */
#else
        if (INT64_MAX / ne1 < cur) return 0;    /* faithful divide-first guard */
#endif
    }
    unsigned __int128 p = (unsigned __int128)(uint64_t)ne0 * (unsigned __int128)(uint64_t)ne1;
    klee_assert(p <= (unsigned __int128)INT64_MAX);
    return 0;
}
