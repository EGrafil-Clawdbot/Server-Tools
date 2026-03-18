#!/usr/bin/env bash
# netstat-summary.sh - Show listening ports and active network connections
set -euo pipefail

echo "=== Network Summary ==="
echo "Timestamp: $(date)"
echo ""

# Prefer ss (modern), fall back to netstat
if command -v ss &>/dev/null; then
  echo "--- Listening TCP ports ---"
  ss -tlnp | awk 'NR==1{print "  "$0} NR>1{print "  "$0}'

  echo ""
  echo "--- Listening UDP ports ---"
  ss -ulnp | awk 'NR==1{print "  "$0} NR>1{print "  "$0}'

  echo ""
  echo "--- Established connections ---"
  ss -tnp state established | awk 'NR==1{print "  "$0} NR>1{print "  "$0}'

elif command -v netstat &>/dev/null; then
  echo "--- Listening ports ---"
  netstat -tlnp 2>/dev/null | awk '{print "  "$0}'

  echo ""
  echo "--- Established connections ---"
  netstat -tnp 2>/dev/null | grep ESTABLISHED | awk '{print "  "$0}'
else
  echo "[!] Neither ss nor netstat found."
  exit 1
fi

echo ""
echo "--- Network interfaces ---"
ip -brief addr show 2>/dev/null || ifconfig 2>/dev/null || echo "  (ip/ifconfig not available)"

echo ""
echo "--- Default route ---"
ip route show default 2>/dev/null || route -n 2>/dev/null | head -5 || true

echo ""
echo "[✓] Network summary complete."
