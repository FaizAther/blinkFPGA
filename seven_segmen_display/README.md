# seven_segmen_display

Go board Apio project. Top module: `SevenSegmenDisplay` (`SevenSegmenDisplay.v`).

## Digit → segments (`a b c d e f g`)

Segment layout:

```text
     a
   f   b
     g
   e   c
     d
```

`1` **= segment ON** (paper / logical truth table). Fill this into Verilog; on the Go board the pins are usually **active-low** (drive `0` to light), so invert each bit for the FPGA outputs.

| Digit | a | b | c | d | e | f | g | `abcdefg` (1=on) | active-low hex `{a,b,c,d,e,f,g}` |
|------:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:----------------:|:----------------------------------:|
| 0 | 1 | 1 | 1 | 1 | 1 | 1 | 0 | `1111110` | `7'b0000001` (`7'h01`) |
| 1 | 0 | 1 | 1 | 0 | 0 | 0 | 0 | `0110000` | `7'b1001111` (`7'h4F`) |
| 2 | 1 | 1 | 0 | 1 | 1 | 0 | 1 | `1101101` | `7'b0010010` (`7'h12`) |
| 3 | 1 | 1 | 1 | 1 | 0 | 0 | 1 | `1111001` | `7'b0000110` (`7'h06`) |
| 4 | 0 | 1 | 1 | 0 | 0 | 1 | 1 | `0110011` | `7'b1001100` (`7'h4C`) |
| 5 | 1 | 0 | 1 | 1 | 0 | 1 | 1 | `1011011` | `7'b0100100` (`7'h24`) |
| 6 | 1 | 0 | 1 | 1 | 1 | 1 | 1 | `1011111` | `7'b0100000` (`7'h20`) |
| 7 | 1 | 1 | 1 | 0 | 0 | 0 | 0 | `1110000` | `7'b0001111` (`7'h0F`) |
| 8 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | `1111111` | `7'b0000000` (`7'h00`) |
| 9 | 1 | 1 | 1 | 1 | 0 | 1 | 1 | `1111011` | `7'b0000100` (`7'h04`) |
| A | 1 | 1 | 1 | 0 | 1 | 1 | 1 | `1110111` | `7'b0001000` (`7'h08`) |
| b | 0 | 0 | 1 | 1 | 1 | 1 | 1 | `0011111` | `7'b1100000` (`7'h60`) |
| C | 1 | 0 | 0 | 1 | 1 | 1 | 0 | `1001110` | `7'b0110001` (`7'h31`) |
| d | 0 | 1 | 1 | 1 | 1 | 0 | 1 | `0111101` | `7'b1000010` (`7'h42`) |
| E | 1 | 0 | 0 | 1 | 1 | 1 | 1 | `1001111` | `7'b0110000` (`7'h30`) |
| F | 1 | 0 | 0 | 0 | 1 | 1 | 1 | `1000111` | `7'b0111000` (`7'h38`) |

PCF pins: `S1_A`…`S1_G` (digit 1), `S2_A`…`S2_G` (digit 2).

## Controls (current design)

| Switch | Role |
|--------|------|
| SW1 | Increment operand `count1` (ones side) |
| SW2 | Increment operand `count2` (tens side) |
| SW3 | Show **sum** on the displays (`show_sum = 1`); operands kept |
| SW4 | Clear sum **view** (`show_sum = 0`); back to operands; counts unchanged |

Adder: `FourBitAddr` → `sum = count1 + count2` (wire). Displays mux operands vs sum digits.

## Learning notes

### `<=` vs `=` in one clocked `always` (the big bug)

**Symptom:** seven-seg patterns worked (combo decoder), but SW1/SW2 “did nothing.”

**Cause:** in the same `always @(posedge CLK)`, `count1`/`count2` were updated with **nonblocking** `<=` on SW1/SW2 and **blocking** `=` on SW3 (`count2 = sum / 10`, etc.).

Yosys kept a broken SW3-only update path and **deleted** the SW1/SW2 logic. In the netlist, `SW1`/`SW2` were **unused** (no cell read those ports); only SW3 enabled the count flops.

**Rule:** for a given `reg`, use **one** style in a clocked block — for sequential logic always **`<=`**. Do not mix `=` and `<=` on the same regs. Prefer computing next values from wires/`sum` on the RHS, not from another `<=` target in the same block.

Also: a module **output** (e.g. adder `.s(sum)`) must drive a **`wire`**, not a `reg`.

### Concat literals must be 1-bit wide

`{1,1,1,1,1,1,1}` is wrong: bare `1` is a **32-bit** integer. The concat is huge; assigning to 7 bits keeps the low bits of the **rightmost** literal → often `7'b0000001` → after active-low invert, **only segment g** lights (e.g. forced `4'd8`).

Use `{1'b1,1'b1,…}` or `7'b1111111`.

### Module-level `if` / `case` ≠ combo mux

Bare `if`/`case` at module scope is treated as **generate**: the condition must be **constant**. Runtime inputs belong in `always @(*)` / `always @(posedge CLK)` or a continuous `assign`.

`always` procedural assigns need a **`reg`** (e.g. `output reg` or an internal `reg` then `assign` out).

### Active-low Go board segments

Paper table is `1` = ON. Board pins light on **`0`**. Invert once in the decoder (`assign seven_seg_display = ~segs`) or at the pins — not both.

### One driver per net

Two `always` blocks writing the same `reg` → **multiply driven** (nextpnr error). Merge updates into **one** clocked `always`.

### Show sum without wiping operands

Don’t write the sum back into `count1`/`count2` if you still need the addends. Use a **`show_sum`** flag and mux display digits: SW3 sets the flag, SW4 clears it; counters stay put.

### Button edges

Count on a clean edge (register previous sample, compare). Level/`pressed` with blocking `=` is easy to get wrong; debounce helps (see `debounced_switch`).

## Commands

```sh
source ../venv/bin/activate
cd seven_segmen_display
apio build
apio upload
apio test
apio sim
```
