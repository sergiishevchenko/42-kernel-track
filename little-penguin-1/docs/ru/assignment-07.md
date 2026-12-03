# Assignment 07 — debugfs `fortytwo`

## Цель

Интерфейс user↔kernel через **debugfs** вместо misc device.

## Требования сабджекта

- Каталог `/sys/kernel/debug/fortytwo/`.
- Файлы:
  - `id` — как в assignment 05 (read/write login), права для всех.
  - `jiffies` — read-only, отдаёт текущие `jiffies`.
  - `foo` — write только root, read всем; хранит до одной страницы; нужен locking.
- При unload — полная очистка debugfs и памяти.
- `CONFIG_DEBUG_FS` в ядре; mount debugfs при необходимости.
- Каталог debugfs сделать доступным (`chown` / права).
- Proof.

## Что сдавать

- `main.c`, `Makefile`
- `proof.log`

## Как сделано в репо

```text
/sys/kernel/debug/fortytwo/id       0666
/sys/kernel/debug/fortytwo/jiffies  0444
/sys/kernel/debug/fortytwo/foo      0644  (+ mutex)
```

```bash
# если debugfs не смонтирован:
mount -t debugfs none /sys/kernel/debug/
assignment-07/proof.sh
```

## На защите

Показать три файла, login через `id`, растущие `jiffies`, запись/чтение `foo`.

## Скрипты

- [`assignment-07/proof.sh`](SCRIPTS.md#assignment-07proofsh) — mount debugfs, тесты `id`/`jiffies`/`foo`, пишет `proof.log`.
