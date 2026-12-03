# Assignment 09 — `/proc/mymounts`

## Goal

A module that lists mount points and their associated names via `/proc/mymounts`.

## Subject requirements

Example:

```text
$> cat /proc/mymounts
root /
sys /sys
proc /proc
run /run
dev /dev
```

Submit the module source and a `Makefile`.

Hints: mount points, directory listing, linked-list traversal in the kernel.

## Turn in

- `main.c`
- `Makefile`

## In this repo

- `proc_create_single("mymounts", ...)`
- Walk the `struct mount` tree from `current->fs` root
- Format: `root <path>` for the root, otherwise `<mountpoint_name> <path>`

Needs access to internal `fs/mount.h` (in this repo via include stubs / the kernel on ft_linux).

## At evaluation

```bash
sudo insmod main.ko
cat /proc/mymounts
# compare with mount / findmnt
sudo rmmod main
```

## Scripts

- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — builds this module too.
- [`scripts/test-module.sh assignment-09`](SCRIPTS.md#test-modulesh) — load/unload; inspect `/proc/mymounts` with `cat`.
