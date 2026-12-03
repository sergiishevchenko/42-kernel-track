# Assignment 01 — Hello World module

## Goal

Write a minimal loadable kernel module (LKM).

## Subject requirements

Expected behaviour:

```text
sudo insmod main.ko
dmesg | tail -1
# Hello world!

sudo rmmod main.ko
dmesg | tail -1
# Cleaning up module.
```

The module must compile on any system (API compatibility across kernel versions).

## Turn in

- `main.c`
- `Makefile`

## In this repo

```c
pr_info("Hello world!\n");       // init
pr_info("Cleaning up module.\n"); // exit
```

Build and test on ft_linux:

```bash
scripts/build-all-modules.sh
scripts/test-module.sh assignment-01
```

## At evaluation

```bash
cd assignment-01
make
sudo insmod main.ko
dmesg | tail -1
sudo rmmod main
dmesg | tail -1
```

## Scripts

- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — builds this and the other modules.
- [`scripts/test-module.sh assignment-01`](SCRIPTS.md#test-modulesh) — `insmod` / `rmmod` + last `dmesg` lines.
