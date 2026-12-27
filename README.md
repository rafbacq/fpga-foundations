# FPGA Foundations

SystemVerilog building blocks and a working button counter on the TUL PYNQ-Z2.
A 125 MHz clock drives an independent heartbeat LED and a three-bit press counter.
The first board build uses **39 LUTs and 79 registers** and meets the specified
125 MHz timing constraints.

[Hardware](#hardware) · [Timing and area](#timing-and-area) · [Run the tests](#run-the-tests) · [Build the bitstream](#build-the-bitstream)

## Hardware

The [board top](boards/pynq_z2/top.sv) connects two counters and two debouncers.
The [XDC](constraints/top.xdc) maps the 8 ns clock to H16 and assigns the buttons and LEDs.

![Elaborated Vivado schematic showing the two counter instances and two button filters](docs/day3/hierarchy.png)

| Control | Expected behavior |
| --- | --- |
| LD0 | Bit 26 of a free-running 27-bit counter. The calculated period is 2²⁷ / 125,000,000 = 1.074 s, about 0.931 Hz. |
| BTN1 | Each accepted press increments LD3–LD1 once. Holding BTN1 keeps the count steady. |
| BTN0 | Holding the button clears LD3–LD1, even during a press of BTN1. LD0 keeps blinking. |

**Board check, December 27, 2026.** Verified blinking, single increments, hold,
wrap from 7 to 0 and reset on the PYNQ-Z2 over JTAG. The blink rate above is
calculated from the clock and divider.

Two synchronizer stages sample each button. A new level must persist for
1,250,000 synchronized samples (10 ms). A one-cycle pulse enables counting,
while the sustained level holds the counter in reset. The counter uses reset priority.

## Timing and area

Baseline from the Vivado 2026.2 GUI build for `xc7z020clg400-1`.
Timing is post-route. Resource counts come from the placed design.

| Check | Worst slack | Total negative slack | Failing endpoints |
| --- | ---: | ---: | ---: |
| [Setup](docs/day3/setup.png) | +4.276 ns | 0 ns | 0 / 119 |
| [Hold](docs/day3/hold.png) | +0.243 ns | 0 ns | 0 / 119 |
| [Pulse width](docs/day3/pulse-width.png) | +3.500 ns | 0 ns | 0 / 80 |

| Slice LUTs | Slice registers | BRAM tiles | DSP slices |
| ---: | ---: | ---: | ---: |
| 39 | 79 | 0 | 0 |

The slowest setup path runs between bits 20 and 18 of the increment debouncer's
stability counter. Routing accounts for 2.757 ns of the 3.720 ns data path.
Vivado reported zero unconstrained internal endpoints. The two active button
inputs and four LED outputs have no external I/O delay constraints. The slack
values describe the constrained paths.

[Resource screenshot](docs/day3/utilization.png) · [Device before placement](docs/day3/device-before-placement.png) · [Placed design](docs/day3/placement.png)

## Run the tests

Use GNU Make, Python with cocotb 2.x, Verilator, Icarus Verilog and Verible on
Linux or WSL. The root Makefile also recognizes the local FPGA venv and OSS
CAD Suite under the home directory. Run these from the repository root.

```bash
make lint
make test
make test SIM=icarus
make test BLOCK=counter
```

The [counter suite](tb/counter/test_counter.py) checks reset, counting, hold,
wraparound and reset priority. The test target discovers suites under
`tb/<block>/` with a Makefile and a matching `test_<block>.py`.
It skips the empty debounce placeholder until tests are added.

[GitHub Actions](.github/workflows/ci.yml) runs lint and the available suites
on Verilator and Icarus for pushes and pull requests. Each simulator uploads
its XML results. Lint includes the reusable RTL and the board hierarchy.

## Build the bitstream

From WSL, use a Windows-mounted checkout and Windows Vivado 2026.2 with
Zynq-7000 support. The default launcher is
`C:\AMDDesignTools\2026.2\Vivado\bin\vivado.bat`.
Override `VIVADO_BAT` in Make for a different installation.

```bash
make bit
```

The [Tcl script](scripts/build.tcl) reads the three design files and XDC,
synthesizes, places and routes the design, then writes reports and
`build/top.bit`. The board can stay off. Review setup, hold and pulse width
in the timing report before programming.

| Local output | What to check |
| --- | --- |
| `reports/top_timing.rpt` | Clock, setup, hold, pulse width and unconstrained paths |
| `reports/top_util.rpt` | Resource usage after routing |
| `reports/methodology.rpt` | Methodology warnings |
| `build/vivado.log` | Tool messages and build errors |

For a hardware check, select JTAG boot and USB power with the board off.
Connect PROG/UART with a data cable, power on, then use Vivado Hardware Manager
to auto-connect and program the Zynq with `build/top.bit`. Press BTN0 before
checking the eight-count sequence. The JTAG configuration is volatile.
