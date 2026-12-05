# addr

Half adder in `Addr.v`, module `HalfAddr`. Inputs `a` and `b`, sum bit `s0`, carry `c1`.

## Half adder

```
   0       0       1       1
  +0      +1      +0      +1

0  0    0  1    0  1    1  0
c1 s0   c1 s0   c1 s0   c1 s0
```

| a | b | c1 | s0 |
|---|---|----|----|
| 0 | 0 | 0  | 0  |
| 0 | 1 | 0  | 1  |
| 1 | 0 | 0  | 1  |
| 1 | 1 | 1  | 0  |

`s0` is 1 when `a` and `b` differ, so `s0 = a ^ b`. `c1` is 1 when both inputs are 1, so `c1 = a & b`.

```verilog
assign s0 = a ^ b;
assign c1 = a & b;
```

## Full adder

Adds a third bit, carry-in `ci`. Sum bit `s`, carry-out `co`.

```
   0      0      0      0      1      1      1      1
   0      0      1      1      0      0      1      1
  +0     +1     +0     +1     +0     +1     +0     +1

0  0   0  1   0  1   1  0   0  1   1  0   1  0   1  1
co s   co s   co s   co s   co s   co s   co s   co s
```

| a | b | ci | co | s |
|---|---|----|----|---|
| 0 | 0 | 0  | 0  | 0 |
| 0 | 0 | 1  | 0  | 1 |
| 0 | 1 | 0  | 0  | 1 |
| 0 | 1 | 1  | 1  | 0 |
| 1 | 0 | 0  | 0  | 1 |
| 1 | 0 | 1  | 1  | 0 |
| 1 | 1 | 0  | 1  | 0 |
| 1 | 1 | 1  | 1  | 1 |

### Count the ones

Count how many of `a`, `b`, and `ci` are 1. That total is 0, 1, 2, or 3. Written in binary, the high bit is `co` and the low bit is `s`.

| ones | binary | co | s |
|------|--------|----|---|
| 0    | 00     | 0  | 0 |
| 1    | 01     | 0  | 1 |
| 2    | 10     | 1  | 0 |
| 3    | 11     | 1  | 1 |

`s` is the 1's place, so it is 1 when the count is 1 or 3. That is the XOR of all three inputs. `co` is the 2's place, so it is 1 when two or more inputs are 1.

### Sum

A half adder already XORs two bits. The full-adder sum is that result XOR the carry-in:

```verilog
s = (a ^ b) ^ ci;
```

`a` also chooses between XOR and XNOR of the other two bits. `a = 0` keeps `b ^ ci`. `a = 1` keeps the opposite, `b ~^ ci`.

```verilog
s = (~a & (b ^ ci)) | (a & (b ~^ ci));
```

### Carry

Start from the split on `a`:

```verilog
co = (a & (b | ci)) + (~a & (b & ci));
```

`a` and `~a` cannot both be 1, so the two products never overlap. On every row the `+` result is 0 or 1, the same as `|`. The boolean form is:

```verilog
co = (a & (b | ci)) | (~a & (b & ci));
```

Distribute the first product:

```verilog
a & (b | ci) = (a & b) | (a & ci);
```

```verilog
co = (a & b) | (a & ci) | (~a & b & ci);
```

The last product is 1 only for `a=0`, `b=1`, `ci=1`. For `a=1`, `b=1`, `ci=1` the first two products are already 1, and `~a & b & ci` is 0. Writing `b & ci` instead covers that same `a=0` row and adds nothing new on the `a=1` row:

```verilog
co = (a & b) | (a & ci) | (b & ci);
```

That is 1 when two or more of `a`, `b`, and `ci` are 1. Folding the first two products back together gives the same function with the `~a` removed:

```verilog
co = (a & (b | ci)) | (b & ci);
```

## Commands

```sh
source ../venv/bin/activate
cd addr
apio build
apio upload
apio test
apio sim
```
