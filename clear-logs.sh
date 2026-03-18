#!/usr/bin/env bash
# clear-logs.sh - Clear old system and application logs
# Usage: sudo ./clear-logs.sh [--days N]
set -euo pipefail

DAYS=${2:-30}
[[ "${1:-}" == "--days" ]] && DAYS="${2:-30}"

echo "=== Log Cleaner ==="
echo "Removing logs older than ${DAYS} days..."

# Journald vacuum
if command -v journalctl &>/dev/null; then
  echo "[*] Vacuuming systemd journal..."
  journalctl --vacuum-time="${DAYS}d"
fi

# Old rotated logs (*.gz, *.1, *.2, etc.)
echo "[*] Removing rotated log archives older than ${DAYS} days..."
find /var/log -type f \( -name "*.gz" -o -name "*.old" \) -mtime +${DAYS} -print -delete

# Truncate common large logs if they exist and are >100MB
for logfile in /var/log/syslog /var/log/messages /var/log/auth.log /var/log/kern.log; do
  if [[ -f "$logfile" ]]; then
    size=$(stat -c%s "$logfile" 2>/dev/null || echo 0)
    if (( size > 104857600 )); then
      echo "[*] Truncating large log: $logfile ($(( size / 1048576 ))MB)"
      truncate -s 0 "$logfile"
    fi
  fi
done

echo "[✓] Log cleanup complete."
