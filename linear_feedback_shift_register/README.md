# linear_feedback_shift_register

3-bit **linear feedback shift register (LFSR)** on the Go board. Top module: `LinearFeedbackShiftRegister`.

Assumes basics from `../learning/README.1.md` and `../learning/README.2.md`.

---

## What it does

A 3-bit register shifts once per **second** (slowed from 25 MHz so LED patterns are visible). Feedback is **XNOR** of bits `[2]` and `[1]`, shifted into bit `[0]`.

| LED | Register bit |
|-----|----------------|
| LED1 | `[0]` (LSB) |
| LED2 | `[1]` |
| LED3 | `[2]` (MSB) |

```
  [2] LED3  <--- old [1]
  [1] LED2  <--- old [0]
  [0] LED1  <--- XNOR([2], [1])
```

On the board you should see the 3-bit pattern change about once per second.

---

## What is an LFSR?

A **linear feedback shift register** is a shift register where the **input bit** comes from **XOR/XNOR of selected taps** inside the register — not from an external pin.

| | Shift register (`../shift_register/`) | LFSR (this project) |
|---|--------------------------------------|---------------------|
| New bit source | `SW1` (external) | Feedback from register |
| Pattern | Whatever you shift in | Pseudo-random sequence |
| Typical use | Serial load | PRNG, scrambling, counters |

```
  Shift register:
    SW1 -->| shift |--> LEDs

  LFSR:
           +-- XNOR(taps) --+
           |                |
           +---[ FF chain ]-+--> LEDs
```

---

## Core logic

```verilog
parameter c_CLKS_PER_SEC = 25000000;   // 25 MHz -> 1 s
reg [24:0] r_count = 0;

r_ShiftRegister <= {
    r_ShiftRegister[1],                          // -> bit [2]
    r_ShiftRegister[0],                          // -> bit [1]
    r_ShiftRegister[2] ~^ r_ShiftRegister[1]     // -> bit [0]
};
```

---

## Concatenation — which bit is `[0]`?

In `{ a, b, c }` Verilog packs **left = MSB**, **right = LSB (bit 0)**:

```
  {  LEFT (MSB)  ,  middle  ,  RIGHT (LSB)  }
       [2]            [1]          [0]
      LED3           LED2          LED1
```

**Rule:** bit `[0]` is always the **last (rightmost)** entry in `{ }`.

Same as `3'b210` means bit2=2, bit1=1, bit0=0.

---

## XNOR feedback

These are **equivalent**:

```verilog
~(r_ShiftRegister[2] ^ r_ShiftRegister[1])
r_ShiftRegister[2] ~^ r_ShiftRegister[1]
r_ShiftRegister[2] ^~ r_ShiftRegister[1]   // also XNOR
```

| Operator | Name | Result when bits equal? |
|----------|------|-------------------------|
| `^` | XOR | 0 |
| `~^` or `^~` | XNOR | 1 |

XNOR outputs 1 when both taps match, 0 when they differ.

---

## 1 second delay (visible LEDs)

At **25 MHz**, one second = **25,000,000** clock cycles. Without slowing down, the LFSR steps millions of times per second and LEDs look static or blurred.

```verilog
always @(posedge CLK) begin
    if (r_count == c_CLKS_PER_SEC - 1) begin
        r_count <= 0;
        r_ShiftRegister <= { ... };   // shift once per second
    end else
        r_count <= r_count + 1;
end
```

| Clock | Cycles per second | Counter width |
|-------|-------------------|---------------|
| 25 MHz | 25_000_000 | 25 bits (`[24:0]`) |

Same idea as debounce counter in `../debounced_switch/` — count clocks, act when limit reached.

---

## Register initialization

Use `=` at declaration, **not** `<=`:

```verilog
reg [2:0] r_ShiftRegister = 3'b001;   // OK
reg [2:0] r_ShiftRegister <= 3'b001;  // WRONG — syntax error
```

- `=` — initial value (simulation; may become power-on state on FPGA)
- `<=` — only inside clocked `always` blocks

---

## Sequential vs combinational

| Part | Type | Code |
|------|------|------|
| LED outputs | Combinational | `assign LED1 = r_ShiftRegister[0]` |
| Shift + counter | Sequential | `always @(posedge CLK)` with `<=` |

---

## Shift direction matters

Swapping concatenation order changes **which end** gets feedback:

```verilog
// Feedback into bit [0] (this project):
{ r[1], r[0], r[2] ~^ r[1] }

// Feedback into bit [2]:
{ r[2] ~^ r[1], r[0], r[1] }
```

Same taps, different direction — sequence on LEDs differs.

---

## `SW1` unused

`SW1` is declared but not connected in the current design. The LFSR runs free on `CLK`. Options later: gate shifts, load seed on button press, or remove the port.

---

## Keyword cheat sheet

| Keyword / syntax | Meaning |
|------------------|---------|
| `{ a, b, c }` | Concatenate; rightmost = bit 0 |
| `~^` | XNOR |
| `^` | XOR |
| `parameter` | Named constant (`c_CLKS_PER_SEC`) |
| `reg [2:0]` | 3-bit register |

---

## Files

| File | Purpose |
|------|---------|
| `LinearFeedbackShiftRegister.v` | LFSR + 1 s delay counter |
| `LinearFeedbackShiftRegister_tb.v` | Simulation testbench |
| `go-board.pcf` | Pin constraints |
| `apio.ini` | Apio config |

---

## Commands

```sh
source ../venv/bin/activate
cd linear_feedback_shift_register
apio build
apio upload
apio test
apio sim
```

---

## Related projects

| Project | Idea |
|---------|------|
| `../shift_register/` | Shift in `SW1` each clock (no feedback) |
| `../debounced_switch/` | Counter-based timing (debounce) |

---

## Quick reference

```
LFSR feedback     ->  new_bit = tap[i] ~^ tap[j]
Bit [0] in { }    ->  last entry (right)
Slow to 1 Hz      ->  count 25_000_000 @ 25 MHz
Init reg          ->  reg x = value;  (not <=)
Same as XNOR      ->  ~(a ^ b)  ==  a ~^ b
```
