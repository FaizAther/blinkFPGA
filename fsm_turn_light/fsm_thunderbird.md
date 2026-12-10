# Go board turn FSM (4 LEDs)

Moore machine. Outputs: `LED1 LED2 LED3 LED4` (1 = on).

- **Left:** grow L1→L4: `1000 → 1100 → 1110 → 1111 → IDLE`
- **Right:** grow L4→L1: `0001 → 0011 → 0111 → 1111 → IDLE`
- Mid-sequence: advance on **clk** (ignore buttons); **reset** → IDLE
- In IDLE: `left∧¬right` → L1; `right∧¬left` → R1; both/none → stay
- Repeat if the side is still held alone when you return to IDLE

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

Graphviz: [`fsm_thunderbird.dot`](fsm_thunderbird.dot) → [`fsm_thunderbird.svg`](fsm_thunderbird.svg) / [`fsm_thunderbird.png`](fsm_thunderbird.png).
