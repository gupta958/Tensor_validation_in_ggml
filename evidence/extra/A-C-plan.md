# Upstream Contribution A + C Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce, as local review-ready artifacts, a formal-proof + oracle-vector package that strengthens upstream draft PR #33264, and buildable regression tests for the `ggml_nbytes`/`ggml_row_size` quantized-size overflow — the user submits them manually.

**Architecture:** Work entirely in a throwaway clone under the scratchpad; the pinned baseline `$LLAMA` is never touched. "Before" = upstream master `90a6562c` (bug present). "After" = `gh pr checkout 33264` on top of master (the actual proposed fix). Durable deliverables (markdown, CSV, test source, logs) are copied into `CSCI5980-2/final/evidence/extra/`; the clone and its build stay in scratch. A-artifacts reuse the existing Stage-2 Z3 and Stage-4 CBMC logs and the 128-bit oracle; C-artifacts are new C++ tests exercised before/after the fix.

**Tech Stack:** C/C++ (ggml), CMake, existing Python helpers (`tools/mkgguf.py`, `tools/type_table.c`), Z3/CBMC logs already produced, `gh` CLI (read-only: diff/checkout).

**Spec:** `CSCI5980-2/final/evidence/extra/A-C-design.md`

## Global Constraints

- Pinned baseline `$LLAMA` (`cbe28bb`) stays byte-for-byte unmodified; all build/run happens in a scratch clone. (verbatim from spec)
- The assistant posts nothing upstream; all artifacts are local files the user submits under their own identity. (verbatim from spec)
- No user email, name, or machine paths in any artifact intended for upstream. (verbatim from spec)
- Test code must actually compile and run against the clone; "before fails / after passes" is observed, not asserted. (verbatim from spec)
- Upstream-facing text is normal prose, no caveman, honest framing: independent rediscovery of a known CVE, not novel discovery. (verbatim from spec)
- Upstream target of record: master `90a6562c`; #33264 is a moving draft — re-read its diff at build time. (verbatim from spec)

## Review Focus

- **`blck==1` (F32) safe branch** — must be shown unaffected by the fix, or a reviewer fears a regression on non-quantized tensors. Covered: Task 3 vector table includes an F32 row; Task 5 unit test includes an F32 case asserting the value is unchanged before and after.
- **Exact-divisibility invariant (`ne0 % blck == 0`)** — the equivalence lemma depends on it; if a crafted `ne0` is not a multiple of `blck`, the loader rejects earlier and the vector is invalid. Covered: Task 3 asserts `ne0 % blck == 0` for every generated row.
- **#33264 fix form (reorder vs `SIZE_MAX` sentinel)** — the test assertions differ (exact size vs `SIZE_MAX`). Covered: Task 4 reads the actual diff and records the form; Task 5/6 assertions are written against it.
- **Padding-guard interaction after fix** — once `ggml_nbytes` returns the true (huge) size, the loader's `nbytes > SIZE_MAX-(align-1)` / accumulation guards should then reject the file. Covered: Task 6 asserts loader rejection after the fix.
- **`ggml_nbytes_pad` propagation** — a near-`SIZE_MAX` nbytes can overflow in padding; #31217 patched it. Covered: Task 5 includes a `ggml_nbytes_pad` assertion aligned to whichever fix form #33264/related use.

---

### Task 1: Scratch clone + before/after builds

**Files:**
- Create: `$SCRATCH/llama-ac/` (clone; throwaway)
- Create: `evidence/extra/env-ac.sh` (records SCRATCH path, master sha, #33264 head sha)

**Interfaces:**
- Produces: `BEFORE_BUILD` and `AFTER_BUILD` — two built ggml trees (same clone, two checkouts) with a static `libggml`; sha of each checkout recorded in `env-ac.sh`.

- [ ] **Step 1:** Clone locally and pin: `git clone https://github.com/ggml-org/llama.cpp.git $SCRATCH/llama-ac && cd $SCRATCH/llama-ac && git log -1 --format=%H` — record as master sha; confirm it is `90a6562c…` (or newer; record whatever it is).
- [ ] **Step 2:** Confirm bug present: `grep -n "ne\[0\]\*tensor->nb\[0\]/blck_size" ggml/src/ggml.c` and the `ggml_row_size` multiply-first line both match. Expected: both found.
- [ ] **Step 3:** Build ggml (reuse the verification toolchain; OpenMP may be off): `cmake -B build-before -DGGML_OPENMP=OFF && cmake --build build-before --target ggml -j`. Expected: `libggml` built.
- [ ] **Step 4:** `gh pr diff 33264 --repo ggml-org/llama.cpp > evidence/extra/pr33264.diff` and read it; record in `env-ac.sh` the fix form (`reorder` or `size_max_sentinel`) and the exact post-fix lines of `ggml_nbytes`/`ggml_row_size`.
- [ ] **Step 5:** `gh pr checkout 33264 --repo ggml-org/llama.cpp` in the clone (detached/worktree is fine); `cmake -B build-after -DGGML_OPENMP=OFF && cmake --build build-after --target ggml -j`. Expected: builds.
- [ ] **Step 6: Commit** the record file.
```bash
git -C "/Users/myangupta/Downloads/CSCI5980-2/final" add evidence/extra/env-ac.sh evidence/extra/pr33264.diff 2>/dev/null || true
# (evidence tree is not a git repo yet; if so, skip commit and note the files are saved)
```

### Task 2: Oracle vector generator + table (A2)

**Files:**
- Create: `tools/gen_ac_vectors.py`
- Create: `evidence/extra/A-oracle-vectors.csv`
- Test: replay via existing `harness/replay/replay` against `BEFORE_BUILD`

**Interfaces:**
- Consumes: `evidence/stage1/type-table.csv` (blck, type_size per type).
- Produces: `A-oracle-vectors.csv` with columns `type_name,type_id,blck,type_size,ne0,true_bytes,wrapped_bytes,guard_passes`.

- [ ] **Step 1: Write the failing check** — `tools/gen_ac_vectors.py` reads `type-table.csv`; for each block type (`blck>1`) pick the smallest `ne0` that is a multiple of `blck`, passes the loader guard `(ne0/blck)*type_size <= SIZE_MAX`, and makes `ne0*type_size` wrap `2^64`. Compute `true_bytes = (ne0//blck)*type_size`, `wrapped_bytes = ((ne0*type_size) % 2**64)//blck`. Include one F32 (`blck==1`) row with `guard_passes=1`, no wrap. Assert in-script: for every block row `wrapped_bytes != true_bytes` and `guard_passes==1` and `ne0 % blck == 0`.
- [ ] **Step 2: Run it** — `python3 tools/gen_ac_vectors.py > evidence/extra/A-oracle-vectors.csv`. Expected: script's internal asserts pass; CSV has one row per type.
- [ ] **Step 3: Cross-check on the real loader** — for 3 representative rows (a basic quant, a K-quant, an IQ type) emit a GGUF via `tools/mkgguf.py` and run `harness/replay/replay alloc <file>` against `BEFORE_BUILD`'s `ggml_nbytes`. Expected: loader ACCEPTS, reported nbytes == `wrapped_bytes` (mismatch vs `true_bytes`) — matching the CSV.
- [ ] **Step 4:** Record the 3 replay logs to `evidence/extra/A-vectors-replay.log`.
- [ ] **Step 5: Commit / save.**

### Task 3: Formal-argument writeup (A1)

**Files:**
- Create: `evidence/extra/A-formal-argument.md`

**Interfaces:**
- Consumes: `evidence/stage2/req05.log` (Z3 L1 SAT wrap / L2 UNSAT no-wrap), `evidence/stage4/bytesize.log` (CBMC line-19 FAILURE / line-20 SUCCESS), `pr33264.diff` and recorded fix form from Task 1.

- [ ] **Step 1:** State the equivalence lemma in prose + a one-line formal form: for valid block tensors (`ne0 % blck == 0`), `(ne0/blck)*type_size` equals the exact mathematical byte size over the integers, and is `<= SIZE_MAX` exactly when the GHSA-96jg loader guard passes; multiply-first `ne0*type_size` may exceed `2^64` under the same guard. Cite the Z3 UNSAT (L2) as the no-wrap proof and the CBMC line-19/line-20 contrast as the operation-level pinpoint.
- [ ] **Step 2:** Map each obligation to #33264's exact post-fix lines (from `pr33264.diff`). If the fix is `reorder`, point at the divide-first expression; if `size_max_sentinel`, note our proof covers the divide-first variant and state what the sentinel form additionally guarantees (no silent wrap), framed as complementary, not contradictory.
- [ ] **Step 3: Verify** — re-open each cited log and confirm the quoted verdict strings exist verbatim (`grep`). Expected: all citations resolve.
- [ ] **Step 4: Save.**

### Task 4: Post-ready review comment (A)

**Files:**
- Create: `evidence/extra/A-review-comment.md`

**Interfaces:**
- Consumes: Tasks 2 and 3 outputs.

- [ ] **Step 1:** Write the comment in normal prose for PR #33264: (a) independent-rediscovery context via four formal tools, (b) the equivalence lemma + tool verdicts (link/attach logs), (c) the multi-type vector table as additional test vectors, (d) an offer of the regression tests from Task 5/6. No RCE overclaim; impact stated as heap under-allocation → OOB in size-by-`ne` consumers.
- [ ] **Step 2: Verify no private data** — `grep -niE "gengeek|myangupta|/Users/|@gmail" evidence/extra/A-review-comment.md evidence/extra/A-formal-argument.md evidence/extra/A-oracle-vectors.csv`. Expected: no matches.
- [ ] **Step 3: Save.**

### Task 5: Regression unit tests — `ggml_nbytes` / `ggml_row_size` / `ggml_nbytes_pad` (C1)

**Files:**
- Create: `evidence/extra/tests/test_nbytes_overflow.c`

**Interfaces:**
- Consumes: `A-oracle-vectors.csv` values; links `libggml` from `BEFORE_BUILD` / `AFTER_BUILD`.
- Produces: a standalone test binary returning non-zero on any mismatch.

- [ ] **Step 1: Write the failing test** — for each vector row, build a stack `struct ggml_tensor` with the crafted `ne[0]`, `ne[1..3]=1`, `type`, and `nb[]` set exactly as `ggml_new_tensor_impl` would (`nb[0]=type_size`, `nb[1]=nb[0]*(ne0/blck)`, …); assert `ggml_nbytes(&t) == true_bytes` (from CSV, as `uint64_t`). Include the F32 row asserting its value is unchanged. Add a `ggml_row_size(type, ne0) == true_bytes` case and a `ggml_nbytes_pad` case consistent with the recorded fix form.
- [ ] **Step 2: Run against BEFORE** — compile against `build-before` `libggml`, run. Expected: FAIL (reports `wrapped_bytes != true_bytes`) — the bug. Save output to `evidence/extra/C-unit-before.log`.
- [ ] **Step 3: Run against AFTER** — compile against `build-after` `libggml`, run. Expected: PASS. Save to `evidence/extra/C-unit-after.log`.
- [ ] **Step 4:** Add a short header comment mapping the test to upstream `tests/test-alloc.cpp` conventions (where its existing nbytes tests live).
- [ ] **Step 5: Commit / save.**

### Task 6: Regression loader test + crafted fixture (C2)

**Files:**
- Create: `evidence/extra/tests/overflow_q8_0.gguf` (fixture via `mkgguf.py`)
- Create: `evidence/extra/tests/test_loader_reject.c`

**Interfaces:**
- Consumes: `tools/mkgguf.py`; links `libggml` from both builds; one vector row (a block type).

- [ ] **Step 1: Write the failing test** — call `gguf_init_from_file`/`_from_buffer` (no_alloc=false) on the crafted fixture; assert the result is **rejected** (NULL ctx) — the correct post-fix behavior (true size then trips the padding/accumulation guard).
- [ ] **Step 2: Run against BEFORE** — expected: file is ACCEPTED (bug: under-allocated). Save `evidence/extra/C-loader-before.log`.
- [ ] **Step 3: Run against AFTER** — expected: file is REJECTED. Save `evidence/extra/C-loader-after.log`.
- [ ] **Step 4: Commit / save.**

### Task 7: RPC reject-path test (C3, best-effort) + tests README

**Files:**
- Create: `evidence/extra/tests/test_rpc_reject.c` OR `evidence/extra/tests/RPC-test-sketch.md`
- Create: `evidence/extra/tests/README.md`

**Interfaces:**
- Consumes: `ggml/src/ggml-rpc/ggml-rpc.cpp` deserialize path.

- [ ] **Step 1:** Read `ggml-rpc.cpp` tensor-deserialize; judge whether a faithful reject-path test is feasible without standing up a server/client. Decision rule: if it needs a live socket/server harness, write `RPC-test-sketch.md` (the exact deserialize call, the crafted `ggml_tensor` from #31217's PoC `ne=[4294967295,2147483647,1,1] nb=[4294967295,7,1,1]`, and the assertion that the tensor is rejected) instead of a half-working binary.
- [ ] **Step 2:** If feasible, write and run the test (before: OOB/accept, after: reject) and save logs; else finalize the sketch.
- [ ] **Step 3:** Write `tests/README.md`: what each test covers, the exact build+run commands used, the observed before/after outputs, and how each maps to an upstream test file (`test-alloc.cpp`, `test-gguf.cpp`, RPC tests).
- [ ] **Step 4: Verify no private data** across `evidence/extra/tests/` (same grep as Task 4 Step 2). Expected: no matches.
- [ ] **Step 5: Commit / save.**
