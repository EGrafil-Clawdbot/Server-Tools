#!/usr/bin/env bash
# backup-configs.sh - Back up key config files to a timestamped tar archive
# Usage: sudo ./backup-configs.sh [output-dir]
set -euo pipefail

OUTPUT_DIR="${1:-/var/backups/server-configs}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="${OUTPUT_DIR}/configs_${TIMESTAMP}.tar.gz"

mkdir -p "$OUTPUT_DIR"

echo "=== Config Backup ==="
echo "Output: $ARCHIVE"

# Paths to include (only those that exist)
PATHS=(
  /etc/nginx
  /etc/apache2
  /etc/httpd
  /etc/ssh/sshd_config
  /etc/fstab
  /etc/hosts
  /etc/hostname
  /etc/resolv.conf
  /etc/crontab
  /etc/cron.d
  /etc/cron.daily
  /etc/cron.weekly
  /etc/cron.monthly
  /etc/sudoers
  /etc/sudoers.d
  /etc/fail2ban
  /etc/ufw
  /etc/firewalld
  /etc/docker
  /etc/mysql
  /etc/postgresql
  /etc/environment
  /etc/profile.d
)

existing=()
for p in "${PATHS[@]}"; do
  [[ -e "$p" ]] && existing+=("$p")
done

echo "[*] Archiving ${#existing[@]} config paths..."
tar -czf "$ARCHIVE" "${existing[@]}" 2>/dev/null || true

size=$(du -sh "$ARCHIVE" | cut -f1)
echo "[✓] Backup saved: $ARCHIVE ($size)"

# Keep only last 10 backups
echo "[*] Pruning old backups (keeping last 10)..."
ls -t "${OUTPUT_DIR}"/configs_*.tar.gz 2>/dev/null | tail -n +11 | xargs -r rm -v

echo "[✓] Done."
