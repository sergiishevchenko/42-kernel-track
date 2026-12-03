# Assignment 09 — `/proc/mymounts`

## Цель

Модуль, который выводит точки монтирования и связанные имена через `/proc/mymounts`.

## Требования сабджекта

Пример:

```text
$> cat /proc/mymounts
root /
sys /sys
proc /proc
run /run
dev /dev
```

Сдать исходник модуля и `Makefile`.

Подсказки: mount points, directory listing, linked list traversal в ядре.

## Что сдавать

- `main.c`
- `Makefile`

## Как сделано в репо

- `proc_create_single("mymounts", ...)`
- Обход дерева `struct mount` от `current->fs` root
- Формат: `root <path>` для корня, иначе `<mountpoint_name> <path>`

Нужен доступ к внутреннему `fs/mount.h` (в репо — через include stubs / ядро на ft_linux).

## На защите

```bash
sudo insmod main.ko
cat /proc/mymounts
# сравнить с mount / findmnt
sudo rmmod main
```

## Скрипты

- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — собирает и этот модуль.
- [`scripts/test-module.sh assignment-09`](SCRIPTS.md#test-modulesh) — load/unload; `/proc/mymounts` смотри вручную через `cat`.
