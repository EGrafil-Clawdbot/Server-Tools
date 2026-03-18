#!/usr/bin/env bash
# update-packages.sh - Update all installed packages
# Supports: apt, dnf, yum, pacman
set -euo pipefail

echo "=== Package Updater ==="

if command -v apt-get &>/dev/null; then
  echo "[*] Using apt..."
  apt-get update -qq
  apt-get upgrade -y
  apt-get dist-upgrade -y
  apt-get autoremove -y
  apt-get autoclean -y

elif command -v dnf &>/dev/null; then
  echo "[*] Using dnf..."
  dnf upgrade --refresh -y
  dnf autoremove -y

elif command -v yum &>/dev/null; then
  echo "[*] Using yum..."
  yum update -y
  yum autoremove -y

elif command -v pacman &>/dev/null; then
  echo "[*] Using pacman..."
  pacman -Syu --noconfirm

else
  echo "[!] No supported package manager found (apt/dnf/yum/pacman)."
  exit 1
fi

echo "[✓] All packages updated."
