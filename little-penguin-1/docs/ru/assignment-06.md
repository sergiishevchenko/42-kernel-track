# Assignment 06 — linux-next

## Цель

Собрать и загрузиться с актуальным деревом **linux-next** (ежедневный интеграционный снимок для следующего merge window).

## Требования сабджекта

- Скачать latest linux-next.
- Собрать и загрузиться.
- Сдать boot log.

Подсказка: `Documentation/development-process/` в исходниках ядра.

## Что сдавать

- `kern.log`

## Как сделано в репо

```bash
scripts/build-kernel.sh linux-next
# reboot
assignment-06/collect.sh
```

Каталог linux-next не удалять — сабджект говорит, что дерево ещё понадобится.

## На защите

```bash
uname -r
# версия должна отражать next-сборку
```

## Скрипты

- [`scripts/build-kernel.sh linux-next`](SCRIPTS.md#build-kernelsh) — клон/сборка linux-next + GRUB.
- [`assignment-06/collect.sh`](SCRIPTS.md#assignment-00collectsh--assignment-02collectsh--assignment-06collectsh) — после reboot пишет `kern.log`.
