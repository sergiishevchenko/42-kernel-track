#!/bin/bash
set -euo pipefail

# Run INSIDE chroot. Usage: ./06-build-kernel.sh [student_login]
# Default login: sshevche

STUDENT_LOGIN="${1:-sshevche}"
MAKEFLAGS="-j$(nproc)"

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[$(date +%H:%M:%S)]${NC} $*"; }

KERNEL_TAR=$(ls /sources/linux-*.tar.xz 2>/dev/null | head -1)
if [ -z "$KERNEL_TAR" ]; then
    echo -e "${RED}Kernel source tarball not found in /sources/${NC}"
    exit 1
fi

KERNEL_VERSION=$(basename "$KERNEL_TAR" | sed 's/linux-//;s/.tar.xz//')
KERNEL_SRC="/usr/src/kernel-${KERNEL_VERSION}"
KERNEL_NAME="vmlinuz-${KERNEL_VERSION}-${STUDENT_LOGIN}"

log "Kernel version: $KERNEL_VERSION"
log "Student login:  $STUDENT_LOGIN"
log "Source dir:     $KERNEL_SRC"
log "Kernel name:    $KERNEL_NAME"
echo ""

rm -rf "$KERNEL_SRC" "/usr/src/linux-${KERNEL_VERSION}"
tar -xf "$KERNEL_TAR" -C /usr/src/
mv "/usr/src/linux-${KERNEL_VERSION}" "$KERNEL_SRC"
ln -sfn "kernel-${KERNEL_VERSION}" "/usr/src/linux-${KERNEL_VERSION}"
cd "$KERNEL_SRC"

make mrproper
make defconfig

log "Configuring kernel for LFS & VirtualBox..."
./scripts/config --set-str CONFIG_LOCALVERSION "-${STUDENT_LOGIN}"
./scripts/config --disable CONFIG_LOCALVERSION_AUTO
./scripts/config --enable CONFIG_DEVTMPFS
./scripts/config --enable CONFIG_DEVTMPFS_MOUNT
./scripts/config --enable CONFIG_EXT2_FS
./scripts/config --enable CONFIG_EXT4_FS
./scripts/config --enable CONFIG_ATA
./scripts/config --enable CONFIG_ATA_PIIX
./scripts/config --enable CONFIG_SATA_AHCI
./scripts/config --enable CONFIG_E1000
./scripts/config --enable CONFIG_E1000E
./scripts/config --enable CONFIG_NETDEVICES
./scripts/config --enable CONFIG_ETHERNET
./scripts/config --enable CONFIG_PACKET
./scripts/config --enable CONFIG_INET
./scripts/config --enable CONFIG_FB
./scripts/config --enable CONFIG_FB_VESA
./scripts/config --enable CONFIG_FRAMEBUFFER_CONSOLE
./scripts/config --enable CONFIG_SYSFB_SIMPLEFB
./scripts/config --enable CONFIG_DRM
./scripts/config --enable CONFIG_DRM_SIMPLEDRM
./scripts/config --enable CONFIG_DRM_FBDEV_EMULATION
./scripts/config --enable CONFIG_INPUT_EVDEV
./scripts/config --enable CONFIG_SERIO_I8042
./scripts/config --enable CONFIG_KEYBOARD_ATKBD
make olddefconfig

log "Building kernel..."
make $MAKEFLAGS

log "Installing modules..."
make modules_install

cp -v arch/x86/boot/bzImage "/boot/${KERNEL_NAME}"
cp -v System.map "/boot/System.map-${KERNEL_VERSION}-${STUDENT_LOGIN}"
cp -v .config "/boot/config-${KERNEL_VERSION}-${STUDENT_LOGIN}"

echo ""
log "Kernel build complete!"
log "  Kernel:     /boot/${KERNEL_NAME}"
log "  System.map: /boot/System.map-${KERNEL_VERSION}-${STUDENT_LOGIN}"
log "  Sources:    ${KERNEL_SRC}"
log "  uname -r:   ${KERNEL_VERSION}-${STUDENT_LOGIN}"
