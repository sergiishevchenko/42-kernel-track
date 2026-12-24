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

if [ ! -d /usr/share/fonts/TTF ] || [ -z "$(ls -A /usr/share/fonts/TTF 2>/dev/null)" ]; then
    echo "[+] Installing DejaVu TTF fonts for dwm/xterm..."
    mkdir -p /usr/share/fonts/TTF
    wget --no-check-certificate -O "$SOURCES/dejavu-fonts-ttf-2.37.tar.bz2" \
        "https://github.com/dejavu-fonts/dejavu-fonts/releases/download/version_2_37/dejavu-fonts-ttf-2.37.tar.bz2"
    tar -xf "$SOURCES/dejavu-fonts-ttf-2.37.tar.bz2" -C "$SOURCES"
    cp -v "$SOURCES"/dejavu-fonts-ttf-2.37/ttf/*.ttf /usr/share/fonts/TTF/
    rm -rf "$SOURCES/dejavu-fonts-ttf-2.37"
    fc-cache -fv
fi

echo "[+] Done! Run: cd /root && startx"
