#!/usr/bin/env python3
"""Apply the explicitly supported Linux socket-routing changes to Sing-box goldens.

The upstream config builder rejects the reserved fake-IP ranges in TUN mode.
The OpenWrt client also requires SO_MARK=0xff on its VLESS outbound. These
are intentional expected-output changes; the Go golden test still verifies
the actual generated JSON against these fixtures and catches unrelated drift.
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
tun_checked = 0
for path in sorted(golden_dir.glob("*.golden.json")):
    original = path.read_text(encoding="utf-8")
    data = json.loads(original)
    for outbound in data.get("outbounds", []):
        if outbound.get("tag") == "proxy" and outbound.get("type") == "vless":
            checked += 1
            outbound["routing_mark"] = 255

    inbounds = data.get("inbounds", [])
    if inbounds and inbounds[0].get("type") == "tun":
        tun_checked += 1
        rules = data.get("route", {}).get("rules", [])
        fake_ip_rule = {
            "ip_cidr": ["198.18.0.0/15", "fc00::/18"],
            "action": "reject",
            "no_drop": True,
        }
        if not any(rule.get("ip_cidr") == fake_ip_rule["ip_cidr"] for rule in rules):
            # DNS hijack rules must remain first; reject synthetic destinations
            # before user routing/bypass rules and the terminal UDP/443 reject.
            insert_at = 2 if len(rules) >= 2 else len(rules)
            rules.insert(insert_at, fake_ip_rule)

    canonical = json.dumps(data, ensure_ascii=False, indent=2, sort_keys=True)
    if original != canonical:
        path.write_text(canonical, encoding="utf-8")
        updated += 1

if checked == 0:
    raise SystemExit("no VLESS proxy outbounds found in sing-box golden fixtures")
if tun_checked == 0:
    raise SystemExit("no TUN-mode golden fixtures found; refusing incomplete synchronization")
print(
    f"Verified {checked} VLESS golden outbounds and {tun_checked} TUN fixtures; "
    f"updated {updated} fixture files with routing_mark=255 and reserved fake-IP rejection (no trailing LF)"
)
