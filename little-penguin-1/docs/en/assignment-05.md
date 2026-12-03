# Assignment 05 — misc device `/dev/fortytwo`

## Goal

Turn the hello module into a misc character device.

## Subject requirements

- Misc device with a **dynamic** minor.
- Node: `/dev/fortytwo`.
- **read** → returns your student login.
- **write** → success only if data equals the login; otherwise `-EINVAL` (“invalid value”).
- Register on load, unregister on unload.
- Proof.

## Turn in

- `main.c`, `Makefile`
- `proof.log`

## In this repo

Login: `sshevche`.

```text
read  → "sshevche"
write "sshevche" → OK (length and content)
write anything else → -EINVAL
```

Check:

```bash
assignment-05/proof.sh
# or manually:
echo -n sshevche | sudo tee /dev/fortytwo
cat /dev/fortytwo
```

## At evaluation

Show `/dev/fortytwo`, a successful write of the login, and an error on wrong data.

## Scripts

- [`assignment-05/proof.sh`](SCRIPTS.md#assignment-05proofsh) — tests `/dev/fortytwo` as user `penguin`, writes `proof.log`.
