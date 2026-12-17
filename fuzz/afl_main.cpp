#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <unistd.h>
extern "C" int LLVMFuzzerTestOneInput(const uint8_t*, size_t);
#ifdef __AFL_FUZZ_TESTCASE_LEN
__AFL_FUZZ_INIT();
#endif
int main(int argc, char** argv) {
#ifdef __AFL_HAVE_MANUAL_CONTROL
    __AFL_INIT();
    unsigned char* buf = __AFL_FUZZ_TESTCASE_BUF;
    while (__AFL_LOOP(10000)) {
        int len = __AFL_FUZZ_TESTCASE_LEN;
        LLVMFuzzerTestOneInput(buf, (size_t)len);
    }
    return 0;
#else
    for (int i = 1; i < argc; ++i) {
        FILE* f = fopen(argv[i], "rb"); if(!f) continue;
        std::vector<uint8_t> b; int c; while((c=fgetc(f))!=EOF) b.push_back((uint8_t)c); fclose(f);
        LLVMFuzzerTestOneInput(b.data(), b.size());
    }
    return 0;
#endif
}
