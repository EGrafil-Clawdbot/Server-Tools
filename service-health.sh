#!/usr/bin/env bash
# service-health.sh - Check the status of common system services
set -euo pipefail

echo "=== Service Health Check ==="
echo "Timestamp: $(date)"
echo ""

SERVICES=(
  ssh
  sshd
  nginx
  apache2
  httpd
  mysql
  mariadb
  postgresql
  docker
  fail2ban
  ufw
  firewalld
  cron
  crond
  rsyslog
  systemd-resolved
)

ok=0
warn=0
fail=0

for svc in "${SERVICES[@]}"; do
  # Skip if unit doesn't exist
  if ! systemctl list-unit-files "${svc}.service" &>/dev/null; then
    continue
  fi
  if ! systemctl list-unit-files "${svc}.service" | grep -q "${svc}.service"; then
    continue
  fi

  state=$(systemctl is-active "${svc}" 2>/dev/null || echo "inactive")
  enabled=$(systemctl is-enabled "${svc}" 2>/dev/null || echo "disabled")

  case "$state" in
    active)
      printf "  ✅ %-25s %s (%s)\n" "${svc}" "$state" "$enabled"
      (( ok++ ))
      ;;
    inactive|failed)
      printf "  ❌ %-25s %s (%s)\n" "${svc}" "$state" "$enabled"
      (( fail++ ))
      ;;
    *)
      printf "  ⚠️  %-25s %s (%s)\n" "${svc}" "$state" "$enabled"
      (( warn++ ))
      ;;
  esac
done

echo ""
echo "Summary: ${ok} running, ${warn} warning, ${fail} failed/inactive"
