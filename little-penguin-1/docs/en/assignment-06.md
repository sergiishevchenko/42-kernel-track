# Assignment 06 — linux-next

## Goal

Build and boot the current **linux-next** tree (daily integration snapshot for the next merge window).

## Requirements

- Download the latest linux-next.
- Build and boot it.
- Submit the boot log.

Hint: `Documentation/development-process/` in the kernel sources.

## Turn in

- `kern.log`

## In this repo

```bash
scripts/build-kernel.sh linux-next
# reboot
assignment-06/collect.sh
```

Keep the linux-next directory for further kernel development.

## At evaluation

```bash
uname -r
# version should reflect a next build
```

