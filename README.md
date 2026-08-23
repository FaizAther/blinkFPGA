# FPGA

## Discovery

```sh
> sudo lsusb # not connected
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 001 Device 002: ID 0846:9053 NetGear, Inc. A6210
Bus 001 Device 003: ID 046d:0a38 Logitech, Inc. Headset H340
Bus 001 Device 004: ID 0bda:0129 Realtek Semiconductor Corp. RTS5129 Card Reader Controller
Bus 001 Device 005: ID 2109:2813 VIA Labs, Inc. VL813 Hub
Bus 001 Device 006: ID 14cd:8601 Super Top 4-Port hub
Bus 001 Device 007: ID 0461:4e04 Primax Electronics, Ltd Lenovo Keyboard KB1021
Bus 001 Device 008: ID 093a:2510 Pixart Imaging, Inc. Optical Mouse
Bus 001 Device 009: ID 0403:6001 Future Technology Devices International, Ltd FT232 Serial (UART) IC
Bus 001 Device 010: ID 0483:374b STMicroelectronics ST-LINK/V2.1
Bus 001 Device 011: ID 0403:6001 Future Technology Devices International, Ltd FT232 Serial (UART) IC
Bus 002 Device 001: ID 1d6b:0003 Linux Foundation 3.0 root hub
Bus 002 Device 002: ID 2109:0813 VIA Labs, Inc. VL813 Hub
```

```sh
> sudo lsusb # go board connected
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 001 Device 002: ID 0846:9053 NetGear, Inc. A6210
Bus 001 Device 003: ID 046d:0a38 Logitech, Inc. Headset H340
Bus 001 Device 004: ID 0bda:0129 Realtek Semiconductor Corp. RTS5129 Card Reader Controller
Bus 001 Device 005: ID 2109:2813 VIA Labs, Inc. VL813 Hub
Bus 001 Device 006: ID 14cd:8601 Super Top 4-Port hub
Bus 001 Device 007: ID 0461:4e04 Primax Electronics, Ltd Lenovo Keyboard KB1021
Bus 001 Device 008: ID 093a:2510 Pixart Imaging, Inc. Optical Mouse
Bus 001 Device 009: ID 0403:6001 Future Technology Devices International, Ltd FT232 Serial (UART) IC
Bus 001 Device 010: ID 0483:374b STMicroelectronics ST-LINK/V2.1
Bus 001 Device 011: ID 0403:6001 Future Technology Devices International, Ltd FT232 Serial (UART) IC
Bus 001 Device 015: ID 0403:6010 Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC
Bus 002 Device 001: ID 1d6b:0003 Linux Foundation 3.0 root hub
Bus 002 Device 002: ID 2109:0813 VIA Labs, Inc. VL813 Hub
```

```sh
# This is the nandland go board
Bus 001 Device 015: ID 0403:6010 Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC
```

[APIO](<https://fpgawars.github.io/apio/docs/supported-boards/>) supports the go board

## Blink

Install [Apio](https://fpgawars.github.io/apio/docs/supported-boards/) in a venv and fetch the blinky example:

```sh
python3 -m venv venv
source venv/bin/activate
pip install apio
apio packages install
apio drivers install ftdi
```

Check that your user is in the `plugdev` group (required for USB access to the Go board):

```sh
groups | grep plugdev
```

If missing, add yourself and re-login:

```sh
sudo usermod -aG plugdev $USER
```

Unplug and replug the board, then confirm it is visible:

```sh
apio devices scan-usb
# PRODUCT should show "Dual RS232-HS", not "--unavail--"
```

Build and upload blinky:

```sh
apio examples fetch go-board/blinky -d blinky
cd blinky
apio build
apio upload
```

## Examples

Apio ships three examples for the Go board. Fetch each into its own directory (the repo root is not empty, so use `-d`):

| Example | Directory | Description |
|---------|-----------|-------------|
| `go-board/blinky` | `blinky/` | Blink LED1 |
| `go-board/leds` | `leds/` | Turn on all four LEDs |
| `go-board/template` | `template/` | Minimal project template |

```sh
apio examples fetch go-board/leds -d leds
apio examples fetch go-board/template -d template
```

Build and upload any example:

```sh
cd leds    # or template
apio build
apio upload
cd blinky_basic
apio test
apio sim
```

List all available examples:

```sh
apio examples list | grep go-board
```
