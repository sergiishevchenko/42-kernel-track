# Little Penguin

Linux kernel development project (42), based on the
[Eudyptula Challenge](http://eudyptula-challenge.org/). Login: `sshevche`.

Subject rule: *all work must be done on your custom Linux distribution*. Builds,
proofs and peer-evaluation run on **ft_linux** — nowhere else.

## What you build

Ten assignments: three custom kernels, five loadable modules, two coding-style
fixes.

| # | Topic | Turn in |
|---|--------|---------|
| 00 | Boot Linus’s tree (`CONFIG_LOCALVERSION_AUTO=y`) | `kern.log`, `.config` |
| 01 | Hello World LKM | `main.c`, `Makefile` |
| 02 | `EXTRAVERSION=-thor_kernel` + patch | `kern.log`, `Makefile.patch` |
| 03 | Fix CodingStyle sample | `fixed.c` |
| 04 | Autoload module on USB keyboard (udev + `MODULE_DEVICE_TABLE`) | code, `99-keyboard.rules`, `proof.log` |
| 05 | Misc device `/dev/fortytwo` (read/write login) | code, `proof.log` |
| 06 | Boot **linux-next** | `kern.log` |
| 07 | Debugfs `fortytwo/{id,jiffies,foo}` | code, `proof.log` |
| 08 | Style + fix `/dev/reverse` (read reverses buffer) | `fixed.c` |
| 09 | `/proc/mymounts` mount list | `main.c`, `Makefile` |

## Workflow on ft_linux

```text
install-git / check-env
  → build-kernel.sh (torvalds | thor | linux-next) → reboot → collect.sh
  → build modules → test-module.sh / proof.sh
  → verify-submission.sh
```

Everything above runs as **root** on the booted ft_linux system, from this
project directory.

## Scripts

| Script | Role |
|--------|------|
| `scripts/fetch-bootstrap.sh` | Download curl/git sources + CA into `bootstrap/` (if the VM has no HTTPS git yet) |
| `scripts/install-git.sh` | Build curl + git with HTTPS from `bootstrap/` |
| `scripts/check-env.sh` | Verify build/module tools are present |
| `scripts/build-kernel.sh` | `torvalds` \| `thor` \| `linux-next` → install + GRUB entry |
| `scripts/build-all-modules.sh` | `make` in assignments 01, 04, 05, 07, 09 |
| `scripts/test-module.sh` | `insmod` / `rmmod` + last `dmesg` lines |
| `scripts/verify-submission.sh` | Check required files and basic content |
| `scripts/pack-artifacts.sh` | Tar `kern.log` / `.config` / `proof.log` / patch |
| `assignment-0{0,2,6}/collect.sh` | Save boot artifacts only if `uname -r` matches the built tree |
| `assignment-0{4,5,7}/proof.sh` | Generate `proof.log` for peer-eval |

`build-kernel.sh` starts from `/boot/config-$(uname -r)`, installs
`/boot/vmlinuz-<release>` and appends `little-penguin <release>` to
`/boot/grub/grub.cfg`. Collect scripts refuse to write if the running kernel is
not the one just built.

## Quick start

On ft_linux, as root:

```bash
# once, if git/HTTPS is missing:
scripts/fetch-bootstrap.sh
scripts/install-git.sh

useradd -m penguin                    # needed by proof 05 / 07
scripts/check-env.sh

scripts/build-kernel.sh torvalds      # reboot → assignment-00/collect.sh
scripts/build-kernel.sh thor          # reboot → assignment-02/collect.sh
scripts/build-kernel.sh linux-next    # reboot → assignment-06/collect.sh

scripts/build-all-modules.sh
scripts/test-module.sh assignment-01
assignment-04/proof.sh                # needs USB HID keyboard
assignment-05/proof.sh
assignment-07/proof.sh                # needs CONFIG_DEBUG_FS + mounted debugfs

scripts/verify-submission.sh
```

Assignment 04 needs USB in the hypervisor (e.g. QEMU + USB 3.0). Assignment 07
needs `mount -t debugfs none /sys/kernel/debug` if it is not already mounted.

## Layout

```
.
├── assignment-00/ … assignment-09/
├── scripts/                 # bootstrap, kernels, modules, verify, pack
├── bootstrap/               # git-ignored: curl/git tarballs
├── include/                 # git-ignored: local clangd stubs
└── compile_flags.txt        # git-ignored
```

## Submission

Only what is in git is evaluated. Expected artifacts per assignment:

- `00` — `kern.log`, `.config`
- `01` — `main.c`, `Makefile`
- `02` — `kern.log`, `Makefile.patch`
- `03` — `fixed.c`
- `04` — `main.c`, `Makefile`, `99-keyboard.rules`, `proof.log`
- `05` — `main.c`, `Makefile`, `proof.log`
- `06` — `kern.log`
- `07` — `main.c`, `Makefile`, `proof.log`
- `08` — `fixed.c`
- `09` — `main.c`, `Makefile`
