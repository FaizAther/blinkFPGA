# blinky

Apio project for the [Nandland Go board](https://www.nandland.com/goboard/). Top module: `Test` (`Blinky.v`).

## What it does

| LED | Behavior |
|-----|----------|
| **LED1** | Off when **SW1 and SW2** are both pressed; on otherwise (`~(SW1 & SW2)`) |
| **LED2** | Blinks when LED1 is on, using counter bit 24 (~3 min at 25 MHz) |
| **LED3** | Toggles on counter bit 25 (slower than LED2) |
| **LED4** | Toggles each time **SW4** is pressed then released |

### Logic blocks

**Counter (sequential)** — 33-bit register clocked at 25 MHz:

```verilog
always @(posedge CLK)
    counter <= counter + 1;
```

**LED1 (combinational)** — both switches must be pressed to turn LED1 off:

```verilog
assign LED1 = ~(SW1 & SW2);
```

**LED2 / LED3 (combinational)** — tap high bits of the counter for slow blinks:

```verilog
assign LED2 = ~LED1 & counter[24];
assign LED3 = counter[25];
```

**LED4 (sequential)** — edge-detected toggle on SW4 release:

1. While SW4 is pressed, set `r_LED4`.
2. When SW4 is released and `r_LED4` was set, flip `r_LED4_state` (drives LED4).

SW4 is sampled on `posedge CLK`, not used as a clock.

## Files

| File | Purpose |
|------|---------|
| `Blinky.v` | Design |
| `Blinky_tb.v` | Simulation testbench |
| `Blinky_tb.gtkw` | GTKWave layout |
| `go-board.pcf` | Pin constraints (LEDs, switches, CLK) |
| `apio.ini` | Board and top-module config |

## Commands

```sh
source ../venv/bin/activate
apio build
apio upload
apio test
apio sim
```
