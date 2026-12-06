#!/bin/sh
# Regression test for idempotent PassWall rule insertion and owned-rule cleanup.
set -eu

GUARD="${1:-package/openrung-client/openrung-passwall-guard}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/bin"
export NFT_TEST_STATE="$TMP/rules"

cat > "$TMP/bin/nft" <<'MOCK'
#!/bin/sh
STATE="$NFT_TEST_STATE"
[ -f "$STATE" ] || : > "$STATE"
if [ "$1" = "-a" ]; then shift; fi
if [ "$1" = "list" ] && [ "$2" = "table" ] && [ "$3" = "inet" ] && [ "$4" = "passwall" ]; then
    exit 0
fi
if [ "$1" = "list" ] && [ "$2" = "chain" ]; then
    chain="$5"
    while IFS='|' read -r c handle rule; do
        [ "$c" = "$chain" ] && printf '%s # handle %s\n' "$rule" "$handle"
    done < "$STATE"
    case "$chain" in PSW_OUTPUT_MANGLE|PSW_OUTPUT_NAT) exit 0 ;; *) exit 1 ;; esac
fi
if [ "$1" = "insert" ] && [ "$2" = "rule" ]; then
    chain="$5"
    mark="$8"
    comment="${11}"
    handle="$(($(wc -l < "$STATE") + 1))"
    printf '%s|%s|meta mark %s return comment "%s"\n' "$chain" "$handle" "$mark" "$comment" >> "$STATE"
    exit 0
fi
if [ "$1" = "delete" ] && [ "$2" = "rule" ]; then
    chain="$5"
    handle="$7"
    grep -v "^$chain|$handle|" "$STATE" > "$STATE.tmp" || true
    mv "$STATE.tmp" "$STATE"
    exit 0
fi
exit 1
MOCK
chmod 0755 "$TMP/bin/nft"

run_guard() {
    PATH="$TMP/bin:$PATH" sh "$GUARD" "$1"
}

# Repeated reconciliation must create exactly one rule per PassWall chain.
: > "$NFT_TEST_STATE"
run_guard once
run_guard once
[ "$(grep -c '^PSW_OUTPUT_MANGLE|' "$NFT_TEST_STATE")" -eq 1 ]
[ "$(grep -c '^PSW_OUTPUT_NAT|' "$NFT_TEST_STATE")" -eq 1 ]
run_guard cleanup
[ ! -s "$NFT_TEST_STATE" ]

# A pre-existing manual rule, including zero-padded mark syntax, is not owned
# by OpenRung and must survive package cleanup.
printf '%s\n' 'PSW_OUTPUT_MANGLE|77|meta mark 0x00004f52 return' > "$NFT_TEST_STATE"
run_guard once
[ "$(grep -c '^PSW_OUTPUT_MANGLE|' "$NFT_TEST_STATE")" -eq 1 ]
[ "$(grep -c '^PSW_OUTPUT_NAT|' "$NFT_TEST_STATE")" -eq 1 ]
run_guard cleanup
[ "$(grep -c '^PSW_OUTPUT_MANGLE|' "$NFT_TEST_STATE")" -eq 1 ]
! grep -q '^PSW_OUTPUT_NAT|' "$NFT_TEST_STATE"

echo "PASS: PassWall guard idempotency, zero-padded mark detection, and owned-rule cleanup"
