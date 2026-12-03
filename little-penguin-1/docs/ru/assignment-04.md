# Assignment 04 — автозагрузка на USB-клавиатуру

## Цель

Модуль из assignment 01 должен сам загружаться при подключении любой USB-клавиатуры через hotplug (udev / kmod).

## Требования сабджекта

- Обновлённый код модуля.
- Rules-файл для вашей системы.
- Proof, что модуль реально грузится на hotplug.

Подсказка в сабджекте: LDD3, глава 14.

## Что сдавать

- `main.c`, `Makefile`
- `99-keyboard.rules`
- `proof.log` (через `proof.sh`)

## Как сделано в репо

В модуле — USB ID table для HID boot keyboard:

```c
USB_INTERFACE_INFO(USB_INTERFACE_CLASS_HID,
                   USB_INTERFACE_SUBCLASS_BOOT,
                   USB_INTERFACE_PROTOCOL_KEYBOARD)
MODULE_DEVICE_TABLE(usb, main_id_table);
```

В udev:

```text
ACTION=="add", SUBSYSTEM=="usb", ... ATTR{bInterfaceProtocol}=="01",
RUN+="/sbin/modprobe main"
```

На ft_linux (нужен USB в UTM / QEMU):

```bash
assignment-04/proof.sh
```

## На защите

Подключить USB-клавиатуру (или эмуляцию) и показать в `dmesg` / `lsmod`, что `main` загрузился без ручного `insmod`.

## Скрипты

- [`assignment-04/proof.sh`](SCRIPTS.md#assignment-04proofsh) — установка модуля + udev, hotplug USB-клавиатуры, пишет `proof.log`.
- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — только сборка без proof.
