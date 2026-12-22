# ft_linux

Custom Linux distribution built from scratch following
[Linux From Scratch (LFS) 12.4 SysV](https://www.linuxfromscratch.org/lfs/view/stable/).

> 42 project · Version 3.6 · login `sshevche`

This system is the base for the rest of the kernel track: later projects
(modules, drivers, syscalls, …) are built, tested and defended here.
The disk image is what you bring to peer-eval.

## Goals (subject)

- Build a Linux kernel (≥ 4.0) whose version string contains the student login
- Install the mandatory userspace packages and keep an FHS-compliant layout
- Boot with a bootloader (GRUB), init (SysVinit), and a device manager (eudev)
- Reach the Internet (IP + DNS) and be able to download source code (`wget`)
- At least three partitions: `/boot`, `/`, swap

## Stack

| Component | Choice |
|-----------|--------|
| Kernel | Linux 6.16.1 → `/boot/vmlinuz-6.16.1-sshevche` |
| Sources | `/usr/src/kernel-6.16.1` |
| Hostname | `sshevche` |
| Init | SysVinit 3.14 |
| Bootloader | GRUB 2.12 |
| Compiler / libc | GCC 15.2.0 / Glibc 2.42 |
| Shell | Bash 5.3 |
| Device manager | Eudev (udev-lfs) |
| Partitions | `sda1` ext2 `/boot` · `sda2` ext4 `/` · `sda3` swap |
| Bonus GUI | Xorg + dwm + xterm (`startx`) |

Login is hardcoded in `LOGIN` and injected by `apply-configs.sh` /
`06-build-kernel.sh` into hostname, GRUB and `CONFIG_LOCALVERSION`.

## Build pipeline

Everything is automated by numbered scripts. Typical flow on a VM:

```text
host check → download sources → partition disk → lfs user
  → cross toolchain → temporary tools → chroot
  → Ch.8–9 packages → configs → kernel → GRUB → reboot → checks
  → (optional) Xorg + dwm
```

| Script | Role |
|--------|------|
| `00-check-host.sh` | Host tools required by LFS |
| `sources/download.sh` | Fetch + verify tarballs (`--bonus` for X stack) |
| `01-prepare-disk.sh` | Wipe target disk, create 3 partitions, mount `$LFS` |
| `setup-lfs-user.sh` | Isolated `lfs` user + env |
| `02-toolchain-cross.sh` | Cross binutils/GCC/glibc (as `lfs`) |
| `03-toolchain-temp.sh` | Temporary userspace (as `lfs`) |
| `04-chroot-setup.sh` | Mounts + enter-ready chroot |
| `05-build-system.sh` | All mandatory packages (resume with `--from`) |
| `apply-configs.sh` | fstab, hostname, network, inittab, grub template, xinitrc |
| `06-build-kernel.sh` | menuconfig + build; installs `vmlinuz-<ver>-<login>` |
| `07-configure-grub.sh` | `grub-install` + final `grub.cfg` |
| `08-final-checks.sh` | Mandatory (+ optional bonus) validation on the booted system |
| `09-umount-and-reboot.sh` | Clean unmount of `$LFS` |
| `10-build-bonus-x.sh` | Minimal Xorg + dwm + xterm |

Long steps (`02`, `03`, `05`, `10`) belong in `tmux`/`screen` with VM snapshots
between phases.

## Quick start

```bash
bash scripts/00-check-host.sh
bash sources/download.sh

# as root — use a SECOND disk if the host OS lives on the same VM
sudo bash scripts/01-prepare-disk.sh /dev/sda   # or /dev/vdb in UTM
sudo bash scripts/setup-lfs-user.sh

sudo su - lfs   # no password is set; use sudo / root
bash /path/to/ft_linux/scripts/02-toolchain-cross.sh
bash /path/to/ft_linux/scripts/03-toolchain-temp.sh
exit

export LFS=/mnt/lfs
sudo bash scripts/04-chroot-setup.sh
# copy scripts/configs into $LFS/root/ft_linux, then:
chroot "$LFS" /usr/bin/env -i HOME=/root TERM="$TERM" \
  PS1='(lfs) \u:\w\$ ' PATH=/usr/bin:/usr/sbin MAKEFLAGS="-j$(nproc)" \
  /bin/bash --login

bash scripts/05-build-system.sh
bash scripts/apply-configs.sh sshevche /
bash scripts/06-build-kernel.sh sshevche
bash scripts/07-configure-grub.sh sshevche /dev/sda /dev/sda2
exit

bash scripts/09-umount-and-reboot.sh
reboot
# boot the LFS disk, then:
bash scripts/08-final-checks.sh sshevche
```

## Requirements checklist

After reboot these must hold (covered by `08-final-checks.sh`):

- `uname -r` contains `sshevche`, kernel ≥ 4.0
- Sources in `/usr/src/kernel-*`, binary `/boot/vmlinuz-*-sshevche`
- Hostname = `sshevche`
- Separate `/boot`, active swap, root mounted
- GRUB + `grub.cfg`, eudev/`udevd`, SysVinit
- Network up, ping 8.8.8.8 + DNS, `wget` or `curl`
- FHS directories present, mandatory packages installed

## Bonus (0–5 on intra)

Intra sheet **Bonus Binaries**: demo the distro; points for X Server + Window
Manager. Stack in this repo: **Xorg + dwm + xterm**.

```bash
bash sources/download.sh --bonus
bash scripts/10-build-bonus-x.sh
startx    # xterm under dwm; leave with Alt+Shift+Q
```

Kernel needs a display driver for the hypervisor (VESA / simpledrm / virtio-gpu).
Bonus is graded only if mandatory is perfect.

## Layout

```
.
├── LOGIN                       # student login
├── sources/                    # wget lists, md5, download.sh
├── configs/                    # fstab, hostname, network, inittab, xinitrc, …
└── scripts/                    # 00–10 + apply-configs / setup-lfs-user
```

## VM

| Resource | Minimum |
|----------|---------|
| Hypervisor | VirtualBox, VMware, or UTM |
| Disk for LFS | 30–40 GB (prefer a dedicated second disk) |
| RAM | 4 GB+ |
| CPU | 2+ cores |

## Submission

```bash
shasum < disk.vdi
```

Commit the checksum; keep the disk image for peer-evaluation.

## References

- [Linux From Scratch](https://www.linuxfromscratch.org/lfs/view/stable/)
- [Beyond Linux From Scratch](https://www.linuxfromscratch.org/blfs/view/stable/)
- [FHS 3.0](https://refspecs.linuxfoundation.org/FHS_3.0/fhs-3.0.html)
- [Kernel.org](https://www.kernel.org/)
