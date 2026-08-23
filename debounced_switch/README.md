# debounced_switch

Same toggle behavior as `../switch/`, but **SW1 is debounced** before edge detection. Top module: `Test` (`Switch.v`).

## What it does

Press **SW1** → LED1 toggles (same UX as `switch/`). Mechanical bounce on the raw switch is filtered out first.

## Architecture

```
  SW1 (noisy) --> [ DebouncedSwitch ] --> w_SW1 (clean) --> [ edge detect ] --> LED1
                         ^                                      ^
                        CLK                                      CLK
```

### Top module (`Switch.v`)

Identical toggle logic to `switch/`, but reads debounced `w_SW1` instead of raw `SW1`:

```verilog
DebouncedSwitch debounced_switch_inst (
    .CLK(CLK),
    .SW (SW1),
    .d_SW(w_SW1)
);

always @(posedge CLK) begin
    r_SW1 <= w_SW1;
    if (r_SW1 == 1'b0 && w_SW1 == 1'b1)
        r_LED1 <= ~r_LED1;
end
```

### Submodule (`DebouncedSwitch.v`)

Waits until SW is stable for **250000 clock cycles** (~10 ms at 25 MHz) before updating output:

```verilog
parameter c_DEBOUNCE_TIME = 250000;

if (SW !== r_SW1 && r_count < c_DEBOUNCE_TIME)
    r_count <= r_count + 1;        // input still bouncing — keep counting
else if (r_count == c_DEBOUNCE_TIME)
    r_SW1 <= SW;                   // stable long enough — accept new value
```

```
  raw SW   _/|_/|‾‾|_|‾‾‾‾‾‾‾‾‾‾‾‾
  d_SW     ___________/‾‾‾‾‾‾‾‾‾‾‾‾   (updates only after stable period)
```

## Why debounce?

Physical switches don't go cleanly 0→1. They **bounce** for milliseconds:

```
  ideal:  ___/‾‾‾‾
  real:   _/|_/|‾|_/|‾‾‾‾   (many fake edges)
```

Without debouncing, one press can toggle the LED multiple times.

## Files

| File | Purpose |
|------|---------|
| `Switch.v` | Top — instantiates debouncer + toggle logic |
| `DebouncedSwitch.v` | Reusable debounce module |
| `Switch_tb.v` | Simulation testbench |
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

## Project progression

| Project | What you learn |
|---------|----------------|
| `blinky_basic/` | Combinational: `assign LED = SW1 & SW2` |
| `switch/` | Edge detect on raw switch |
| `debounced_switch/` | Module instantiation + debouncing |
