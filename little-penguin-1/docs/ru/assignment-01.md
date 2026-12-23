# Assignment 01 — Hello World kernel module

## Цель

Написать простейший загружаемый модуль ядра Linux (LKM — *Loadable Kernel Module*), который при загрузке выводит в лог ядра `Hello world!`, а при выгрузке — `Cleaning up module.`.

## Теория

### Что такое LKM (Loadable Kernel Module)
Linux — монолитное ядро с поддержкой динамически загружаемых модулей (`*.ko`). Модуль исполняется в **kernel space (ring 0)**, имеет прямой доступ к структурам ядра и не использует `libc` (вместо `printf` применяется `printk` / `pr_info`).

### Жизненный цикл модуля
- **`module_init(fn)`** — регистрирует точку входа, вызываемую ядром при `insmod` / `modprobe`. Возвращает `0` при успехе или отрицательный код ошибки (`-ENOMEM`, `-EINVAL`, ...).
- **`module_exit(fn)`** — регистрирует функцию очистки, вызываемую при `rmmod`.
- **`__init` / `__exit`** — секции ELF: код `__init` освобождается из памяти после инициализации, а `__exit` не включается, если модуль вкомпилирован в ядро статически.
- **`MODULE_LICENSE("GPL")`** — обязательный макрос; без GPL-совместимой лицензии ядро помечает себя как *tainted* и закрывает доступ к символам `EXPORT_SYMBOL_GPL`.

### Логирование в ядре
`pr_info("Hello world!\n")` — обёртка над `printk(KERN_INFO ...)`. Завершающий `\n` важен: без него строка может не сброситься из буфера `dmesg` сразу.

### Как работает Kbuild (`Makefile`)
Внешний модуль собирается системой сборки самого ядра (**Kbuild**):
```makefile
obj-m += main.o

all:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules

clean:
	make -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean
```
`-C` переходит в дерево заголовков/исходников текущего ядра, а `M=$(PWD)` указывает, где лежат исходники внешнего модуля.

## Что сдаётся

- `main.c`
- `Makefile`

## Сборка и проверка

```bash
cd assignment-01
make
sudo insmod main.ko
dmesg | tail -n 1
# Hello world!

sudo rmmod main
dmesg | tail -n 1
# Cleaning up module.
```
