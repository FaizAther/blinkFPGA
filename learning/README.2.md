# FPGA / Verilog learning notes (part 2)

New concepts from **switch**, **debounced_switch**, **shift_register**, and **linear_feedback_shift_register**. See `README.1.md` for basics.

---

## Edge detection

Detect a **0 → 1 transition** (button press), not "switch is high".

```verilog
reg r_SW1 = 0;

always @(posedge CLK) begin
    r_SW1 <= SW1;                        // remember last cycle
    if (r_SW1 == 1'b0 && SW1 == 1'b1)    // rising edge
        r_LED1 <= ~r_LED1;
end
```

```
  SW1   ____/‾‾‾‾\____________/‾‾‾‾\____
  r_SW1 ____/‾‾‾‾\____________/‾‾‾‾\____   (delayed copy)
             ^                    ^
          0->1 seen            0->1 seen
          toggle               toggle
```

| Signal | Role |
|--------|------|
| `SW1` | Current switch (level) |
| `r_SW1` | Previous switch (stored in FF) |
| `r_SW1==0 && SW1==1` | Rising edge this clock |

C analogy: not `if (button)` every loop — detect `!was_pressed && pressed`.

---

## Sample switches on CLK (don't clock from SW)

```verilog
// BAD — not synthesizable
always @(posedge CLK, SW4) ...

// GOOD
always @(posedge CLK)
    if (SW4) ...
```

| | Switch as clock | Sample on CLK |
|---|----------------|---------------|
| Synthesis | Fails / unreliable | Works |
| Bounce | Multiple false edges | One sample per clock |
| Timing | Async — hard to analyze | Sync — standard FF input |

Buttons are **level** signals. Your logic should be **edge-triggered** (clocked FFs).

---

## Switch bounce and debouncing

Real switches chatter before settling:

```
  ideal:  ___/‾‾‾‾‾‾
  real:   _/|_/|‾|_/|‾‾‾‾‾‾
```

**Debouncing** — wait until input is stable for N clock cycles before accepting a change:

```verilog
parameter c_DEBOUNCE_TIME = 250000;   // ~10 ms @ 25 MHz

if (SW !== r_SW1 && r_count < c_DEBOUNCE_TIME)
    r_count <= r_count + 1;           // still changing — wait
else if (r_count == c_DEBOUNCE_TIME)
    r_SW1 <= SW;                      // stable — update
```

```
  raw SW  _/|_/|‾‾|_|‾‾‾‾‾‾‾‾
  clean   _________/‾‾‾‾‾‾‾‾   (one clean edge after settle time)
```

---

## Module instantiation (submodules)

Split design into reusable blocks:

```verilog
module DebouncedSwitch (
    input  wire CLK,
    input  wire SW,
    output wire d_SW
);
    ...
endmodule
```

Use it in the top module:

```verilog
wire w_SW1;

DebouncedSwitch debounced_switch_inst (
    .CLK (CLK),
    .SW  (SW1),
    .d_SW(w_SW1)
);
```

| Keyword | Meaning |
|---------|---------|
| `module` | Define a block (like a C function / class) |
| instance name | `debounced_switch_inst` — label for this copy |
| `.port(signal)` | Wire top-level signal to submodule port |
| `wire` | Connection between modules |

Hierarchy:

```
  Test (top)
    └── DebouncedSwitch debounced_switch_inst
          └── registers + counter inside
```

---

## `parameter`

Compile-time constant (like `#define` or `const`):

```verilog
parameter c_DEBOUNCE_TIME = 250000;
```

Used to size counters and set timing without magic numbers scattered in code.

---

## `!==` vs `!=`

| Operator | Meaning |
|----------|---------|
| `==` / `!=` | Logical compare (unknowns can become `x`) |
| `===` / `!==` | **Case equality** — bit-exact, includes `x` and `z` |

In testbenches:

```verilog
if (LED1 !== 1'b1)   // correct: compare to 1-bit value
if (LED1 !== 0'b1)   // ERROR: 0-bit width — illegal
```

Width goes **before** `'`: `1'b1` = one bit, value 1.

---

## Synthesizable vs simulation-only

| Synthesizes to FPGA | Simulation only |
|---------------------|-----------------|
| `always @(posedge CLK)` | `initial`, `#delay` |
| `assign`, `module` | `$display`, `$fatal`, `$finish` |
| `parameter` | `$dumpvars` (waves) |

Testbench delays (`#10`) and `$display` never become hardware.

---

## Testbench tips (from today)

```verilog
`timescale 100 ns / 10 ns   // #1 = 100 ns

reg CLK = 0;
always #0.5 CLK = ~CLK;     // must drive CLK if design uses it

SW1 = 1;                    // use = in initial, not <=
repeat (2) @(posedge CLK);  // wait for clock edges

$display("LED1=%b", LED1);  // BEFORE $fatal — fatal stops sim
if (LED1 !== 1'b1) $fatal(1, "...");
```

Check must match design intent — `SW1 & SW2` gives LED=1 when both on, not off.

---

## Build errors seen today

| Error | Cause | Fix |
|-------|-------|-----|
| `non-synthesizable event list` | `@(posedge CLK, SW4)` | Clock only: `@(posedge CLK)` |
| `Sized constant must have size > 0` | `0'b1` instead of `1'b1` | Put width before `'` |
| `$display` never prints | Placed after `$fatal` | Print before check |
| Sim fails before GTKWave | `$fatal` in testbench | Fix test or use `` `ifdef APIO_SIM `` |

---

## GTKWave warnings

```
GLIBC_2.38 / libgvfsdbus.so   → bundled GTK vs system GIO (harmless if waves load)
libGL / swrast                → software rendering fallback (usually OK)
```

Fix for GIO noise: `GIO_MODULE_DIR=/nonexistent` in oss-cad-suite gtkwave launcher (may reset on `apio packages install --force`).

Zoom in to see edges — full-run view makes CLK look like a solid bar.

---

## Shift register (concatenation)

Shift bits each clock by assigning a **new concatenated value**:

```verilog
reg [2:0] r = 3'b000;

always @(posedge CLK)
    r <= { r[2:0], SW1 };   // shift left: SW1 enters bit [0]
```

In `{ a, b, c }` Verilog packs **left = MSB**, **right = LSB (bit 0)**:

```
  {  LEFT (MSB)  ,  middle  ,  RIGHT (LSB)  }
       [2]            [1]          [0]
      LED3           LED2          LED1
```

**Rule:** bit `[0]` is always the **last (rightmost)** entry in `{ }`.

Same as `3'b210` means bit2=2, bit1=1, bit0=0.

| Keyword / syntax | Meaning |
|------------------|---------|
| `{ a, b, c }` | Concatenate; rightmost = bit 0 |
| `r[2:0]` | 3-bit slice (bits 2 down to 0) |

---

## Linear feedback shift register (LFSR)

A **linear feedback shift register** is a shift register where the **input bit** comes from **XOR/XNOR of selected taps** inside the register — not from an external pin.

| | Shift register | LFSR |
|---|----------------|------|
| New bit source | External pin (`SW1`) | Feedback from register |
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

3-bit example — feedback into bit `[0]`:

```
  [2] LED3  <--- old [1]
  [1] LED2  <--- old [0]
  [0] LED1  <--- XNOR([2], [1])
```

```verilog
r_ShiftRegister <= {
    r_ShiftRegister[1],                        // -> bit [2]
    r_ShiftRegister[0],                        // -> bit [1]
    r_ShiftRegister[2] ~^ r_ShiftRegister[1]   // -> bit [0]
};
```

**Shift direction matters** — swapping concatenation order changes which end gets feedback:

```verilog
// Feedback into bit [0]:
{ r[1], r[0], r[2] ~^ r[1] }

// Feedback into bit [2]:
{ r[2] ~^ r[1], r[0], r[1] }
```

Same taps, different direction — sequence on LEDs differs.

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

## Slow timing for visible LEDs (1 second delay)

At **25 MHz**, one second = **25,000,000** clock cycles. Without slowing down, an LFSR steps millions of times per second and LEDs look static or blurred.

```verilog
parameter c_CLKS_PER_SEC = 25000000;
reg [24:0] r_count = 0;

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

Same idea as debounce counter — count clocks, act when limit reached.

---

## Register initialization (reminder)

Use `=` at declaration, **not** `<=`:

```verilog
reg [2:0] r_ShiftRegister = 3'b001;   // OK
reg [2:0] r_ShiftRegister <= 3'b001;  // WRONG — syntax error
```

- `=` — initial value (simulation; may become power-on state on FPGA)
- `<=` — only inside clocked `always` blocks

---

## Sequential vs combinational (LFSR example)

| Part | Type | Code |
|------|------|------|
| LED outputs | Combinational | `assign LED1 = r_ShiftRegister[0]` |
| Shift + counter | Sequential | `always @(posedge CLK)` with `<=` |

---

## Keyword cheat sheet (new)

| Keyword | What |
|---------|------|
| `parameter` | Named constant |
| `wire` | Connection between logic or modules |
| `module` / `endmodule` | Block definition |
| `.port(sig)` | Port map at instantiation |
| `!==` | Case-equal compare (testbenches) |
| `1'b0` / `1'b1` | 1-bit binary literal |
| `@(posedge CLK)` | Synthesize-able clock edge |
| `{ a, b, c }` | Concatenate; rightmost = bit 0 |
| `^` | XOR |
| `~^` / `^~` | XNOR |
| `reg [2:0]` | 3-bit register |
| `$display` | Print to terminal (sim) |
| `$fatal` | Stop sim with error |
| `$dumpvars` | Record waves for GTKWave |
| `` `timescale `` | Sim time unit |
| `#N` | Delay N time units (sim only) |

---

## Project map

```
blinky_basic/                  combinational: LED = SW1 & SW2
switch/                        sequential: toggle LED on SW1 rising edge
debounced_switch/              submodule + debounce, then same toggle logic
blinky/                        counters, combo + sequential mixed
shift_register/                shift SW1 into register each clock
linear_feedback_shift_register/  LFSR with XNOR feedback, 1 s delay
```

---

## Quick reference

```
Button press detect   →  r_prev <= in;  if (!r_prev && in) ...
Debounce              →  count stable cycles before accepting change
Submodule             →  ModuleName inst (.port(wire), ...);
Don't                 →  always @(posedge SW)
Do                    →  always @(posedge CLK) sample SW inside
TB clock              →  always #0.5 CLK = ~CLK;
Compare               →  if (out !== 1'b1)  not 0'b1
Bit [0] in { }        →  last entry (right)
LFSR feedback         →  new_bit = tap[i] ~^ tap[j]
Same as XNOR          →  ~(a ^ b)  ==  a ~^ b
Slow to 1 Hz          →  count 25_000_000 @ 25 MHz
Init reg              →  reg x = value;  (not <=)
```
