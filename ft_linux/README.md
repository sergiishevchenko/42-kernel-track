# ft_linux

Custom Linux distribution built from scratch following [Linux From Scratch (LFS) 12.4](https://www.linuxfromscratch.org/lfs/view/stable/).

> 42 project · Version 3.6

## What is this

A fully functional Linux system compiled entirely from source code — kernel, toolchain, core utilities, networking, bootloader. No package manager, no pre-built binaries. Everything is built by hand (or by the scripts in this repo).

### Key specs

| Component | Choice |
|-----------|--------|
| Kernel | Linux 6.16.1 |
| Init system | SysVinit 3.14 |
| Bootloader | GRUB 2.12 |
| Compiler | GCC 15.2.0 |
| C library | Glibc 2.42 |
| Shell | Bash 5.3 |
| Device manager | Eudev (udev-lfs) |
| Partitions | `/boot` (ext2) + `/` (ext4) + swap |
| Bonus GUI | Xorg + dwm + xterm (`startx`) |

### Mandatory packages (70+)

Acl, Attr, Autoconf, Automake, Bash, Bc, Binutils, Bison, Bzip2, Check, Coreutils, DejaGNU, Diffutils, E2fsprogs, Elfutils, Eudev, Expat, Expect, File, Findutils, Flex, Gawk, GCC, GDBM, Gettext, Glibc, GMP, Gperf, Grep, Groff, GRUB, Gzip, Iana-Etc, Inetutils, Intltool, IPRoute2, Kbd, Kmod, Less, Libcap, Libpipeline, Libtool, M4, Make, Man-DB, Man-pages, MPC, MPFR, Ncurses, OpenSSL, Patch, Perl, Pkg-config, Procps, Psmisc, Python, Readline, Sed, Shadow, Sysklogd, Sysvinit, Tar, Tcl, Texinfo, Util-linux, Vim, XML::Parser, Xz, Zlib, Zstd

## Project structure

```
.
├── docs/
│   ├── en/                     # Technical documentation + subject
│   └── ru/                     # Step-by-step guide + LFS tutorial
├── sources/
│   ├── wget-list.txt           # Mandatory package URLs
│   ├── md5sums.txt             # Mandatory checksums
│   ├── bonus-wget-list.txt     # Xorg + dwm package URLs
│   ├── bonus-md5sums.txt       # Known bonus checksums
│   └── download.sh             # Download (+ --bonus)
├── configs/
│   ├── fstab / grub.cfg        # Mount table + bootloader
│   ├── hostname / hosts        # Network identity
│   ├── ifconfig.eth0[.dhcp]    # Network interface
│   ├── xinitrc                 # startx → xterm + dwm
│   └── ...                     # locale, profile, inittab, etc.
└── scripts/
    ├── lib.sh                  # Shared helpers
    ├── setup-lfs-user.sh       # Create lfs user + env
    ├── apply-configs.sh        # Deploy configs with login
    ├── 00-check-host.sh
    ├── 01-prepare-disk.sh
    ├── 02-toolchain-cross.sh
    ├── 03-toolchain-temp.sh
    ├── 04-chroot-setup.sh
    ├── 05-build-system.sh      # LFS Ch.8–9 packages
    ├── 06-build-kernel.sh
    ├── 07-configure-grub.sh
    ├── 08-final-checks.sh
    ├── 09-umount-and-reboot.sh
    └── 10-build-bonus-x.sh     # Xorg + dwm + xterm
```

## Quick start

```bash
# 1. Check host system has all required tools
bash scripts/00-check-host.sh

# 2. Download all source packages (~1.5 GB)
bash sources/download.sh

# 3. Prepare disk (as root, inside VM)
bash scripts/01-prepare-disk.sh /dev/sda

# 4. Create lfs user
bash scripts/setup-lfs-user.sh

# 5. Build cross-toolchain (as user 'lfs')
su - lfs
bash scripts/02-toolchain-cross.sh
bash scripts/03-toolchain-temp.sh
exit

# 6. Setup and enter chroot (as root)
bash scripts/04-chroot-setup.sh
chroot "$LFS" /usr/bin/env -i HOME=/root TERM="$TERM" \
  PS1='(lfs) \u:\w\$ ' PATH=/usr/bin:/usr/sbin MAKEFLAGS="-j$(nproc)" \
  /bin/bash --login

# 7. Build all system packages inside chroot
bash scripts/05-build-system.sh

# 8. Apply configs + build kernel + GRUB
bash scripts/apply-configs.sh <student_login> /
bash scripts/06-build-kernel.sh <student_login>
bash scripts/07-configure-grub.sh <student_login>
exit

# 9. Unmount and reboot
bash scripts/09-umount-and-reboot.sh
reboot

# 10. Validate on booted system
bash scripts/08-final-checks.sh <student_login>

# 11. Bonus (5 pts): X Server + Window Manager
bash sources/download.sh --bonus
bash scripts/10-build-bonus-x.sh
startx
```

## Bonus

Intra rates **Bonus Binaries** 0–5 for a live demo of the distro and software, with points for **X Applications (Window Manager, X Server)**.

This repo targets that with **Xorg + dwm + xterm**:

```bash
bash sources/download.sh --bonus
bash scripts/10-build-bonus-x.sh
startx
```

Enable a display driver in the kernel for your hypervisor (VESA / simpledrm / virtio-gpu). Bonus is only graded if mandatory is perfect.

## Requirements

| Resource | Minimum |
|----------|---------|
| Hypervisor | VirtualBox or VMWare |
| Host OS | Any Linux (Debian minimal or LFS Live CD) |
| Disk | 30 GB |
| RAM | 4 GB |
| CPU cores | 2+ (more = faster compilation) |

## Submission

```bash
shasum < disk.vdi
```

Push the checksum to the git repo. Keep the disk image for peer-evaluation.

## Resources

- [Linux From Scratch](https://www.linuxfromscratch.org/lfs/view/stable/) — the primary guide
- [Beyond Linux From Scratch](https://www.linuxfromscratch.org/blfs/view/stable/) — Xorg / GUI packages used by the bonus script
- [Filesystem Hierarchy Standard](https://refspecs.linuxfoundation.org/FHS_3.0/fhs-3.0.html)
- [Kernel.org](https://www.kernel.org/)
