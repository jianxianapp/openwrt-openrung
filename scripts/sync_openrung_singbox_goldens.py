#!/usr/bin/env python3
"""Synchronize sing-box golden fixtures after all OpenRung patches."""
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
    data = json.loads(path.read_text(encoding="utf-8"))
    changed = False
    for outbound in data.get("outbounds", []):
        if outbound.get("tag") == "proxy" and outbound.get("type") == "vless":
            checked += 1
            if outbound.get("routing_mark") != 255:
                outbound["routing_mark"] = 255
                changed = True
    if changed:
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        updated += 1

if checked == 0:
    raise SystemExit("no VLESS proxy outbounds found in sing-box golden fixtures")
print(f"Verified {checked} VLESS golden outbounds; updated {updated} fixture files to routing_mark=255")
