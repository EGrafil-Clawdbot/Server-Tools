#!/usr/bin/env bash
# user-audit.sh - Audit system users, login shells, and recent logins
set -euo pipefail

echo "=== User Audit ==="
echo "Timestamp: $(date)"
echo ""

echo "--- Users with login shells ---"
awk -F: '$7 !~ /nologin|false/ && $3 >= 1000 {printf "  %-20s uid=%-6s home=%s\n", $1, $3, $6}' /etc/passwd

echo ""
echo "--- System accounts with shells (potential concern) ---"
awk -F: '$7 !~ /nologin|false/ && $3 < 1000 && $3 != 0 {printf "  %-20s uid=%-6s shell=%s\n", $1, $3, $7}' /etc/passwd

echo ""
echo "--- Users with sudo access ---"
if [[ -f /etc/sudoers ]]; then
  grep -v "^#\|^$\|Defaults" /etc/sudoers | awk '{print "  " $0}' 2>/dev/null || true
fi
if [[ -d /etc/sudoers.d ]]; then
  for f in /etc/sudoers.d/*; do
    [[ -f "$f" ]] && echo "  [sudoers.d: $(basename "$f")]" && grep -v "^#\|^$" "$f" | awk '{print "    " $0}'
  done
fi

echo ""
echo "--- Last 10 logins ---"
last -n 10 2>/dev/null || echo "  (last not available)"

echo ""
echo "--- Currently logged in ---"
who 2>/dev/null || echo "  (none)"

echo ""
echo "--- Failed login attempts (last 20) ---"
if [[ -f /var/log/auth.log ]]; then
  grep "Failed password" /var/log/auth.log | tail -20 | awk '{print "  " $0}' || true
elif [[ -f /var/log/secure ]]; then
  grep "Failed password" /var/log/secure | tail -20 | awk '{print "  " $0}' || true
else
  echo "  (auth log not found)"
fi

echo ""
echo "[✓] User audit complete."
