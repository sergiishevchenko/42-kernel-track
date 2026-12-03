# Assignment 00 — custom kernel

## Goal

Build and boot a kernel from Linus Torvalds’ Git tree (`torvalds/linux` on git.kernel.org), not from a distro package.

## Subject requirements

- Download Linus’s latest Git tree.
- Build, install, and boot it.
- Config must enable `CONFIG_LOCALVERSION_AUTO=y`.

## Turn in

- `kern.log` — kernel boot log
- `.config` — config used for the build

## In this repo

On ft_linux:

```bash
scripts/build-kernel.sh torvalds
# reboot into that kernel
assignment-00/collect.sh
```

`collect.sh` only saves the log and `.config` if `uname -r` matches the built release.

## At evaluation

```bash
uname -r
# LOCALVERSION_AUTO suffix from git should appear
zgrep -i localversion /proc/config.gz 2>/dev/null || grep LOCALVERSION_AUTO assignment-00/.config
```

## Scripts

- [`scripts/build-kernel.sh torvalds`](SCRIPTS.md#build-kernelsh) — clone Linus’s tree, build, install, add GRUB entry.
- [`assignment-00/collect.sh`](SCRIPTS.md#assignment-00collectsh--assignment-02collectsh--assignment-06collectsh) — after reboot writes `.config` and `kern.log` only if `uname -r` matches.
