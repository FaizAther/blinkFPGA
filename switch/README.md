# switch

Go board project: **toggle LED1 on each SW1 press** (rising edge). Top module: `Test` (`Switch.v`).

## What it does

Press **SW1** once → LED1 toggles. Press again → toggles back. Holding or releasing SW1 alone does nothing extra.

| Action | LED1 |
|--------|------|
| Start | off |
| SW1 press (0 → 1) | toggle |
| SW1 held | no change |
| SW1 release | no change |
| Next press | toggle again |

## How it works

### Edge detection (sequential)

The switch is a **level** signal; we want one action per **press**. Store the previous switch state and compare:

```verilog
always @(posedge CLK) begin
    r_SW1 <= SW1;
    if (r_SW1 == 1'b0 && SW1 == 1'b1)
        r_LED1 <= ~r_LED1;   // rising edge: was 0, now 1
end
assign LED1 = r_LED1;
```

```
  SW1  ____/‾‾‾‾\________________/‾‾‾‾\____
  r_SW1 ____/‾‾‾‾\________________/‾‾‾‾\____  (one cycle delayed)
              ^                      ^
           toggle                 toggle
  LED1 ______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\___________
```

On each clock edge:
- `r_SW1` holds **last** cycle's SW1
- If last was 0 and current is 1 → user just pressed → flip LED

### Why clock SW1, not use it as a clock?

```verilog
always @(posedge CLK, SW4)   // BAD — not synthesizable
```

Use `always @(posedge CLK)` and sample switches inside. See `learning/README.2.md`.

## Files

| File | Purpose |
|------|---------|
| `Switch.v` | Top design |
| `Switch_tb.v` | Sim: press / hold / release / toggle checks |
| `Switch_tb.gtkw` | GTKWave layout |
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

## Learnings

- **Sequential edge detect** — remember previous input, react on 0→1
- **Sample buttons on CLK** — don't clock from a switch
- Real switches **bounce** — see `../debounced_switch/` for filtering
