# Assignment 04 — автозагрузка модуля при подключении USB-клавиатуры

## Цель

Доработать модуль из Assignment 01 так, чтобы он автоматически загружался ядром/udev при подключении любой USB-клавиатуры (hotplug), без ручного вызова `insmod`.

## Теория

### Как работает USB hotplug в Linux
1. При подключении USB-устройства контроллер (xHCI/EHCI) генерирует прерывание, ядро читает USB-дескрипторы устройства (`bInterfaceClass`, `bInterfaceSubClass`, `bInterfaceProtocol`).
2. Ядро отправляет событие **uevent** (с полем `MODALIAS=usb:...`) в userspace через сокет `netlink`.
3. Демон **udevd** получает событие, проверяет правила в `/etc/udev/rules.d/` и `/usr/lib/udev/rules.d/` и вызывает `modprobe`.
4. `modprobe` ищет подходящий модуль по базе `/lib/modules/$(uname -r)/modules.alias` (которая генерируется `depmod` из макроса `MODULE_DEVICE_TABLE`).

### USB HID Boot Keyboard
По спецификации USB HID любая стандартная клавиатура объявляет интерфейс со следующими кодами:
- `bInterfaceClass = 0x03` (`USB_INTERFACE_CLASS_HID`)
- `bInterfaceSubClass = 0x01` (`USB_INTERFACE_SUBCLASS_BOOT`)
- `bInterfaceProtocol = 0x01` (`USB_INTERFACE_PROTOCOL_KEYBOARD`)

В коде модуля это описывается через:
```c
static const struct usb_device_id main_id_table[] = {
	{ USB_INTERFACE_INFO(USB_INTERFACE_CLASS_HID,
			     USB_INTERFACE_SUBCLASS_BOOT,
			     USB_INTERFACE_PROTOCOL_KEYBOARD) },
	{ }
};
MODULE_DEVICE_TABLE(usb, main_id_table);
```

### Правило udev (`99-keyboard.rules`)
```text
ACTION=="add", SUBSYSTEM=="usb", ATTR{bInterfaceClass}=="03", ATTR{bInterfaceSubClass}=="01", ATTR{bInterfaceProtocol}=="01", RUN+="/sbin/modprobe main"
```
После копирования правила в `/etc/udev/rules.d/` и модуля в `/lib/modules/$(uname -r)/extra/` нужно выполнить `depmod -a` и `udevadm control --reload-rules`.

## Что сдаётся

- `main.c`, `Makefile`
- `99-keyboard.rules`
- `proof.log`

## Проверка на `ft_linux`

```bash
assignment-04/proof.sh
```

Вручную можно отследить события и загрузку модуля:

```bash
udevadm monitor --udev &
lsmod | grep main
dmesg | tail -n 5
```
