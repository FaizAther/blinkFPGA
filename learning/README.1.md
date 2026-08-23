# FPGA / Verilog learning notes

Notes from Nandland Go board + Apio. Written for a C background.

---

## HDL vs C

Verilog **describes hardware**, not a program that runs step-by-step.

| C | Verilog / FPGA |
|---|----------------|
| Variables on the stack | `reg` can become flip-flops or latches; `wire` = connections |
| Loop / sequential code | Parallel logic; counters + clock edges replace loops |
| `gcc` + run | `apio build` + `apio upload` (flash a circuit) |
| `main()` | `module` with `input` / `output` ports |

Everything in the design exists **at once**. Clocked blocks update on clock edges; `assign` is continuous.

---

## Combinational vs sequential

These are the two kinds of digital logic. Almost every design mixes both.

| | Combinational | Sequential |
|---|---------------|------------|
| Memory? | **No** — output depends only on **current inputs** | **Yes** — has state (FFs / sometimes latches) |
| When it updates | Immediately when inputs change | On **clock edges** (usually) |
| Verilog | `assign`, or `always @(*)` with `=` | `always @(posedge CLK)` with `<=` |
| C analogy | Pure function: `return a & b;` | Variable that persists: `x = x + 1;` each tick |

### Combinational (no memory)

```verilog
assign LED1 = SW1 & SW2;
```

```
  SW1 ----+
          | AND |---- LED1     // no clock, no storage
  SW2 ----+

  Inputs change --> output updates (after tiny gate delay)
```

Same idea in an `always` block (still combo if every path assigns):

```verilog
always @(*) begin
    LED1 = SW1 & SW2;
end
```

### Sequential (has memory / clock)

```verilog
always @(posedge CLK)
    counter <= counter + 1;
```

```
            +-----+
  CLK ----->| FF  |---- counter
  (logic)-->|     |
            +-----+

  Only on rising CLK:  counter := counter + 1
  Between edges:       counter HOLDS
```

### Together (typical design)

```
  switches --> [ combinational ] --+
                                   |
                                   v
                                 [ FFs ] ----> LEDs / next state
                                   ^
  CLK -----------------------------+
```

Example from blinky ideas:

```verilog
// Combinational
assign LED1 = SW1 & SW2;

// Sequential
always @(posedge CLK)
    counter <= counter + 1;

// Mix: combo reads sequential state
assign LED3 = counter[25];
```

### How they connect to other notes

| Topic | Combinational | Sequential |
|-------|---------------|------------|
| Assignment | `=` / `assign` | `<=` in clocked `always` |
| Trigger | any input change | edge (posedge CLK) |
| Storage | none (or accidental latch) | flip-flops |
| Sensitivity | `always @(*)` | `always @(posedge CLK)` |

**Rule of thumb:** if you need to **remember** something across time → sequential (clocked FF). If the output is only a **function of inputs right now** → combinational.

---

## `<=` vs `=` (blocking vs non-blocking)

These are **both assignments**. They differ in **when** the left-hand side updates.

| Context | Use | Name |
|---------|-----|------|
| `always @(posedge CLK)` | **`<=`** | non-blocking |
| `assign ...` | **`=`** | continuous |
| `always @(*)` combinational | **`=`** | blocking |
| `initial` in a testbench | **`=`** | blocking (stimulus) |

### Non-blocking `<=` (clocked / flip-flops)

```verilog
always @(posedge CLK) begin
    a <= b;
    c <= a;   // c gets OLD a — pipelined
end
```

All RHS use **old** values first. All LHS update **together** at the end of the time step.

```
Before clock edge:     a=0  b=1  c=?

                       +---------------+
  posedge CLK -------> | read ALL RHS  |  (a_old=0, b=1)
                       | then write    |
                       | a<=b   c<=a   |
                       +---------------+

After clock edge:      a=1  c=0     <-- c got OLD a, not new a
```

Matches real hardware: every flip-flop samples previous state on the same clock edge.

C-ish mental model:

```c
tmp_a = b;
tmp_c = a;   // old a
a = tmp_a;
c = tmp_c;
```

### Blocking `=` (combinational / testbench)

```verilog
always @(*) begin
    a = b;
    c = a;   // c gets NEW a (= b)
end
```

Runs top-to-bottom like C. Each line finishes before the next.

```
  a = b;     // a becomes b NOW
  c = a;     // c sees the NEW a

  time ---->   a=b ----> c=a(new)
               |_______________|
               sequential, like C
```

```verilog
assign LED1 = SW1 & SW2;   // continuous wire — always use =
```

### Golden rules

1. **Clocked sequential** → `<=`
2. **Combinational** (`assign` / `always @(*)`) → `=`
3. **Never mix** `=` and `<=` to the same `reg` in ways that confuse intent
4. **Testbench `initial`** → drive inputs with `=`

### Why `=` in a clocked block is bad

```verilog
// BAD
always @(posedge CLK) begin
    a = b;
    c = a;   // sim may see new a; synth may build different hardware
end
```

Simulation and synthesis can disagree → hard bugs.

---

## Level trigger vs edge trigger

**Trigger** = *when* the circuit reacts to a signal.

| | Level-triggered | Edge-triggered |
|---|-----------------|----------------|
| Reacts while | Signal stays **high** (or low) | Signal **changes** (0→1 or 1→0) |
| Window | Whole time level is held | Instant of the transition |
| Typical hardware | Latch, async logic, some IRQ lines | Flip-flop, most FPGA clocks |
| Verilog look | `always @(en or d)` + `if (en)` | `always @(posedge CLK)` |

### Picture

```
Level (active-high):
  EN   _____/------------\_____
            |<-- react ->|         // sensitive for entire high period

Edge (rising):
  CLK  ____/---\___/---\___
           ^       ^               // react only at these moments
```

Same idea with both edges labeled:

```
  CLK  ____/----\____/----\____
           ^    v    ^    v
        posedge   negedge
         (0->1)    (1->0)
```

### Edge-triggered (preferred for clocks)

```verilog
always @(posedge CLK)    // rising edge only
    q <= d;

always @(negedge CLK)    // falling edge only
    q <= d;
```

One sample per edge. Stable, easy to time. This is how almost all FPGA sequential logic should work.

C analogy: “on interrupt rising edge, read the pin once” — not “while the pin is high, keep reading forever.”

### Level-triggered

```verilog
// While EN is high, q follows d (transparent latch behavior)
always @(en or d)
    if (en)
        q = d;
```

While the level is active, inputs can keep changing the output. That “open window” is why latches are harder to time than FFs.

Buttons/switches are **level** signals in the physical world (held down = high). You usually **sample them on a clock edge** so your design stays edge-triggered:

```verilog
always @(posedge CLK)
    if (SW4)           // SW4 is a level; sampled only on CLK edge
        r_LED4 <= 1'b1;
```

Don’t use a switch as a clock (`always @(posedge SW4)`) — bounce and async timing make that unreliable. Sample on `CLK` instead.

### How this maps to latches / FFs

| Trigger style | Storage device |
|---------------|----------------|
| Edge-triggered clock | Flip-flop |
| Level-sensitive enable | Latch |

Same idea, different words: **edge → FF**, **level → latch**.

---

## Latches vs flip-flops

Both store state. They **sample** differently (edge vs level — see above).

| | Flip-flop (FF) | Latch |
|---|----------------|-------|
| When it captures | On **clock edge** (usually rising) | While enable is **level-high** (transparent) |
| How you write it | `always @(posedge CLK)` | Incomplete `always @(*)` / level-sensitive enable |
| Preferred on FPGAs? | **Yes** | Usually **no** (infer accidentally) |
| Timing | Predictable, edge-aligned | Harder; transparent windows |

### Flip-flop (what you want)

```verilog
reg q;
always @(posedge CLK)
    q <= d;          // sample d only on rising edge
```

```
  CLK  ____/---\___/---\___
  D    ______1_______0_____
  Q    ______0_______1_____
           ^       ^
        sample  sample
```

C analogy: update once per “interrupt / tick”, not continuously while a flag is set.

Your counter is flip-flops:

```verilog
always @(posedge CLK)
    counter <= counter + 1;
```

Each bit of `counter` is typically one FF.

### Latch (usually accidental)

A latch holds its value when not “enabled”. Synthesis creates one when combinational logic **doesn’t assign in every path**:

```verilog
// BAD — incomplete if → latch inferred for q
always @(*) begin
    if (en)
        q = d;       // when en=0, q keeps old value → LATCH
end
```

**Transparent vs hold** — the two modes of a level-triggered latch:

```
         opaque     TRANSPARENT      HOLD (opaque again)
  EN   ________/---------------\________________
  D    ________XXXXX_X_XXXXX____________________
  Q    ________XXXXX_X_XXXXX--------------------
               |<- Q copies D ->|<-- Q frozen -->|
```

Walkthrough:

```
  time --->

  1) EN low (before the pulse)
     EN=0, if (en) is false → code does NOT assign q
     Q keeps whatever it had. Latch is opaque (closed).

  2) EN high  <----- transparent window -----
     EN=1, if (en) is true → q = d continuously
     Whatever D does, Q follows it (like a wire).
     That is why D is drawn as XXXXXXX and Q matches.

  3) EN falls back low
     if (en) false again → stop writing q
     Q freezes at the LAST value of D  (drawn as ------)
     Latch is holding. D can change later; Q ignores it.
```

Compare to a flip-flop:

```
  Latch:   open the gate WHILE EN is high; Q follows D the whole time
  FF:      peek at D only at the CLOCK EDGE; ignore D the rest of the time

  Latch window:  |################|     (whole high pulse)
  FF window:     ^                       (one instant)
```

C analogy:

```c
// Latch (level) — while button held, out = in; when released, remember last
if (en) q = d;          // en still true? keep updating

// FF (edge) — only on the rising interrupt
on_rising_edge(clk) { q = d; }
```

Fix: always assign (default), or use a clocked FF:

```verilog
// Combinational — always assign
always @(*) begin
    q = 1'b0;        // default
    if (en)
        q = d;
end

// Or sequential FF (preferred for state)
always @(posedge CLK)
    if (en)
        q <= d;
```

### Level-sensitive “intentional” latch (avoid unless you know why)

```verilog
always @(en or d)
    if (en)
        q = d;       // transparent while en=1
```

FPGAs are built around FFs. Latches are easy to create by mistake and hard to time.

### How to remember

| Code pattern | Hardware |
|--------------|----------|
| `always @(posedge CLK) ... <= ...` | Flip-flops |
| `assign out = ...` | Pure combinational (no storage) |
| `always @(*)` with **all** paths assigned | Combinational |
| `always @(*)` with **missing** assignment | **Latch** (bad) |

`reg` in Verilog does **not** mean “flip-flop”. It means “can be assigned in a procedural block”. Synthesis decides FF / latch / combo from the coding style.

---

## Registers and bit width

```verilog
reg [23:0] counter;   // 24 bits (23 down to 0)
reg [96:0] counter;   // 97 bits — [N:0] has N+1 bits
```

- Language: no practical max width.
- Go board (iCE40 HX1K): ~1280 FFs — each counter bit ≈ one FF.
- `assign LED = counter[23]` toggles every 2²³ clocks.

---

## Sensitivity lists

```verilog
always @(inp1 or inp2)   // any change (0→1 or 1→0)
always @(posedge CLK)    // rising edge only → FF
always @(negedge CLK)    // falling edge
always @(*)              // modern combo; auto inputs
```

```
  inp1  ___/---\_______/---\___
  inp2  _______/---\___________
           ^   ^   ^   ^
           |___|___|___|   <-- @(inp1 or inp2) fires on ANY of these
```

`@(inp1 or inp2)` is **not** “when high” — any transition.

---

## Constraints: PCF vs SDC

| File | Toolchain | Purpose |
|------|-----------|---------|
| **`.pcf`** | Apio / iCE40 | Pin mapping: `set_io LED1 56` |
| **`.sdc`** | iCEcube2, Xilinx, etc. | Timing: `create_clock` |

Go board + Apio uses **`go-board.pcf`**. `timing.sdc` is ignored unless:

```ini
nextpnr-extra-options =
    --sdc timing.sdc
```

iCE40 alternatives:

```pcf
set_frequency CLK 25
```

```ini
nextpnr-extra-options =
    --freq 25
```

Clock the oscillator, not a switch:

```tcl
create_clock -period 40.0 -name CLK [get_ports {CLK}]   # 40 ns = 25 MHz
```

---

## Build flow (Apio)

```
Blinky.v  →  Yosys (synth)  →  nextpnr + .pcf  →  icepack  →  iceprog upload
```

---

## Testbench

Simulation-only wrapper around the DUT.

| Piece | Role |
|-------|------|
| `*_tb.v` | Stimulus, checks, `$finish` |
| `$dumpvars(0, tb)` | Record waves to `.vcd` |
| `UUT` | Instance under test |
| `apio test` | Batch; `$fatal` on fail |
| `apio sim` | Run + GTKWave |

### Printing values

```verilog
$display("SW1=%b SW2=%b LED1=%b", SW1, SW2, LED1);
```

Put `$display` **before** `$fatal` — `$fatal` stops the sim.

Literals: `1'b0` / `1'b1` (width before `'`). `0'b1` is illegal (zero width).

Drive TB inputs with `=` in `initial`, not `<=`.

### Checks must match the design

```verilog
assign LED1 = SW1 & SW2;
// both switches on → LED1 = 1
if (LED1 !== 1'b1) $fatal(...);   // expect 1, not 0
```

| SW1 | SW2 | LED1 (`&`) |
|-----|-----|------------|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

Apio defines `APIO_SIM=1` during sim:

```verilog
`ifdef APIO_SIM
  assign LED2 = counter[4];
`else
  assign LED2 = counter[24];
`endif
```

Do **not** call `$dumpfile()` in Apio TBs.

---

## Sim clock and `timescale`

```verilog
`timescale 100 ns / 10 ns
//          time unit / precision

reg CLK = 0;
always #0.5 CLK = ~CLK;
```

```
  time unit = 100 ns
  #0.5 = 0.5 x 100 ns = 50 ns per toggle

  CLK  ___/----\____/----\____
          | 50 | 50 |
          |<--100ns>|     = one period = 10 MHz
```

| Step | Calculation |
|------|-------------|
| `#0.5` | 0.5 × 100 ns = **50 ns** per toggle |
| Period | 2 × 50 ns = **100 ns** |
| Frequency | **10 MHz** |

Real Go board: **25 MHz** (40 ns). Match with `#0.2` half-period.

`#` delays are simulation-only — not synthesised.

---

## GTKWave

| File | What |
|------|------|
| `_build/default/*_tb.vcd` | Waveform data |
| `*_tb.gtkw` | Viewer layout (signals, zoom) |

Zoom in (e.g. 0–5000 ns) to see edges. Full-run view makes CLK look solid. High counter bits need millions of cycles to toggle.

**File → Write Save File** keeps your `.gtkw`.

---

## Go board setup (quick)

```sh
python3 -m venv venv && source venv/bin/activate
pip install apio && apio packages install
apio drivers install ftdi
groups | grep plugdev   # sudo usermod -aG plugdev $USER
apio examples fetch go-board/blinky -d blinky
cd blinky && apio build && apio upload
```

USB product should be `Dual RS232-HS` (not `--unavail--`) — needs `plugdev`.

---

## File cheat sheet

| File | Purpose |
|------|---------|
| `Blinky.v` | Design (synthesised) |
| `Blinky_tb.v` | Simulation testbench |
| `Blinky_tb.gtkw` | GTKWave UI config |
| `go-board.pcf` | Pin constraints |
| `apio.ini` | Board, top module, default TB |
| `timing.sdc` | Ignored by default on iCE40/Apio |

---

## Quick reference card

```
Combinational       →  assign y = a & b;   // no memory, now
Sequential          →  always @(posedge CLK) q <= d;  // memory, on edge
Edge-triggered      →  always @(posedge CLK)  q <= d;     // flip-flop
Level-triggered     →  react while signal held high/low   // latch-like
Clocked state       →  always @(posedge CLK)  q <= d;     // flip-flop
Combo logic         →  assign y = a & b;      // or always @(*) with =
Incomplete if       →  latch (usually a bug)
Sample buttons      →  if (SW) on posedge CLK — don't clock from SW
TB stimulus         →  initial + = + #delay + $display / $fatal
Pins                →  .pcf
Timing (iCE40)      →  set_frequency / --freq  (SDC optional via nextpnr)
```
