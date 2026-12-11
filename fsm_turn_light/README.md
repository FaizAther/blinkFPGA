# fsm_turn_light

Go board Apio project. Top module: `FsmTurnLight` (`FsmTurnLight.v`).

Thunderbird-style turn signal on **4 LEDs** (Lab 4 idea, adapted from 3+3 lights).

## What it does

- Grow a bar of LEDs each second (`one_sec_pulse` → enable).
- **Direction:** `invert` (SW1, debounced) selects normal vs **bit-reversed** pattern in `QuadLight`.
- Target Lab behavior: IDLE + left/right; mid-sequence finishes even if the button is released; repeat if still held in IDLE.

## FSM (4 LEDs, Moore)

Outputs: `LED1 LED2 LED3 LED4` (1 = on).  
**Left** grows L1→L4; **right** grows L4→L1 (same as bit-reversing the left patterns).

![FSM](fsm_thunderbird.png)

```mermaid
stateDiagram-v2
  [*] --> IDLE: reset
  IDLE --> IDLE: else / both
  IDLE --> L1: left ∧ ¬right
  IDLE --> R1: right ∧ ¬left

  L1 --> L2: clk
  L2 --> L3: clk
  L3 --> L4: clk
  L4 --> IDLE: clk

  R1 --> R2: clk
  R2 --> R3: clk
  R3 --> R4: clk
  R4 --> IDLE: clk

  state IDLE: IDLE\n0000
  state L1: L1\n1000
  state L2: L2\n1100
  state L3: L3\n1110
  state L4: L4\n1111
  state R1: R1\n0001
  state R2: R2\n0011
  state R3: R3\n0111
  state R4: R4\n1111
```

| Side | Pattern sequence |
|------|------------------|
| Left | `1000 → 1100 → 1110 → 1111 → IDLE` |
| Right | `0001 → 0011 → 0111 → 1111 → IDLE` |

Also: [`fsm_thunderbird.dot`](fsm_thunderbird.dot) / [`.svg`](fsm_thunderbird.svg) / [`fsm_thunderbird.md`](fsm_thunderbird.md).

Lab 4 (Basys) uses 6 lights `LC LB LA | RA RB RC` with fill `001 → 011 → 111`; same idea, more lamps.

## Learning notes

### Lab pattern = growing `1`s, not one-hot

Thunderbird is **fill**: LA, then LA+LB, then LA+LB+LC — not a single walking bit `[1000]→[0100]→…`.

### Which arcs see the buttons

Only **IDLE** should look at `left`/`right`. Mid-sequence advances on the **tick** (and reset). Spec: release mid-pattern → still finish; repeat only if the side is still held alone when back in IDLE.

### `assign` vs `<=` vs `=`

| Form | Use |
|------|-----|
| `assign y = a;` | Continuous wire / combo (e.g. `LED1 = lit[0]`) |
| `<=` in `always @(posedge CLK)` | Flip-flops / FSM state |
| `=` in `always @(*)` | Combo procedural block |

**Rule of thumb**

- Must **remember** something across time? → `always @(posedge CLK)` with `<=`
- Just **compute** from what’s true right now? → `always @(*)` with `=` or a plain `assign`
- **Connect** bits to pins with no logic? → `assign` outside is enough (often clearer than `@(*)`)

**For this FSM:** next-state + lights stay in `@(*)`; only `state_p` updates live in the `posedge CLK` block (`state_p <= state_n` when `clk_en`).

Don’t treat a 1-cycle `clk_en` pulse as `always @(posedge clk_en)` — prefer `always @(posedge CLK) if (clk_en) …`.

`always @(*)` does **not** advance the machine by itself; it only drives `state_n` (the suggested next). The register + `clk_en` is what **takes** that suggestion once per slow tick.

### Module ports vs “globals”

Board LEDs are **top-level ports** (PCF names). Child modules get them only if the top declares and connects them. One driver per LED net.

### Module header / generate `if`

Port list ends with `);` (no trailing comma). Bare `if` at module scope ≠ combo logic (generate / syntax error).

### Mirror direction ≠ bitwise NOT

`~4'b0001` → `1110`. Left↔right grow needs **bit reverse**:

```verilog
{pat[0], pat[1], pat[2], pat[3]}  // 0001 → 1000
```

Put that once in `QuadLight` (`invert` input); FSM only walks `P1…P4`.

### `localparam` for patterns / states

Prefer `localparam [3:0] P1 = 4'b0001, …` over `` `define `` (scoped, typed width).

### Nonblocking RHS

```verilog
val <= P1;
if (invert) val <= ~val;  // BAD: ~val is OLD val, not ~P1
```

One expression: `val <= invert ? mirror(P1) : P1;`

### Switch toggle

`if (w_SW1) invert <= ~invert` on every `CLK` while held → millions of toggles. Use a **rising edge** (previous sample + debounced `w_SW1`), and keep `invert` **1 bit**.

### Instance vs signal

`.clk(osp)` is wrong if `osp` is the **instance name**. Pass the wire (`one_sec_clk` / `CLK`). Unused ports (e.g. `clk` on a pure `assign` LED mapper) can be removed.

### `default_nettype none`

Typos like `w_S1` vs `w_SW1` become hard errors (no implicit wires) — good; fix the name.

### Optional compact grow

For steps `0..3`: `val <= (4'b1 << (state+1)) - 4'b1` yields `0001,0011,0111,1111` — can replace a pattern table if you keep widths straight.

## Commands

```sh
source ../venv/bin/activate
cd fsm_turn_light
apio build
apio upload
apio test
apio sim
# redraw FSM: dot -Tpng fsm_thunderbird.dot -o fsm_thunderbird.png
```
