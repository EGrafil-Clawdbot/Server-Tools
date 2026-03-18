#!/usr/bin/env bash
# disk-cleanup.sh - Free up disk space: temp files, old kernels, package cache
set -euo pipefail

echo "=== Disk Cleanup ==="
before=$(df -h / | awk 'NR==2{print $3}')
echo "Disk used before: $before"

# /tmp files older than 7 days
echo "[*] Clearing /tmp (>7 days)..."
find /tmp -mindepth 1 -mtime +7 -print -delete 2>/dev/null || true

# /var/tmp files older than 30 days
echo "[*] Clearing /var/tmp (>30 days)..."
find /var/tmp -mindepth 1 -mtime +30 -print -delete 2>/dev/null || true

# Package manager caches
if command -v apt-get &>/dev/null; then
  echo "[*] Cleaning apt cache..."
  apt-get autoremove -y
  apt-get clean
fi

if command -v dnf &>/dev/null; then
  echo "[*] Cleaning dnf cache..."
  dnf clean all
fi

if command -v yum &>/dev/null; then
  echo "[*] Cleaning yum cache..."
  yum clean all
fi

# Thumbnail caches per user
echo "[*] Clearing user thumbnail caches..."
find /home -type d -name ".thumbnails" -exec rm -rf {} + 2>/dev/null || true
find /home -type d -name "thumbnails" -path "*/.cache/*" -exec rm -rf {} + 2>/dev/null || true

# Core dumps
echo "[*] Removing core dumps..."
find / -xdev -name "core" -type f -print -delete 2>/dev/null || true

after=$(df -h / | awk 'NR==2{print $3}')
echo "Disk used after: $after"
echo "[✓] Disk cleanup complete."
