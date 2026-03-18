#!/usr/bin/env bash
# rotate-logs.sh - Manually trigger logrotate for all configurations
set -euo pipefail

echo "=== Log Rotation ==="

if ! command -v logrotate &>/dev/null; then
  echo "[!] logrotate not found. Install with: apt install logrotate"
  exit 1
fi

echo "[*] Running logrotate (forced)..."
logrotate -f /etc/logrotate.conf

echo ""
echo "[*] Rotation status (last run times):"
if [[ -f /var/lib/logrotate/status ]]; then
  cat /var/lib/logrotate/status | head -40
elif [[ -f /var/lib/logrotate.status ]]; then
  cat /var/lib/logrotate.status | head -40
fi

echo ""
echo "[✓] Log rotation complete."
