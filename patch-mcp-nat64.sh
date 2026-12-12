#!/usr/bin/env bash
# Let duckduckgo-mcp-server read IPv4-only sites on NAT64/DNS64 networks (e.g. Orange here).
# Its SSRF guard rejects 64:ff9b::/96 addresses; this makes it check the IPv4 embedded in
# them instead, so private/loopback targets stay blocked. Rerun after each reinstall/upgrade.
# Run it from your own Git Bash, not from inside the Claude app (app-private AppData).
set -euo pipefail
F="$(uv tool dir)/duckduckgo-mcp-server/Lib/site-packages/duckduckgo_mcp_server/server.py"
[ -f "$F" ] || { echo "Not found: $F (run: uv tool install duckduckgo-mcp-server==0.7.0)" >&2; exit 1; }
uv run --quiet --no-project python - "$F" <<'EOF'
import sys
path = sys.argv[1]
src = open(path, encoding="utf-8").read()
if "NAT64 (RFC 6052)" in src:
    print("already patched:", path)
    sys.exit(0)
anchor = """        if isinstance(ip, ipaddress.IPv6Address) and ip.ipv4_mapped is not None:
            ip = ip.ipv4_mapped
"""
patch = """        # NAT64 (RFC 6052): 64:ff9b::/96 embeds an IPv4 address; classify that one.
        if isinstance(ip, ipaddress.IPv6Address) and ip in ipaddress.ip_network("64:ff9b::/96"):
            ip = ipaddress.IPv4Address(ip.packed[-4:])
"""
if src.count(anchor) != 1:
    sys.exit("anchor not found: package version changed, patch not applied")
open(path, "w", encoding="utf-8", newline="").write(src.replace(anchor, anchor + patch))
print("patched:", path)
EOF
echo "Restart ./serve.sh to use it."
