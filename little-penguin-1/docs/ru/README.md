# Little Penguin — документация на русском

Проект по разработке ядра Linux (42), основан на [Eudyptula Challenge](http://eudyptula-challenge.org/).

Общий гайд по сборке и запуску на `ft_linux`: [GUIDE.md](GUIDE.md).  
English notes: [../en/README.md](../en/README.md).

## Задания

| Док | Тема | Артефакты |
|-----|------|-----------|
| [00](assignment-00.md) | Сборка ядра Linus (`torvalds/linux`) | `kern.log`, `.config` |
| [01](assignment-01.md) | Hello World kernel module | `main.c`, `Makefile` |
| [02](assignment-02.md) | `EXTRAVERSION` `-thor_kernel` | `kern.log`, `Makefile.patch` |
| [03](assignment-03.md) | Linux kernel coding style | `fixed.c` |
| [04](assignment-04.md) | Автозагрузка модуля на USB-клавиатуру | `main.c`, `Makefile`, `99-keyboard.rules`, `proof.log` |
| [05](assignment-05.md) | Misc device `/dev/fortytwo` | `main.c`, `Makefile`, `proof.log` |
| [06](assignment-06.md) | Сборка `linux-next` | `kern.log` |
| [07](assignment-07.md) | Debugfs `/sys/kernel/debug/fortytwo` | `main.c`, `Makefile`, `proof.log` |
| [08](assignment-08.md) | Coding style + исправление `/dev/reverse` | `fixed.c` |
| [09](assignment-09.md) | `/proc/mymounts` | `main.c`, `Makefile` |

## Связанные файлы

- [GUIDE.md](GUIDE.md) — пошаговое руководство по запуску на `ft_linux`
- [README.md](../../README.md) — быстрый старт проекта
