# Session context — resume here

Handoff notes for continuing FPGA work on the Nandland Go board from another machine. Last updated during Cursor agent session (Aug 2026).

---

## Who / what

- **User:** C programmer, new to HDL/Verilog
- **Board:** [Nandland Go board](https://www.nandland.com/goboard/) — Lattice iCE40 HX1K, 25 MHz clock
- **USB ID when connected:** `0403:6010` (FT2232, product `Dual RS232-HS`)
- **Toolchain:** Apio CLI + Yosys + nextpnr-ice40 + iceprog (open source, not iCEcube2)
- **Repo:** `git@github.com:FaizAther/blinkFPGA.git` (branch `main`)

---

## First-time setup (new machine)

```sh
cd fpga
python3 -m venv venv
source venv/bin/activate
pip install apio
apio packages install
apio drivers install ftdi          # needs sudo
sudo usermod -aG plugdev $USER      # then re-login
```

Verify board:

```sh
apio devices scan-usb
# PRODUCT must show "Dual RS232-HS", not "--unavail--"
```

Apio packages live in `~/.apio/packages/` (not in repo). venv is in `./venv/`.

---

## Repo layout

```
fpga/
├── README.md              # USB discovery + apio install + examples
├── CONTEXT.md             # this file
├── new-project.sh         # scaffold new apio project: ./new-project.sh my_name
├── learning/
│   ├── README.1.md        # HDL basics, <= vs =, latches/FFs, combo/seq, GTKWave, PCF
│   └── README.2.md        # edge detect, debounce, modules, testbench tips
├── blinky/                # full demo: switches, counter blink, SW4 toggle
├── blinky_basic/          # LED1 = SW1 & SW2 (combinational)
├── switch/                # toggle LED1 on SW1 rising edge (raw switch)
├── debounced_switch/      # same + DebouncedSwitch submodule
├── multiplexer/           # SW1/SW2 select which LED gets SW3
├── shift_register/        # 4-bit shift reg, SW1 serial in, LEDs show bits
├── leds/                  # apio example: all LEDs on
└── template/              # apio example skeleton
```

Each project is a self-contained Apio dir: `apio.ini`, `go-board.pcf`, `*.v`, optional `*_tb.v`.

---

## Projects summary

| Project | Top module | Behavior |
|---------|------------|----------|
| `blinky_basic` | `Test` | `LED1 = SW1 & SW2` |
| `blinky` | `Test` | LED1 active-low when both SW pressed; LED2/3 counter bits; LED4 toggles on SW4 press/release |
| `switch` | `Test` | Toggle LED1 on each SW1 press (edge detect on raw SW1) |
| `debounced_switch` | `Test` | Same as switch but SW1 through `DebouncedSwitch` (~10 ms filter) |
| `multiplexer` | `Multiplexer` | SW1/SW2 decode which LED; SW3 is data input |
| `shift_register` | `ShiftRegister` | `{r[2:0], SW1}` each clock; LEDs = register bits |

Per-project READMEs exist in most folders.

---

## Standard workflow

```sh
source venv/bin/activate
cd <project>
apio build
apio upload
apio test          # batch sim
apio sim           # sim + GTKWave
```

New project:

```sh
./new-project.sh my_project
# creates my_project/MyProject.v, MyProject_tb.v, apio.ini, go-board.pcf, README.md
```

---

## Key Verilog concepts covered (see learning/)

- **HDL ≠ C** — describes parallel hardware, not sequential program
- **Combinational** — `assign`, `always @(*)` with `=`, no memory
- **Sequential** — `always @(posedge CLK)` with `<=`, flip-flops
- **`<=` vs `=`** — non-blocking for clocked; blocking for combo/TB
- **Latch vs FF** — incomplete `if` in combo → latch; clock edge → FF
- **Level vs edge trigger** — sample buttons on CLK, don't use SW as clock
- **Edge detection** — `r_prev <= in; if (!r_prev && in) ...`
- **Debouncing** — count stable cycles before accepting switch change
- **Module instantiation** — `ModuleName inst (.port(wire), ...)`
- **Constraints** — `.pcf` for pins (Apio/iCE40); `.sdc` NOT used unless `--sdc` in apio.ini
- **Testbench** — needs CLK if design uses it; `$display` before `$fatal`; `1'b1` not `0'b1`

---

## Fixes / gotchas already hit

| Issue | Fix |
|-------|-----|
| USB `--unavail--` in apio scan | Add user to `plugdev`, re-login, replug board |
| `apio examples fetch` in repo root | Use `-d dirname` (root not empty) |
| `always @(posedge CLK, SW4)` | Not synthesizable — clock only, sample SW inside |
| Missing comma in port list | `output LED1,` before next port |
| GTKWave GIO/GLIBC warnings | `export GIO_MODULE_DIR="/nonexistent"` in `~/.apio/packages/oss-cad-suite/bin/gtkwave` (may reset on `apio packages install --force`) |
| TB race on posedge | Use `#1` after `@(posedge CLK)` before checking registers |
| `timing.sdc` in project | Ignored by default on iCE40; use `set_frequency CLK 25` in PCF or `--freq 25` in apio.ini |

---

## Files worth reading first when resuming

1. `learning/README.1.md` — fundamentals
2. `learning/README.2.md` — switch/edge/debounce/modules
3. `switch/Switch.v` + `debounced_switch/DebouncedSwitch.v` — progression
4. `shift_register/ShiftRegister.v` + `ShiftRegister_tb.v` — shift + test patterns

---

## Git state (at handoff)

- Remote: `origin` → `git@github.com:FaizAther/blinkFPGA.git`
- Branch: `main`
- Some local changes may be uncommitted (e.g. `blinky/Blinky.v`, new project dirs). Run `git status` on the new machine after clone/pull.

---

## Prompt for next agent session

Paste this to Cursor when resuming:

> I'm working on the Nandland Go board with Apio (repo blinkFPGA). Read `CONTEXT.md` and `learning/README.1.md` / `README.2.md`. I'm a C programmer learning Verilog. Current projects are under `blinky/`, `switch/`, `debounced_switch/`, `multiplexer/`, `shift_register/`. Toolchain is venv + apio; board needs plugdev group.

---

## Hardware notes

- Go board appears as FT2232 `0403:6010`
- Apio board id: `go-board`
- Pin constraints: `go-board.pcf` (from Nandland / apio examples)
- Flash ID `0xFF` warnings during upload are normal; OK if `VERIFY OK`
