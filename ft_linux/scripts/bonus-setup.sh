#!/bin/bash
set -euo pipefail

REPO_URL="https://github.com/sergiishevchenko/42-kernel-track/archive/refs/heads/main.tar.gz"
WORK_DIR="/root/ft_linux-repo"
SCRIPTS_DIR="/root/ft_linux/scripts"
SOURCES="/sources"
LOG_FILE="/root/bonus-x.log"

echo "[+] Fetching latest repo..."
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR" "$SCRIPTS_DIR" "$SOURCES"
wget --no-check-certificate -O "$WORK_DIR/repo.tar.gz" "$REPO_URL"
tar -xf "$WORK_DIR/repo.tar.gz" -C "$WORK_DIR" --strip-components=1

cp -v "$WORK_DIR"/ft_linux/scripts/* "$SCRIPTS_DIR/"
cp -v "$WORK_DIR"/ft_linux/sources/download.sh \
      "$WORK_DIR"/ft_linux/sources/bonus-wget-list.txt \
      "$WORK_DIR"/ft_linux/sources/bonus-md5sums.txt "$SOURCES/"

echo "[+] Downloading bonus sources..."
bash "$SOURCES/download.sh" --bonus --insecure

echo "[+] Building Xorg + dwm + xterm (log: $LOG_FILE)..."
bash "$SCRIPTS_DIR/10-build-bonus-x.sh" 2>&1 | tee -a "$LOG_FILE"
