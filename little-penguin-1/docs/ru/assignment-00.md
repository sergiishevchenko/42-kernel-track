# Assignment 00 — сборка ядра из дерева Линуса Торвальдса

## Цель

Клонировать официальное Git-дерево ядра Linux (`torvalds/linux`), сконфигурировать его с включённой опцией `CONFIG_LOCALVERSION_AUTO=y`, собрать, установить и загрузиться в новое ядро.

## Теория

### Что такое `torvalds/linux`
Репозиторий `git://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git` — это **mainline**-ветка ядра Linux, куда Линус Торвальдс принимает изменения во время merge window и выпускает release candidates (`-rc1`, `-rc2`, ...) и финальные релизы.

### Зачем нужна опция `CONFIG_LOCALVERSION_AUTO=y`
Скрипт `scripts/setlocalversion` во время сборки проверяет состояние Git-репозитория:
- если `HEAD` не совпадает с точным тегом релиза, к строке версии добавляется количество коммитов и короткий SHA-хеш (например, `6.16.0-rc2-00142-g3a4b5c6d7e8f`);
- если в рабочем дереве есть незакоммиченные изменения, добавляется суффикс `-dirty`.

Это позволяет однозначно определить, из какого именно коммита было собрано запущенное ядро.

### Основные этапы сборки ядра
1. **Конфигурация (`.config`)** — выбор встроенных компонентов (`=y`) и загружаемых модулей (`=m`). За основу удобно взять рабочий конфиг текущего ядра (`/boot/config-$(uname -r)`) и обновить его через `make olddefconfig`.
2. **Компиляция (`make -j$(nproc)`)** — собирает сжатый образ `arch/x86/boot/bzImage` и модули `*.ko`.
3. **Установка модулей (`make modules_install`)** — копирует модули в `/lib/modules/<kernelrelease>/` и обновляет зависимости (`depmod`).
4. **Установка ядра** — копирование `bzImage` → `/boot/vmlinuz-<kernelrelease>`, `System.map` и `.config`, затем добавление пункта в `/boot/grub/grub.cfg`.

## Что сдаётся

- `kern.log` — лог загрузки нового ядра (`dmesg`)
- `.config` — итоговый файл конфигурации, с которым ядро собрано

## Порядок выполнения на `ft_linux`

```bash
scripts/build-kernel.sh torvalds
reboot
```

После выбора нового ядра в GRUB и загрузки:

```bash
assignment-00/collect.sh
```

`collect.sh` проверяет, что `uname -r` совпадает с собранным релизом, после чего сохраняет `kern.log` и `.config`.

## Проверка

```bash
uname -r
grep CONFIG_LOCALVERSION_AUTO assignment-00/.config
head -n 20 assignment-00/kern.log
```
