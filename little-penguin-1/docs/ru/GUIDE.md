# Little Penguin — руководство по сборке и запуску на `ft_linux`

Вся работа с ядром и загружаемыми модулями (LKM) выполняется непосредственно внутри собственной ОС **ft_linux** (LFS в VirtualBox).

---

## Общая схема работы

```text
1. Подготовка ft_linux:
   - проверка сети, места на диске (>= 25 ГБ), USB-контроллера, GRUB
   - установка git и сертификатов CA (если ещё не стоят)

2. Сборка и загрузка 3 ядер:
   - torvalds/linux (assignment 00)  → reboot → сбор kern.log и .config
   - -thor_kernel   (assignment 02)  → reboot → сбор kern.log и Makefile.patch
   - linux-next     (assignment 06)  → reboot → сбор kern.log

3. Сборка и проверка модулей ядра (assignments 01, 04, 05, 07, 08, 09):
   - компиляция через kbuild против текущего ядра (/lib/modules/$(uname -r)/build)
   - тестирование insmod/rmmod, udev hotplug, /dev/fortytwo, debugfs, /proc/mymounts
   - сохранение proof.log для заданий 04, 05, 07
```

---

## Таблица артефактов

| Задание | Тема | Что сдаётся |
|---|---|---|
| 00 | Сборка `torvalds/linux` с `CONFIG_LOCALVERSION_AUTO=y` | `kern.log`, `.config` |
| 01 | Базовый LKM (`Hello world!` / `Cleaning up module.`) | `main.c`, `Makefile` |
| 02 | Патч `EXTRAVERSION = -thor_kernel` | `kern.log`, `Makefile.patch` |
| 03 | Приведение C-кода к Linux kernel coding style | `fixed.c` |
| 04 | Автозагрузка модуля при подключении USB-клавиатуры | `main.c`, `Makefile`, `99-keyboard.rules`, `proof.log` |
| 05 | Символьное misc-устройство `/dev/fortytwo` | `main.c`, `Makefile`, `proof.log` |
| 06 | Сборка и загрузка `linux-next` | `kern.log` |
| 07 | Интерфейс в `debugfs` (`/sys/kernel/debug/fortytwo`) | `main.c`, `Makefile`, `proof.log` |
| 08 | Стиль + исправление `/dev/reverse` | `fixed.c` |
| 09 | Виртуальный файл `/proc/mymounts` | `main.c`, `Makefile` |

---

## Шаг 0. Подготовка окружения `ft_linux`

1. **Проверка системы и загрузки:**
   ```bash
   uname -rm
   cat /proc/cmdline
   mountpoint /boot
   ls /boot/grub/grub.cfg /boot/config-$(uname -r)
   ```
   За основу конфигурации новых ядер берётся `/boot/config-$(uname -r)`, а параметры из `/proc/cmdline` (`root=/dev/sda2 ro`) используются для новых пунктов меню GRUB.

2. **Свободное место на диске (минимум 25 ГБ):**
   Три дерева исходников ядра + объектные файлы занимают 15–25 ГБ.
   ```bash
   df -h / /boot
   ```
   Если места на корневом разделе не хватает, подключи второй виртуальный диск в VirtualBox (например, 40 ГБ), отформатируй его в `ext4` и смонтируй в `/usr/src/little-penguin`:
   ```bash
   mkfs.ext4 /dev/sdb
   mkdir -p /usr/src/little-penguin
   mount /dev/sdb /usr/src/little-penguin
   echo '/dev/sdb /usr/src/little-penguin ext4 defaults 1 2' >> /etc/fstab
   ```

3. **USB для задания 04:**
   В настройках VirtualBox включи **USB 2.0 (EHCI)** или **USB 3.0 (xHCI)** и убедись, что в ядре включены `CONFIG_USB`, `CONFIG_USB_XHCI_HCD` / `CONFIG_USB_EHCI_HCD`, `CONFIG_USB_HID`.
   Проверка внутри VM:
   ```bash
   grep -l '^03$' /sys/bus/usb/devices/*/bInterfaceClass
   ```

4. **Сеть и системное время:**
   Для работы HTTPS и `git clone` время в VM должно быть актуальным:
   ```bash
   ping -c 2 1.1.1.1
   date
   ```

---

## Шаг 1. Сборка ядер (assignments 00, 02, 06)

### Assignment 00 (`torvalds/linux`)
```bash
scripts/build-kernel.sh torvalds
reboot
```
В меню GRUB выбери собранное ядро `torvalds`, после загрузки выполни:
```bash
assignment-00/collect.sh
```

### Assignment 02 (`-thor_kernel`)
```bash
scripts/build-kernel.sh thor
reboot
```
После загрузки в ядро с `-thor_kernel` в `uname -r`:
```bash
assignment-02/collect.sh
```

### Assignment 06 (`linux-next`)
```bash
scripts/build-kernel.sh linux-next
reboot
```
После загрузки в `linux-next`:
```bash
assignment-06/collect.sh
```

---

## Шаг 2. Сборка и тестирование модулей (assignments 01, 04, 05, 07, 08, 09)

Собрать все модули против текущего ядра:
```bash
scripts/build-all-modules.sh
```

Запустить тесты и собрать `proof.log`:
```bash
scripts/test-module.sh assignment-01
assignment-04/proof.sh
assignment-05/proof.sh
assignment-07/proof.sh
scripts/test-module.sh assignment-09
```

Для `assignment-03/fixed.c` и `assignment-08/fixed.c` рекомендуется прогнать `scripts/checkpatch.pl --no-tree -f <файл>` из дерева исходников ядра.

---

## Шаг 3. Типичные проблемы и диагностика

- **`insmod: Invalid module format`** — модуль собран против другой версии ядра. Пересобери его (`make clean && make`) под текущим `uname -r`.
- **Нет `/sys/kernel/debug`** — смонтируй `debugfs`: `mount -t debugfs none /sys/kernel/debug`.
- **Не срабатывает правило udev в задании 04** — выполни `udevadm control --reload-rules && udevadm trigger` и проверь события через `udevadm monitor --udev`.
- **Ядро не грузится из GRUB** — проверь, что драйверы диска (`CONFIG_SATA_AHCI`, `CONFIG_ATA_PIIX`) и ФС (`CONFIG_EXT4_FS`) встроены в ядро (`=y`), а не собраны модулями (`=m`).
