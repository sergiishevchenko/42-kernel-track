# Скрипты little-penguin

Все пути от корня проекта. Большинство скриптов на **ft_linux** нужно запускать от **root**.

## Общая схема

```text
Mac                         ft_linux
───                         ────────
fetch-bootstrap.sh  ──▶     install-git.sh
                            check-env.sh
                            build-kernel.sh  → reboot → collect.sh
                            build-all-modules.sh / test-module.sh / proof.sh
                            verify-submission.sh
pack-artifacts.sh   ◀──     (kern.log, .config, proof.log, …)
```

---

## `scripts/` — инфраструктура

### `fetch-bootstrap.sh`

**Где:** Mac (или любая машина с `curl`).

**Что делает:** качает в `bootstrap/` исходники curl, git и `cacert.pem`. На чистом ft_linux часто нет git/HTTPS — эти архивы потом ставятся через `install-git.sh`.

```bash
scripts/fetch-bootstrap.sh
```

### `install-git.sh`

**Где:** ft_linux, root.

**Что делает:** из `bootstrap/` собирает curl + git, ставит CA bundle, настраивает `http.sslCAInfo`. После этого можно клонировать деревья ядра с git.kernel.org.

```bash
scripts/install-git.sh
```

### `check-env.sh`

**Где:** ft_linux.

**Что делает:** проверяет наличие инструментов для сборки ядра (`gcc`, `make`, `bison`, …), модулей (`insmod`, `depmod`, …), git, udev. Печатает `OK` / `MISSING`. Не чинит окружение — только диагностика.

```bash
scripts/check-env.sh
```

### `build-kernel.sh`

**Где:** ft_linux, root.

**Что делает:** клонирует/обновляет дерево ядра в `/usr/src/little-penguin/`, берёт за основу `/boot/config-$(uname -r)`, включает нужные опции, собирает, ставит `vmlinuz` + modules, дописывает пункт в `/boot/grub/grub.cfg`.

| Аргумент | Дерево | Задание |
|----------|--------|---------|
| `torvalds` | torvalds/linux | 00 |
| `thor` | то же + commit `EXTRAVERSION=-thor_kernel` | 02 |
| `linux-next` | next/linux-next | 06 |

```bash
scripts/build-kernel.sh torvalds
scripts/build-kernel.sh thor
scripts/build-kernel.sh linux-next
```

После сборки — **reboot** в новый пункт GRUB, затем соответствующий `collect.sh`.

### `build-all-modules.sh`

**Где:** ft_linux (ядро с headers, обычно то, на котором сейчас boot).

**Что делает:** `make clean && make` в `assignment-01`, `04`, `05`, `07`, `09`.

```bash
scripts/build-all-modules.sh
```

### `test-module.sh`

**Где:** ft_linux, root.

**Что делает:** в указанной директории пересобирает модуль, `insmod` → печатает последнюю строку `dmesg` → `rmmod` → снова `dmesg`. По умолчанию модуль `main`.

```bash
scripts/test-module.sh assignment-01
scripts/test-module.sh assignment-01 main
```

### `verify-submission.sh`

**Где:** Mac или ft_linux.

**Что делает:** проверяет, что файлы сдачи на месте (`kern.log`, `.config`, `proof.log`, исходники) и базовые содержимые проверки (login в коде, патч, и т.п.). Печатает `OK` / `MISSING` / `FAIL`.

```bash
scripts/verify-submission.sh
```

### `pack-artifacts.sh`

**Где:** ft_linux (после collect/proof).

**Что делает:** упаковывает артефакты (`kern.log`, `.config`, `proof.log`, `Makefile.patch`) в tar.gz, чтобы перенести на Mac.

```bash
scripts/pack-artifacts.sh                  # → /tmp/little-penguin-artifacts.tar.gz
scripts/pack-artifacts.sh /tmp/out.tar.gz
```

---

## Скрипты внутри заданий

### `assignment-00/collect.sh` · `assignment-02/collect.sh` · `assignment-06/collect.sh`

**Когда:** уже загрузились в ядро, собранное через `build-kernel.sh`.

**Что делают:**

1. Считают ожидаемый `kernelrelease` из дерева исходников.
2. Сравнивают с `uname -r` — если не совпало, **отказываются** писать файлы (чтобы не сдать лог «не того» ядра).
3. Пишут артефакты:
   - **00:** `.config` + `kern.log` (+ проверка `CONFIG_LOCALVERSION_AUTO=y`)
   - **02:** `Makefile.patch` (`git format-patch`) + `kern.log` (+ checkpatch)
   - **06:** `kern.log` (ожидает `*-next-*` в версии)

```bash
assignment-00/collect.sh
assignment-02/collect.sh
assignment-06/collect.sh
# опционально путь к дереву:
assignment-00/collect.sh /usr/src/little-penguin/linux
```

### `assignment-04/proof.sh`

**Когда:** USB / HID-клавиатура видна в системе (UTM QEMU + USB).

**Что делает:** собирает и ставит модуль + udev rule, чистит `dmesg`, симулирует/использует hotplug USB keyboard, пишет `proof.log` (`modinfo` aliases, rules, `lsmod`, сообщения модуля).

```bash
assignment-04/proof.sh
```

### `assignment-05/proof.sh`

**Когда:** есть пользователь `penguin` (`useradd -m penguin`).

**Что делает:** `insmod`, проверяет `/dev/fortytwo` от имени `penguin`: read login, write правильный/неправильный, пишет `proof.log`.

```bash
useradd -m penguin   # один раз
assignment-05/proof.sh
```

### `assignment-07/proof.sh`

**Когда:** `CONFIG_DEBUG_FS`, пользователь `penguin`.

**Что делает:** монтирует debugfs при необходимости, `insmod`, проверяет `id` / `jiffies` / `foo` от root и от `penguin`, пишет `proof.log`.

```bash
assignment-07/proof.sh
```

---

## Типичный порядок

```bash
# Mac
scripts/fetch-bootstrap.sh

# ft_linux
scripts/install-git.sh
scripts/check-env.sh
scripts/build-kernel.sh torvalds && reboot   # → assignment-00/collect.sh
scripts/build-kernel.sh thor && reboot       # → assignment-02/collect.sh
scripts/build-kernel.sh linux-next && reboot # → assignment-06/collect.sh
scripts/build-all-modules.sh
scripts/test-module.sh assignment-01
assignment-04/proof.sh
assignment-05/proof.sh
assignment-07/proof.sh
scripts/verify-submission.sh
scripts/pack-artifacts.sh
```
