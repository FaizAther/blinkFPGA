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

## Commands

```sh
source ../venv/bin/activate
cd seven_segmen_display
apio build
apio upload
apio test
apio sim
```
