# Assignment 02 — EXTRAVERSION `-thor_kernel`

## Цель

Взять дерево ядра из assignment 00 и поменять `EXTRAVERSION` в корневом `Makefile`, чтобы после пересборки и reboot в `uname -r` было `-thor_kernel`.

## Требования сабджекта

- Изменить `EXTRAVERSION` так, чтобы в строке версии было `-thor_kernel`.
- Сдать патч к оригинальному `Makefile` в стиле Linux (`Documentation/SubmittingPatches`).

## Что сдавать

- `kern.log` — лог загрузки с новым ядром
- `Makefile.patch` — патч

## Как сделано в репо

Патч меняет:

```diff
-EXTRAVERSION =
+EXTRAVERSION = -thor_kernel
```

На ft_linux:

```bash
scripts/build-kernel.sh thor
# reboot
assignment-02/collect.sh
```

## На защите

```bash
uname -r
# ...-thor_kernel...
```

## Скрипты

- [`scripts/build-kernel.sh thor`](SCRIPTS.md#build-kernelsh) — EXTRAVERSION commit + пересборка.
- [`assignment-02/collect.sh`](SCRIPTS.md#assignment-00collectsh--assignment-02collectsh--assignment-06collectsh) — `Makefile.patch` + `kern.log` (проверка `-thor_kernel`).
