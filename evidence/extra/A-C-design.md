# Design: upstream contribution A + C (beyond-plan)

Date: 2026-12-06
Status: DRAFT — awaiting approval before any build
Location rationale: co-located with the beyond-plan work under `CSCI5980-2/final/evidence/extra/`
(this tree is the user's chosen evidence location; the repo is not under git).

## Intent and why

The planned four-stage verification independently re-derived a real, known llama.cpp defect
(CVE-2026-33298 / GHSA-96jg family): `ggml_nbytes()` and `ggml_row_size()` compute a
block-quantized tensor's size with a multiply-before-divide (`ne0*nb0/blck`) that wraps `size_t`,
while the GGUF loader's own representability guard divides first and so passes the crafted tensor.
The result is a tensor that passes every loader check but whose allocated buffer is far smaller
than its declared element count — a heap under-allocation that OOBs in any consumer that sizes
work by `ne`/`nelements`.

The hunt for a *distinct, unpatched* overflow (plan step B) closed as a well-founded negative
(`evidence/extra/B-arithmetic-safety-audit.md`): every other arithmetic site in the GGUF loader
is provably guarded. The sole live defect is already the subject of three in-flight upstream PRs
(#27200, #31217, #33264) and an advisory. Opening a duplicate fix PR would be redundant.

Therefore the contribution is **additive, not duplicative**: give the strongest in-flight PR the
two things it and its siblings currently lack — (A) a formal, tool-checked correctness argument
for the fix, and (C) the regression tests reviewers have explicitly asked for. This turns the
course project's formal apparatus into real upstream value and gives the report an honest,
high-credibility outcome (independent rediscovery + formal validation of a real CVE).

## Goals

- **A.** Produce a review-comment package for draft PR **#33264** (the PR whose analysis matches
  ours: patches both `ggml.c` and `gguf.cpp`, names `ggml_row_size`). It contains:
  1. A plain-English + formal argument that the divide-first form is **exact for all valid
     block-quantized tensors** (where `ne0 % blck == 0`) and **never wraps** when the GHSA-96jg
     loader guard passes, whereas multiply-first can wrap. Backed by the existing Stage-2 Z3
     (L1 SAT wrap / L2 UNSAT no-wrap) and Stage-4 CBMC (line-19 FAILURE / line-20 SUCCESS)
     artifacts, mapped to #33264's exact current diff.
  2. A **multi-quant-type oracle vector table**: for each quantized type, a crafted `ne0` that
     passes the loader guard yet wraps `ggml_nbytes`, with true size vs wrapped size, from the
     128-bit oracle.
- **C.** Produce **regression tests**, as buildable C/C++ following llama.cpp conventions:
  1. `ggml_nbytes` / `ggml_row_size` unit cases across all quantized types: before the fix they
     wrap, after the fix they return the exact size (or `SIZE_MAX` sentinel, per whichever fix
     form). Suitable for `tests/test-alloc.cpp` or `tests/test-gguf.cpp`.
  2. A GGUF loader-level case: a crafted file (via existing `tools/mkgguf.py`) that the loader
     must reject or load consistently after the fix.
  3. Best-effort: the RPC reject-path test reviewers flagged as missing on #31217 — or, if the
     RPC harness is too heavy to stand up faithfully, a documented sketch plus the unit-level
     equivalent.

## Non-goals

- Not opening or editing any upstream PR, issue, or comment. All artifacts are local files; the
  **user submits** manually under their own identity.
- Not claiming novel discovery. Framing is explicit independent rediscovery of a known CVE.
- Not re-fixing the bug our own way to compete with #33264; we back the existing fix.
- Not modifying the pinned baseline checkout.

## Anti-goals (would make this a failure even if it "works")

- Any artifact intended for upstream that contains the user's email, name, or machine paths.
- A test that is pasted but never actually compiled/run — credibility depends on it building.
- Overstating impact (e.g. claiming RCE) beyond what we can show (heap under-allocation → OOB in
  size-by-`ne` consumers).
- A proof writeup that does not match #33264's *current* diff (the draft may change).

## Constraints

- Pinned baseline `$LLAMA` (cbe28bb) stays byte-for-byte unmodified. Any build/run of the fix or
  tests happens in a **copy** under scratch or `evidence/extra/build/`.
- Upstream-facing text is normal prose, no caveman, no private data.
- Verified before claimed: the test code must compile and run against a real (copied) tree, and
  the "after-fix passes / before-fix fails" behavior must be observed, not asserted.
- Current master for all upstream-facing claims is `90a6562c` (verified both functions still
  multiply-first). #33264 is a moving draft — re-read its diff at build time.

## Approaches considered

- **B — hunt a distinct novel bug (chosen first, now closed):** rejected as a deliverable after a
  full static arithmetic-safety sweep found no unpatched site. Retained as report evidence.
- **Duplicate fix PR (#1+#2 originally):** rejected — #33264 already does exactly this.
- **A — strengthen #33264 (chosen):** additive formal proof + vectors. Low risk, true OSS.
- **C — regression tests (chosen):** fills the gap reviewers named. Rarely duplicated, welcomed.
- Delivery: **prepare locally, user submits** (chosen over "I post with approval" and
  "local only") — real contribution path, zero identity/irreversibility risk from the assistant.

## The how, as decided

- Artifacts land in `evidence/extra/`:
  - `A-review-comment.md` — the post-ready comment (prose), referencing attached logs/table.
  - `A-formal-argument.md` — the mapped Z3/CBMC proof narrative + the equivalence lemma.
  - `A-oracle-vectors.csv` — per-type crafted `ne0`, true size, wrapped size, guard-pass flag.
  - `tests/` — the C/C++ regression test file(s) + a README on how they integrate upstream and
    how they were built/run locally.
  - `build/` — the throwaway copied tree used to compile/run (git-ignored conceptually; not the
    baseline).
- Reuse existing assets: 128-bit oracle (`harness/replay/replay.cpp`), `tools/mkgguf.py`,
  `tools/type_table.c`, Stage-2/Stage-4 logs.

## Left to the builder (plan stage)

- Re-fetch and read #33264's current diff; map each proof obligation to the exact post-fix lines.
- Pick the upstream test file + conventions (`test-alloc.cpp` vs `test-gguf.cpp`) by reading them.
- Decide RPC-test depth after reading `ggml-rpc.cpp` deserialize; downgrade to sketch if needed.
- Choose which quant types to enumerate for the vector table (cover block types incl. a K-quant
  and an IQ type; include the `blck==1` F32 case as the contrasting safe branch).

## Riskiest step

Standing up the **copied tree build + the RPC reject-path test**. The ggml build and llama.cpp
test harness (CMake) can be friction, and the RPC path may be heavy to reproduce faithfully.
Mitigation: build only what the tests need; if the RPC harness is disproportionate, scope C to
the `ggml_nbytes`/`ggml_row_size` unit tests + the GGUF loader case (both clearly welcome) and
deliver the RPC test as a documented sketch rather than a half-working harness.
