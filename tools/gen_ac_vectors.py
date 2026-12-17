#!/usr/bin/env python3
"""Generate oracle test vectors for the ggml_nbytes / ggml_row_size multiply-first
overflow in the block-quantized size path that bypasses the GHSA-96jg guard (PR #33264; distinct from CVE-2026-33298, the blck==1 bug).

For each block-quantized type we pick the smallest row length ne0 that:
  * is a multiple of the block size      (loader invariant: ne0 % blck == 0),
  * passes the GHSA-96jg loader guard     (ne0/blck)*type_size <= SIZE_MAX,
  * yet overflows the multiply-first form  ne0*type_size >= 2^64.

The implementation computes nbytes (dim 0) as  ne0*nb0/blck  with nb0 == type_size,
in size_t (mod 2^64). We report:
  true_bytes    = (ne0 // blck) * type_size                      (exact, divide-first)
  wrapped_bytes = ((ne0 * type_size) % 2**64) // blck            (what the buggy code returns)
  guard_passes  = 1 iff (ne0 // blck) * type_size <= SIZE_MAX

Because every block type here has type_size/blck < 2 and ne0 <= INT64_MAX, true_bytes is
always <= SIZE_MAX on this single-dimension path; so the post-fix divide-first code
returns true_bytes exactly (the SIZE_MAX sentinel in PR #33264 is exercised separately by
the strided unit case, which needs an enlarged nb[0]).

Input : evidence/stage1/type-table.csv  (id,name,blck_size,type_size,is_quantized)
Output: CSV on stdout
        type_name,type_id,blck,type_size,ne0,true_bytes,wrapped_bytes,guard_passes
Run    : python3 -I tools/gen_ac_vectors.py > evidence/extra/A-oracle-vectors.csv
"""
import csv
import os
import sys

U64 = 1 << 64
SIZE_MAX = U64 - 1
INT64_MAX = (1 << 63) - 1

HERE = os.path.dirname(os.path.abspath(__file__))
TYPE_TABLE = os.path.join(HERE, "..", "evidence", "stage1", "type-table.csv")

# Representative set: basic quants, a K-quant, an IQ type, plus F32 (safe blck==1 control).
WANT = {"f32", "q4_0", "q4_1", "q8_0", "q6_K", "iq1_s"}


def smallest_wrapping_ne0(blck, type_size):
    """Smallest ne0, multiple of blck, with ne0*type_size >= 2^64 and ne0 <= INT64_MAX."""
    # need ne0 >= ceil(2^64 / type_size), rounded up to a multiple of blck
    base = -(-U64 // type_size)            # ceil division
    ne0 = -(-base // blck) * blck          # round up to multiple of blck
    if ne0 * type_size < U64:              # guard against off-by-one
        ne0 += blck
    return ne0


def main():
    rows = []
    with open(TYPE_TABLE, newline="") as f:
        r = csv.reader(f)
        header = next(r)
        for rec in r:
            if len(rec) < 5:
                continue
            # Some type names contain commas ("REMOVED, use ..."), which shift columns.
            # Trailing columns are stable: ... , blck_size, type_size, is_quantized.
            tid = rec[0]
            isq = rec[-1]
            tsize = int(rec[-2])
            blck = int(rec[-3])
            name = ",".join(rec[1:-3])
            if name not in WANT:
                continue
            if blck == 1:
                # F32 control: no multiply-first overflow on dim 0; pick a benign ne0.
                ne0 = 1024
                true_bytes = (ne0 // blck) * tsize
                wrapped = ((ne0 * tsize) % U64) // blck
                guard = 1 if true_bytes <= SIZE_MAX else 0
                rows.append((name, tid, blck, tsize, ne0, true_bytes, wrapped, guard))
                continue
            ne0 = smallest_wrapping_ne0(blck, tsize)
            assert ne0 % blck == 0, f"{name}: ne0 not multiple of blck"
            assert ne0 <= INT64_MAX, f"{name}: ne0 exceeds INT64_MAX"
            assert ne0 * tsize >= U64, f"{name}: ne0*type_size does not wrap"
            true_bytes = (ne0 // blck) * tsize
            wrapped = ((ne0 * tsize) % U64) // blck
            guard = 1 if true_bytes <= SIZE_MAX else 0
            assert guard == 1, f"{name}: loader guard would reject (true size > SIZE_MAX)"
            assert wrapped != true_bytes, f"{name}: wrapped equals true (no bug exhibited)"
            rows.append((name, tid, blck, tsize, ne0, true_bytes, wrapped, guard))

    if not rows:
        sys.exit("no matching types found in type-table.csv")

    w = csv.writer(sys.stdout)
    w.writerow(["type_name", "type_id", "blck", "type_size", "ne0",
                "true_bytes", "wrapped_bytes", "guard_passes"])
    for row in rows:
        w.writerow(row)


if __name__ == "__main__":
    main()
