# Stage 1 exit summary — isolate target + concrete test (proposal Step 1)

Revision cbe28bb3cb0758f0c566a9a3561766821aeb0748. Baseline checkout unmodified.
All builds out-of-tree under final/build. Upstream compare: master 2ed8d0971bdc... (2026-12-06).

## Deliverables (spec §7 Stage-1 exit evidence)
- Source-to-slice mapping + real type table: evidence/stage1/type-table.csv
- Requirement/case matrix (22 rows): evidence/stage1/req-case-matrix.csv
- Reproducible corpus: fuzz/corpus/*.gguf (18 spec-§6 cases) + builder tools/mkgguf.py
- Loading mode recorded per case (meta / no_alloc / alloc+data): evidence/stage1/corpus-replay.log
- Oracle differential driver: harness/replay/replay.cpp (128-bit exact byte-size oracle)
- Fuzz target (ASan+UBSan, afl-clang-fast, OpenMP off): fuzz/fuzz_gguf.cpp
- AFL++ campaign: 150 s, execs_done=21750, ~145 exec/s, stability 99.04%, cvg 1.19%, 55 queue, 16 crashes
  log evidence/stage1/afl-run.log, stats evidence/stage1/afl-stats.txt
- Crash triage (all 16 classified): evidence/stage1/afl-crashes/triage.txt
- Replayable inputs for every finding: evidence/stage1/findings/*.gguf

## Findings
- F-01 REQ-05: ggml_nbytes ordered overflow -> accepted q4_1 tensor reports nbytes=0 vs true ~2.9e18.
            Reproduces pinned AND current upstream (byte-identical). Size-integrity / under-alloc risk.
            NOT crash-discoverable (silent) -> found only by the oracle differential, not by fuzzing.
- F-02 REQ-02: UBSan invalid-enum load on untrusted type bytes, gguf.cpp:730 (tensor) and :584 (KV).
            FIXED upstream (read int32 -> validate -> cast). 14/16 fuzz crashes. No OOB/corruption.
            Distinct from the known test-fixture sentinel at tests/test-gguf.cpp:160.
- F-03 REQ-08: GGML_ASSERT abort on representable-but-huge allocation (ggml.c:1644). 2/16 crashes.
            Robustness/availability, not memory safety. Low severity.

## Separation (REQ-08)
- Real implementation behavior: F-01 (size wrap), F-02 (enum-load UB, pinned only).
- Environment: AFL crash-reporter/shared-memory handled via AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES
  (no system modification; no sudo launchctl run).
- Robustness: F-03.
- Fixture: pre-existing test-gguf.cpp:160 enum sentinel — not retriggered here; separate from F-02.

## Carry into Stage 2 (Z3)
- REQ-05 obligation seeded by F-01: prove ne0*type_size (multiply-first, size_t) can wrap while the
  loader's divide-first guard (nelements/blck <= SIZE_MAX/type_size) still accepts.
- REQ-03/04 dimension loop: prove ordered-prefix guard rejects before performing the overflow.
- REQ-06 alignment/accumulation, REQ-07 range: encode GGML_PAD and offset<=len, len<=len-offset.
