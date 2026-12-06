#!/usr/bin/env python3
"""Synchronize sing-box golden fixtures after all OpenRung patches.

Go's encoding/json sorts map keys before marshaling. Canonicalize every fixture
(not only files whose routing_mark changed) to keep byte-for-byte comparisons
stable with Go's output.
"""
from pathlib import Path
import json
import sys

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
golden_dir = root / "connectcore/client/testdata/singbox"
if not golden_dir.is_dir():
    raise SystemExit(f"missing sing-box golden directory: {golden_dir}")

updated = 0
checked = 0
for path in sorted(golden_dir.glob("*.golden.json")):
    original = path.read_text(encoding="utf-8")
    data = json.loads(original)
    for outbound in data.get("outbounds", []):
        if outbound.get("tag") == "proxy" and outbound.get("type") == "vless":
            checked += 1
            outbound["routing_mark"] = 255

    # encoding/json marshals map keys in lexicographic order and emits a final LF.
    canonical = json.dumps(
        data, ensure_ascii=False, indent=2, sort_keys=True
    ) + "\n"
    if original != canonical:
        path.write_text(canonical, encoding="utf-8")
        updated += 1

if checked == 0:
    raise SystemExit("no VLESS proxy outbounds found in sing-box golden fixtures")
print(
    f"Verified {checked} VLESS golden outbounds; canonicalized {updated} "
    "fixture files with routing_mark=255"
)
