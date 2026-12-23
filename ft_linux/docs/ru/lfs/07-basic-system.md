# 07. Базовая система (глава 8 LFS)

Соответствует: **LFS Chapter 8 — Installing Basic System Software**  
Скрипт: `scripts/05-build-system.sh`  
Среда: **chroot, root**

## Что происходит в этой главе

Самая длинная часть LFS. Здесь собираются «настоящие» пакеты конечной системы:

- Glibc (финальная)
- GCC (финальный)
- Coreutils, Bash, Perl, Python, …
- Shadow, Util-linux, E2fsprogs
- SysVinit, udev/eudev, GRUB package, Vim, …

После главы 8 у тебя должен быть работоспособный userspace (ещё без своего ядра на `/boot`).

## Порядок пакетов важен

Нельзя ставить GCC до GMP/MPFR/MPC.  
Нельзя нормально собрать много пакетов до финального Glibc.  
Поэтому LFS задаёт жёсткий порядок.

Скрипт `05-build-system.sh` следует упрощённому порядку LFS 12.4 и умеет:

```bash
cd /root/ft_linux
bash scripts/05-build-system.sh
bash scripts/05-build-system.sh --list
bash scripts/05-build-system.sh --from zlib
bash scripts/05-build-system.sh --reset
```

Прогресс пишется в `/root/.ft_linux_ch8.state` (одна строка — один собранный пакет). При повторном запуске готовые пакеты пропускаются. Если пакет пришлось доустановить вручную, добавь его имя в state-файл: `echo "gmp" >> /root/.ft_linux_ch8.state`.

## Теория: сборка финальной системы

### Почему порядок пакетов жёсткий

У каждого пакета есть **зависимости сборки**: заголовки и библиотеки, которые должны уже стоять. Примеры:

- GCC нужны GMP, MPFR, MPC → они идут раньше;
- почти всё линкуется с glibc → она первая из «настоящих» пакетов;
- Perl нужен для `XML::Parser`, `intltool`, `automake`, `openssl`;
- Python, Ninja, Meson нужны для `udev` из исходников systemd.

LFS выстроил порядок так, чтобы каждый пакет собирался только с уже установленными **финальными** версиями зависимостей, а не с временными из глав 5–6.

### Финальный Glibc

Glibc собирается в отдельном каталоге `build/` (собирать в дереве исходников glibc запрещает). Важное:

- `--enable-kernel=4.19` — минимальная версия ядра, на которой будет работать glibc. Чем ниже, тем больше кода совместимости;
- патч `glibc-*-fhs-1.patch` убирает нестандартный каталог `/var/db` в пользу FHS-путей;
- после установки генерируются **локали** (`localedef`): описания языка, кодировки, формата дат и чисел (`en_US.UTF-8`, `C.UTF-8`);
- `/etc/nsswitch.conf` определяет, где glibc ищет пользователей, группы и имена хостов (`files` = `/etc/passwd`, `/etc/hosts`; `dns` = DNS-сервер);
- `/etc/ld.so.conf` и `ldconfig` — откуда загрузчик берёт библиотеки.

Тест `test-installation.pl` в конце `make install` в LFS 12.4 отключают `sed`-ом: в chroot он ищет библиотеки, которых ещё нет.

### Разделяемые библиотеки, soname и ldconfig

Имя файла библиотеки обычно выглядит так:

```text
libz.so          → симлинк для линкера при сборке (-lz)
libz.so.1        → soname: имя, записанное в бинарник
libz.so.1.3.1    → настоящий файл
```

- **soname** меняется только при несовместимом изменении ABI. Программа, собранная с `libz.so.1`, будет работать с любой `1.x`.
- **`ldconfig`** сканирует каталоги из `/etc/ld.so.conf`, создаёт симлинки soname и кэш `/etc/ld.so.cache`, по которому загрузчик быстро находит библиотеки.

```bash
ldconfig -p | grep libz
ldd /usr/bin/xz
```

### Почему удаляют `.a` и `.la`

- **`.a`** (статические библиотеки) LFS часто удаляет (`--disable-static`, `rm /usr/lib/libz.a`): они занимают место, а статически слинкованные программы не получат исправлений безопасности при обновлении библиотеки.
- **`.la`** (файлы libtool) могут вызывать лишние зависимости при линковке, поэтому их тоже удаляют.

### Финальный GCC

Финальный GCC ставит компилятор и его библиотеки в `/usr` навсегда:

- `libgcc_s.so`, `libstdc++.so` — runtime-библиотеки для программ на C/C++;
- **LTO-плагин** (`liblto_plugin.so`) в `/usr/lib/bfd-plugins` позволяет линкеру делать оптимизацию всей программы сразу (Link-Time Optimization);
- после установки LFS снова делает sanity check: компилирует тестовую программу и проверяет, что используются правильные `crt*.o`, заголовки из `/usr/include` и загрузчик `/lib64/ld-linux-x86-64.so.2`.

### Системы сборки: Autotools, Meson и Ninja

| Система | Шаги | Пакеты |
|---------|------|--------|
| Autotools | `./configure` → `make` → `make install` | большинство GNU-пакетов |
| Meson + Ninja | `meson setup build` → `ninja` → `ninja install` | systemd/udev, kmod (часть), библиотеки Xorg |
| Свой Makefile | `make` → `make install` | bzip2, sysvinit, `iana-etc` (просто копирование) |

**Meson** генерирует файлы сборки, а **Ninja** очень быстро их выполняет: только то, что изменилось, и максимально параллельно. Meson и его зависимости (`setuptools`, `wheel`, `flit_core`) ставятся через Python, поэтому они идут после Python.

### GCC 15 и стандарт C23

GCC 15 по умолчанию компилирует C в режиме **C23** (`-std=gnu23`). В C23:

- `bool`, `true`, `false` стали **ключевыми словами**, поэтому старый код с `#define true 1` или `typedef int bool` перестаёт компилироваться;
- объявление `void f();` теперь означает «функция **без** аргументов», а не «аргументы не указаны». Вызов `f(1, 2)` становится ошибкой.

На этой сборке это сломало несколько пакетов (`gmp`, `bc`, `ncurses` C++-биндинги, `inetutils`, `procps-ng`). Решения: патч из LFS 12.4, флаг `-std=gnu17` или отключение проблемной части.

### Как udev попадает в систему

Отдельного проекта eudev в LFS 12.4 нет: **udev собирается из исходников systemd** только частично (`udevadm`, `systemd-hwdb`, `libudev`, правила и хелперы вроде `ata_id`, `scsi_id`). Остальной systemd не устанавливается. Затем `udev-lfs` добавляет правила и скрипты для SysV. Для сборки нужны Meson, Ninja, а также Python-модули `Jinja2` и `MarkupSafe` (шаблоны конфигов).

## Группы пакетов (по смыслу)

### Ядро userspace

| Пакет | Роль |
|-------|------|
| man-pages, iana-etc | документация и сетевые имена сервисов |
| glibc | стандартная C-библиотека |
| zlib, bzip2, xz, zstd | сжатие |
| readline, ncurses | терминал / line editing |

### Toolchain финальный

| Пакет | Роль |
|-------|------|
| binutils, gmp, mpfr, mpc, gcc | компилятор и линкер «навсегда» |
| m4, bison, flex, pkgconf | генераторы и pkg-config |
| make, automake, autoconf, libtool | система сборки |

### Безопасность и пользователи

| Пакет | Роль |
|-------|------|
| attr, acl, libcap, libxcrypt | права и capabilities |
| shadow | `passwd`, пользователи/группы |

### Утилиты и языки

| Пакет | Роль |
|-------|------|
| coreutils, findutils, grep, sed, gawk, tar | база UNIX |
| bash, less, vim | shell и редактор |
| perl, python, expat, openssl | скрипты и TLS |

### Система

| Пакет | Роль |
|-------|------|
| kmod, util-linux, e2fsprogs, procps | модули, диски, процессы |
| iproute2, inetutils | сеть |
| sysvinit, sysklogd, udev/eudev | init, логи, устройства |
| grub | пакет загрузчика |
| lfs-bootscripts | скрипты запуска SysV |
| tzdata | часовые пояса |

## Обязательные пакеты ft_linux

Сверься со subject: Acl, Attr, Autoconf, Automake, Bash, Bc, Binutils, Bison, Bzip2, Coreutils, Diffutils, E2fsprogs, Eudev, Expat, File, Findutils, Flex, Gawk, GCC, GDBM, Gettext, Glibc, GMP, Gperf, Grep, Groff, GRUB, Gzip, Iana-Etc, Inetutils, Intltool, IPRoute2, Kbd, Kmod, Less, Libcap, Libpipeline, Libtool, M4, Make, Man-DB, Man-pages, MPC, MPFR, Ncurses, Patch, Perl, Pkg-config, Procps, Psmisc, Readline, Sed, Shadow, Sysklogd, Sysvinit, Tar, Texinfo, Util-linux, Vim, XML::Parser, Xz, Zlib, …

Если скрипт пропустил пакет из subject — дособери вручную по [LFS Ch.8](https://www.linuxfromscratch.org/lfs/view/stable/chapter08/chapter08.html).

## Важные замечания

1. **Автоматизация ≠ магия.** Флаги LFS иногда меняются между минорными версиями. При ошибке `configure` открой официальную страницу пакета.
2. **udev.** Собирается функцией `build_eudev` из `systemd-*.tar.gz` + `udev-lfs`. Перед ним в `/sources` должны быть `jinja2-*.tar.gz` и `markupsafe-*.tar.gz`, и эти модули должны быть установлены в Python.
3. **Тесты.** LFS иногда предлагает `make check`. Для ft_linux это желательно, но не всегда обязательно на защите; экономит время, если пропускать осознанно.
4. **После главы 8** ещё нужна конфигурация (глава 9) и ядро (глава 10).

## Время

Без тестов (`make check`) на VM с 2 ядрами (`-j2`) — около **4–5 часов**. С тестами — 10–20 часов. Самые долгие пакеты: `gcc`, `glibc`, `binutils`, `Python`, `perl`.

## Итог главы

Основные пакеты установлены. Система почти «жива», но не настроена и не загружается своим ядром.

Далее: [08. Конфигурация системы](08-system-config.md)
