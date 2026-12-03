# Assignment 08 — style + fix reverse device

## Goal

Fix the given broken module: coding style **and** behaviour.

## Subject requirements

- Match Linux coding style.
- Fix the logic (the sample is full of bugs).
- Submit `fixed.c`.

The subject deliberately does not explain what the code should do — that is part of the task.

## Turn in

- `fixed.c`

## What the module does (after the fix)

Misc device `/dev/reverse`:

- **write** — stores data (up to `PAGE_SIZE`);
- **read** — returns it **reversed**.

## What was broken in the original

- No proper GPL license, broken style.
- `misc_register` returned `1` instead of 0 / error code.
- No `misc_deregister` in exit.
- Global `tmp`, oversized malloc, unsafe reverse via `strlen`.
- Write overflowed / wrong length handling.

## At evaluation

```bash
# build as a module (reuse a Makefile from a neighbouring assignment)
echo -n hello | sudo tee /dev/reverse
cat /dev/reverse
# olleh
```

## Scripts

No project script: turn in `fixed.c`. For a manual check, build it as a module using a Makefile from a neighbouring assignment.
