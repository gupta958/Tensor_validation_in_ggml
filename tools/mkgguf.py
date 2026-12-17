#!/usr/bin/env python3
"""Offline GGUF v3 input builder for the research corpus (not part of any deployed path).

Writes little-endian GGUF bytes exactly as gguf_init_from_reader parses them at the pinned
revision (ggml/src/gguf.cpp): magic, version, n_tensors (i64), n_kv (i64), KV pairs,
tensor infos (name, n_dims u32, ne i64 * n_dims, type i32, offset u64), padding, data.

Fields can be given raw so malformed inputs (bad offsets, truncation, odd n_dims) are possible.
"""
import json, struct, sys

GGUF_TYPE_UINT32 = 4

def gstr(s: bytes) -> bytes:
    return struct.pack("<Q", len(s)) + s

def build(spec: dict) -> bytes:
    out = bytearray(b"GGUF")
    out += struct.pack("<I", spec.get("version", 3))
    tensors = spec.get("tensors", [])
    kvs = []
    if "alignment" in spec:
        kvs.append((b"general.alignment", GGUF_TYPE_UINT32, struct.pack("<I", spec["alignment"])))
    out += struct.pack("<q", spec.get("n_tensors", len(tensors)))
    out += struct.pack("<q", spec.get("n_kv", len(kvs)))
    for key, typ, raw in kvs:
        out += gstr(key) + struct.pack("<I", typ) + raw
    for t in tensors:
        ne = t["ne"]
        out += gstr(t["name"].encode())
        out += struct.pack("<I", t.get("n_dims", len(ne)))
        for v in ne:
            out += struct.pack("<q", v)
        out += struct.pack("<i", t["type"])
        out += struct.pack("<Q", t["offset"])
    align = spec.get("alignment", 32)
    if spec.get("pad", True) and align > 0 and tensors:
        while len(out) % align:
            out += b"\0"
    out += bytes(spec.get("data_len", 0))
    if "truncate" in spec:
        out = out[: spec["truncate"]]
    return bytes(out)

if __name__ == "__main__":
    # usage: mkgguf.py cases.json outdir   (cases.json: {"case_id": spec, ...})
    cases = json.load(open(sys.argv[1]))
    for cid, spec in cases.items():
        with open(f"{sys.argv[2]}/{cid}.gguf", "wb") as f:
            f.write(build(spec))
        print(cid)
