# Assignment 04 — autoload on USB keyboard

## Goal

The module from assignment 01 must load automatically when any USB keyboard is plugged in, via hotplug (udev / kmod).

## Subject requirements

- Updated module code.
- A rules file for your system.
- Proof that the module loads on hotplug.

Hint in the subject: LDD3, chapter 14.

## Turn in

- `main.c`, `Makefile`
- `99-keyboard.rules`
- `proof.log` (from `proof.sh`)

## In this repo

The module exports a USB ID table for HID boot keyboards:

```c
USB_INTERFACE_INFO(USB_INTERFACE_CLASS_HID,
                   USB_INTERFACE_SUBCLASS_BOOT,
                   USB_INTERFACE_PROTOCOL_KEYBOARD)
MODULE_DEVICE_TABLE(usb, main_id_table);
```

udev rule:

```text
ACTION=="add", SUBSYSTEM=="usb", ... ATTR{bInterfaceProtocol}=="01",
RUN+="/sbin/modprobe main"
```

On ft_linux (USB support required in UTM / QEMU):

```bash
assignment-04/proof.sh
```

## At evaluation

Plug in a USB keyboard (or emulated one) and show in `dmesg` / `lsmod` that `main` loaded without a manual `insmod`.

## Scripts

- [`assignment-04/proof.sh`](SCRIPTS.md#assignment-04proofsh) — install module + udev, USB keyboard hotplug, writes `proof.log`.
- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — build only, no proof.
