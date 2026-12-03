# Assignment 02 — EXTRAVERSION `-thor_kernel`

## Goal

Take the kernel tree from assignment 00 and change `EXTRAVERSION` in the top-level `Makefile` so that after rebuild and reboot, `uname -r` contains `-thor_kernel`.

## Subject requirements

- Set `EXTRAVERSION` so the running version string includes `-thor_kernel`.
- Submit a patch against the original `Makefile` following Linux patch rules (`Documentation/SubmittingPatches`).

## Turn in

- `kern.log` — boot log of the new kernel
- `Makefile.patch` — the patch

## In this repo

The patch does:

```diff
-EXTRAVERSION =
+EXTRAVERSION = -thor_kernel
```

On ft_linux:

```bash
scripts/build-kernel.sh thor
# reboot
assignment-02/collect.sh
```

## At evaluation

```bash
uname -r
# ...-thor_kernel...
```

## Scripts

- [`scripts/build-kernel.sh thor`](SCRIPTS.md#build-kernelsh) — EXTRAVERSION commit + rebuild.
- [`assignment-02/collect.sh`](SCRIPTS.md#assignment-00collectsh--assignment-02collectsh--assignment-06collectsh) — `Makefile.patch` + `kern.log` (checks `-thor_kernel`).
