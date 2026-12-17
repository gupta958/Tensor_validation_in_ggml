#!/bin/bash
# Replays each input in each loading mode in a separate process; records exit status (REQ-08).
source "$(dirname "$0")/env.sh"
for f in "$@"; do
  for m in meta noalloc alloc; do
    out=$("$ROOT/harness/replay/replay" "$m" "$f" 2>&1); rc=$?
    echo "== $(basename "$f") mode=$m exit=$rc"
    echo "$out" | grep -E "ACCEPTED|REJECTED|tensor |GGML_ASSERT|ERROR: AddressSanitizer|runtime error|gguf_init_from_reader: (tensor|incorrect|failed)" | head -12
  done
done
