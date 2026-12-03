# Assignment 03 — Linux coding style

## Goal

Bring the given C file in line with [Documentation/CodingStyle](https://www.kernel.org/doc/html/latest/process/coding-style.html).

## Subject requirements

- Fix style (8-wide tabs, braces, spacing, includes, `__init`/`__exit`, etc.).
- Submit the updated file.

## Turn in

- `fixed.c`

## What we fixed in this repo

The subject sample was broken in style and loop logic. In `fixed.c`:

- include order, `static`, `__init` / `__exit`
- tabs, K&R braces
- loop `for (x = 0; x < y; ++x)` instead of comparing to a pointer
- `pr_info` with `\n`
- `MODULE_LICENSE("GPL")`

## At evaluation

You can run `scripts/checkpatch.pl` from a kernel tree against `fixed.c`.

## Scripts

No project script: turn in `fixed.c`. Style can be checked with `scripts/checkpatch.pl` from a kernel tree.
