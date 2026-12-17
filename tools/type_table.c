// Prints the real ggml type traits at the pinned revision (REQ-02: use actual type/block pairs).
#include <stdio.h>
#include "ggml.h"
int main(void) {
    printf("id,name,blck_size,type_size,is_quantized\n");
    for (int t = 0; t < GGML_TYPE_COUNT; ++t) {
        printf("%d,%s,%lld,%zu,%d\n", t, ggml_type_name((enum ggml_type)t),
               (long long)ggml_blck_size((enum ggml_type)t), ggml_type_size((enum ggml_type)t),
               ggml_is_quantized((enum ggml_type)t));
    }
    printf("GGML_TYPE_COUNT=%d\n", GGML_TYPE_COUNT);
    return 0;
}
