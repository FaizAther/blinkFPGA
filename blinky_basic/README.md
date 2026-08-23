# blinky_basic

Simplified Go board project. Top module: `Test` (`Blinky.v`).

## What it does

| Input | Effect |
|-------|--------|
| **SW1 + SW2** both on | **LED1** on |
| Otherwise | LED1 off |

**LED2, LED3, LED4** are always off.

### Logic

**Counter** — increments every clock (not wired to any LED yet):

```verilog
always @(posedge CLK)
    counter <= counter + 1;
```

**LED1 (combinational)** — AND of both switches:

```verilog
assign LED1 = SW1 & SW2;
```

Pure combinational demo: no blinking, no button-toggle state machine.

## Files

| File | Purpose |
|------|---------|
| `Blinky.v` | Design |
| `Blinky_tb.v` | Testbench (checks LED1 vs switch combinations) |
| `go-board.pcf` | Pin constraints |
| `apio.ini` | Board config |

## Commands

```sh
source ../venv/bin/activate
apio build
apio upload
apio test
apio sim
```
