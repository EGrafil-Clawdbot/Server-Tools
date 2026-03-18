#!/usr/bin/env bash
# cron-audit.sh - List all cron jobs across all users and system cron directories
set -euo pipefail

echo "=== Cron Audit ==="
echo "Timestamp: $(date)"
echo ""

echo "--- /etc/crontab ---"
if [[ -f /etc/crontab ]]; then
  grep -v "^#\|^$" /etc/crontab | awk '{print "  "$0}'
else
  echo "  (not found)"
fi

echo ""
echo "--- /etc/cron.d/ ---"
if [[ -d /etc/cron.d ]]; then
  for f in /etc/cron.d/*; do
    [[ -f "$f" ]] || continue
    echo "  [$(basename "$f")]"
    grep -v "^#\|^$" "$f" | awk '{print "    "$0}'
  done
else
  echo "  (not found)"
fi

for dir in /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly; do
  echo ""
  echo "--- $dir ---"
  if [[ -d "$dir" ]]; then
    ls "$dir" | awk '{print "  "$0}'
  else
    echo "  (not found)"
  fi
done

echo ""
echo "--- Per-user crontabs ---"
for user in $(cut -d: -f1 /etc/passwd); do
  crontab_content=$(crontab -u "$user" -l 2>/dev/null | grep -v "^#\|^$" || true)
  if [[ -n "$crontab_content" ]]; then
    echo "  [${user}]"
    echo "$crontab_content" | awk '{print "    "$0}'
  fi
done

echo ""
echo "--- Systemd timers ---"
if command -v systemctl &>/dev/null; then
  systemctl list-timers --all --no-pager 2>/dev/null | awk '{print "  "$0}'
fi

echo ""
echo "[✓] Cron audit complete."
