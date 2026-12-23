# Assignment 02 — `EXTRAVERSION` `-thor_kernel`

## Цель

Изменить переменную `EXTRAVERSION` в корневом `Makefile` дерева ядра из Assignment 00 так, чтобы в строке версии (`uname -r`) присутствовал суффикс `-thor_kernel`, пересобрать ядро, загрузиться в него и оформить патч по правилам Linux kernel.

## Теория

### Как формируется версия ядра (`UTS_RELEASE`)
В начале корневого `Makefile` ядра заданы 4 переменные:
```makefile
VERSION = 6
PATCHLEVEL = 16
SUBLEVEL = 0
EXTRAVERSION = -thor_kernel
```
Итоговая строка `KERNELRELEASE` (которую возвращает `uname -r`) складывается из:
```text
$(VERSION).$(PATCHLEVEL).$(SUBLEVEL)$(EXTRAVERSION)$(LOCALVERSION)
```
Например: `6.16.0-thor_kernel-00001-g...`.

### Оформление патча в стиле Linux (`SubmittingPatches`)
В разработке ядра Linux патчи оформляются в формате **unified diff** (`git format-patch` или `git diff`) с:
- понятным заголовком и описанием изменения;
- строкой `Signed-off-by: Name <email>` (Developer Certificate of Origin — подтверждение авторства и права на передачу кода под лицензией проекта);
- чистым минимальным diff без лишних правок пробелов.

```diff
-EXTRAVERSION =
+EXTRAVERSION = -thor_kernel
```

## Что сдаётся

- `kern.log` — лог загрузки нового ядра
- `Makefile.patch` — патч к оригинальному `Makefile`

## Порядок выполнения на `ft_linux`

```bash
scripts/build-kernel.sh thor
reboot
```

После загрузки в ядро с `-thor_kernel`:

```bash
assignment-02/collect.sh
```

## Проверка

```bash
uname -r
# ...-thor_kernel...
cat assignment-02/Makefile.patch
```
