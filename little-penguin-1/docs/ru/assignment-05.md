# Assignment 05 — misc character device `/dev/fortytwo`

## Цель

Превратить модуль ядра в символьное устройство подсистемы **misc** с динамическим minor-номером и нодой `/dev/fortytwo`, реализующее чтение логина студента и валидацию записи.

## Теория

### Что такое `miscdevice`
Подсистема `misc` (major-номер **10**) упрощает создание простых символьных устройств: не нужно вручную выделять major-номер (`alloc_chrdev_region`), создавать `class` и `device` для `udev`. Достаточно заполнить `struct miscdevice` с `minor = MISC_DYNAMIC_MINOR` и вызвать `misc_register()` — ядро и `udev` автоматически создадут `/dev/fortytwo`.

### Операции `struct file_operations`
- **`.read`** — вызывается при чтении из `/dev/fortytwo` (например, `cat /dev/fortytwo`). Функция `simple_read_from_buffer()` безопасно копирует данные из kernel space в user space (`copy_to_user`) и корректно обновляет смещение `*ppos` (чтобы `cat` не ушёл в бесконечный цикл).
- **`.write`** — вызывается при записи (например, `echo -n sshevche > /dev/fortytwo`). Данные копируются из user space через `copy_from_user()` (прямое разыменование user-указателя в ядре запрещено и опасно). Если длина и содержимое совпадают с логином (`sshevche`) — возвращается число записанных байт; иначе — `-EINVAL`.
- **Права доступа** — `.mode = 0666` позволяет обычным пользователям читать и писать в `/dev/fortytwo` без `sudo`.

### Очистка при выгрузке
В `module_exit` обязательно вызывается `misc_deregister(&fortytwo_dev)`, иначе `/dev/fortytwo` останется «висеть» с указателем на выгруженный код, что приведёт к kernel oops при следующем обращении.

## Что сдаётся

- `main.c`, `Makefile`
- `proof.log`

## Проверка

```bash
assignment-05/proof.sh
```

Ручная проверка:

```bash
ls -l /dev/fortytwo
cat /dev/fortytwo
# sshevche

echo -n sshevche > /dev/fortytwo   # успех (код возврата 0)
echo -n wrong > /dev/fortytwo      # ошибка: Invalid argument (-EINVAL)
```
