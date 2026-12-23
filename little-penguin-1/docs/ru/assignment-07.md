# Assignment 07 — интерфейс в `debugfs` (`/sys/kernel/debug/fortytwo`)

## Цель

Создать в виртуальной файловой системе **debugfs** каталог `/sys/kernel/debug/fortytwo/` с тремя файлами (`id`, `jiffies`, `foo`), обеспечивающими обмен данными между userspace и ядром с корректными правами доступа и синхронизацией.

## Теория

### Что такое `debugfs`
`debugfs` — виртуальная файловая система в RAM, предназначенная для экспорта отладочной информации из ядра в userspace без жёстких ограничений `sysfs` (где действует правило «один файл — одно значение»). Требует `CONFIG_DEBUG_FS=y` в ядре и монтирования:
```bash
mount -t debugfs none /sys/kernel/debug
```

### Три файла в `/sys/kernel/debug/fortytwo/`

| Файл | Права | Поведение |
|---|---|---|
| `id` | `0666` | Чтение возвращает логин (`sshevche`), запись принимает только точное совпадение с логином, иначе `-EINVAL` (как в Assignment 05). |
| `jiffies` | `0444` | Только чтение: возвращает текущее значение глобального счётчика `jiffies` — числа тиков системного таймера с момента загрузки ядра (частота `HZ` тиков/сек). |
| `foo` | `0644` | Запись доступна только `root`, чтение — всем пользователям. Хранит буфер размером до одной страницы памяти (`PAGE_SIZE`, обычно 4096 байт). |

### Синхронизация (locking) для `foo`
Несколько процессов могут одновременно читать и писать в `foo`. Без блокировки возможна гонка данных (*data race*): читатель увидит частично перезаписанный буфер. Для защиты используется `DEFINE_MUTEX(foo_mutex)`:
- `mutex_lock(&foo_mutex)` перед чтением/записью буфера и длины;
- `mutex_unlock(&foo_mutex)` сразу после.
Мьютекс (а не spinlock) выбран потому, что `copy_to_user` / `copy_from_user` могут заснуть (page fault), а удерживать spinlock во сне в ядре запрещено.

### Очистка при выгрузке
В `module_exit` вызывается `debugfs_remove_recursive(dir)`, который удаляет каталог `fortytwo` вместе со всеми вложенными файлами, и освобождается выделенная под `foo` память (`kfree` / `free_page`).

## Что сдаётся

- `main.c`, `Makefile`
- `proof.log`

## Проверка

```bash
mountpoint -q /sys/kernel/debug || mount -t debugfs none /sys/kernel/debug
assignment-07/proof.sh
```

Ручная проверка:
```bash
cat /sys/kernel/debug/fortytwo/id
cat /sys/kernel/debug/fortytwo/jiffies
echo "hello kernel" | sudo tee /sys/kernel/debug/fortytwo/foo
cat /sys/kernel/debug/fortytwo/foo
```
