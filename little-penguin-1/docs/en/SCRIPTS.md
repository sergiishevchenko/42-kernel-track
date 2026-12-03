# Little Penguin scripts

Paths are relative to the project root. Most scripts on **ft_linux** must run as **root**.

## Overview

```text
Mac                         ft_linux
───                         ────────
fetch-bootstrap.sh  ──▶     install-git.sh
                            check-env.sh
                            build-kernel.sh  → reboot → collect.sh
                            build-all-modules.sh / test-module.sh / proof.sh
                            verify-submission.sh
pack-artifacts.sh   ◀──     (kern.log, .config, proof.log, …)
```

---

## `scripts/` — infrastructure

### `fetch-bootstrap.sh`

**Where:** Mac (or any host with `curl`).

**What:** downloads curl, git sources and `cacert.pem` into `bootstrap/`. Bare ft_linux often has no git/HTTPS; those archives are installed later with `install-git.sh`.

```bash
scripts/fetch-bootstrap.sh
```

### `install-git.sh`

**Where:** ft_linux, root.

**What:** builds curl + git from `bootstrap/`, installs the CA bundle, sets `http.sslCAInfo`. After that you can clone kernel trees from git.kernel.org.

```bash
scripts/install-git.sh
```

### `check-env.sh`

**Where:** ft_linux.

**What:** checks tools for kernel builds (`gcc`, `make`, `bison`, …), modules (`insmod`, `depmod`, …), git, udev. Prints `OK` / `MISSING`. Diagnostics only — does not fix the system.

```bash
scripts/check-env.sh
```

### `build-kernel.sh`

**Where:** ft_linux, root.

**What:** clones/updates a kernel tree under `/usr/src/little-penguin/`, starts from `/boot/config-$(uname -r)`, configures, builds, installs `vmlinuz` + modules, appends a GRUB entry to `/boot/grub/grub.cfg`.

| Argument | Tree | Assignment |
|----------|------|------------|
| `torvalds` | torvalds/linux | 00 |
| `thor` | same + commit `EXTRAVERSION=-thor_kernel` | 02 |
| `linux-next` | next/linux-next | 06 |

```bash
scripts/build-kernel.sh torvalds
scripts/build-kernel.sh thor
scripts/build-kernel.sh linux-next
```

After the build: **reboot** into the new GRUB entry, then run the matching `collect.sh`.

### `build-all-modules.sh`

**Where:** ft_linux (booted kernel with headers).

**What:** `make clean && make` in `assignment-01`, `04`, `05`, `07`, `09`.

```bash
scripts/build-all-modules.sh
```

### `test-module.sh`

**Where:** ft_linux, root.

**What:** rebuilds the module in the given directory, `insmod` → prints last `dmesg` line → `rmmod` → `dmesg` again. Default module name: `main`.

```bash
scripts/test-module.sh assignment-01
scripts/test-module.sh assignment-01 main
```

### `verify-submission.sh`

**Where:** Mac or ft_linux.

**What:** checks that submission files exist (`kern.log`, `.config`, `proof.log`, sources) and runs basic content checks. Prints `OK` / `MISSING` / `FAIL`.

```bash
scripts/verify-submission.sh
```

### `pack-artifacts.sh`

**Where:** ft_linux (after collect/proof).

**What:** packs artifacts (`kern.log`, `.config`, `proof.log`, `Makefile.patch`) into a tar.gz to copy back to the Mac.

```bash
scripts/pack-artifacts.sh                  # → /tmp/little-penguin-artifacts.tar.gz
scripts/pack-artifacts.sh /tmp/out.tar.gz
```

---

## Per-assignment scripts

### `assignment-00/collect.sh` · `assignment-02/collect.sh` · `assignment-06/collect.sh`

**When:** already booted into the kernel built by `build-kernel.sh`.

**What:**

1. Computes expected `kernelrelease` from the source tree.
2. Compares with `uname -r` — if they differ, **refuses** to write files (avoids submitting the wrong boot log).
3. Writes artifacts:
   - **00:** `.config` + `kern.log` (also checks `CONFIG_LOCALVERSION_AUTO=y`)
   - **02:** `Makefile.patch` (`git format-patch`) + `kern.log` (runs checkpatch)
   - **06:** `kern.log` (expects `*-next-*` in the version)

```bash
assignment-00/collect.sh
assignment-02/collect.sh
assignment-06/collect.sh
# optional tree path:
assignment-00/collect.sh /usr/src/little-penguin/linux
```

### `assignment-04/proof.sh`

**When:** a USB / HID keyboard is visible (UTM QEMU + USB).

**What:** builds and installs the module + udev rule, clears `dmesg`, exercises USB keyboard hotplug, writes `proof.log` (`modinfo` aliases, rules, `lsmod`, module messages).

```bash
assignment-04/proof.sh
```

### `assignment-05/proof.sh`

**When:** user `penguin` exists (`useradd -m penguin`).

**What:** `insmod`, tests `/dev/fortytwo` as `penguin` (read login, good/bad write), writes `proof.log`.

```bash
useradd -m penguin   # once
assignment-05/proof.sh
```

### `assignment-07/proof.sh`

**When:** `CONFIG_DEBUG_FS`, user `penguin`.

**What:** mounts debugfs if needed, `insmod`, tests `id` / `jiffies` / `foo` as root and as `penguin`, writes `proof.log`.

```bash
assignment-07/proof.sh
```

---

## Typical order

```bash
# Mac
scripts/fetch-bootstrap.sh

# ft_linux
scripts/install-git.sh
scripts/check-env.sh
scripts/build-kernel.sh torvalds && reboot   # → assignment-00/collect.sh
scripts/build-kernel.sh thor && reboot       # → assignment-02/collect.sh
scripts/build-kernel.sh linux-next && reboot # → assignment-06/collect.sh
scripts/build-all-modules.sh
scripts/test-module.sh assignment-01
assignment-04/proof.sh
assignment-05/proof.sh
assignment-07/proof.sh
scripts/verify-submission.sh
scripts/pack-artifacts.sh
```
