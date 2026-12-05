#!/usr/bin/env python3
"""Add isolated TCP DNS primary/backup failover to pinned OpenRung source."""
from pathlib import Path

def replace(path, old, new):
    p = Path(path)
    s = p.read_text(encoding="utf-8")
    if s.count(old) != 1:
        raise SystemExit(f"{path}: expected one DNS patch anchor, found {s.count(old)}: {old[:100]!r}")
    p.write_text(s.replace(old, new, 1), encoding="utf-8")

replace("connectcore/client/singbox_config.go",
"""\tDNSShapeDoHFailover
)""",
"""\tDNSShapeDoHFailover
\tDNSShapeTCPFailover
)""")

replace("connectcore/client/singbox_config.go",
"""\tif input.DNSShape == DNSShapeDoHFailover {
\t\tif err := validateDoHDNSServers(dnsServers); err != nil {
\t\t\treturn nil, err
\t\t}
\t}""",
"""\tif input.DNSShape == DNSShapeDoHFailover {
\t\tif err := validateDoHDNSServers(dnsServers); err != nil {
\t\t\treturn nil, err
\t\t}
\t}
\tif input.DNSShape == DNSShapeTCPFailover {
\t\tif len(dnsServers) == 0 || len(dnsServers) > 2 {
\t\t\treturn nil, errors.New("TCP DNS failover requires one or two DNS servers")
\t\t}
\t\tfor _, server := range dnsServers {
\t\t\tif net.ParseIP(server) == nil {
\t\t\t\treturn nil, fmt.Errorf("DNS server %q must be an IP address", server)
\t\t\t}
\t\t}
\t}""")

replace("connectcore/client/singbox_config.go",
"""\t\tif fakeIPEnabled(input) {
\t\t\tdns["servers"] = append(dns["servers"].([]any), fakeIPServerObject(input.FakeIPBlock))
\t\t\tdns["rules"] = []any{fakeIPDNSRule()}
\t\t}
\t\treturn dns""",
"""\t\tif input.DNSShape == DNSShapeTCPFailover {
\t\t\tdns["rules"] = dnsFailoverRules(dnsServers, nil, false)
\t\t\tdns["final"] = fmt.Sprintf("dns-%d", len(dnsServers)-1)
\t\t\tdns["timeout"] = dnsFallbackTimeout
\t\t}
\t\tif fakeIPEnabled(input) {
\t\t\tdns["servers"] = append(dns["servers"].([]any), fakeIPServerObject(input.FakeIPBlock))
\t\t\tif input.DNSShape != DNSShapeTCPFailover {
\t\t\t\tdns["rules"] = []any{fakeIPDNSRule()}
\t\t\t} else {
\t\t\t\tdns["rules"] = append(dns["rules"].([]any), fakeIPDNSRule())
\t\t\t}
\t\t}
\t\treturn dns""")

replace("connectcore/engine.go",
"""\tTunnelMTU int""",
"""\tTunnelMTU int

\t// ProxyDNSServers is the private OpenWrt resolver chain used only by OpenRung.
\tProxyDNSServers []string""")

replace("connectcore/engine.go",
"""\tinput := client.SingBoxConfigInput{Relay: cand, Mode: mode.inboundMode()}
\ts.applySplitTunnel(&input)""",
"""\tinput := client.SingBoxConfigInput{Relay: cand, Mode: mode.inboundMode()}
\tif mode == ModeProxy && len(s.ProxyDNSServers) > 0 {
\t\tinput.DNSServers = append([]string(nil), s.ProxyDNSServers...)
\t\tinput.DNSShape = client.DNSShapeTCPFailover
\t}
\ts.applySplitTunnel(&input)""")

// The Linux direct-WAN patch runs before this script and adds context/punchcore
// imports. Match only the standard-library import sequence, which remains stable.
replace("cmd/client/host.go",
"""\t"errors"
\t"runtime"
\t"time" """.trimEnd(),
"""\t"errors"
\t"net"
\t"os"
\t"runtime"
\t"strings"
\t"time" """ .trimEnd())

replace("cmd/client/host.go",
"""\tengine := host.engine
\tengine.Sink = sink""",
"""\tengine := host.engine
\tengine.Sink = sink
\tprimary := strings.TrimSpace(os.Getenv("OPENRUNG_DNS_PRIMARY"))
\tsecondary := strings.TrimSpace(os.Getenv("OPENRUNG_DNS_SECONDARY"))
\tif primary == "" { primary = "1.1.1.1" }
\tif secondary == "" { secondary = "8.8.8.8" }
\tif net.ParseIP(primary) != nil {
\t\tengine.ProxyDNSServers = []string{primary}
\t\tif net.ParseIP(secondary) != nil && secondary != primary {
\t\t\tengine.ProxyDNSServers = append(engine.ProxyDNSServers, secondary)
\t\t}
\t} else {
\t\tengine.ProxyDNSServers = []string{"1.1.1.1", "8.8.8.8"}
\t}""")

test = Path("connectcore/client/openwrt_dns_failover_test.go")
if test.exists():
    raise SystemExit("refusing to overwrite existing DNS regression test")
test.write_text("""package client

import "testing"

func TestOpenWrtTCPDNSFailoverConfig(t *testing.T) {
    dns := buildDNSConfig(SingBoxConfigInput{DNSShape: DNSShapeTCPFailover}, []string{"1.1.1.1", "2001:4860:4860::8888"}, nil)
    servers, ok := dns["servers"].([]any)
    if !ok || len(servers) != 2 { t.Fatalf("expected two DNS servers, got %#v", dns["servers"]) }
    first := servers[0].(map[string]any)
    second := servers[1].(map[string]any)
    if first["server"] != "1.1.1.1" || second["server"] != "2001:4860:4860::8888" { t.Fatalf("primary/backup order changed: %#v", servers) }
    if first["type"] != "tcp" || first["detour"] != "proxy" { t.Fatalf("DNS is not TCP via proxy: %#v", first) }
    if dns["final"] != "dns-1" { t.Fatalf("backup should be final resolver, got %#v", dns["final"]) }
}

func TestOpenWrtTCPDNSFailoverSingleServer(t *testing.T) {
    dns := buildDNSConfig(SingBoxConfigInput{DNSShape: DNSShapeTCPFailover}, []string{"9.9.9.9"}, nil)
    if dns["final"] != "dns-0" { t.Fatalf("single server final mismatch: %#v", dns["final"]) }
}
""", encoding="utf-8")
print("OpenWrt private TCP DNS failover patch and regression tests applied")
