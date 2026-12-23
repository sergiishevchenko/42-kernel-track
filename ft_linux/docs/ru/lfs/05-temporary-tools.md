# 05. Временные инструменты

Соответствует: **LFS Chapters 6–7 — Cross Temporary Tools / Temporary Tools**  
Скрипт: `scripts/03-toolchain-temp.sh`  
Пользователь: **lfs**

## Зачем эта фаза

У тебя уже есть кросс-компилятор, но для работы внутри chroot нужны базовые программы:

- shell (`bash`)
- `make`, `sed`, `grep`, `tar`, …
- второй проход Binutils/GCC уже «ближе к финальной системе»

Эти пакеты ставятся в `$LFS/usr` через `DESTDIR=$LFS`, но **собираются кросс-компилятором** (`--host=$LFS_TGT`).

## Пакеты (типичный набор)

```text
M4, Ncurses, Bash, Coreutils, Diffutils, File, Findutils,
Gawk, Grep, Gzip, Make, Patch, Sed, Tar, Xz,
Binutils (pass 2), GCC (pass 2)
```

После Bash:

```text
$LFS/bin/sh → bash
```

После GCC pass 2:

```text
$LFS/usr/bin/cc → gcc
```

## Как запускать

```bash
sudo su - lfs
bash scripts/03-toolchain-temp.sh
```

Время: ещё **4–8 часов**.

## Паттерн сборки одного пакета

Почти все пакеты здесь выглядят так:

```bash
tar -xf package-*.tar.xz
cd package-*/
./configure --prefix=/usr --host=$LFS_TGT --build=$(config.guess)
make -j$(nproc)
make DESTDIR=$LFS install
cd .. && rm -rf package-*/
```

`--host` говорит: «бинарник будет работать на целевой системе».  
`DESTDIR` говорит: «положи файлы под `$LFS`, не в корень хоста».

## Теория: временные инструменты

### `--prefix` и `DESTDIR`: в чём разница

Это частый вопрос на защите.

- **`--prefix=/usr`** (для `configure`) — где программа будет лежать **во время работы**. Этот путь «зашивается» в бинарники и конфиги: программа будет искать свои файлы в `/usr/share/...`, `/usr/lib/...`.
- **`DESTDIR=$LFS`** (для `make install`) — куда файлы скопировать **сейчас**. К каждому пути добавляется префикс: `/usr/bin/bash` → `$LFS/usr/bin/bash`.

```text
configure --prefix=/usr       →  программа «думает», что живёт в /usr
make DESTDIR=$LFS install     →  физически файлы ложатся в /mnt/lfs/usr
после chroot в $LFS           →  /mnt/lfs/usr становится /usr — пути совпали
```

Если поставить `--prefix=$LFS/usr`, программа после chroot искала бы файлы по несуществующему пути `/mnt/lfs/usr`.

### `--host` и `--build`

- `--build=$(build-aux/config.guess)` — на чём собираем (хост). `config.guess` определяет триплет машины автоматически.
- `--host=$LFS_TGT` — где будет работать результат.

Раз `build ≠ host`, `configure` понимает, что идёт кросс-компиляция: вызывает `x86_64-lfs-linux-gnu-gcc` вместо `gcc` и **не пытается запускать** тестовые программы (они собраны для другой системы). Некоторые тесты `configure` из-за этого не могут ничего проверить, поэтому LFS иногда подсказывает ответ заранее через переменные вида `gl_cv_func_..._works=y`.

### Зачем нужен второй проход Binutils и GCC

Компилятор pass 1 работает на хосте и ставится в `$LFS/tools`. После chroot хоста «не будет», и `$LFS/tools` использовать уже нельзя. Поэтому:

- **Binutils pass 2** и **GCC pass 2** собираются кросс-компилятором с `--host=$LFS_TGT`, то есть это уже программы **для** LFS;
- они ставятся в `$LFS/usr` и работают внутри chroot;
- GCC pass 2 собирается с полной поддержкой shared-библиотек и потоков.

После этого внутри chroot есть рабочий `gcc`, которым соберётся финальная система (глава 07).

### Почему именно эти пакеты

Это минимум, который нужен, чтобы внутри chroot работал shell и сборка пакетов:

| Пакет | Зачем внутри chroot |
|-------|---------------------|
| bash | Shell и интерпретатор скриптов `configure` |
| coreutils | `ls`, `cp`, `mv`, `mkdir`, `install`, `chmod` |
| make, m4 | Сборка по `Makefile`, макросы autoconf |
| grep, sed, gawk | Обработка текста в скриптах сборки |
| tar, gzip, xz | Распаковка исходников |
| diffutils, patch | Применение патчей |
| findutils, file | Поиск файлов, определение типа |
| ncurses | Библиотека терминала для bash и других программ |

### Остаток главы 7 LFS

Часть временных инструментов собирается **уже внутри chroot**: `gettext`, `bison`, `perl`, `Python`, `texinfo`, `util-linux`. Без `bison` и `python` не соберётся финальный glibc. В этом проекте они вынесены в начало `05-build-system.sh` как пакеты `ch7-*`.

### Символические ссылки

После установки bash создаётся `sh → bash`, после GCC — `cc → gcc`. Многие скрипты вызывают именно `sh` и `cc`, а не конкретные программы. Симлинк — особый файл, который хранит **путь** к другому файлу:

```bash
ln -sv bash $LFS/bin/sh
ls -l $LFS/bin/sh
```

## Особые случаи

### Ncurses

Сначала собирается вспомогательный `tic` на хосте, потом основная библиотека для цели. Нужна wide-char версия (`--enable-widec`).

### Coreutils

Отдельно обрабатывается `chroot` (перенос в `sbin` и man8).

### GCC pass 2

Это уже более полный компилятор, установленный в `$LFS/usr`. После него можно переходить к chroot.

## Проверка

```bash
ls $LFS/usr/bin/bash
ls $LFS/usr/bin/make
ls $LFS/usr/bin/gcc
$LFS/usr/bin/bash --version
```

## Типичные ошибки

| Проблема | Решение |
|----------|---------|
| `configure` не находит кросс-gcc | `$LFS/tools/bin` должен быть первым в PATH |
| Ncurses падает | Проверь, что `tic` собрался во вложенном `build/` |
| Случайно ставишь без `DESTDIR` | Файлы улетят на хост — плохо; чини и повторяй |

## Итог главы

Временный userspace готов. Дальше — root ownership и `chroot`.

Далее: [06. Chroot](06-chroot.md)
