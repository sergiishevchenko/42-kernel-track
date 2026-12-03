# Assignment 03 — Linux coding style

## Цель

Привести выданный C-файл к [Documentation/CodingStyle](https://www.kernel.org/doc/html/latest/process/coding-style.html).

## Требования сабджекта

- Исправить стиль (отступы табами 8, скобки, пробелы, includes, `__init`/`__exit`, и т.д.).
- Сдать обновлённый файл.

## Что сдавать

- `fixed.c`

## Что правили в этом репо

Исходник из сабджекта был «сломан» по стилю и логике цикла. В `fixed.c`:

- порядок includes, `static`, `__init` / `__exit`
- табы, K&R braces
- цикл `for (x = 0; x < y; ++x)` вместо сравнения с указателем
- `pr_info` с `\n`
- `MODULE_LICENSE("GPL")`

## На защите

Можно прогнать `scripts/checkpatch.pl` из дерева ядра на `fixed.c`.

## Скрипты

Отдельного скрипта нет: сдаётся готовый `fixed.c`. Стиль можно проверить `scripts/checkpatch.pl` из дерева ядра.
