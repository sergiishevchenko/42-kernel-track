# Assignment 00 — своё ядро

## Цель

Собрать и загрузиться с ядром из Git-дерева Линуса Торвальдса (`torvalds/linux` на git.kernel.org), не из готового пакета дистрибутива.

## Требования сабджекта

- Скачать latest Git tree Линуса.
- Собрать, установить, загрузиться.
- В конфиге обязательно: `CONFIG_LOCALVERSION_AUTO=y`.

## Что сдавать

- `kern.log` — лог загрузки ядра
- `.config` — конфиг, с которым собрали

## Как сделано в репо

На ft_linux:

```bash
scripts/build-kernel.sh torvalds
# reboot в это ядро
assignment-00/collect.sh
```

`collect.sh` сохраняет лог и `.config` только если `uname -r` совпадает с собранным релизом.

## На защите

```bash
uname -r
# в версии должен быть LOCALVERSION_AUTO-суффикс из git
zgrep -i localversion /proc/config.gz 2>/dev/null || grep LOCALVERSION_AUTO assignment-00/.config
```

## Скрипты

- [`scripts/build-kernel.sh torvalds`](SCRIPTS.md#build-kernelsh) — клонирует дерево Линуса, собирает, ставит, добавляет GRUB.
- [`assignment-00/collect.sh`](SCRIPTS.md#assignment-00collectsh--assignment-02collectsh--assignment-06collectsh) — после reboot пишет `.config` и `kern.log`, только если `uname -r` совпал.
