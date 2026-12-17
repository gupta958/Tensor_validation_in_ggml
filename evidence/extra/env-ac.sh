# A+C contribution env (beyond-plan). Baseline $LLAMA untouched; work in scratch clone.
export AC_CLONE="/private/tmp/claude-501/-Users-myangupta-Downloads-CSCI5980-2-final/2e1921e3-46af-4e78-b70e-86146481c358/scratchpad/llama-ac"
export AC_MASTER_SHA="90a6562cd"      # BEFORE: bug present (ggml.c:1335 nbytes, :1364 row_size)
export AC_PR_SHA="8d82ff3ce"             # AFTER: PR #33264 head
export AC_FIX_FORM="divide_first_plus_size_max_sentinel"
# For guard-passing vectors (true_bytes<=SIZE_MAX): AFTER returns exact true_bytes.
# For true_bytes>SIZE_MAX vectors: AFTER returns SIZE_MAX sentinel (loader rejects these via GHSA-96jg guard anyway).
# PR also adds gguf.cpp gr.remain() check: ctx->size > remaining file size -> reject.
