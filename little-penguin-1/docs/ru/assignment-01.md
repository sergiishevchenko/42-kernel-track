# Assignment 01 — Hello World module

## Цель

Написать простейший loadable kernel module (LKM).

## Требования сабджекта

Поведение:

```text
sudo insmod main.ko
dmesg | tail -1
# Hello world!

sudo rmmod main.ko
dmesg | tail -1
# Cleaning up module.
```

Модуль должен собираться на разных версиях ядра (совместимость API).

## Что сдавать

- `main.c`
- `Makefile`

## Как сделано в репо

```c
pr_info("Hello world!\n");      // init
pr_info("Cleaning up module.\n"); // exit
```

Сборка и проверка на ft_linux:

```bash
scripts/build-all-modules.sh
scripts/test-module.sh assignment-01
```

## На защите

```bash
cd assignment-01
make
sudo insmod main.ko
dmesg | tail -1
sudo rmmod main
dmesg | tail -1
```

## Скрипты

- [`scripts/build-all-modules.sh`](SCRIPTS.md#build-all-modulessh) — собирает этот и другие модули.
- [`scripts/test-module.sh assignment-01`](SCRIPTS.md#test-modulesh) — `insmod` / `rmmod` + вывод `dmesg`.
