# 08. Конфигурация системы

Соответствует: **LFS Chapter 9 — System Configuration**  
Скрипты/файлы: `scripts/apply-configs.sh`, `configs/*`

## Зачем конфигурация

Пакеты установлены, но система не знает:

- как монтировать диски
- как себя зовут
- какой DNS
- какой runlevel
- как поднять сеть

Без этого после reboot будет kernel panic / emergency shell / отсутствие сети.

## Теория: как система загружается и настраивается

### SysVinit: PID 1

После загрузки ядро запускает **один** процесс в userspace — `/sbin/init` с PID 1. Все остальные процессы — его потомки. Особенности PID 1:

- если он завершится, ядро упадёт с `Kernel panic - not syncing: Attempted to kill init!`;
- он «усыновляет» осиротевшие процессы и собирает их статус завершения (иначе они станут зомби);
- он запускает и перезапускает сервисы и консоли.

**SysVinit** — классическая init-система, вся логика которой в shell-скриптах. Альтернатива — **systemd** (юниты, параллельный запуск, свой журнал). Сабджект разрешает любую из них; этот проект использует SysVinit.

### Runlevels

**Runlevel** — режим работы системы, набор запущенных сервисов:

| Runlevel | Смысл |
|----------|-------|
| 0 | Выключение (halt) |
| 1 / S | Однопользовательский режим: только root, без сети (восстановление) |
| 2 | Многопользовательский без сети |
| 3 | Многопользовательский с сетью, текстовый режим (**по умолчанию в LFS**) |
| 4 | Не используется |
| 5 | Как 3, но с графикой |
| 6 | Перезагрузка |

```bash
runlevel
init 6
shutdown -h now
```

### Формат `/etc/inittab`

Каждая строка: `id:runlevels:action:process`.

```text
id:3:initdefault:
si::sysinit:/etc/rc.d/init.d/rc S
l3:3:wait:/etc/rc.d/init.d/rc 3
ca:12345:ctrlaltdel:/sbin/shutdown -t1 -a -r now
1:2345:respawn:/sbin/agetty --noclear tty1 9600
```

| action | Смысл |
|--------|-------|
| `initdefault` | Runlevel по умолчанию |
| `sysinit` | Выполнить один раз при загрузке, до всего остального |
| `wait` | Запустить при входе в runlevel и дождаться завершения |
| `respawn` | Перезапускать, если процесс завершился (консоли `agetty`) |
| `ctrlaltdel` | Что делать при Ctrl+Alt+Del |

### Bootscripts: `/etc/rc.d`

Пакет `lfs-bootscripts` ставит скрипты в `/etc/rc.d/init.d/`. В каталогах `rcS.d`, `rc0.d`…`rc6.d` лежат **симлинки** на них:

```text
/etc/rc.d/rc3.d/S10sysklogd  → ../init.d/sysklogd
/etc/rc.d/rc3.d/S20network   → ../init.d/network
/etc/rc.d/rc0.d/K80network   → ../init.d/network
```

- `S` = start, `K` = kill (stop);
- число задаёт порядок: меньше — раньше;
- скрипт `rc` при смене runlevel вызывает `K*` скрипты с аргументом `stop`, а `S*` с аргументом `start`.

Примерный порядок при загрузке (`rcS.d`): монтирование `/proc`, `/sys`, `/run` → загрузка модулей → запуск `udevd` и обработка устройств → включение swap → проверка ФС (`fsck`) → перемонтирование `/` в режим чтения-записи и монтирование остального из `fstab` → очистка `/tmp` → настройка консоли и часов. Затем `rc3.d`: `sysklogd`, сеть.

### udev: менеджер устройств

Ядро обнаруживает устройство (диск, сетевую карту, USB) и отправляет событие **uevent** в userspace через сокет **netlink**. Демон `udevd`:

1. получает событие с атрибутами устройства (`SUBSYSTEM`, `DEVNAME`, `MODALIAS`…);
2. применяет правила из `/usr/lib/udev/rules.d/` и `/etc/udev/rules.d/`;
3. создаёт симлинки (`/dev/disk/by-uuid/...`), выставляет права и группы;
4. по `MODALIAS` вызывает `modprobe`, и тот загружает нужный **модуль ядра** (из пакета `kmod`).

Это и есть «загрузчик модулей», который требует сабджект.

**Coldplug**: устройства, обнаруженные ядром до запуска `udevd`, событий уже не пришлют. Поэтому при загрузке выполняется `udevadm trigger` — ядро повторно отправляет события для всех устройств, а затем `udevadm settle` ждёт, пока они обработаются.

```bash
udevadm monitor
udevadm info /dev/sda
lsmod
modinfo e1000
```

### Поля `/etc/fstab`

```text
/dev/sda2   /      ext4  defaults  1  1
│           │      │     │         │  └─ pass: порядок fsck (1 = корень, 2 = остальные, 0 = не проверять)
│           │      │     │         └─ dump: резервное копирование утилитой dump (обычно 0 или 1)
│           │      │     └─ опции монтирования (defaults = rw, suid, dev, exec, auto, nouser, async)
│           │      └─ тип ФС
│           └─ точка монтирования
└─ устройство (или UUID=..., LABEL=...)
```

**UUID** надёжнее `/dev/sdX`: имя устройства может смениться при изменении порядка дисков, а UUID ФС — нет (`blkid`).

### Сеть: что нужно для работы интернета

Чтобы `wget https://...` работал, нужна вся цепочка:

| Уровень | Что настраивается | Где |
|---------|-------------------|-----|
| Драйвер | Модуль сетевой карты (`e1000` в VirtualBox) | ядро |
| Интерфейс | Имя (`eth0`/`enp0s3`), состояние `UP` | `ip link` |
| IP-адрес | Адрес и маска сети | `/etc/sysconfig/ifconfig.eth0` |
| Шлюз | Куда отправлять пакеты в интернет | `GATEWAY=` в том же файле |
| DNS | Перевод имён в IP | `/etc/resolv.conf` |
| Сертификаты | Проверка HTTPS-серверов | Корневые сертификаты CA. В базовой LFS их нет: ставятся пакетом `make-ca` из BLFS, иначе `wget https://...` выдаст ошибку проверки сертификата |

В VirtualBox NAT: адрес VM `10.0.2.15/24`, шлюз `10.0.2.2`, DNS-прокси `10.0.2.3`.

```bash
ip addr
ip route
cat /etc/resolv.conf
ping -c3 10.0.2.2
ping -c3 1.1.1.1
ping -c3 google.com
```

Если работает пинг по IP, но не по имени — проблема в DNS. Если не работает и по IP — в драйвере, адресе или шлюзе.

### Hostname и `/etc/hosts`

- `/etc/hostname` — имя машины; bootscript `localnet` применяет его при загрузке. По сабджекту — твой логин.
- `/etc/hosts` — локальная таблица «имя → IP», проверяется до DNS (порядок задаёт `nsswitch.conf`).

### Пароли: `/etc/shadow`

После установки `shadow` хеши паролей хранятся не в `/etc/passwd` (он читаем всеми), а в `/etc/shadow` с правами только для root. Формат хеша: `$6$соль$хеш` (`6` = SHA-512, `y` = yescrypt).

### Логи: sysklogd

`syslogd` принимает сообщения программ через сокет `/dev/log` и пишет их в файлы по правилам `/etc/syslog.conf` (`/var/log/messages`, `auth.log`…). Сообщения ядра читаются через `dmesg`.

## Быстрое применение шаблонов

Из chroot (или с хоста в `$LFS`):

```bash
bash scripts/apply-configs.sh <student_login> /
# или с хоста:
bash scripts/apply-configs.sh <student_login> $LFS
```

Скрипт подставляет `<STUDENT_LOGIN>` и `<LINUX_VERSION>` и копирует файлы в `/etc` и `/boot/grub`.

## Ключевые файлы

### `/etc/fstab`

Таблица монтирования. Должна совпадать с реальной разметкой:

```text
/dev/sda2  /      ext4  defaults  1 1
/dev/sda1  /boot  ext2  defaults  1 2
/dev/sda3  swap   swap  pri=1     0 0
```

Плюс virtual FS: `proc`, `sysfs`, `devpts`, `tmpfs`, `devtmpfs`.

Лучше позже заменить `/dev/sdaX` на `UUID=...` (`blkid`).

### `/etc/hostname` и `/etc/hosts`

Для ft_linux hostname = **твой login**.

```text
# hostname
jdoe

# hosts
127.0.0.1  localhost
127.0.1.1  jdoe
```

### `/etc/resolv.conf`

DNS, иначе не резолвятся имена:

```text
nameserver 8.8.8.8
nameserver 8.8.4.4
```

### Сеть: `/etc/sysconfig/ifconfig.eth0`

В репо два шаблона:

- `configs/ifconfig.eth0` — static (типичный VirtualBox NAT: `10.0.2.15`)
- `configs/ifconfig.eth0.dhcp` — DHCP

Имя интерфейса может быть `eth0`, `enp0s3` и т.д. Уточни через `ip link` после первой загрузки (или по драйверу в ядре).

Нужны **lfs-bootscripts** и сетевой сервис SysV, иначе файл сам по себе не поднимет интерфейс.

### `/etc/inittab`

Конфиг SysVinit: default runlevel 3, getty на tty1–tty6, обработка Ctrl+Alt+Del.

### Локаль и профиль

- `/etc/locale.conf` — `LANG=en_US.UTF-8`
- `/etc/profile` — `PATH`, `umask`
- локали должны быть сгенерированы (`localedef`) на этапе glibc/главы 9

### Часовой пояс

```bash
ln -sfv /usr/share/zoneinfo/Europe/Zurich /etc/localtime
```

(или другой регион)

## Пароль root

```bash
passwd root
```

Без этого не войдёшь после boot.

## wget / curl

Для оценки нужно уметь качать исходники. Убедись, что есть `wget` или `curl` (и openssl/сертификаты при необходимости).

## Bootscripts

Пакет `lfs-bootscripts` создаёт `/etc/rc.d/...`. Настрой:

- сеть
- udev
- sysklogd
- mounting

По книге LFS глава 9 — обязательное чтение.

## Итог главы

Система сконфигурирована. Осталось своё ядро и GRUB.

Далее: [09. Ядро и загрузчик](09-kernel-and-boot.md)
