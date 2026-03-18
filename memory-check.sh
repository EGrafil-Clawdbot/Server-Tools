#!/usr/bin/env bash
# memory-check.sh - Report memory and swap usage, highlight top consumers
set -euo pipefail

echo "=== Memory Check ==="
echo "Timestamp: $(date)"
echo ""

echo "--- Overview ---"
free -h

echo ""
echo "--- /proc/meminfo highlights ---"
grep -E "^(MemTotal|MemFree|MemAvailable|Buffers|Cached|SwapTotal|SwapFree|Dirty|Shmem|Slab):" /proc/meminfo | \
  awk '{printf "  %-22s %s %s\n", $1, $2, $3}'

echo ""
echo "--- Top 10 memory consumers (RSS) ---"
ps aux --sort=-%mem | awk 'NR==1{print "  "$0} NR>1 && NR<=11{print "  "$0}'

echo ""
# Warn if available memory < 10%
mem_total=$(grep MemTotal /proc/meminfo | awk '{print $2}')
mem_avail=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
pct=$(( mem_avail * 100 / mem_total ))
echo "Available memory: ${pct}%"
if (( pct < 10 )); then
  echo "⚠️  WARNING: Less than 10% memory available!"
elif (( pct < 20 )); then
  echo "⚠️  NOTICE: Less than 20% memory available."
else
  echo "✅ Memory looks healthy."
fi

# Swap check
swap_total=$(grep SwapTotal /proc/meminfo | awk '{print $2}')
if (( swap_total > 0 )); then
  swap_free=$(grep SwapFree /proc/meminfo | awk '{print $2}')
  swap_used=$(( swap_total - swap_free ))
  swap_pct=$(( swap_used * 100 / swap_total ))
  echo "Swap used: ${swap_pct}%"
  (( swap_pct > 50 )) && echo "⚠️  More than 50% swap in use — consider adding RAM or investigating leaks."
fi

echo ""
echo "[✓] Memory check complete."
