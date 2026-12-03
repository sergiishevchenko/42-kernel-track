# Assignment 07 — debugfs `fortytwo`

## Goal

User↔kernel interface via **debugfs** instead of a misc device.

## Subject requirements

- Directory `/sys/kernel/debug/fortytwo/`.
- Files:
  - `id` — same as assignment 05 (read/write login), readable/writable by everyone.
  - `jiffies` — read-only; returns the current kernel `jiffies` value.
  - `foo` — writable by root only, readable by all; stores up to one page; needs locking.
- On unload — clean up all debugfs entries and free memory.
- Kernel needs `CONFIG_DEBUG_FS`; mount debugfs if needed.
- Make the debug directory accessible (`chown` / permissions).
- Proof.

## Turn in

- `main.c`, `Makefile`
- `proof.log`

## In this repo

```text
/sys/kernel/debug/fortytwo/id       0666
/sys/kernel/debug/fortytwo/jiffies  0444
/sys/kernel/debug/fortytwo/foo      0644  (+ mutex)
```

```bash
# if debugfs is not mounted:
mount -t debugfs none /sys/kernel/debug/
assignment-07/proof.sh
```

## At evaluation

Show the three files, login via `id`, increasing `jiffies`, and read/write on `foo`.

## Scripts

- [`assignment-07/proof.sh`](SCRIPTS.md#assignment-07proofsh) — mount debugfs, test `id`/`jiffies`/`foo`, writes `proof.log`.
