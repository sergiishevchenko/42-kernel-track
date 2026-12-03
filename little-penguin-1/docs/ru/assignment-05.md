# Assignment 05 — misc device `/dev/fortytwo`

## Цель

Превратить hello-модуль в misc character device.

## Требования сабджекта

- Misc device с **динамическим** minor.
- Нода: `/dev/fortytwo`.
- **read** → возвращает student login.
- **write** → успех, только если данные == login; иначе `-EINVAL` («invalid value»).
- register при load, unregister при unload.
- Proof.

## Что сдавать

- `main.c`, `Makefile`
- `proof.log`

## Как сделано в репо

Login: `sshevche`.

```text
read  → "sshevche"
write "sshevche" → OK (длина и содержимое)
write чего-то ещё → -EINVAL
```

Проверка:

```bash
assignment-05/proof.sh
# или вручную:
echo -n sshevche | sudo tee /dev/fortytwo
cat /dev/fortytwo
```

## На защите

Показать `/dev/fortytwo`, успешный write логина и ошибку на неверных данных.

## Скрипты

- [`assignment-05/proof.sh`](SCRIPTS.md#assignment-05proofsh) — тесты `/dev/fortytwo` от пользователя `penguin`, пишет `proof.log`.
